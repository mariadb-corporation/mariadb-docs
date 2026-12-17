---
description: >-
  How the CONNECT OPTION_LIST table option works, which keys it accepts for each
  table type, their defaults, and which table options it cannot override.
---

# CONNECT OPTION_LIST Options

CONNECT handles many table types, and most type-specific settings do not have their own `CREATE TABLE` option. They are set in the `OPTION_LIST` table option instead. This page explains how `OPTION_LIST` is read and lists the keys that CONNECT looks up in it, grouped by table type. The options that have their own `CREATE TABLE` option are described in [CONNECT Create Table Options](connect-create-table-options.md).

## Syntax

```sql
... OPTION_LIST='key1=value1,key2=value2,...'
```

* Entries are separated by commas, so a value cannot contain a comma. A value can contain an equals sign: only the first `=` of an entry separates the key from the value.
* Keys are not case sensitive.
* Spaces around keys and values are ignored.
* A key is read up to 15 characters, and a value up to 255 characters. Longer text is cut.
* An entry without `=` is a key with an empty value.
* CONNECT does not check the list for unknown keys. A key that CONNECT does not look up, such as a misspelled one, is ignored without an error.

### Value types

The value type is decided by the key, not by the value:

* **Boolean** keys are true when the value is empty, starts with `y` or `Y`, or is a non-zero number. Any other value, such as `no` or `0`, is false.
* **Number** keys are read as a whole number. Text that is not a number gives 0.
* **String** keys are used as written.

## Options that OPTION_LIST can and cannot set

When CONNECT looks up an option, it reads the dedicated `CREATE TABLE` option first.

* **String options** that have a dedicated option (for example `FILE_NAME`, `TABNAME`, `DBNAME`, `SRCDEF`, `COLIST`, `CONNECTION`) are read from `OPTION_LIST` only if the dedicated option is not set. Some keys use a different name than the `CREATE TABLE` option:

  | Key in OPTION_LIST   | CREATE TABLE option |
  | -------------------- | ------------------- |
  | `Type`               | `TABLE_TYPE`        |
  | `Optname`            | `XFILE_NAME`        |
  | `Tablist`            | `TABLE_LIST`        |
  | `Database`, `DBname` | `DBNAME`            |
  | `Separator`          | `SEP_CHAR`          |
  | `Connect`            | `CONNECTION`        |
  | `URL`                | `HTTP`              |

* **Number and Boolean options** that have a dedicated option are never read from `OPTION_LIST`. A dedicated value always applies, even when it is the default. These options can be set only with their own `CREATE TABLE` option:

  `LRECL`, `BLOCK_SIZE`, `MULTIPLE`, `HEADER`, `QUOTED`, `ENDING`, `COMPRESS`, `MAPPED`, `HUGE`, `SPLIT`, `READONLY`, `SEPINDEX`, and `ZIPPED`.

  The exception is `Split` for [VEC](connect-table-types/connect-vec-table-type.md) tables, described below, which CONNECT reads as a number and therefore takes from `OPTION_LIST`.

* Some names that look like options do not come from `OPTION_LIST`. `Avglen` is the `AVG_ROW_LENGTH` table option, `Estimate` is the `MAX_ROWS` table option, and `Query_String`, `Table_charset`, and `Partname` come from the statement, the table, and the partition.

## File tables

These keys apply to tables based on a data file: [DOS and FIX](connect-table-types/connect-dos-and-fix-table-types.md), [BIN](connect-table-types/connect-bin-table-type.md), [CSV and FMT](connect-table-types/connect-csv-and-fmt-table-types.md), [DBF](connect-table-types/connect-dbf-table-type.md), [VEC](connect-table-types/connect-vec-table-type.md), [JSON](connect-table-types/connect-json-table-type/README.md), and [zipped files](connect-table-types/connect-zipped-file-tables.md).

### Zipped files

These keys are read when `ZIPPED=1` for the file table types above.

| Key          | Type    | Default                                      | What it does                                                                                                                                  |
| ------------ | ------- | -------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `Entry`      | String  | none                                         | The name or pattern of the entry in the zip file. A pattern uses `*` or `?`.                                                                  |
| `Mulentries` | Boolean | true if `Entry` contains `*` or `?`          | Whether the table reads several entries of the zip file.                                                                                      |
| `Append`     | Boolean | false                                        | Used when a zipped table is created. Adds the entry to an existing zip file.                                                                  |
| `Password`   | String  | none                                         | The password of the zip file.                                                                                                                 |
| `Load`       | String  | none                                         | Read by `CREATE TABLE` only. The file to load into the zip file, as the entry named by `Entry`. |

