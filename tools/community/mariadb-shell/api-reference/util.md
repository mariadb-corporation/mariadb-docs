---
description: >-
  Global object that groups miscellaneous tools like dump, load, copy, and table import and export.
---

# util

## Objects and Classes

| Name | Description |
| --- | --- |
| [`util.debug`](util/util-debug.md) | Debugging and diagnostic utilities. |

## Functions

| Function | Description |
| --- | --- |
| [`change_password()`](#change_password) | Changes password for an account. |
| [`copy_instance()`](#copy_instance) | Copies a source instance to the target instance. Requires an open global Shell session to the source instance, if there is none, an exception is raised. |
| [`copy_schemas()`](#copy_schemas) | Copies schemas from the source instance to the target instance. Requires an open global Shell session to the source instance, if there is none, an exception is raised. |
| [`copy_tables()`](#copy_tables) | Copies tables and views from schema in the source instance to the target instance. Requires an open global Shell session to the source instance, if there is none, an exception is raised. |
| [`dump_instance()`](#dump_instance) | Dumps the whole database to files in the output directory. |
| [`dump_schemas()`](#dump_schemas) | Dumps the specified schemas to the files in the output directory. |
| [`dump_tables()`](#dump_tables) | Dumps the specified tables or views from the given schema to the files in the target directory. |
| [`export_table()`](#export_table) | Exports the specified table to the data dump file. |
| [`import_table()`](#import_table) | Import table dump stored in files to target table using LOAD DATA LOCAL INFILE calls in parallel connections. |
| [`load_dump()`](#load_dump) | Loads database dumps created by MariaDB Shell. |

## change_password()

Changes password for an account.

```python
util.change_password([options])
```

| Parameter | Description |
| --- | --- |
| `options` | Dictionary - Optional arguments. |

Changes the password of an account. If no account is specified, the currently authenticated user is used. The new password is prompted for, twice, unless it is given in the newPassword option.

Changing the password of another account requires the CREATE USER privilege, or the UPDATE privilege on the mysql schema.

### Examples

util.change\_password() - changes the password of the current user.

util.change\_password({"account":"user@localhost"}) - changes the password of "user@localhost".

util.change\_password({"newPassword":"xxxx"}) - changes the password of the current user to "xxxx" without prompting.

The options parameter accepts the following options:

* account: String - account whose password will be changed. If not set, the currently authenticated user is used (default not set).
* newPassword: String - password to change to for the specified account. If not set, it will be prompted (default not set).

## copy_instance()

Copies a source instance to the target instance. Requires an open global Shell session to the source instance, if there is none, an exception is raised.

```python
util.copy_instance(connectionData[, options])
```

| Parameter | Description |
| --- | --- |
| `connectionData` | Specifies the connection information required to establish a connection to the target instance. |
| `options` | Dictionary with the copy options. |

Runs simultaneous dump and load operations, while storing the dump artifacts in memory.

### Connection Data

The connection data may be specified in the following formats:

* A URI string
* A dictionary with the connection options

A basic URI string has the following format:

\[scheme://\]\[user\[:password\]@\]&lt;host\[:port\]\|socket&gt;\[/schema\]\[?option=value&option=value...\]

For additional information on connection data use [`\? connection`](../connecting/connection-uris-and-options.md#uri-syntax).

### The following options are supported

* `dataMaskingPolicies`: bool (default: true) - MySQL only: include data masking policies in the copy.
* `users`: bool (default: true) - Include users, roles and grants in the copy.
* `excludeUsers`: list of strings (default not set) - Skip copying the specified users. Each user is in the format of 'user\_name'\[@'host'\]. If the host is not specified, all the accounts with the given user name are excluded.
* `includeUsers`: list of strings (default not set) - Copy only the specified users. Each user is in the format of 'user\_name'\[@'host'\]. If the host is not specified, all the accounts with the given user name are included. By default, all users are included.
* `excludeSchemas`: list of strings (default: empty) - List of schemas to be excluded from the copy.
* `includeSchemas`: list of strings (default: empty) - List of schemas to be included in the copy.
* `excludeTables`: list of strings (default: empty) - List of tables or views to be excluded from the copy in the format of `schema`.`table`.
* `includeTables`: list of strings (default: empty) - List of tables or views to be included in the copy in the format of `schema`.`table`.
* `events`: bool (default: true) - Include events from each copied schema.
* `excludeEvents`: list of strings (default: empty) - List of events to be excluded from the copy in the format of `schema`.`event`.
* `includeEvents`: list of strings (default: empty) - List of events to be included in the copy in the format of `schema`.`event`.
* `routines`: bool (default: true) - Include functions and stored procedures for each copied schema.
* `excludeRoutines`: list of strings (default: empty) - List of routines to be excluded from the copy in the format of `schema`.`routine`.
* `includeRoutines`: list of strings (default: empty) - List of routines to be included in the copy in the format of `schema`.`routine`.
* `libraries`: bool (default: true) - MySQL only: include library objects for each copied schema.
* `excludeLibraries`: list of strings (default: empty) - MySQL only: list of library objects to be excluded from the copy in the format of `schema`.`library`.
* `includeLibraries`: list of strings (default: empty) - MySQL only: list of library objects to be included in the copy in the format of `schema`.`library`.
* `triggers`: bool (default: true) - Include triggers for each copied table.
* `excludeTriggers`: list of strings (default: empty) - List of triggers to be excluded from the copy in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `includeTriggers`: list of strings (default: empty) - List of triggers to be included in the copy in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `where`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a valid SQL condition expression used to filter the data being copied.
* `partitions`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a list of valid partition names used to limit the data copy to just the specified partitions.
* `tzUtc`: bool (default: true) - Convert TIMESTAMP data to UTC.
* `consistent`: bool (default: true) - Enable or disable consistent data copies. When enabled, produces a transactionally consistent copy at a specific point in time.
* `skipConsistencyChecks`: bool (default: false) - Skips additional consistency checks which are executed when running consistent copies and i.e. backup lock cannot not be acquired.
* `ddlOnly`: bool (default: false) - Only copy Data Definition Language (DDL) from the database.
* `dataOnly`: bool (default: false) - Only copy data from the database.
* `checksum`: bool (default: false) - Compute checksums of the data and verify tables in the target instance against these checksums.
* `dryRun`: bool (default: false) - Simulates a copy and prints everything that would be performed, without actually doing so.
* `chunking`: bool (default: true) - Enable chunking of the tables.
* `bytesPerChunk`: string (default: "64M") - Sets average estimated number of bytes to be copied in each chunk, enables `chunking`.
* `threads`: int (default: 4) - Use N threads to read the data from the source server and additional N threads to write the data to the target server.
* `maxRate`: string (default: "0") - Limit data read throughput to maximum rate, measured in bytes per second per thread. Use maxRate="0" to set no limit.
* `showProgress`: bool (default: true if stdout is a TTY device, false otherwise) - Enable or disable copy progress information.
* `defaultCharacterSet`: string (default: "utf8mb4") - Character set used for the copy.
* `allowDataMasking`: bool (default: false) - MySQL only: allows to copy data with masked values. When set to false, an attempt to copy data using an account that cannot access columns with masking policies will result in an error. When enabled, downgrades this error to a warning.
* `analyzeTables`: "off", "on", "histogram" (default: off) - If 'on', executes ANALYZE TABLE for all tables, once copied. If set to 'histogram' (MySQL only), only tables that have histogram information stored in the copy will be analyzed.
* `deferTableIndexes`: "off", "fulltext", "all" (default: fulltext) - If "all", creation of "all" indexes except PRIMARY is deferred until after table data is copied, which in many cases can reduce load times. If "fulltext", only full-text indexes will be deferred.
* `dropExistingObjects`: bool (default false) - Perform the copy even if it contains objects that already exist in the target database. Drops existing user accounts and objects (excluding schemas) before copying them. Mutually exclusive with `ignoreExistingObjects`.
* `handleGrantErrors`: "abort", "drop\_account", "ignore" (default: abort) - Specifies action to be performed in case of errors related to the GRANT/REVOKE statements, "abort": throws an error and aborts the copy, "drop\_account": deletes the problematic account and continues, "ignore": ignores the error and continues copying the account.
* `ignoreExistingObjects`: bool (default false) - Perform the copy even if it contains objects that already exist in the target database. Ignores existing user accounts and objects. Mutually exclusive with `dropExistingObjects`.
* `ignoreVersion`: bool (default false) - Perform the copy even if the major version number of the server where it was created is different from where it will be loaded.
* `loadIndexes`: bool (default: true) - use together with `deferTableIndexes` to control whether secondary indexes should be recreated at the end of the copy.
* `maxBytesPerTransaction`: string (default: the value of `bytesPerChunk`) - Specifies the maximum number of bytes that can be copied per single LOAD DATA statement. Supports unit suffixes: k (kilobytes), M (Megabytes), G (Gigabytes). Minimum value: 4096.
* `schema`: string (default not set) - Copy the data into the given schema. This option can only be used when copying just one schema.
* `sessionInitSql`: list of strings (default: \[\]) - execute the given list of SQL statements in each session about to copy data.
* `skipBinlog`: bool (default: false) - Disables the binary log for the sessions used by the loader (set sql\_log\_bin=0).
* `updateGtidSet`: "off", "replace", "append" (default: off) - if set to a value other than 'off' updates GTID\_PURGED by either replacing its contents or appending to it the gtid set present in the copy. On MariaDB the gtid position is written to gtid\_slave\_pos instead, which the server only allows while it is not replicating.

For discussion of all options see: dump\_instance() and load\_dump().

## copy_schemas()

Copies schemas from the source instance to the target instance. Requires an open global Shell session to the source instance, if there is none, an exception is raised.

```python
util.copy_schemas(schemas, connectionData[, options])
```

| Parameter | Description |
| --- | --- |
| `schemas` | List of strings with names of schemas to be copied. |
| `connectionData` | Specifies the connection information required to establish a connection to the target instance. |
| `options` | Dictionary with the copy options. |

Runs simultaneous dump and load operations, while storing the dump artifacts in memory.

### Connection Data

The connection data may be specified in the following formats:

* A URI string
* A dictionary with the connection options

A basic URI string has the following format:

\[scheme://\]\[user\[:password\]@\]&lt;host\[:port\]\|socket&gt;\[/schema\]\[?option=value&option=value...\]

For additional information on connection data use [`\? connection`](../connecting/connection-uris-and-options.md#uri-syntax).

### The following options are supported

* `excludeTables`: list of strings (default: empty) - List of tables or views to be excluded from the copy in the format of `schema`.`table`.
* `includeTables`: list of strings (default: empty) - List of tables or views to be included in the copy in the format of `schema`.`table`.
* `events`: bool (default: true) - Include events from each copied schema.
* `excludeEvents`: list of strings (default: empty) - List of events to be excluded from the copy in the format of `schema`.`event`.
* `includeEvents`: list of strings (default: empty) - List of events to be included in the copy in the format of `schema`.`event`.
* `routines`: bool (default: true) - Include functions and stored procedures for each copied schema.
* `excludeRoutines`: list of strings (default: empty) - List of routines to be excluded from the copy in the format of `schema`.`routine`.
* `includeRoutines`: list of strings (default: empty) - List of routines to be included in the copy in the format of `schema`.`routine`.
* `libraries`: bool (default: true) - MySQL only: include library objects for each copied schema.
* `excludeLibraries`: list of strings (default: empty) - MySQL only: list of library objects to be excluded from the copy in the format of `schema`.`library`.
* `includeLibraries`: list of strings (default: empty) - MySQL only: list of library objects to be included in the copy in the format of `schema`.`library`.
* `triggers`: bool (default: true) - Include triggers for each copied table.
* `excludeTriggers`: list of strings (default: empty) - List of triggers to be excluded from the copy in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `includeTriggers`: list of strings (default: empty) - List of triggers to be included in the copy in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `where`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a valid SQL condition expression used to filter the data being copied.
* `partitions`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a list of valid partition names used to limit the data copy to just the specified partitions.
* `tzUtc`: bool (default: true) - Convert TIMESTAMP data to UTC.
* `consistent`: bool (default: true) - Enable or disable consistent data copies. When enabled, produces a transactionally consistent copy at a specific point in time.
* `skipConsistencyChecks`: bool (default: false) - Skips additional consistency checks which are executed when running consistent copies and i.e. backup lock cannot not be acquired.
* `ddlOnly`: bool (default: false) - Only copy Data Definition Language (DDL) from the database.
* `dataOnly`: bool (default: false) - Only copy data from the database.
* `checksum`: bool (default: false) - Compute checksums of the data and verify tables in the target instance against these checksums.
* `dryRun`: bool (default: false) - Simulates a copy and prints everything that would be performed, without actually doing so.
* `chunking`: bool (default: true) - Enable chunking of the tables.
* `bytesPerChunk`: string (default: "64M") - Sets average estimated number of bytes to be copied in each chunk, enables `chunking`.
* `threads`: int (default: 4) - Use N threads to read the data from the source server and additional N threads to write the data to the target server.
* `maxRate`: string (default: "0") - Limit data read throughput to maximum rate, measured in bytes per second per thread. Use maxRate="0" to set no limit.
* `showProgress`: bool (default: true if stdout is a TTY device, false otherwise) - Enable or disable copy progress information.
* `defaultCharacterSet`: string (default: "utf8mb4") - Character set used for the copy.
* `allowDataMasking`: bool (default: false) - MySQL only: allows to copy data with masked values. When set to false, an attempt to copy data using an account that cannot access columns with masking policies will result in an error. When enabled, downgrades this error to a warning.
* `analyzeTables`: "off", "on", "histogram" (default: off) - If 'on', executes ANALYZE TABLE for all tables, once copied. If set to 'histogram' (MySQL only), only tables that have histogram information stored in the copy will be analyzed.
* `deferTableIndexes`: "off", "fulltext", "all" (default: fulltext) - If "all", creation of "all" indexes except PRIMARY is deferred until after table data is copied, which in many cases can reduce load times. If "fulltext", only full-text indexes will be deferred.
* `dropExistingObjects`: bool (default false) - Perform the copy even if it contains objects that already exist in the target database. Drops existing user accounts and objects (excluding schemas) before copying them. Mutually exclusive with `ignoreExistingObjects`.
* `handleGrantErrors`: "abort", "drop\_account", "ignore" (default: abort) - Specifies action to be performed in case of errors related to the GRANT/REVOKE statements, "abort": throws an error and aborts the copy, "drop\_account": deletes the problematic account and continues, "ignore": ignores the error and continues copying the account.
* `ignoreExistingObjects`: bool (default false) - Perform the copy even if it contains objects that already exist in the target database. Ignores existing user accounts and objects. Mutually exclusive with `dropExistingObjects`.
* `ignoreVersion`: bool (default false) - Perform the copy even if the major version number of the server where it was created is different from where it will be loaded.
* `loadIndexes`: bool (default: true) - use together with `deferTableIndexes` to control whether secondary indexes should be recreated at the end of the copy.
* `maxBytesPerTransaction`: string (default: the value of `bytesPerChunk`) - Specifies the maximum number of bytes that can be copied per single LOAD DATA statement. Supports unit suffixes: k (kilobytes), M (Megabytes), G (Gigabytes). Minimum value: 4096.
* `schema`: string (default not set) - Copy the data into the given schema. This option can only be used when copying just one schema.
* `sessionInitSql`: list of strings (default: \[\]) - execute the given list of SQL statements in each session about to copy data.
* `skipBinlog`: bool (default: false) - Disables the binary log for the sessions used by the loader (set sql\_log\_bin=0).
* `updateGtidSet`: "off", "replace", "append" (default: off) - if set to a value other than 'off' updates GTID\_PURGED by either replacing its contents or appending to it the gtid set present in the copy. On MariaDB the gtid position is written to gtid\_slave\_pos instead, which the server only allows while it is not replicating.

For discussion of all options see: dump\_schemas() and load\_dump().

## copy_tables()

Copies tables and views from schema in the source instance to the target instance. Requires an open global Shell session to the source instance, if there is none, an exception is raised.

```python
util.copy_tables(schema, tables, connectionData[, options])
```

| Parameter | Description |
| --- | --- |
| `schema` | Name of the schema that contains tables and views to be copied. |
| `tables` | List of strings with names of tables and views to be copied. |
| `connectionData` | Specifies the connection information required to establish a connection to the target instance. |
| `options` | Dictionary with the copy options. |

Runs simultaneous dump and load operations, while storing the dump artifacts in memory.

### Connection Data

The connection data may be specified in the following formats:

* A URI string
* A dictionary with the connection options

A basic URI string has the following format:

\[scheme://\]\[user\[:password\]@\]&lt;host\[:port\]\|socket&gt;\[/schema\]\[?option=value&option=value...\]

For additional information on connection data use [`\? connection`](../connecting/connection-uris-and-options.md#uri-syntax).

### The following options are supported

* `all`: bool (default: false) - Copy all views and tables from the specified schema, requires the `tables` argument to be an empty list.
* `triggers`: bool (default: true) - Include triggers for each copied table.
* `excludeTriggers`: list of strings (default: empty) - List of triggers to be excluded from the copy in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `includeTriggers`: list of strings (default: empty) - List of triggers to be included in the copy in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `where`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a valid SQL condition expression used to filter the data being copied.
* `partitions`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a list of valid partition names used to limit the data copy to just the specified partitions.
* `tzUtc`: bool (default: true) - Convert TIMESTAMP data to UTC.
* `consistent`: bool (default: true) - Enable or disable consistent data copies. When enabled, produces a transactionally consistent copy at a specific point in time.
* `skipConsistencyChecks`: bool (default: false) - Skips additional consistency checks which are executed when running consistent copies and i.e. backup lock cannot not be acquired.
* `ddlOnly`: bool (default: false) - Only copy Data Definition Language (DDL) from the database.
* `dataOnly`: bool (default: false) - Only copy data from the database.
* `checksum`: bool (default: false) - Compute checksums of the data and verify tables in the target instance against these checksums.
* `dryRun`: bool (default: false) - Simulates a copy and prints everything that would be performed, without actually doing so.
* `chunking`: bool (default: true) - Enable chunking of the tables.
* `bytesPerChunk`: string (default: "64M") - Sets average estimated number of bytes to be copied in each chunk, enables `chunking`.
* `threads`: int (default: 4) - Use N threads to read the data from the source server and additional N threads to write the data to the target server.
* `maxRate`: string (default: "0") - Limit data read throughput to maximum rate, measured in bytes per second per thread. Use maxRate="0" to set no limit.
* `showProgress`: bool (default: true if stdout is a TTY device, false otherwise) - Enable or disable copy progress information.
* `defaultCharacterSet`: string (default: "utf8mb4") - Character set used for the copy.
* `allowDataMasking`: bool (default: false) - MySQL only: allows to copy data with masked values. When set to false, an attempt to copy data using an account that cannot access columns with masking policies will result in an error. When enabled, downgrades this error to a warning.
* `analyzeTables`: "off", "on", "histogram" (default: off) - If 'on', executes ANALYZE TABLE for all tables, once copied. If set to 'histogram' (MySQL only), only tables that have histogram information stored in the copy will be analyzed.
* `deferTableIndexes`: "off", "fulltext", "all" (default: fulltext) - If "all", creation of "all" indexes except PRIMARY is deferred until after table data is copied, which in many cases can reduce load times. If "fulltext", only full-text indexes will be deferred.
* `dropExistingObjects`: bool (default false) - Perform the copy even if it contains objects that already exist in the target database. Drops existing user accounts and objects (excluding schemas) before copying them. Mutually exclusive with `ignoreExistingObjects`.
* `handleGrantErrors`: "abort", "drop\_account", "ignore" (default: abort) - Specifies action to be performed in case of errors related to the GRANT/REVOKE statements, "abort": throws an error and aborts the copy, "drop\_account": deletes the problematic account and continues, "ignore": ignores the error and continues copying the account.
* `ignoreExistingObjects`: bool (default false) - Perform the copy even if it contains objects that already exist in the target database. Ignores existing user accounts and objects. Mutually exclusive with `dropExistingObjects`.
* `ignoreVersion`: bool (default false) - Perform the copy even if the major version number of the server where it was created is different from where it will be loaded.
* `loadIndexes`: bool (default: true) - use together with `deferTableIndexes` to control whether secondary indexes should be recreated at the end of the copy.
* `maxBytesPerTransaction`: string (default: the value of `bytesPerChunk`) - Specifies the maximum number of bytes that can be copied per single LOAD DATA statement. Supports unit suffixes: k (kilobytes), M (Megabytes), G (Gigabytes). Minimum value: 4096.
* `schema`: string (default not set) - Copy the data into the given schema. This option can only be used when copying just one schema.
* `sessionInitSql`: list of strings (default: \[\]) - execute the given list of SQL statements in each session about to copy data.
* `skipBinlog`: bool (default: false) - Disables the binary log for the sessions used by the loader (set sql\_log\_bin=0).
* `updateGtidSet`: "off", "replace", "append" (default: off) - if set to a value other than 'off' updates GTID\_PURGED by either replacing its contents or appending to it the gtid set present in the copy. On MariaDB the gtid position is written to gtid\_slave\_pos instead, which the server only allows while it is not replicating.

For discussion of all options see: dump\_tables() and load\_dump().

## dump_instance()

Dumps the whole database to files in the output directory.

```python
util.dump_instance(outputUrl[, options])
```

| Parameter | Description |
| --- | --- |
| `outputUrl` | Target directory to store the dump files. |
| `options` | Dictionary with the dump options. |

The `outputUrl` specifies URL to a directory where the dump is going to be stored. If the output directory does not exist but its parent does, it is created. If the output directory exists, it must be empty. All directories are created with the following access rights (on operating systems which support them): `rwxr-x---`. All files are created with the following access rights (on operating systems which support them): `rw-r-----`. Allowed values:

* `[file://]/local/path` - local file storage (default)
* `oci/bucket/path` - OCI Object Storage, when the `osBucketName` option is given
* `aws/bucket/path` - AWS S3 Object Storage, when the `s3BucketName` option is given
* `azure/container/path` - Azure Blob Storage, when the `azureContainerName` option is given
* **OCI Pre-Authenticated Request to a bucket or a prefix** - dumps to the OCI Object Storage using a PAR

For additional information on remote storage support use [`\? remote storage`](../utilities/dump-and-load/object-storage/README.md).

### The following options are supported

* `targetVersion`: string (default: the MariaDB version Shell was built against) - Specifies the version of the destination MariaDB server.
* `dataMaskingPolicies`: bool (default: true) - MySQL only: include data masking policies in the dump file.
* `users`: bool (default: true) - Include users, roles and grants in the dump file.
* `excludeUsers`: array of strings (default not set) - Skip dumping the specified users. Each user is in the format of 'user\_name'\[@'host'\]. If the host is not specified, all the accounts with the given user name are excluded.
* `includeUsers`: array of strings (default not set) - Dump only the specified users. Each user is in the format of 'user\_name'\[@'host'\]. If the host is not specified, all the accounts with the given user name are included. By default, all users are included.
* `excludeSchemas`: list of strings (default: empty) - List of schemas to be excluded from the dump.
* `includeSchemas`: list of strings (default: empty) - List of schemas to be included in the dump.
* `excludeTables`: list of strings (default: empty) - List of tables or views to be excluded from the dump in the format of `schema`.`table`.
* `includeTables`: list of strings (default: empty) - List of tables or views to be included in the dump in the format of `schema`.`table`.
* `events`: bool (default: true) - Include events from each dumped schema.
* `excludeEvents`: list of strings (default: empty) - List of events to be excluded from the dump in the format of `schema`.`event`.
* `includeEvents`: list of strings (default: empty) - List of events to be included in the dump in the format of `schema`.`event`.
* `routines`: bool (default: true) - Include functions and stored procedures for each dumped schema.
* `excludeRoutines`: list of strings (default: empty) - List of routines to be excluded from the dump in the format of `schema`.`routine`.
* `includeRoutines`: list of strings (default: empty) - List of routines to be included in the dump in the format of `schema`.`routine`.
* `libraries`: bool (default: true) - MySQL only: include library objects for each dumped schema.
* `excludeLibraries`: list of strings (default: empty) - MySQL only: list of library objects to be excluded from the dump in the format of `schema`.`library`.
* `includeLibraries`: list of strings (default: empty) - MySQL only: list of library objects to be included in the dump in the format of `schema`.`library`.
* `triggers`: bool (default: true) - Include triggers for each dumped table.
* `excludeTriggers`: list of strings (default: empty) - List of triggers to be excluded from the dump in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `includeTriggers`: list of strings (default: empty) - List of triggers to be included in the dump in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `where`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a valid SQL condition expression used to filter the data being exported.
* `partitions`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a list of valid partition names used to limit the data export to just the specified partitions.
* `tzUtc`: bool (default: true) - Convert TIMESTAMP data to UTC.
* `consistent`: bool (default: true) - Enable or disable consistent data dumps. When enabled, produces a transactionally consistent dump at a specific point in time.
* `skipConsistencyChecks`: bool (default: false) - Skips additional consistency checks which are executed when running consistent dumps and i.e. backup lock cannot not be acquired.
* `ddlOnly`: bool (default: false) - Only dump Data Definition Language (DDL) from the database.
* `dataOnly`: bool (default: false) - Only dump data from the database.
* `checksum`: bool (default: false) - Compute and include checksum of the dumped data.
* `dryRun`: bool (default: false) - Print information about what would be dumped, but do not dump anything.
* `chunking`: bool (default: true) - Enable chunking of the tables.
* `bytesPerChunk`: string (default: "64M") - Sets average estimated number of bytes to be written to each chunk file, enables `chunking`.
* `threads`: int (default: 4) - Use N threads to dump data chunks from the server.
* `fieldsTerminatedBy`: string (default: "\\t") - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsEnclosedBy`: char (default: '') - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsEscapedBy`: char (default: '\\') - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsOptionallyEnclosed`: bool (default: false) - Set to true if the input values are not necessarily enclosed within quotation marks specified by `fieldsEnclosedBy` option. Set to false if all fields are quoted by character specified by `fieldsEnclosedBy` option.
* `linesTerminatedBy`: string (default: "\\n") - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE. See SELECT ... INTO OUTFILE in the server documentation.
* `dialect`: enum (default: "default") - Setup fields and lines options that matches specific data file format. Can be used as base dialect and customized with `fieldsTerminatedBy`, `fieldsEnclosedBy`, `fieldsEscapedBy`, `fieldsOptionallyEnclosed` and `linesTerminatedBy` options. Must be one of the following values: default, csv, tsv, csv-unix or csv-rfc-unix.
* `maxRate`: string (default: "0") - Limit data read throughput to maximum rate, measured in bytes per second per thread. Use maxRate="0" to set no limit.
* `showProgress`: bool (default: true if stdout is a TTY device, false otherwise) - Enable or disable dump progress information.
* `defaultCharacterSet`: string (default: "utf8mb4") - Character set used for the dump.
* `allowDataMasking`: bool (default: false) - MySQL only: allows to dump data with masked values. When set to false, an attempt to dump data using an account that cannot access columns with masking policies will result in an error. When enabled, downgrades this error to a warning.
* `compression`: string (default: "zstd;level=1") - Compression used when writing the data dump files, one of: "none", "gzip", "zstd". Compression level may be specified as "gzip;level=8" or "zstd;level=8".
* `osBucketName`: string (default: not set) - Name of the OCI Object Storage bucket to use. The bucket must already exist.
* `osNamespace`: string (default: not set) - Specifies the namespace where the bucket is located, if not given it will be obtained using the tenancy ID on the OCI configuration.
* `ociConfigFile`: string (default: not set) - Use the specified OCI configuration file instead of the one at the default location.
* `ociProfile`: string (default: not set) - Use the specified OCI profile instead of the default one.
* `ociAuth`: string (default: not set) - Use the specified authentication method when connecting to the OCI. Allowed values: `api_key` (used when not explicitly set), `instance_obo_user`, `instance_principal`, `resource_principal`, `security_token`.
* `s3BucketName`: string (default: not set) - Name of the AWS S3 bucket to use. The bucket must already exist.
* `s3CredentialsFile`: string (default: not set) - Use the specified AWS `credentials` file.
* `s3ConfigFile`: string (default: not set) - Use the specified AWS `config` file.
* `s3Profile`: string (default: not set) - Use the specified AWS profile.
* `s3Region`: string (default: not set) - Use the specified AWS region.
* `s3EndpointOverride`: string (default: not set) - Use the specified AWS S3 API endpoint instead of the default one.
* `azureContainerName`: string (default: not set) - Name of the Azure container to use. The container must already exist.
* `azureConfigFile`: string (default: not set) - Use the specified Azure configuration file instead of the one at the default location.
* `azureStorageAccount`: string (default: not set) - The account to be used for the operation.
* `azureStorageSasToken`: string (default: not set) - Azure Shared Access Signature (SAS) token, to be used for the authentication of the operation, instead of a key.

### Requirements

* A dump loads into MariaDB 11.4 or newer, or MySQL 5.7 or newer. Older servers can be dumped, to move their data to one of those.
* Size limit for individual files uploaded to the cloud storage is 1.2 TiB.
* Columns with data types which are not safe to be stored in text form (i.e. BLOB) are converted to Base64, hence the size of such columns cannot exceed approximately 0.74 \* `max_allowed_packet` bytes, as configured through that system variable at the target server.
* Schema object names must use latin1 or utf8 character set.
* Only tables which use the InnoDB storage engine are guaranteed to be dumped with consistent data.

### Details

This operation writes SQL files per each schema, table and view dumped, along with some global SQL files.

Table data dumps are written to text files using the specified file format, optionally splitting them into multiple chunk files.

Requires an open, global Shell session, and uses its connection options, such as compression, ssl-mode, etc., to establish additional connections.

Data dumps cannot be created for the following tables:

* mysql.apply\_status
* mysql.general\_log
* mysql.schema
* mysql.slow\_log
* mysql.transaction\_registry

Dumps cannot be created for the following schemas:

* information\_schema,
* mysql,
* ndbinfo,
* performance\_schema,
* sys.

### Options

If the `excludeSchemas` or `includeSchemas` options contain a schema which is not included in the dump or does not exist, it is ignored.

The names given in the `exclude{object}`, `include{object}`, `where` or `partitions` options should be valid identifiers, quoted using backtick characters when required.

If the `exclude{object}`, `include{object}`, `where` or `partitions` options contain an object which does not exist, or an object which belongs to a schema which does not exist, it is ignored.

The `tzUtc` option allows dumping TIMESTAMP data when a server has data in different time zones or data is being moved between servers with different time zones.

If the `consistent` option is set to true, a global read lock is set using the `FLUSH TABLES WITH READ LOCK` statement, all threads establish connections with the server and start transactions using:

* SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ
* START TRANSACTION WITH CONSISTENT SNAPSHOT

Once all the threads start transactions, the instance is locked for backup and the global read lock is released.

If the account used for the dump does not have enough privileges to execute FLUSH TABLES, LOCK TABLES will be used as a fallback instead. All tables being dumped, in addition to DDL and GRANT related tables in the mysql schema will be temporarily locked.

The `ddlOnly` and `dataOnly` options cannot both be set to true at the same time.

The `chunking` option causes the the data from each table to be split and written to multiple chunk files. If this option is set to false, table data is written to a single file.

If the `chunking` option is set to `true`, but a table to be dumped cannot be chunked (for example if it does not contain a primary key or a unique index), data is dumped to multiple files using a single thread.

The value of the `threads` option must be a positive number.

The `dialect` option predefines the set of options fieldsTerminatedBy (FT), fieldsEnclosedBy (FE), fieldsOptionallyEnclosed (FOE), fieldsEscapedBy (FESC) and linesTerminatedBy (LT) in the following manner:

* default: no quoting, tab-separated, LF line endings. (LT=&lt;LF&gt;, FESC='\\', FT=&lt;TAB&gt;, FE=&lt;empty&gt;, FOE=false)
* csv: optionally quoted, comma-separated, CRLF line endings. (LT=&lt;CR&gt;&lt;LF&gt;, FESC='\\', FT=",", FE='"', FOE=true)
* tsv: optionally quoted, tab-separated, CRLF line endings. (LT=&lt;CR&gt;&lt;LF&gt;, FESC='\\', FT=&lt;TAB&gt;, FE='"', FOE=true)
* csv-unix: fully quoted, comma-separated, LF line endings. (LT=&lt;LF&gt;, FESC='\\', FT=",", FE='"', FOE=false)
* csv-rfc-unix: optionally quoted, comma-separated, LF line endings, no escapes inside quotes (except for " which is escaped as ""), NULL values encoded as unquoted NULL string, compatible with RFC4180. (LT=&lt;LF&gt;, FESC=&lt;empty&gt;, FT=",", FE='"', FOE=true)

Both the `bytesPerChunk` and `maxRate` options support unit suffixes:

* k - for kilobytes,
* M - for Megabytes,
* G - for Gigabytes,

i.e. maxRate="2k" - limit throughput to 2000 bytes per second.

The value of the `bytesPerChunk` option cannot be smaller than "128k".

## dump_schemas()

Dumps the specified schemas to the files in the output directory.

```python
util.dump_schemas(schemas, outputUrl[, options])
```

| Parameter | Description |
| --- | --- |
| `schemas` | List of schemas to be dumped. |
| `outputUrl` | Target directory to store the dump files. |
| `options` | Dictionary with the dump options. |

The `schemas` parameter cannot be an empty list.

The `outputUrl` specifies URL to a directory where the dump is going to be stored. If the output directory does not exist but its parent does, it is created. If the output directory exists, it must be empty. All directories are created with the following access rights (on operating systems which support them): `rwxr-x---`. All files are created with the following access rights (on operating systems which support them): `rw-r-----`. Allowed values:

* `[file://]/local/path` - local file storage (default)
* `oci/bucket/path` - OCI Object Storage, when the `osBucketName` option is given
* `aws/bucket/path` - AWS S3 Object Storage, when the `s3BucketName` option is given
* `azure/container/path` - Azure Blob Storage, when the `azureContainerName` option is given
* **OCI Pre-Authenticated Request to a bucket or a prefix** - dumps to the OCI Object Storage using a PAR

For additional information on remote storage support use [`\? remote storage`](../utilities/dump-and-load/object-storage/README.md).

### The following options are supported

* `targetVersion`: string (default: the MariaDB version Shell was built against) - Specifies the version of the destination MariaDB server.
* `excludeTables`: list of strings (default: empty) - List of tables or views to be excluded from the dump in the format of `schema`.`table`.
* `includeTables`: list of strings (default: empty) - List of tables or views to be included in the dump in the format of `schema`.`table`.
* `events`: bool (default: true) - Include events from each dumped schema.
* `excludeEvents`: list of strings (default: empty) - List of events to be excluded from the dump in the format of `schema`.`event`.
* `includeEvents`: list of strings (default: empty) - List of events to be included in the dump in the format of `schema`.`event`.
* `routines`: bool (default: true) - Include functions and stored procedures for each dumped schema.
* `excludeRoutines`: list of strings (default: empty) - List of routines to be excluded from the dump in the format of `schema`.`routine`.
* `includeRoutines`: list of strings (default: empty) - List of routines to be included in the dump in the format of `schema`.`routine`.
* `libraries`: bool (default: true) - MySQL only: include library objects for each dumped schema.
* `excludeLibraries`: list of strings (default: empty) - MySQL only: list of library objects to be excluded from the dump in the format of `schema`.`library`.
* `includeLibraries`: list of strings (default: empty) - MySQL only: list of library objects to be included in the dump in the format of `schema`.`library`.
* `triggers`: bool (default: true) - Include triggers for each dumped table.
* `excludeTriggers`: list of strings (default: empty) - List of triggers to be excluded from the dump in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `includeTriggers`: list of strings (default: empty) - List of triggers to be included in the dump in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `where`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a valid SQL condition expression used to filter the data being exported.
* `partitions`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a list of valid partition names used to limit the data export to just the specified partitions.
* `tzUtc`: bool (default: true) - Convert TIMESTAMP data to UTC.
* `consistent`: bool (default: true) - Enable or disable consistent data dumps. When enabled, produces a transactionally consistent dump at a specific point in time.
* `skipConsistencyChecks`: bool (default: false) - Skips additional consistency checks which are executed when running consistent dumps and i.e. backup lock cannot not be acquired.
* `ddlOnly`: bool (default: false) - Only dump Data Definition Language (DDL) from the database.
* `dataOnly`: bool (default: false) - Only dump data from the database.
* `checksum`: bool (default: false) - Compute and include checksum of the dumped data.
* `dryRun`: bool (default: false) - Print information about what would be dumped, but do not dump anything.
* `chunking`: bool (default: true) - Enable chunking of the tables.
* `bytesPerChunk`: string (default: "64M") - Sets average estimated number of bytes to be written to each chunk file, enables `chunking`.
* `threads`: int (default: 4) - Use N threads to dump data chunks from the server.
* `fieldsTerminatedBy`: string (default: "\\t") - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsEnclosedBy`: char (default: '') - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsEscapedBy`: char (default: '\\') - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsOptionallyEnclosed`: bool (default: false) - Set to true if the input values are not necessarily enclosed within quotation marks specified by `fieldsEnclosedBy` option. Set to false if all fields are quoted by character specified by `fieldsEnclosedBy` option.
* `linesTerminatedBy`: string (default: "\\n") - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE. See SELECT ... INTO OUTFILE in the server documentation.
* `dialect`: enum (default: "default") - Setup fields and lines options that matches specific data file format. Can be used as base dialect and customized with `fieldsTerminatedBy`, `fieldsEnclosedBy`, `fieldsEscapedBy`, `fieldsOptionallyEnclosed` and `linesTerminatedBy` options. Must be one of the following values: default, csv, tsv, csv-unix or csv-rfc-unix.
* `maxRate`: string (default: "0") - Limit data read throughput to maximum rate, measured in bytes per second per thread. Use maxRate="0" to set no limit.
* `showProgress`: bool (default: true if stdout is a TTY device, false otherwise) - Enable or disable dump progress information.
* `defaultCharacterSet`: string (default: "utf8mb4") - Character set used for the dump.
* `allowDataMasking`: bool (default: false) - MySQL only: allows to dump data with masked values. When set to false, an attempt to dump data using an account that cannot access columns with masking policies will result in an error. When enabled, downgrades this error to a warning.
* `compression`: string (default: "zstd;level=1") - Compression used when writing the data dump files, one of: "none", "gzip", "zstd". Compression level may be specified as "gzip;level=8" or "zstd;level=8".
* `osBucketName`: string (default: not set) - Name of the OCI Object Storage bucket to use. The bucket must already exist.
* `osNamespace`: string (default: not set) - Specifies the namespace where the bucket is located, if not given it will be obtained using the tenancy ID on the OCI configuration.
* `ociConfigFile`: string (default: not set) - Use the specified OCI configuration file instead of the one at the default location.
* `ociProfile`: string (default: not set) - Use the specified OCI profile instead of the default one.
* `ociAuth`: string (default: not set) - Use the specified authentication method when connecting to the OCI. Allowed values: `api_key` (used when not explicitly set), `instance_obo_user`, `instance_principal`, `resource_principal`, `security_token`.
* `s3BucketName`: string (default: not set) - Name of the AWS S3 bucket to use. The bucket must already exist.
* `s3CredentialsFile`: string (default: not set) - Use the specified AWS `credentials` file.
* `s3ConfigFile`: string (default: not set) - Use the specified AWS `config` file.
* `s3Profile`: string (default: not set) - Use the specified AWS profile.
* `s3Region`: string (default: not set) - Use the specified AWS region.
* `s3EndpointOverride`: string (default: not set) - Use the specified AWS S3 API endpoint instead of the default one.
* `azureContainerName`: string (default: not set) - Name of the Azure container to use. The container must already exist.
* `azureConfigFile`: string (default: not set) - Use the specified Azure configuration file instead of the one at the default location.
* `azureStorageAccount`: string (default: not set) - The account to be used for the operation.
* `azureStorageSasToken`: string (default: not set) - Azure Shared Access Signature (SAS) token, to be used for the authentication of the operation, instead of a key.

### Requirements

* A dump loads into MariaDB 11.4 or newer, or MySQL 5.7 or newer. Older servers can be dumped, to move their data to one of those.
* Size limit for individual files uploaded to the cloud storage is 1.2 TiB.
* Columns with data types which are not safe to be stored in text form (i.e. BLOB) are converted to Base64, hence the size of such columns cannot exceed approximately 0.74 \* `max_allowed_packet` bytes, as configured through that system variable at the target server.
* Schema object names must use latin1 or utf8 character set.
* Only tables which use the InnoDB storage engine are guaranteed to be dumped with consistent data.

### Details

This operation writes SQL files per each schema, table and view dumped, along with some global SQL files.

Table data dumps are written to text files using the specified file format, optionally splitting them into multiple chunk files.

Requires an open, global Shell session, and uses its connection options, such as compression, ssl-mode, etc., to establish additional connections.

Data dumps cannot be created for the following tables:

* mysql.apply\_status
* mysql.general\_log
* mysql.schema
* mysql.slow\_log
* mysql.transaction\_registry

### Options

The names given in the `exclude{object}`, `include{object}`, `where` or `partitions` options should be valid identifiers, quoted using backtick characters when required.

If the `exclude{object}`, `include{object}`, `where` or `partitions` options contain an object which does not exist, or an object which belongs to a schema which does not exist, it is ignored.

The `tzUtc` option allows dumping TIMESTAMP data when a server has data in different time zones or data is being moved between servers with different time zones.

If the `consistent` option is set to true, a global read lock is set using the `FLUSH TABLES WITH READ LOCK` statement, all threads establish connections with the server and start transactions using:

* SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ
* START TRANSACTION WITH CONSISTENT SNAPSHOT

Once all the threads start transactions, the instance is locked for backup and the global read lock is released.

If the account used for the dump does not have enough privileges to execute FLUSH TABLES, LOCK TABLES will be used as a fallback instead. All tables being dumped, in addition to DDL and GRANT related tables in the mysql schema will be temporarily locked.

The `ddlOnly` and `dataOnly` options cannot both be set to true at the same time.

The `chunking` option causes the the data from each table to be split and written to multiple chunk files. If this option is set to false, table data is written to a single file.

If the `chunking` option is set to `true`, but a table to be dumped cannot be chunked (for example if it does not contain a primary key or a unique index), data is dumped to multiple files using a single thread.

The value of the `threads` option must be a positive number.

The `dialect` option predefines the set of options fieldsTerminatedBy (FT), fieldsEnclosedBy (FE), fieldsOptionallyEnclosed (FOE), fieldsEscapedBy (FESC) and linesTerminatedBy (LT) in the following manner:

* default: no quoting, tab-separated, LF line endings. (LT=&lt;LF&gt;, FESC='\\', FT=&lt;TAB&gt;, FE=&lt;empty&gt;, FOE=false)
* csv: optionally quoted, comma-separated, CRLF line endings. (LT=&lt;CR&gt;&lt;LF&gt;, FESC='\\', FT=",", FE='"', FOE=true)
* tsv: optionally quoted, tab-separated, CRLF line endings. (LT=&lt;CR&gt;&lt;LF&gt;, FESC='\\', FT=&lt;TAB&gt;, FE='"', FOE=true)
* csv-unix: fully quoted, comma-separated, LF line endings. (LT=&lt;LF&gt;, FESC='\\', FT=",", FE='"', FOE=false)
* csv-rfc-unix: optionally quoted, comma-separated, LF line endings, no escapes inside quotes (except for " which is escaped as ""), NULL values encoded as unquoted NULL string, compatible with RFC4180. (LT=&lt;LF&gt;, FESC=&lt;empty&gt;, FT=",", FE='"', FOE=true)

Both the `bytesPerChunk` and `maxRate` options support unit suffixes:

* k - for kilobytes,
* M - for Megabytes,
* G - for Gigabytes,

i.e. maxRate="2k" - limit throughput to 2000 bytes per second.

The value of the `bytesPerChunk` option cannot be smaller than "128k".

## dump_tables()

Dumps the specified tables or views from the given schema to the files in the target directory.

```python
util.dump_tables(schema, tables, outputUrl[, options])
```

| Parameter | Description |
| --- | --- |
| `schema` | Name of the schema that contains tables/views to be dumped. |
| `tables` | List of tables/views to be dumped. |
| `outputUrl` | Target directory to store the dump files. |
| `options` | Dictionary with the dump options. |

The `tables` parameter cannot be an empty list.

The `outputUrl` specifies URL to a directory where the dump is going to be stored. If the output directory does not exist but its parent does, it is created. If the output directory exists, it must be empty. All directories are created with the following access rights (on operating systems which support them): `rwxr-x---`. All files are created with the following access rights (on operating systems which support them): `rw-r-----`. Allowed values:

* `[file://]/local/path` - local file storage (default)
* `oci/bucket/path` - OCI Object Storage, when the `osBucketName` option is given
* `aws/bucket/path` - AWS S3 Object Storage, when the `s3BucketName` option is given
* `azure/container/path` - Azure Blob Storage, when the `azureContainerName` option is given
* **OCI Pre-Authenticated Request to a bucket or a prefix** - dumps to the OCI Object Storage using a PAR

For additional information on remote storage support use [`\? remote storage`](../utilities/dump-and-load/object-storage/README.md).

### The following options are supported

* `targetVersion`: string (default: the MariaDB version Shell was built against) - Specifies the version of the destination MariaDB server.
* `all`: bool (default: false) - Dump all views and tables from the specified schema.
* `triggers`: bool (default: true) - Include triggers for each dumped table.
* `excludeTriggers`: list of strings (default: empty) - List of triggers to be excluded from the dump in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `includeTriggers`: list of strings (default: empty) - List of triggers to be included in the dump in the format of `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger).
* `where`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a valid SQL condition expression used to filter the data being exported.
* `partitions`: dictionary (default: not set) - A key-value pair of a table name in the format of `schema.table` and a list of valid partition names used to limit the data export to just the specified partitions.
* `tzUtc`: bool (default: true) - Convert TIMESTAMP data to UTC.
* `consistent`: bool (default: true) - Enable or disable consistent data dumps. When enabled, produces a transactionally consistent dump at a specific point in time.
* `skipConsistencyChecks`: bool (default: false) - Skips additional consistency checks which are executed when running consistent dumps and i.e. backup lock cannot not be acquired.
* `ddlOnly`: bool (default: false) - Only dump Data Definition Language (DDL) from the database.
* `dataOnly`: bool (default: false) - Only dump data from the database.
* `checksum`: bool (default: false) - Compute and include checksum of the dumped data.
* `dryRun`: bool (default: false) - Print information about what would be dumped, but do not dump anything.
* `chunking`: bool (default: true) - Enable chunking of the tables.
* `bytesPerChunk`: string (default: "64M") - Sets average estimated number of bytes to be written to each chunk file, enables `chunking`.
* `threads`: int (default: 4) - Use N threads to dump data chunks from the server.
* `fieldsTerminatedBy`: string (default: "\\t") - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsEnclosedBy`: char (default: '') - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsEscapedBy`: char (default: '\\') - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsOptionallyEnclosed`: bool (default: false) - Set to true if the input values are not necessarily enclosed within quotation marks specified by `fieldsEnclosedBy` option. Set to false if all fields are quoted by character specified by `fieldsEnclosedBy` option.
* `linesTerminatedBy`: string (default: "\\n") - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE. See SELECT ... INTO OUTFILE in the server documentation.
* `dialect`: enum (default: "default") - Setup fields and lines options that matches specific data file format. Can be used as base dialect and customized with `fieldsTerminatedBy`, `fieldsEnclosedBy`, `fieldsEscapedBy`, `fieldsOptionallyEnclosed` and `linesTerminatedBy` options. Must be one of the following values: default, csv, tsv, csv-unix or csv-rfc-unix.
* `maxRate`: string (default: "0") - Limit data read throughput to maximum rate, measured in bytes per second per thread. Use maxRate="0" to set no limit.
* `showProgress`: bool (default: true if stdout is a TTY device, false otherwise) - Enable or disable dump progress information.
* `defaultCharacterSet`: string (default: "utf8mb4") - Character set used for the dump.
* `allowDataMasking`: bool (default: false) - MySQL only: allows to dump data with masked values. When set to false, an attempt to dump data using an account that cannot access columns with masking policies will result in an error. When enabled, downgrades this error to a warning.
* `compression`: string (default: "zstd;level=1") - Compression used when writing the data dump files, one of: "none", "gzip", "zstd". Compression level may be specified as "gzip;level=8" or "zstd;level=8".
* `osBucketName`: string (default: not set) - Name of the OCI Object Storage bucket to use. The bucket must already exist.
* `osNamespace`: string (default: not set) - Specifies the namespace where the bucket is located, if not given it will be obtained using the tenancy ID on the OCI configuration.
* `ociConfigFile`: string (default: not set) - Use the specified OCI configuration file instead of the one at the default location.
* `ociProfile`: string (default: not set) - Use the specified OCI profile instead of the default one.
* `ociAuth`: string (default: not set) - Use the specified authentication method when connecting to the OCI. Allowed values: `api_key` (used when not explicitly set), `instance_obo_user`, `instance_principal`, `resource_principal`, `security_token`.
* `s3BucketName`: string (default: not set) - Name of the AWS S3 bucket to use. The bucket must already exist.
* `s3CredentialsFile`: string (default: not set) - Use the specified AWS `credentials` file.
* `s3ConfigFile`: string (default: not set) - Use the specified AWS `config` file.
* `s3Profile`: string (default: not set) - Use the specified AWS profile.
* `s3Region`: string (default: not set) - Use the specified AWS region.
* `s3EndpointOverride`: string (default: not set) - Use the specified AWS S3 API endpoint instead of the default one.
* `azureContainerName`: string (default: not set) - Name of the Azure container to use. The container must already exist.
* `azureConfigFile`: string (default: not set) - Use the specified Azure configuration file instead of the one at the default location.
* `azureStorageAccount`: string (default: not set) - The account to be used for the operation.
* `azureStorageSasToken`: string (default: not set) - Azure Shared Access Signature (SAS) token, to be used for the authentication of the operation, instead of a key.

### Requirements

* A dump loads into MariaDB 11.4 or newer, or MySQL 5.7 or newer. Older servers can be dumped, to move their data to one of those.
* Size limit for individual files uploaded to the cloud storage is 1.2 TiB.
* Columns with data types which are not safe to be stored in text form (i.e. BLOB) are converted to Base64, hence the size of such columns cannot exceed approximately 0.74 \* `max_allowed_packet` bytes, as configured through that system variable at the target server.
* Schema object names must use latin1 or utf8 character set.
* Only tables which use the InnoDB storage engine are guaranteed to be dumped with consistent data.
* Views and triggers to be dumped must not use qualified names to reference other views or tables.
* Since util.dump\_tables() function does not dump routines, any routines referenced by the dumped objects are expected to already exist when the dump is loaded.

### Details

This operation writes SQL files per each table and view dumped, along with some global SQL files. The information about the source schema is also saved, meaning that when using the util.load\_dump() function to load the dump, it is automatically recreated. Alternatively, dump can be loaded into another existing schema using the `schema` option.

Table data dumps are written to text files using the specified file format, optionally splitting them into multiple chunk files.

Requires an open, global Shell session, and uses its connection options, such as compression, ssl-mode, etc., to establish additional connections.

### Options

If the `all` option is set to true and the `tables` parameter is set to an empty array, all views and tables from the specified schema are going to be dumped. If the `tables` parameter is not set to an empty array, an exception is thrown.

The names given in the `exclude{object}`, `include{object}`, `where` or `partitions` options should be valid identifiers, quoted using backtick characters when required.

If the `exclude{object}`, `include{object}`, `where` or `partitions` options contain an object which does not exist, or an object which belongs to a schema which does not exist, it is ignored.

The `tzUtc` option allows dumping TIMESTAMP data when a server has data in different time zones or data is being moved between servers with different time zones.

If the `consistent` option is set to true, a global read lock is set using the `FLUSH TABLES WITH READ LOCK` statement, all threads establish connections with the server and start transactions using:

* SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ
* START TRANSACTION WITH CONSISTENT SNAPSHOT

Once all the threads start transactions, the instance is locked for backup and the global read lock is released.

If the account used for the dump does not have enough privileges to execute FLUSH TABLES, LOCK TABLES will be used as a fallback instead. All tables being dumped, in addition to DDL and GRANT related tables in the mysql schema will be temporarily locked.

The `ddlOnly` and `dataOnly` options cannot both be set to true at the same time.

The `chunking` option causes the the data from each table to be split and written to multiple chunk files. If this option is set to false, table data is written to a single file.

If the `chunking` option is set to `true`, but a table to be dumped cannot be chunked (for example if it does not contain a primary key or a unique index), data is dumped to multiple files using a single thread.

The value of the `threads` option must be a positive number.

The `dialect` option predefines the set of options fieldsTerminatedBy (FT), fieldsEnclosedBy (FE), fieldsOptionallyEnclosed (FOE), fieldsEscapedBy (FESC) and linesTerminatedBy (LT) in the following manner:

* default: no quoting, tab-separated, LF line endings. (LT=&lt;LF&gt;, FESC='\\', FT=&lt;TAB&gt;, FE=&lt;empty&gt;, FOE=false)
* csv: optionally quoted, comma-separated, CRLF line endings. (LT=&lt;CR&gt;&lt;LF&gt;, FESC='\\', FT=",", FE='"', FOE=true)
* tsv: optionally quoted, tab-separated, CRLF line endings. (LT=&lt;CR&gt;&lt;LF&gt;, FESC='\\', FT=&lt;TAB&gt;, FE='"', FOE=true)
* csv-unix: fully quoted, comma-separated, LF line endings. (LT=&lt;LF&gt;, FESC='\\', FT=",", FE='"', FOE=false)
* csv-rfc-unix: optionally quoted, comma-separated, LF line endings, no escapes inside quotes (except for " which is escaped as ""), NULL values encoded as unquoted NULL string, compatible with RFC4180. (LT=&lt;LF&gt;, FESC=&lt;empty&gt;, FT=",", FE='"', FOE=true)

Both the `bytesPerChunk` and `maxRate` options support unit suffixes:

* k - for kilobytes,
* M - for Megabytes,
* G - for Gigabytes,

i.e. maxRate="2k" - limit throughput to 2000 bytes per second.

The value of the `bytesPerChunk` option cannot be smaller than "128k".

## export_table()

Exports the specified table to the data dump file.

```python
util.export_table(table, outputUrl[, options])
```

| Parameter | Description |
| --- | --- |
| `table` | Name of the table to be exported. |
| `outputUrl` | Target file to store the data. |
| `options` | Dictionary with the export options. |

The value of `table` parameter should be in form of `table` or `schema`.`table`, quoted using backtick characters when required. If schema is omitted, an active schema on the global Shell session is used. If there is none, an exception is raised.

The `outputUrl` specifies URL to a file where the exported data is going to be stored. The parent directory of the output file must exist. If the output file exists, it is going to be overwritten. The output file is created with the following access rights (on operating systems which support them): `rw-r-----`. Allowed values:

* `[file://]/local/path` - local file storage (default)
* `oci/bucket/path` - OCI Object Storage, when the `osBucketName` option is given
* `aws/bucket/path` - AWS S3 Object Storage, when the `s3BucketName` option is given
* `azure/container/path` - Azure Blob Storage, when the `azureContainerName` option is given
* **OCI Pre-Authenticated Request to an object** - exports to a specific file

For additional information on remote storage support use [`\? remote storage`](../utilities/dump-and-load/object-storage/README.md).

### The following options are supported

* `where`: string (default: not set) - A valid SQL condition expression used to filter the data being exported.
* `partitions`: list of strings (default: not set) - A list of valid partition names used to limit the data export to just the specified partitions.
* `fieldsTerminatedBy`: string (default: "\\t") - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsEnclosedBy`: char (default: '') - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsEscapedBy`: char (default: '\\') - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE.
* `fieldsOptionallyEnclosed`: bool (default: false) - Set to true if the input values are not necessarily enclosed within quotation marks specified by `fieldsEnclosedBy` option. Set to false if all fields are quoted by character specified by `fieldsEnclosedBy` option.
* `linesTerminatedBy`: string (default: "\\n") - This option has the same meaning as the corresponding clause for SELECT ... INTO OUTFILE. See SELECT ... INTO OUTFILE in the server documentation.
* `dialect`: enum (default: "default") - Setup fields and lines options that matches specific data file format. Can be used as base dialect and customized with `fieldsTerminatedBy`, `fieldsEnclosedBy`, `fieldsEscapedBy`, `fieldsOptionallyEnclosed` and `linesTerminatedBy` options. Must be one of the following values: default, csv, tsv, csv-unix or csv-rfc-unix.
* `maxRate`: string (default: "0") - Limit data read throughput to maximum rate, measured in bytes per second per thread. Use maxRate="0" to set no limit.
* `showProgress`: bool (default: true if stdout is a TTY device, false otherwise) - Enable or disable dump progress information.
* `defaultCharacterSet`: string (default: "utf8mb4") - Character set used for the dump.
* `allowDataMasking`: bool (default: false) - MySQL only: allows to dump data with masked values. When set to false, an attempt to dump data using an account that cannot access columns with masking policies will result in an error. When enabled, downgrades this error to a warning.
* `compression`: string (default: "none") - Compression used when writing the data dump files, one of: "none", "gzip", "zstd". Compression level may be specified as "gzip;level=8" or "zstd;level=8".
* `osBucketName`: string (default: not set) - Name of the OCI Object Storage bucket to use. The bucket must already exist.
* `osNamespace`: string (default: not set) - Specifies the namespace where the bucket is located, if not given it will be obtained using the tenancy ID on the OCI configuration.
* `ociConfigFile`: string (default: not set) - Use the specified OCI configuration file instead of the one at the default location.
* `ociProfile`: string (default: not set) - Use the specified OCI profile instead of the default one.
* `ociAuth`: string (default: not set) - Use the specified authentication method when connecting to the OCI. Allowed values: `api_key` (used when not explicitly set), `instance_obo_user`, `instance_principal`, `resource_principal`, `security_token`.
* `s3BucketName`: string (default: not set) - Name of the AWS S3 bucket to use. The bucket must already exist.
* `s3CredentialsFile`: string (default: not set) - Use the specified AWS `credentials` file.
* `s3ConfigFile`: string (default: not set) - Use the specified AWS `config` file.
* `s3Profile`: string (default: not set) - Use the specified AWS profile.
* `s3Region`: string (default: not set) - Use the specified AWS region.
* `s3EndpointOverride`: string (default: not set) - Use the specified AWS S3 API endpoint instead of the default one.
* `azureContainerName`: string (default: not set) - Name of the Azure container to use. The container must already exist.
* `azureConfigFile`: string (default: not set) - Use the specified Azure configuration file instead of the one at the default location.
* `azureStorageAccount`: string (default: not set) - The account to be used for the operation.
* `azureStorageSasToken`: string (default: not set) - Azure Shared Access Signature (SAS) token, to be used for the authentication of the operation, instead of a key.

### Requirements

* A dump loads into MariaDB 11.4 or newer, or MySQL 5.7 or newer. Older servers can be dumped, to move their data to one of those.
* Size limit for individual files uploaded to the cloud storage is 1.2 TiB.
* Columns with data types which are not safe to be stored in text form (i.e. BLOB) are converted to Base64, hence the size of such columns cannot exceed approximately 0.74 \* `max_allowed_packet` bytes, as configured through that system variable at the target server.

### Details

This operation writes table data dump to the specified by the user files.

Requires an open, global Shell session, and uses its connection options, such as compression, ssl-mode, etc., to establish additional connections.

### Options

The `dialect` option predefines the set of options fieldsTerminatedBy (FT), fieldsEnclosedBy (FE), fieldsOptionallyEnclosed (FOE), fieldsEscapedBy (FESC) and linesTerminatedBy (LT) in the following manner:

* default: no quoting, tab-separated, LF line endings. (LT=&lt;LF&gt;, FESC='\\', FT=&lt;TAB&gt;, FE=&lt;empty&gt;, FOE=false)
* csv: optionally quoted, comma-separated, CRLF line endings. (LT=&lt;CR&gt;&lt;LF&gt;, FESC='\\', FT=",", FE='"', FOE=true)
* tsv: optionally quoted, tab-separated, CRLF line endings. (LT=&lt;CR&gt;&lt;LF&gt;, FESC='\\', FT=&lt;TAB&gt;, FE='"', FOE=true)
* csv-unix: fully quoted, comma-separated, LF line endings. (LT=&lt;LF&gt;, FESC='\\', FT=",", FE='"', FOE=false)
* csv-rfc-unix: optionally quoted, comma-separated, LF line endings, no escapes inside quotes (except for " which is escaped as ""), NULL values encoded as unquoted NULL string, compatible with RFC4180. (LT=&lt;LF&gt;, FESC=&lt;empty&gt;, FT=",", FE='"', FOE=true)

The `maxRate` option supports unit suffixes:

* k - for kilobytes,
* M - for Megabytes,
* G - for Gigabytes,

i.e. maxRate="2k" - limit throughput to 2000 bytes per second.

## import_table()

Import table dump stored in files to target table using LOAD DATA LOCAL INFILE calls in parallel connections.

```python
util.import_table(urls[, options])
```

| Parameter | Description |
| --- | --- |
| `urls` | URL or list of URLs to files with user data. URL can contain a glob pattern with wildcard '\*' and/or '?'. All selected files must be chunks of the same target table. |
| `options` | Dictionary with import options |

The `urls` parameter is a string or list of strings which specifies the files to be imported. Allowed values:

* `[file://]/local/path` - local file storage (default)
* `oci/bucket/path` - OCI Object Storage, when the `osBucketName` option is given
* `aws/bucket/path` - AWS S3 Object Storage, when the `s3BucketName` option is given
* `azure/container/path` - Azure Blob Storage, when the `azureContainerName` option is given
* **OCI Pre-Authenticated Request to an object** - imports a specific file
* **OCI Pre-Authenticated Request to a bucket or a prefix** - imports files matching the glob pattern

For additional information on remote storage support use [`\? remote storage`](../utilities/dump-and-load/object-storage/README.md).

Options dictionary:

* `schema`: string (default: current Shell active schema) - Name of target schema.
* `table`: string (default: filename without extension) - Name of target table.
* `columns`: array of strings and/or integers (default: empty array) - This option takes an array of column names as its value. The order of the column names indicates how to match data file columns with table columns. Use non-negative integer \`i\` to capture column value into user variable @i. With user variables, the decodeColumns option enables you to perform preprocessing transformations on their values before assigning the result to columns.
* `fieldsTerminatedBy`: string (default: "\\t") - This option has the same meaning as the corresponding clause for LOAD DATA INFILE.
* `fieldsEnclosedBy`: char (default: '') - This option has the same meaning as the corresponding clause for LOAD DATA INFILE.
* `fieldsEscapedBy`: char (default: '\\') - This option has the same meaning as the corresponding clause for LOAD DATA INFILE.
* `fieldsOptionallyEnclosed`: bool (default: false) - Set to true if the input values are not necessarily enclosed within quotation marks specified by `fieldsEnclosedBy` option. Set to false if all fields are quoted by character specified by `fieldsEnclosedBy` option.
* `linesTerminatedBy`: string (default: "\\n") - This option has the same meaning as the corresponding clause for LOAD DATA INFILE. For example, to import Windows files that have lines terminated with carriage return/linefeed pairs, use --lines-terminated-by="\\r\\n". (You might have to double the backslashes, depending on the escaping conventions of your command interpreter.) See LOAD DATA INFILE in the server documentation.
* `replaceDuplicates`: bool (default: false) - If true, input rows that have the same value for a primary key or unique index as an existing row will be replaced, otherwise input rows will be skipped.
* `threads`: int (default: 8) - Use N threads to sent file chunks to the server.
* `bytesPerChunk`: string (minimum: "131072", default: "50M") - Send bytesPerChunk (+ bytes to end of the row) in single LOAD DATA call. Unit suffixes, k - for Kilobytes (n \* 1'000 bytes), M - for Megabytes (n \* 1'000'000 bytes), G - for Gigabytes (n \* 1'000'000'000 bytes), bytesPerChunk="2k" - ~2 kilobyte data chunk will be sent to the server. Not available for multiple files import.
* `maxBytesPerTransaction`: string (default: empty) - Specifies the maximum number of bytes that can be loaded from a dump data file per single LOAD DATA statement. If a content size of data file is bigger than this option value, then multiple LOAD DATA statements will be executed per single file. If this option is not specified explicitly, dump data file sub-chunking will be disabled. Use this option with value less or equal to global variable 'max\_binlog\_cache\_size' to mitigate "DBError 1197 (HY000): Multi-statement transaction required more than 'max\_binlog\_cache\_size' bytes of storage". Unit suffixes: k (Kilobytes), M (Megabytes), G (Gigabytes). Minimum value: 4096.
* `maxRate`: string (default: "0") - Limit data send throughput to maxRate in bytes per second per thread. maxRate="0" - no limit. Unit suffixes, k - for Kilobytes (n \* 1'000 bytes), M - for Megabytes (n \* 1'000'000 bytes), G - for Gigabytes (n \* 1'000'000'000 bytes), maxRate="2k" - limit to 2 kilobytes per second.
* `showProgress`: bool (default: true if stdout is a tty, false otherwise) - Enable or disable import progress information.
* `skipRows`: int (default: 0) - Skip first N physical lines from each of the imported files. You can use this option to skip an initial header line containing column names.
* `dialect`: enum (default: "default") - Setup fields and lines options that matches specific data file format. Can be used as base dialect and customized with fieldsTerminatedBy, fieldsEnclosedBy, fieldsOptionallyEnclosed, fieldsEscapedBy and linesTerminatedBy options. Must be one of the following values: default, csv, tsv, json, csv-unix or csv-rfc-unix.
* `decodeColumns`: map (default: not set) - A map between columns names and SQL expressions to be applied on the loaded data. Column value captured in 'columns' by integer is available as user variable '@i', where \`i\` is that integer. Requires 'columns' to be set.
* `characterSet`: string (default: not set) - Interpret the information in the input file using this character set encoding. characterSet set to "binary" specifies "no conversion". If not set, the server will use the character set indicated by the character\_set\_database system variable to interpret the information in the file.
* `sessionInitSql`: list of strings (default: \[\]) - Execute the given list of SQL statements in each session about to load data.
* `osBucketName`: string (default: not set) - Name of the OCI Object Storage bucket to use. The bucket must already exist.
* `osNamespace`: string (default: not set) - Specifies the namespace where the bucket is located, if not given it will be obtained using the tenancy ID on the OCI configuration.
* `ociConfigFile`: string (default: not set) - Use the specified OCI configuration file instead of the one at the default location.
* `ociProfile`: string (default: not set) - Use the specified OCI profile instead of the default one.
* `ociAuth`: string (default: not set) - Use the specified authentication method when connecting to the OCI. Allowed values: `api_key` (used when not explicitly set), `instance_obo_user`, `instance_principal`, `resource_principal`, `security_token`.
* `s3BucketName`: string (default: not set) - Name of the AWS S3 bucket to use. The bucket must already exist.
* `s3CredentialsFile`: string (default: not set) - Use the specified AWS `credentials` file.
* `s3ConfigFile`: string (default: not set) - Use the specified AWS `config` file.
* `s3Profile`: string (default: not set) - Use the specified AWS profile.
* `s3Region`: string (default: not set) - Use the specified AWS region.
* `s3EndpointOverride`: string (default: not set) - Use the specified AWS S3 API endpoint instead of the default one.
* `azureContainerName`: string (default: not set) - Name of the Azure container to use. The container must already exist.
* `azureConfigFile`: string (default: not set) - Use the specified Azure configuration file instead of the one at the default location.
* `azureStorageAccount`: string (default: not set) - The account to be used for the operation.
* `azureStorageSasToken`: string (default: not set) - Azure Shared Access Signature (SAS) token, to be used for the authentication of the operation, instead of a key.

`dialect` predefines following set of options fieldsTerminatedBy (FT), fieldsEnclosedBy (FE), fieldsOptionallyEnclosed (FOE), fieldsEscapedBy (FESC) and linesTerminatedBy (LT) in following manner:

* default: no quoting, tab-separated, LF line endings. (LT=&lt;LF&gt;, FESC='\\', FT=&lt;TAB&gt;, FE=&lt;empty&gt;, FOE=false)
* csv: optionally quoted, comma-separated, CRLF line endings. (LT=&lt;CR&gt;&lt;LF&gt;, FESC='\\', FT=",", FE='"', FOE=true)
* tsv: optionally quoted, tab-separated, CRLF line endings. (LT=&lt;CR&gt;&lt;LF&gt;, FESC='\\', FT=&lt;TAB&gt;, FE='"', FOE=true)
* json: one JSON document per line. (LT=&lt;LF&gt;, FESC=&lt;empty&gt;, FT=&lt;LF&gt;, FE=&lt;empty&gt;, FOE=false)
* csv-unix: fully quoted, comma-separated, LF line endings. (LT=&lt;LF&gt;, FESC='\\', FT=",", FE='"', FOE=false)
* csv-rfc-unix: optionally quoted, comma-separated, LF line endings, no escapes inside quotes (except for " which is escaped as ""), NULL values encoded as unquoted NULL string, compatible with RFC4180. (LT=&lt;LF&gt;, FESC=&lt;empty&gt;, FT=",", FE='"', FOE=true)

If the `schema` is not provided, an active schema on the global session, if set, will be used.

If the input values are not necessarily enclosed within `fieldsEnclosedBy`, set `fieldsOptionallyEnclosed` to true.

If you specify one separator that is the same as or a prefix of another, LOAD DATA INFILE cannot interpret the input properly.

Connection options set in the global session, such as compression, ssl-mode, etc. are used in parallel connections.

Each parallel connection sets the following session variables:

* SET SQL\_MODE = ''; -- Clear SQL Mode
* SET NAMES ?; -- Set to characterSet option if provided by user.
* SET unique\_checks = 0 -- on MariaDB only when `replaceDuplicates` is true: with duplicates skipped, MariaDB's bulk insert into an empty InnoDB table can drop rows without a warning.
* SET foreign\_key\_checks = 0
* SET check\_constraint\_checks = 0 -- MariaDB only, which enforces CHECK constraints per session rather than per constraint.
* SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

Note: because of storage engine limitations, table locks held by MyISAM will cause imports of such tables to be sequential, regardless of the number of threads used.

## load_dump()

Loads database dumps created by MariaDB Shell.

```python
util.load_dump(url[, options])
```

| Parameter | Description |
| --- | --- |
| `url` | defines the location of the dump to be loaded |
| `options` | Dictionary with load options |

The `url` parameter identifies the location of the dump to be loaded. Allowed values:

* `[file://]/local/path` - local file storage (default)
* `oci/bucket/path` - OCI Object Storage, when the `osBucketName` option is given
* `aws/bucket/path` - AWS S3 Object Storage, when the `s3BucketName` option is given
* `azure/container/path` - Azure Blob Storage, when the `azureContainerName` option is given
* **OCI Pre-Authenticated Request to a bucket or a prefix** - loads a dump from OCI Object Storage using a single PAR

For additional information on remote storage support use [`\? remote storage`](../utilities/dump-and-load/object-storage/README.md).

load\_dump() will load a dump from the specified path. It transparently handles compressed files and directly streams data when loading from remote storage. If the 'waitDumpTimeout' option is set, it will load a dump on-the-fly, loading table data chunks as the dumper produces them. The target must be MariaDB 11.4 or newer, or MySQL 5.7 or newer.

Table data will be loaded in parallel using the configured number of threads (4 by default). Multiple threads per table can be used if the dump was created with table chunking enabled. Data loads are scheduled across threads in a way that tries to maximize parallelism, while also minimizing lock contention from concurrent loads to the same table. If there are more tables than threads, different tables will be loaded per thread, larger tables first. If there are more threads than tables, then chunks from larger tables will be proportionally assigned more threads.

LOAD DATA LOCAL INFILE is used to load table data and thus, the 'local\_infile' global system variable must be enabled on the server.

If target MySQL server supports BULK LOAD, the load operation of compatible tables can be offloaded to the target server, which parallelizes and loads data directly from the Cloud storage.

### Resuming

The load command will store progress information into a file for each step of the loading process, including successfully completed and interrupted/failed ones. If that file already exists, its contents will be used to skip steps that have already been completed and retry those that failed or didn't start yet.

When resuming, table chunks that have started being loaded but didn't finish are loaded again. Duplicate rows are discarded by the server. Tables that do not have unique keys are truncated before the load is resumed.

IMPORTANT: Resuming assumes that no changes have been made to the partially loaded data between the failure and the retry. Resuming after external changes has undefined behavior and may lead to data loss.

The progress state file has a default name of load-progress.&lt;server&gt;.json, where &lt;server&gt; identifies the target server: &lt;hostname&gt;-&lt;port&gt;-&lt;server\_id&gt; on MariaDB, its server\_uuid on MySQL. It is written to the same location as the dump. If 'progressFile' is specified, progress will be written to either a local file at the given path, or, if the HTTP(S) scheme is used, to a remote file using HTTP PUT requests. Setting it to an empty string will disable progress tracking and resuming.

If the 'resetProgress' option is enabled, progress information from previous load attempts of the dump to the destination server is discarded and the load is restarted. You may use this option to retry loading the whole dump from the beginning. However, changes made to the database are not reverted, so previously loaded objects should be manually dropped first.

Options dictionary:

* `analyzeTables`: "off", "on", "histogram" (default: off) - If 'on', executes ANALYZE TABLE for all tables, once loaded. If set to 'histogram' (MySQL only), only tables that have histogram information stored in the dump will be analyzed. This option can be used even if all 'load' options are disabled.
* `backgroundThreads`: int (default not set) - Number of additional threads to use to fetch contents of metadata and DDL files. If not set, loader will use the value of the `threads` option in case of a local dump, or four times that value in case on a non-local dump.
* `characterSet`: string (default taken from dump) - Overrides the character set to be used for loading dump data. By default, the same character set used for dumping will be used (utf8mb4 if not set on dump).
* `checksum`: bool (default: false) - Verify tables against checksums that were computed during dump.
* `createInvisiblePKs`: bool (default taken from dump) - Automatically create an invisible Primary Key for each table which does not have one. By default, set to true if the dump requests invisible primary keys, false otherwise. Requires MySQL 8.0.24+ or MariaDB 10.3+.
* `deferTableIndexes`: "off", "fulltext", "all" (default: fulltext) - If "all", creation of "all" indexes except PRIMARY is deferred until after table data is loaded, which in many cases can reduce load times. If "fulltext", only full-text indexes will be deferred.
* `disableBulkLoad`: bool (default: false) - MySQL only: do not use BULK LOAD feature to load the data, even when available.
* `dropExistingObjects`: bool (default false) - Load the dump even if it contains user accounts or DDL objects that already exist in the target database. If this option is set to false, any existing object results in an error. Setting it to true drops existing user accounts and objects before creating them. Schemas are not dropped. Mutually exclusive with `ignoreExistingObjects`.
* `dryRun`: bool (default: false) - Scans the dump and prints everything that would be performed, without actually doing so.
* `excludeEvents`: array of strings (default not set) - Skip loading specified events from the dump. Strings are in format `schema`.`event`, quoted using backtick characters when required.
* `excludeLibraries`: array of strings (default not set) - MySQL only: skip loading specified library objects from the dump. Strings are in format `schema`.`library`, quoted using backtick characters when required.
* `excludeRoutines`: array of strings (default not set) - Skip loading specified routines from the dump. Strings are in format `schema`.`routine`, quoted using backtick characters when required.
* `excludeSchemas`: array of strings (default not set) - Skip loading specified schemas from the dump.
* `excludeTables`: array of strings (default not set) - Skip loading specified tables from the dump. Strings are in format `schema`.`table`, quoted using backtick characters when required.
* `excludeTriggers`: array of strings (default not set) - Skip loading specified triggers from the dump. Strings are in format `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger), quoted using backtick characters when required.
* `excludeUsers`: array of strings (default not set) - Skip loading specified users from the dump. Each user is in the format of 'user\_name'\[@'host'\]. If the host is not specified, all the accounts with the given user name are excluded.
* `handleGrantErrors`: "abort", "drop\_account", "ignore" (default: abort) - Specifies action to be performed in case of errors related to the GRANT/REVOKE statements, "abort": throws an error and aborts the load, "drop\_account": deletes the problematic account and continues, "ignore": ignores the error and continues loading the account.
* `ignoreExistingObjects`: bool (default false) - Load the dump even if it contains user accounts or DDL objects that already exist in the target database. If this option is set to false, any existing object results in an error. Setting it to true ignores existing objects, but the CREATE statements are still going to be executed, except for the tables and views. Mutually exclusive with `dropExistingObjects`.
* `ignoreVersion`: bool (default false) - Load the dump even if the major version number of the server where it was created is different from where it will be loaded.
* `includeEvents`: array of strings (default not set) - Loads only the specified events from the dump. Strings are in format `schema`.`event`, quoted using backtick characters when required. By default, all events are included.
* `includeLibraries`: array of strings (default not set) - MySQL only: loads only the specified library objects from the dump. Strings are in format `schema`.`library`, quoted using backtick characters when required. By default, all library objects are included.
* `includeRoutines`: array of strings (default not set) - Loads only the specified routines from the dump. Strings are in format `schema`.`routine`, quoted using backtick characters when required. By default, all routines are included.
* `includeSchemas`: array of strings (default not set) - Loads only the specified schemas from the dump. By default, all schemas are included.
* `includeTables`: array of strings (default not set) - Loads only the specified tables from the dump. Strings are in format `schema`.`table`, quoted using backtick characters when required. By default, all tables from all schemas are included.
* `includeTriggers`: array of strings (default not set) - Loads only the specified triggers from the dump. Strings are in format `schema`.`table` (all triggers from the specified table) or `schema`.`table`.`trigger` (the individual trigger), quoted using backtick characters when required. By default, all triggers are included.
* `includeUsers`: array of strings (default not set) - Load only the specified users from the dump. Each user is in the format of 'user\_name'\[@'host'\]. If the host is not specified, all the accounts with the given user name are included. By default, all users are included.
* `loadData`: bool (default: true) - Loads table data from the dump.
* `loadDdl`: bool (default: true) - Executes DDL/SQL scripts in the dump.
* `loadIndexes`: bool (default: true) - use together with `deferTableIndexes` to control whether secondary indexes should be recreated at the end of the load. Useful when loading DDL and data separately.
* `loadUsers`: bool (default: false) - Executes SQL scripts for user accounts, roles and grants contained in the dump. Note: statements for the current user will be skipped.
* `maxBytesPerTransaction`: string (default taken from dump) - Specifies the maximum number of bytes that can be loaded from a dump data file per single LOAD DATA statement. Supports unit suffixes: k (kilobytes), M (Megabytes), G (Gigabytes). Minimum value: 4096. If this option is not specified explicitly, the value of the `bytesPerChunk` dump option is used, but only in case of the files with data size greater than `1.5 * bytesPerChunk`. Not used if table is BULK LOADED.
* `progressFile`: path (default: load-progress.&lt;server&gt;.json, see above) - Stores load progress information in the given local file path.
* `resetProgress`: bool (default: false) - Discards progress information of previous load attempts to the destination server and loads the whole dump again.
* `schema`: string (default not set) - Load the dump into the given schema. This option can only be used when loading just one schema, (either only one schema was dumped, or schema filters result in only one schema).
* `sessionInitSql`: list of strings (default: \[\]) - execute the given list of SQL statements in each session about to load data.
* `showMetadata`: bool (default: false) - Displays the metadata information stored in the dump files, i.e. binary log file name and position.
* `showProgress`: bool (default: true if stdout is a tty, false otherwise) - Enable or disable import progress information.
* `skipBinlog`: bool (default: false) - Disables the binary log for the sessions used by the loader (set sql\_log\_bin=0).
* `threads`: int (default: 4) - Number of threads to use to import table data.
* `updateGtidSet`: "off", "replace", "append" (default: off) - if set to a value other than 'off' updates GTID\_PURGED by either replacing its contents or appending to it the gtid set present in the dump. On MariaDB the gtid position is written to gtid\_slave\_pos instead, which the server only allows while it is not replicating.
* `waitDumpTimeout`: float (default: 0) - Loads a dump while it's still being created. Once all uploaded tables are processed the command will either wait for more data, the dump is marked as completed or the given timeout (in seconds) passes. &lt;= 0 disables waiting.
* `osBucketName`: string (default: not set) - Name of the OCI Object Storage bucket to use. The bucket must already exist.
* `osNamespace`: string (default: not set) - Specifies the namespace where the bucket is located, if not given it will be obtained using the tenancy ID on the OCI configuration.
* `ociConfigFile`: string (default: not set) - Use the specified OCI configuration file instead of the one at the default location.
* `ociProfile`: string (default: not set) - Use the specified OCI profile instead of the default one.
* `ociAuth`: string (default: not set) - Use the specified authentication method when connecting to the OCI. Allowed values: `api_key` (used when not explicitly set), `instance_obo_user`, `instance_principal`, `resource_principal`, `security_token`.
* `s3BucketName`: string (default: not set) - Name of the AWS S3 bucket to use. The bucket must already exist.
* `s3CredentialsFile`: string (default: not set) - Use the specified AWS `credentials` file.
* `s3ConfigFile`: string (default: not set) - Use the specified AWS `config` file.
* `s3Profile`: string (default: not set) - Use the specified AWS profile.
* `s3Region`: string (default: not set) - Use the specified AWS region.
* `s3EndpointOverride`: string (default: not set) - Use the specified AWS S3 API endpoint instead of the default one.
* `azureContainerName`: string (default: not set) - Name of the Azure container to use. The container must already exist.
* `azureConfigFile`: string (default: not set) - Use the specified Azure configuration file instead of the one at the default location.
* `azureStorageAccount`: string (default: not set) - The account to be used for the operation.
* `azureStorageSasToken`: string (default: not set) - Azure Shared Access Signature (SAS) token, to be used for the authentication of the operation, instead of a key.

Connection options set in the global session, such as compression, ssl-mode, etc. are inherited by load sessions.

Examples:

```text
util.load_dump('sakila_dump')

util.load_dump('mysql/sales', {
    'osBucketName': 'mybucket',    // OCI Object Storage bucket
    'waitDumpTimeout': 1800        // wait for new data for up to 30mins
})
```

### Loading a dump using Pre-authenticated Requests (PAR)

When a dump is created in OCI Object Storage, it is possible to load it using a single pre-authenticated request which gives access to the location of the dump. The requirements for this PAR include:

* Permits object reads
* Enables object listing

Given a dump located at a bucket root and a PAR created for the bucket, the dump can be loaded by providing the PAR as the URL parameter:

Example:

```text
Dump Location: root of 'test' bucket

uri = 'https://*.objectstorage.*.oci.customer-oci.com/p/*/n/*/b/test/o/'

util.load_dump(uri, { 'progressFile': 'load_progress.txt' })
```

Given a dump located at some directory within a bucket and a PAR created for the given directory, the dump can be loaded by providing the PAR and the prefix as the URL parameter:

Example:

```text
Dump Location: directory 'dump' at the 'test' bucket
PAR created using the 'dump/' prefix.

uri = 'https://*.objectstorage.*.oci.customer-oci.com/p/*/n/*/b/test/o/dump/'

util.load_dump(uri, { 'progressFile': 'load_progress.txt' })
```

In both of the above cases the load is done using pure HTTP GET requests and the `progressFile` option is mandatory.
