---
description: Write the result of a SELECT statement to a file with SELECT ... INTO OUTFILE.
---

# SELECT INTO OUTFILE

## Syntax

```bnf
SELECT ... INTO OUTFILE 'file_name'
        [CHARACTER SET charset_name]
        [export_options]

export_options:
    [{FIELDS | COLUMNS}
        [TERMINATED BY 'string']
        [[OPTIONALLY] ENCLOSED BY 'char']
        [ESCAPED BY 'char']
    ]
    [LINES
        [STARTING BY 'string']
        [TERMINATED BY 'string']
    ]
```

![Railroad diagram of SELECT INTO OUTFILE — equivalent to the BNF above](../../../../.gitbook/assets/select-into-outfile-railroad.svg)

![Railroad diagram of export_options](../../../../.gitbook/assets/select-into-outfile-export-options-railroad.svg)

## Description

`SELECT INTO OUTFILE` writes the resulting rows to a file, and allows the use of column and row terminators to specify a particular output format. The default is to terminate fields with tabs (`\t`) and lines with newlines (`\n`).

_file\_name_ can be an absolute path or a relative path. A relative path that includes a directory starts from the [data directory](../../../../server-management/variables-and-modes/server-system-variables.md#datadir). A file name without a directory is written to the directory of the current database, inside the data directory.

The file must not exist. It cannot be overwritten. A user needs the [FILE](../../account-management-sql-statements/grant.md#global-privileges) privilege to run this statement. Also, MariaDB needs permission to write files in the specified location. If the [secure\_file\_priv](../../../../server-management/variables-and-modes/server-system-variables.md#secure_file_priv) system variable is set to a non-empty directory name, the file can only be written to that directory or one of its subdirectories.

The [LOAD DATA INFILE](../inserting-loading-data/load-data-into-tables-or-index/load-data-infile.md) statement complements `SELECT INTO OUTFILE`.

### Character Sets

The `CHARACTER SET` clause specifies the [character set](../../../data-types/string-data-types/character-sets/) in which the results are to be written. Without the clause, no conversion takes place (the binary character set). In this case, if there are multiple character sets, the output will contain these too, and may not easily be able to be reloaded.

In cases where you have two servers using different character-sets, using `SELECT INTO OUTFILE` to transfer data from one to the other can have unexpected results. To ensure that MariaDB correctly interprets the escape sequences, use the `CHARACTER SET` clause on both the `SELECT INTO OUTFILE` statement and the subsequent [LOAD DATA INFILE](../inserting-loading-data/load-data-into-tables-or-index/load-data-infile.md) statement.

## Example

The following example produces a file in the CSV format:

```sql
SELECT customer_id, firstname, surname FROM customer
  INTO OUTFILE '/exportdata/customers.txt'
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\n';
```

The following ANSI syntax is also supported for simple `SELECT` without `UNION` :

```sql
SELECT customer_id, firstname, surname INTO OUTFILE '/exportdata/customers.txt'
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\n'
  FROM customers;
```

If you want to use the ANSI syntax with `UNION` or similar construct you have to use the syntax:

```sql
SELECT  * INTO OUTFILE "/tmp/skr3" 
FROM (SELECT * FROM t1 UNION SELECT * FROM t1);
```

## See Also

* [SELECT](select.md)
* [LOAD\_FILE()](../../../sql-functions/string-functions/load_file.md) function
* [LOAD DATA INFILE](../inserting-loading-data/load-data-into-tables-or-index/load-data-infile.md)
* [SELECT INTO Variable](../../programmatic-compound-statements/selectinto.md)
* [SELECT INTO DUMPFILE](select-into-dumpfile.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