When `CREATE TABLE` loads a file with `Load`, it reads `Append` and `Mulentries` itself, and for these two it treats a value as true only if it starts with `1`, `Y`, or `y`, or is `ON`. The default is false.

### FIX and BIN

| Key      | Type    | Default | What it does                                                                                                                |
| -------- | ------- | ------- | --------------------------------------------------------------------------------------------------------------------------- |
| `EOF`    | Number  | 0       | A non-zero value means the file ends with an extra end-of-file character (0x0A).                                             |
| `Padded` | Boolean | false   | The table file is padded.                                                                                                   |
| `Blksize`| Number  | 0       | The block size in bytes of a padded file. When `Padded` is true, the number of records in a block is `Blksize` divided by `LRECL`. |
| `Endian` | String  | none    | The byte order of binary numbers, `L` for little endian or `B` for big endian. Only the first letter is used. Column formats can override it. |

### CSV and FMT

| Key      | Type    | Default | What it does                                                                                                  |
| -------- | ------- | ------- | ------------------------------------------------------------------------------------------------------------- |
| `Maxerr` | Number  | 0       | The maximum number of bad lines.                                                                              |
| `Accept` | Boolean | false   | When true and `Maxerr` is 0, all bad lines are accepted.                                                       |

### DBF

| Key        | Type    | Default | What it does                                                                                                              |
| ---------- | ------- | ------- | ------------------------------------------------------------------------------------------------------------------------- |
| `Maxerr`   | Number  | 0       | The maximum number of bad records.                                                                                        |
| `Accept`   | Boolean | false   | When true, bad records are accepted.                                                                                      |
| `Readmode` | Number  | 0       | Which records are read: 0 for records that are not deleted, 1 for all records, and 2 for deleted records only.            |

### VEC

| Key     | Type   | Default                                       | What it does                                                                                       |
| ------- | ------ | --------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| `Split` | Number | 1 if `MAX_ROWS` is not set, otherwise 0       | Whether each column is stored in its own file (split). Use `Split=0` or `Split=1` in `OPTION_LIST`. |

For VEC tables, CONNECT takes `Split` from `OPTION_LIST`. The `SPLIT` table option is only checked at creation time, to reject a split table without a file name.

## JSON tables

These keys apply to [JSON](connect-table-types/connect-json-table-type/README.md) tables, including JSON tables over a MongoDB connection and the BSON variant. See [JSON table definition](connect-table-types/connect-json-table-type/connect-json-table-definition.md) for examples.

