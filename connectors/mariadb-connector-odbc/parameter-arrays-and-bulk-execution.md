---
description: >-
  Use parameter arrays with MariaDB Connector/ODBC. Learn when the driver sends
  an array in one bulk execution, when it runs the statement once per row, and
  how to bind the arrays.
icon: layer-group
---

# Parameter Arrays and Bulk Execution

An ODBC application can run one prepared statement for many sets of parameter values with a single `SQLExecute()` call. MariaDB Connector/ODBC sends the whole array to the server in one bulk execution when the statement and the binding allow it. Otherwise, it runs the statement once for each set of values. This page describes when each of the two happens and how to bind the arrays.

The page covers only the parts that are specific to the driver. For the general ODBC API, see the Microsoft [ODBC documentation](https://learn.microsoft.com/en-us/sql/odbc/reference/develop-app/binding-arrays-of-parameters).

## Statement Attributes

The driver supports these statement attributes for parameter arrays:

| Attribute | Purpose |
| --- | --- |
| `SQL_ATTR_PARAMSET_SIZE` | Number of parameter sets (rows) in the array. |
| `SQL_ATTR_PARAM_BIND_TYPE` | Layout of the bound values. Use `SQL_PARAM_BIND_BY_COLUMN` for column-wise binding, or the size of a row structure for row-wise binding. |
| `SQL_ATTR_PARAM_STATUS_PTR` | Array that receives a status for each parameter set. |
| `SQL_ATTR_PARAMS_PROCESSED_PTR` | Receives the number of parameter sets processed. |
| `SQL_ATTR_PARAM_OPERATION_PTR` | Array in which a value of `SQL_PARAM_IGNORE` makes the driver skip that parameter set. |
| `SQL_ATTR_PARAM_BIND_OFFSET_PTR` | Offset that is added to the bound addresses. |

## When the Driver Uses Bulk Execution

The driver checks the conditions each time the statement runs. It uses bulk execution only when all of the following are true:

* `SQL_ATTR_PARAMSET_SIZE` is greater than 1.
* The binding is column-wise: `SQL_ATTR_PARAM_BIND_TYPE` is `SQL_PARAM_BIND_BY_COLUMN`, which is the default.
* The statement is an `INSERT`, a `REPLACE`, or an `UPDATE`. The driver decides this from the first keyword of the statement text. `REPLACE` is handled like `INSERT`.
* No parameter is a data-at-execution parameter. That is, no parameter uses `SQL_DATA_AT_EXEC` or `SQL_LEN_DATA_AT_EXEC()` as its length or indicator.

If any condition is not met, the driver runs the statement once for each parameter set, in order. A `SELECT`, `DELETE` or `CALL` statement always runs this way, as does a statement with row-wise binding.

If the server does not support bulk operations, the driver prepares the statement on the client side instead of using a server-side prepared statement.

## Differences in Results

The status array and the return code of `SQLExecute()` differ between the two ways of running a statement:

| | Bulk execution | One execution per row |
| --- | --- | --- |
| Success | Every entry of the status array is `SQL_PARAM_SUCCESS`. | The entry of each parameter set that succeeded is `SQL_PARAM_SUCCESS`. |
| Failure | `SQLExecute()` returns `SQL_ERROR`, and the whole array fails together: in a test on an InnoDB table, none of the rows was inserted. The status array does not tell you which row caused the error, so read the statement's diagnostic record with `SQLGetDiagRec()` instead. | When the server rejects a row, do not rely on the status entries of the rows after it, or on those rows having run: in a test, a row after the rejected one was not inserted (see [ODBC-532](https://jira.mariadb.org/browse/ODBC-532)). `SQLExecute()` returns `SQL_SUCCESS_WITH_INFO` if some parameter sets succeeded, and `SQL_ERROR` if none did. |
| Skipped rows (`SQL_PARAM_IGNORE`) | Skipped. | Skipped. The status entry is `SQL_PARAM_UNUSED`. |

## Example: Column-Wise Array Binding

The following example inserts three rows into a table with one `SQLExecute()` call. It binds one array for each column, which meets the conditions for bulk execution. The example omits error handling to keep it short. In your application, check the return code of every ODBC call.

```sql
CREATE TABLE test.contacts (id INT PRIMARY KEY, name VARCHAR(20));
```

```c
#ifdef _WIN32
#include <windows.h>   /* must come before sql.h on Windows */
#endif
#include <stdio.h>
#include <sql.h>
#include <sqlext.h>

#define ROWS     3
#define NAME_LEN 20

/* One array for each column. For the string column, a fixed-width
   buffer for each row, and an indicator for each row. The arrays must stay
   valid until the statement is executed and then freed or has its parameters
   reset, so here they are file-scope, not local variables. */
SQLINTEGER ids[ROWS]               = { 1, 2, 3 };
SQLCHAR    names[ROWS][NAME_LEN]   = { "Ann", "Bob", "Cy" };
SQLLEN     name_ind[ROWS]          = { SQL_NTS, SQL_NTS, SQL_NTS };

SQLUSMALLINT status[ROWS];
SQLULEN      processed = 0;

void insert_contacts(SQLHSTMT stmt)
{
  /* Column-wise binding of ROWS parameter sets */
  SQLSetStmtAttr(stmt, SQL_ATTR_PARAM_BIND_TYPE,
                 (SQLPOINTER)SQL_PARAM_BIND_BY_COLUMN, 0);
  SQLSetStmtAttr(stmt, SQL_ATTR_PARAMSET_SIZE, (SQLPOINTER)ROWS, 0);

  /* Optional: collect a status for each row and the number of rows processed */
  SQLSetStmtAttr(stmt, SQL_ATTR_PARAM_STATUS_PTR, status, 0);
  SQLSetStmtAttr(stmt, SQL_ATTR_PARAMS_PROCESSED_PTR, &processed, 0);

  SQLPrepare(stmt, (SQLCHAR *)"INSERT INTO test.contacts (id, name) VALUES (?, ?)",
             SQL_NTS);

  /* Fixed-length column: no indicator needed */
  SQLBindParameter(stmt, 1, SQL_PARAM_INPUT, SQL_C_SLONG, SQL_INTEGER,
                   0, 0, ids, 0, NULL);
  /* String column: buffer length is the width of one row of the array */
  SQLBindParameter(stmt, 2, SQL_PARAM_INPUT, SQL_C_CHAR, SQL_VARCHAR,
                   NAME_LEN - 1, 0, names, NAME_LEN, name_ind);

  SQLRETURN rc = SQLExecute(stmt);
  if (SQL_SUCCEEDED(rc))
  {
    printf("Parameter sets processed: %lu\n", (unsigned long)processed);
  }
}
```

If you change the example to use row-wise binding, or add a parameter that you send with `SQLPutData()`, the driver runs the `INSERT` once for each row instead of sending the array in one bulk execution.

## See Also

* [Batch Operations with MariaDB Connector/C](../mariadb-connector-c/batch-operations-with-mariadb-connector-c.md): the C API that the driver builds on for bulk execution
* [About MariaDB Connector/ODBC](mariadb-connector-odbc-guide.md)
