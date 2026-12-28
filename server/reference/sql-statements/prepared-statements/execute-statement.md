---
description: >-
  Run a previously prepared statement. This command executes the statement using
  the specified name, optionally supplying input parameters.
---

# EXECUTE Statement

## Syntax

```bnf
EXECUTE [LOCAL] stmt_name
    [USING param[, param] ...]

param:
    expression | IGNORE | DEFAULT
```

## Description

After preparing a statement with [PREPARE](prepare-statement.md), you execute it with an`EXECUTE` statement that refers to the prepared statement name. If the prepared statement contains any parameter markers, you must supply a`USING` clause that lists expressions containing the values to be bound to the parameters. The `USING` clause must name exactly as many expressions as the number of parameter markers in the statement.

You can execute a given prepared statement multiple times, passing different variables to it or setting the variables to different values before each execution.

If the specified statement has not been PREPAREd, an error similar to the following is produced:

```sql
ERROR 1243 (HY000): Unknown prepared statement handler (stmt_name) given to EXECUTE
```

Parameters can be arbitrary expressions, not just user variables (@var\_name). Subqueries and stored function calls are not supported. `IGNORE` and `DEFAULT` can be used for parameters that supply column values, for example in an [INSERT](../data-manipulation/inserting-loading-data/insert.md) statement.

### LOCAL Statement Names

{% hint style="info" %}
`EXECUTE LOCAL` is available from MariaDB 13.1.1.
{% endhint %}

Inside a stored procedure, `EXECUTE LOCAL spvar` executes the prepared statement whose name is the _value_ of the stored-procedure variable `spvar`, rather than a literal name. A `USING` clause is supported as usual. `EXECUTE LOCAL` is only valid inside a stored procedure, and like the plain form is not permitted in stored functions or triggers.

**Example:**

```sql
CREATE PROCEDURE p1()
BEGIN
  DECLARE spvar_with_ps_name VARCHAR(64) DEFAULT 'my_stmt';
  DECLARE a INT DEFAULT 5;

  PREPARE my_stmt FROM 'SELECT ?';
  EXECUTE LOCAL spvar_with_ps_name USING a;
END;
```

## Example

See [example in PREPARE](prepare-statement.md#example).

## See Also

* [EXECUTE IMMEDIATE](execute-immediate.md)

<sub>_This page is licensed: GPLv2, originally from_</sub> [<sub>_fill\_help\_tables.sql_</sub>](https://github.com/MariaDB/server/blob/main/scripts/fill_help_tables.sql)

{% @marketo/form formId="4316" %}