| Key         | Type    | Default | What it does                                                                                                                                                  |
| ----------- | ------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Object`    | String  | none    | The path, inside the JSON document, of the part that holds the table rows. A leading `$` and `.` are removed.                                                 |
| `Expand`    | String  | none    | The name of the column whose array is expanded into several rows.                                                                                              |
| `Limit`     | Number  | 50      | The maximum number of array values used when an array is expanded.                                                                                              |
| `Pretty`    | Number  | 2       | The layout of the file. With 2, the file is read as one document. With other values, `LRECL` must be specified when columns are discovered.                    |
| `Jmode`     | Number  | 0       | The kind of value that each row is: 0 for an object, 1 for an array, and 2 for a value.                                                                         |
| `Base`      | Number  | 0       | The base of array indexes. Any non-zero value means 1.                                                                                                         |
| `Accept`    | Boolean | false   | When true, a column is kept during column discovery even if its type cannot be determined, for example a void array.                                          |
| `Separator` | String  | `.`     | The character separating the parts of a JSON path. Same as `SEP_CHAR`.                                                                                         |

### JSON column discovery

These keys are read only when `CREATE TABLE` has no column definitions and CONNECT discovers the columns.

| Key         | Type    | Default                                       | What it does                                                                                                                         |
| ----------- | ------- | --------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| `Level`     | Number  | The `connect_default_depth` system variable   | How deep in the JSON tree columns are discovered. Values below that depth are not discovered as separate columns.                   |
| `Depth`     | Number  | The value of `Level`                          | Same as `Level`. When both are set, `Depth` is used.                                                                                  |
| `Stringify` | String  | none                                          | A list of column names that are discovered as text columns holding the JSON text of the value.                                       |
| `Jsize`     | Number  | 1024                                          | The length of the text columns that hold a nested JSON value: those at the depth limit and those listed in `Stringify`.             |
| `Fullarray` | Boolean | false                                         | When true, discovery looks at up to `Limit` values of each array, and names the columns with a numeric suffix such as `_0`, `_1`.    |

## MONGO tables

These keys apply to [MONGO](connect-table-types/connect-mongo-table-type.md) tables, and to JSON tables that use a connection. The names are the same for both.

| Key        | Type    | Default                                                 | What it does                                                                |
| ---------- | ------- | ------------------------------------------------------- | --------------------------------------------------------------------------- |
| `Pipeline` | Boolean | false                                                   | `COLIST` is an aggregation pipeline.                                        |
| `Version`  | Number  | 3                                                       | The version of the MongoDB driver.                                          |
| `Driver`   | String  | none                                                    | The MongoDB driver, C or Java.                                              |
| `Wrapper`  | String  | `Mongo3Interface`, or `Mongo2Interface` for version 2   | The name of the Java wrapper.                                               |
| `Stringify`| String  | none                                                    | Same as for JSON tables.                                                    |
| `Base`     | Number  | 0                                                       | Same as for JSON tables.                                                    |

## XML tables

These keys apply to [XML](connect-table-types/connect-xml-table-type.md) tables.

| Key         | Type    | Default                                            | What it does                                                                                                                                  |
| ----------- | ------- | -------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `Coltype`   | String  | `T`                                                | The default column type. `A`, `@`, or `0` for attributes. `T`, `N`, or `1` for tags. `C`, `P`, `H`, or `2` for an HTML table. Only the first letter is used. |
| `Rownode`   | String  | none, or `TR` for an HTML table                    | The name of the first-level nodes, which are the rows.                                                                                         |
| `Colnode`   | String  | none, or `TD` for an HTML table                    | The name of the second-level nodes.                                                                                                            |
| `Mulnode`   | String  | none                                               | The name of the node that has multiple values.                                                                                                 |
| `Expand`    | Boolean | false                                              | Put multiple tags in several rows.                                                                                                             |
| `Limit`     | Number  | 50                                                 | The limit of multiple values.                                                                                                                  |
| `XmlDB`     | String  | none                                               | The name of the XML DB node.                                                                                                                   |
| `Nslist`    | String  | none                                               | The list of namespaces to register.                                                                                                            |
| `DefNs`     | String  | none                                               | A name for the default namespace.                                                                                                              |
| `Attribute` | String  | none                                               | The attributes of the table node.                                                                                                              |
| `HeadAttr`  | String  | none                                               | The attributes of the header node.                                                                                                             |
| `Encoding`  | String  | `UTF-8`                                            | The encoding of a new XML table file.                                                                                                          |
| `Xmlsup`    | String  | `*`                                                | The XML parser. A value starting with `M` or `D` selects the MS-DOM parser, and any other value except `*` selects libxml2. The default is MS-DOM on Windows and libxml2 on other systems. |
| `Skipnull`  | Boolean | false                                              | Read during column discovery only. Skip null columns.                                                                                          |
| `Entry`     | String  | none                                               | For zipped files, the name or pattern of the zip entry.                                                                                        |
| `Mulentries`| Boolean | false                                              | For zipped files, whether several entries are read. Read only if `Entry` is not set; otherwise it is true when `Entry` contains `*` or `?`.   |
| `Name`, `Table_name` | String | the table name                          | Deprecated names for `TABNAME`.                                                                                                                |
| `Flag`      | Number  | none                                               | No longer supported. Setting it returns an error.                                                                                              |

## INI and DIR tables

| Key       | Table type                                                                               | Type    | Default | What it does                                                                                    |
| --------- | ---------------------------------------------------------------------------------------- | ------- | ------- | ----------------------------------------------------------------------------------------------- |
| `Layout`  | [INI](connect-table-types/connect-ini-table-type.md)                                      | String  | `C`     | `R` for row layout or `C` for column layout. Only the first letter is used.                      |
| `Secsize` | [INI](connect-table-types/connect-ini-table-type.md)                                      | Size    | `8K`    | The length of the section list buffer. A number, optionally followed by `K` or `M`.             |
| `Subdir`  | [DIR](connect-table-types/connect-table-types-special-virtual-tables.md#dir-type)         | Boolean | false   | Include subdirectories.                                                                          |
| `Nodir`   | [DIR](connect-table-types/connect-table-types-special-virtual-tables.md#dir-type)         | Boolean | true    | Exclude directories from the file list.                                                          |

## REST tables

A [REST](connect-table-types/connect-files-retrieved-using-rest-queries.md) table is a JSON, XML, or CSV table that has the `HTTP` or `URI` option.

| Key    | Type    | Default | What it does                                                                                                                       |
| ------ | ------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| `Curl` | Boolean | false   | Retrieve the file with curl. CONNECT also uses curl when the REST library is not available.                                        |

## External tables

These keys apply to [ODBC](connect-table-types/connect-odbc-table-type-accessing-tables-from-another-dbms.md), [JDBC](connect-table-types/connect-jdbc-table-type-accessing-tables-from-another-dbms.md), and [MYSQL](connect-table-types/connect-mysql-table-type-accessing-mysqlmariadb-tables.md) tables, as noted. See [External table types](connect-table-types/connect-external-table-types.md).

### ODBC and JDBC

| Key                    | Type    | Default                   | What it does                                                                                                                         |
| ---------------------- | ------- | ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| `User`                 | String  | none                      | The user name for the remote data source.                                                                                            |
| `Password`             | String  | none                      | The password for the remote data source.                                                                                             |
| `Name`                 | String  | the table name            | The remote table name. Same as `TABNAME`.                                                                                            |
| `Schema`               | String  | none                      | The schema of the remote table. Same as `DBNAME`.                                                                                    |
| `Qualifier`, `Catalog` | String  | none                      | The catalog of the remote table.                                                                                                     |
| `Memory`               | Number  | 0                         | Put the result set in memory. Use 1 or 2. A true Boolean value, such as `yes`, is read as 1.                                         |
| `Execsrc`              | Boolean | false                     | The `SRCDEF` definition is a list of commands to execute, not a query.                                                               |
| `Maxerr`               | Number  | 0                         | For tables that execute commands, the number of errors tolerated. Execution stops when the number of errors is greater than `Maxerr`. |
| `Phpos`                | String  | none                      | The positions of the place holders in the statement.                                                                                 |
| `Scrollable`           | Boolean | false                     | Use a scrollable cursor.                                                                                                             |
| `Maxres`               | Number  | 0                         | The maximum number of rows returned by a catalog table.                                                                              |
| `Colpat`               | String  | none                      | Used only by catalog tables with `CATFUNC=COLUMNS`. A pattern for the column names.                                                  |
| `Tabtype`              | String  | none                      | Used only by catalog tables with `CATFUNC=TABLES`. The table types to list.                                                          |

### ODBC

| Key              | Type    | Default                 | What it does                                                                           |
| ---------------- | ------- | ----------------------- | -------------------------------------------------------------------------------------- |
| `Catver`         | Number  | 2                       | The ODBC version used by the catalog functions.                                        |
| `ConnectTimeout` | Number  | The ODBC login timeout  | The connection timeout.                                                                |
| `QueryTimeout`   | Number  | The ODBC query timeout  | The query timeout.                                                                     |
| `UseDSN`         | Boolean | false                   | Connect with `SQLConnect`, using a data source name, instead of `SQLDriverConnect` with a connection string. |

### JDBC

| Key       | Type   | Default | What it does                                                                       |
| --------- | ------ | ------- | ---------------------------------------------------------------------------------- |
| `Driver`  | String | none    | The JDBC driver class.                                                             |
| `Wrapper` | String | none    | The name of the Java wrapper.                                                      |
| `Url`     | String | none    | Deprecated. The JDBC URL, read only if `CONNECTION` is not set.                    |

### MYSQL

The MYSQL table type reads its own keys. It does not read the ODBC and JDBC keys above, except for the ones listed here.

| Key        | Type    | Default                                     | What it does                                                                                                                                  |
| ---------- | ------- | ------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `Host`     | String  | `localhost`                                 | The host. Used when `CONNECTION` is not a URL.                                                                                                |
| `Port`     | Number  | The port of the local MariaDB server        | The port. Used when `CONNECTION` is not a URL.                                                                                                |
| `Database` | String  | The current database                        | The remote database. Same as `DBNAME`.                                                                                                        |
| `User`     | String  | `root`                                      | The user name.                                                                                                                                |
| `Password` | String  | none                                        | The password.                                                                                                                                 |
| `Name`     | String  | the table name                              | The remote table name. Deprecated. Same as `TABNAME`.                                                                                         |
| `Execsrc`  | Boolean | false                                       | The `SRCDEF` definition is a list of commands to execute, not a query.                                                                        |
| `Maxerr`   | Number  | 0                                           | For tables that execute commands, the number of errors tolerated. Execution stops when the number of errors is greater than `Maxerr`.        |
| `Bind`     | Number  | 0                                           | Use a prepared statement for inserts.                                                                                                         |
| `Delayed`  | Number  | 0                                           | Use delayed inserts.                                                                                                                          |
| `Ignored`  | Number  | 0                                           | Use `INSERT IGNORE`.                                                                                                                          |

For a MYSQL table that uses a `CONNECTION` URL, `Host`, `Port`, `Database`, `User`, `Password`, and `Tabname` are read from `OPTION_LIST` only for the parts that the URL leaves empty.

### Condition aliases

| Key     | Type   | Default | What it does                                                                                                                                                                                       |
| ------- | ------ | ------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Alias` | String | none    | For ODBC, JDBC, MYSQL, TBL, and WMI tables, the aliases used when CONNECT pushes conditions to the data source, in the form `alias=expression;...`. See [External table types](connect-table-types/connect-external-table-types.md). |

## Virtual and combined tables

| Key        | Table type                                                                                                         | Type    | Default                                                    | What it does                                                                                           |
| ---------- | ------------------------------------------------------------------------------------------------------------------ | ------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| `Maxerr`   | [TBL](connect-table-types/connect-tbl-table-type-table-list.md)                                                    | Number  | 0                                                          | The maximum number of errors. Read only when `TABLE_LIST` is set.                                      |
| `Accept`   | [TBL](connect-table-types/connect-tbl-table-type-table-list.md)                                                    | Boolean | false                                                      | Accept a column that cannot be found in a sub-table, instead of raising an error. Read only when `TABLE_LIST` is set. |
| `Thread`   | [TBL](connect-table-types/connect-tbl-table-type-table-list.md)                                                    | Boolean | false                                                      | Not supported in release builds. Setting it returns the error `Option THREAD is no more supported`.    |
| `Host`, `User`, `Password`, `Port` | [PIVOT](connect-table-types/connect-pivot-table-type.md)                           | String, Number | `localhost`, `*`, none, 3306                         | The connection to the server that holds the source table.                                                          |
| `PivotCol` | [PIVOT](connect-table-types/connect-pivot-table-type.md)                                                           | String  | none                                                       | The pivot column.                                                                                      |
| `FncCol`   | [PIVOT](connect-table-types/connect-pivot-table-type.md)                                                           | String  | none                                                       | The data column. It can have the form `function(column)`.                                              |
| `Function` | [PIVOT](connect-table-types/connect-pivot-table-type.md)                                                           | String  | `SUM`                                                      | The aggregate function. Not used when `FncCol` has the form `function(column)`.                        |
| `Groupby`  | [PIVOT](connect-table-types/connect-pivot-table-type.md)                                                           | Boolean | false                                                      | The source table is already in group-by format.                                                        |
| `Accept`   | [PIVOT](connect-table-types/connect-pivot-table-type.md)                                                           | Boolean | false                                                      | When a source value matches no pivot column, skip it instead of raising an error.                      |
| `Skipcol`  | [PIVOT](connect-table-types/connect-pivot-table-type.md)                                                           | String  | none                                                       | Read during column discovery only. The columns to skip.                                                |
| `OccurCol` | [OCCUR](connect-table-types/connect-occur-table-type.md)                                                           | String  | the value of `COLIST`                                      | The column that receives the occurrences.                                                              |
| `RankCol`  | [OCCUR](connect-table-types/connect-occur-table-type.md)                                                           | String  | none                                                       | The column that receives the rank of each occurrence.                                                  |
| `Colname`  | [XCOL](connect-table-types/connect-xcol-table-type.md)                                                             | String  | none                                                       | The name of the column that receives the list items.                                                   |
| `Mult`     | [XCOL](connect-table-types/connect-xcol-table-type.md)                                                             | Number  | 10                                                         | The multiplication factor.                                                                             |
| `Namespace`, `Class` | [WMI](connect-table-types/connect-table-types-special-virtual-tables.md#windows-management-instrumentation-table-type-wmi) | String | `Root\CimV2`, and a class depending on the namespace | The WMI namespace and class.                         |

Which keys apply also depends on the build. For example, the Java keys apply only to builds with JDBC or MongoDB support, and WMI is available only on Windows.

## Column discovery

When a `CREATE TABLE` statement has no column definitions, CONNECT discovers the columns. For that it reads some keys at creation time, in addition to the keys for the table type:

* `Host`, `User`, `Password`, `Port`, and `Database` for the connection. The default host is `localhost`. The default user is empty for ODBC and JDBC tables, and `root` for the other types.
* `Colist`, `OccurCol`, `RankCol`, `PivotCol`, and `FncCol` for OCCUR and PIVOT tables.
* `Maxres`, `ConnectTimeout`, `QueryTimeout`, and `UseDSN` in builds with ODBC support, and `Driver` in builds with Java support.
* `Namespace` and `Class` for WMI tables, on Windows only.

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
