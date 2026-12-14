# MaxScale Exasol CDC

{% hint style="info" %}
This functionality is available from MaxScale 26.10.
{% endhint %}

## Overview

Exasol CDC replicates the changes of a MariaDB server into Exasol. It is part of
the [binlogrouter](maxscale-binlogrouter.md): the binlogrouter replicates the
binary logs of a MariaDB primary, and Exasol CDC applies the row and
schema changes in those logs to Exasol, using ODBC.

Exasol CDC is enabled by setting
[odbc\_connection\_string](#odbc_connection_string) in a binlogrouter service,
and started with [cdc-start](#starting-and-stopping).

Existing tables are copied into Exasol with [cdc-sync](#copying-tables), both
to load a new target and to add tables to a running replication.

The replication position is stored in Exasol, in the table
`maxscale_cdc.gtid_position`, so replication resumes where it stopped after
a restart of MaxScale. The table has one row per service, so several services
can replicate into the same Exasol database. Up to MaxScale 26.10.0 the
position was in the table `maxscale_cdc.gtid_current_pos`. From 26.10.1 it is
moved to `maxscale_cdc.gtid_position` when replication starts, and
`maxscale_cdc.gtid_current_pos` remains as a view of it.

Rows are collected into batches, called cycles, limited by
[odbc\_perf\_max\_buffered\_rows](#odbc_perf_max_buffered_rows) and
[odbc\_perf\_max\_buffer\_time](#odbc_perf_max_buffer_time). Up to
[odbc\_perf\_ncycles](#odbc_perf_ncycles) cycles are applied in parallel.

## Requirements

On the MariaDB primary:
```
binlog_format=ROW
binlog_row_image=FULL
binlog_row_metadata=FULL
```
Replicated tables must use a transactional storage engine, normally InnoDB.

The Exasol user of the connection must be able to create, alter and drop
schemas and tables. If users are replicated, it must also be able to create
users and roles and to grant privileges.

Exasol CDC cannot be used when
[config\_sync\_cluster](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/global-settings.md#config_sync_cluster)
is set: a binlogrouter service with `odbc_connection_string` then fails to
start.

Exasol CDC does not start until the binlogrouter has read
`lower_case_table_names` from the primary, see [Table Names](#table-names).

## Settings

The settings are given in the binlogrouter service. None of them are dynamic:

### `odbc_connection_string`

* Type: string
* Mandatory: No
* Dynamic: No
* Default: `""`
* Description: The ODBC connection string for Exasol.

```
odbc_connection_string=DRIVER=/usr/lib64/maxscale/exasol/current/lib/libexaodbc.so;EXAHOST=exasoldb:8563;UID=cdc_user;PWD=cdc_password;FINGERPRINT=NOCERTCHECK
```

Referring to the driver through the `current` symbolic link keeps the
configuration working when a MaxScale update brings a new driver. The driver can
also be declared in `/etc/odbcinst.ini` and the connection given as a DSN, see
[ODBC](maxscale-exasolrouter.md#odbc) in the Exasolrouter documentation.

MaxScale adds the driver options that make Exasol exchange text as UTF-8, so
they need not be given.

**From MaxScale 26.10.1,** the password in the connection string may be
either a plain text password or an [encrypted password](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/README.md#encrypting-passwords).
An encrypted password is created using `maxpasswd` and is given as the
value of `PWD`, `PASSWORD` or `PASSWD`, whichever the connection string
uses.
```
odbc_connection_string=DRIVER=/usr/lib64/maxscale/exasol/current/lib/libexaodbc.so;EXAHOST=exasoldb:8563;UID=cdc_user;PWD=61DD955512C39A4A8BC4BB1E5F116705;FINGERPRINT=NOCERTCHECK
```
MaxScale decrypts the password before the connection string is given to
the ODBC driver. Only the password can be encrypted.

### `odbc_include_tables`

* Type: stringlist
* Mandatory: No
* Dynamic: No
* Default: `""` (all tables)
* Description: The schemas and tables to replicate

The tables to replicate, `schema.table`, or `schema.*` for all tables
of a schema. A table that is not listed is not replicated, and DDL on it is
ignored.
```
odbc_include_tables=shop.orders,shop.customers,stats.*
```

[cdc-sync](#copying-tables) adds the tables it copies to this list.

### `odbc_exclude_tables`

* Type: stringlist
* Mandatory: No
* Dynamic: No
* Default: `""`
* Description: The schemas and tables not to replicate

**From MaxScale 26.10.1.** The tables not to replicate, `schema.table`, or
`schema.*` for all tables of a schema. Exclude wins over
[`odbc_include_tables`](#odbc_include_tables) and
[`odbc_insert_only_tables`](#odbc_insert_only_tables).
```
odbc_include_tables=shop.*
odbc_exclude_tables=shop.sessions
```

[cdc-sync](#copying-tables) removes the tables it copies from this list.

### `odbc_insert_only_tables`

* Type: stringlist
* Mandatory: No
* Dynamic: No
* Default: `""`
* Description: Tables whose data is kept in Exasol when it is deleted in MariaDB

The tables, `schema.table`, or `schema.*` for all tables of a schema, whose
data is kept in Exasol when it is deleted in MariaDB. Inserts and updates are
replicated as for any other table, but deletes are not, so a row deleted in
MariaDB remains in Exasol. Neither are the statements that would remove data
from the table in Exasol: `TRUNCATE TABLE`, `DROP TABLE` and
`ALTER TABLE ... DROP COLUMN`. Other DDL, such as adding a column, is handled
as for any other table.

The tables are identified by name. If a table is renamed to a name that is
not listed, its data remains in Exasol under the new name, but deletes and
DDL on it are then replicated as for any other table.

A table listed here is replicated even if it is not listed in
[`odbc_include_tables`](#odbc_include_tables), unless it is listed in
[`odbc_exclude_tables`](#odbc_exclude_tables).

A `DROP DATABASE` is not replicated if any of its tables, or the schema
itself with `schema.*`, is listed here. All tables of the schema are then
kept in Exasol, including those that are not listed.

```
odbc_insert_only_tables=audit.events,history.*
```

### `odbc_case`

* Type: [enum](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/README.md#enumerations)
* Mandatory: No
* Dynamic: No
* Values: `keep`, `sensitive`, `insensitive`
* Default: `keep`
* Description: Exasol identifier comparison

How Exasol compares identifiers. `sensitive` and `insensitive` set the Exasol
system parameter `SQL_IDENTIFIER_COMPARISON` when replication starts; `keep`
leaves it as it is.
You are strongly advised to set odbc_case to `insensitive`, as it matches how MariaDB
compares column names and prevents errors.

**Note** The parameter is system-wide in Exasol, so it affects all users of the
database.

### `odbc_create_table_from_sql`

* Type: [boolean](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/README.md#booleans)
* Mandatory: No
* Dynamic: No
* Default: `false`
* Description: Create tables from `CREATE TABLE`

If `true`, a table is created in Exasol when its `CREATE TABLE` is replicated.
If `false`, it is created when a row of the table is first inserted, and
DDL on a table that does not yet exist in Exasol is ignored.

The setting becomes `true` if [odbc\_manage\_user\_grants](#odbc_manage_user_grants) is true.

### `odbc_stop_on_error`

* Type: [boolean](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/README.md#booleans)
* Mandatory: No
* Dynamic: No
* Default: `true`
* Description: Whether to stop replication on an error

What should happen when a transaction cannot be applied to Exasol, see
[Errors](#errors).

### `odbc_manage_user_grants`

* Type: [boolean](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/README.md#booleans)
* Mandatory: No
* Dynamic: No
* Default: `false`
* Description: Whether to replicate users, roles and grants

Replicate users, roles and grants, see [Users and Grants](#users-and-grants).
Enabling this also enables
[`odbc_create_table_from_sql`](#odbc_create_table_from_sql).

### Tuning

{% hint style="warning" %}
These settings may change or be removed in a later release, as tuning is
expected to become largely automatic.
{% endhint %}

#### `odbc_perf_max_buffered_rows`

* Type: count
* Mandatory: No
* Dynamic: No
* Default: `750000`
* Description: Max rows to buffer before pipeline processing

The maximum number of accumulated rows that are applied as one batch.

#### `odbc_perf_max_buffer_time`

* Type: [duration](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/README.md#durations)
* Mandatory: No
* Dynamic: No
* Default: `2s`
* Description: Longest time rows are accumulated before pipeline processing

The longest time rows are accumulated before they are applied.

#### `odbc_perf_max_buffer_time_in_idle`

* Type: [duration](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/README.md#durations)
* Mandatory: No
* Dynamic: No
* Default: `500ms`
* Description: Longest time rows are accumulated with an idle pipeline

The longest time rows are accumulated while the pipeline is idle.

#### `odbc_perf_ncycles`

* Type: count
* Mandatory: No
* Dynamic: No
* Default: `4`, range 1 to 4
* Description: Number of parallel cycles

How many cycles are applied in parallel. A lower value uses less memory and
loads Exasol less. If there is reason to tune CDC memory usage it is better
to first lower odbc_perf_max_buffered_rows. Only then odbc_perf_ncycles if needed.

#### `odbc_perf_nthreads`

* Type: count
* Mandatory: No
* Dynamic: No
* Default: `0` (no limit)
* Description: Threads in pipeline

The maximum number of threads used for applying data.
It is not recommended that this value be changed.

#### `odbc_perf_batch_size`

* Type: [size](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/README.md#sizes)
* Mandatory: No
* Dynamic: No
* Default: `200Mi`
* Description: Network request payload size

The largest amount of data (payload) sent to Exasol in one network request.

## Starting and Stopping

```
maxctrl call command binlogrouter cdc-start <service> [gtid=<gtid> | skip-diagnosed-error]
maxctrl call command binlogrouter cdc-stop <service>
```
A new Exasol CDC is stopped until `cdc-start` or [cdc-sync](#copying-tables) is
run. Whether it is running or stopped is remembered over restarts of MaxScale,
in the file `cdc-state.json` in the binlog directory.

* Without arguments, `cdc-start` continues from the position stored in Exasol.
  If Exasol has no stored position, replication starts from the first binary
  log of the binlogrouter.
* `gtid=<gtid>` starts replicating from the given GTID. Only the changes after
  it reach Exasol, so to get all the data, the binary logs must go back to when
  it was created; otherwise use [cdc-sync](#copying-tables).
* `skip-diagnosed-error` allows replication to continue in face of a single replication
  (exasol-cdc) error that was stopped at and found by replication diagnostics.
  skip-diagnosed-error continues from the stored position, but drops the
  transaction that replication diagnostics stopped at, see [Errors](#errors). From MaxScale
  26.10.1.

`cdc-stop` also pauses a `cdc-sync` job, and `cdc-start` resumes it. While a
job is replaying or merging, `cdc-start gtid=<gtid>` and
`cdc-start skip-diagnosed-error` are refused.

## Bulk Copy

**Only in MaxScale 26.10.0.** There, an existing database was copied into
Exasol with `cdc-start <service> bulk-copy=<file>`. From 26.10.1 the copy is
done with [cdc-sync](#copying-tables), which takes the same file.

## Copying Tables

**From MaxScale 26.10.1.**

```
maxctrl call command binlogrouter cdc-sync <service> conf=<file>
maxctrl call command binlogrouter cdc-sync <service>
maxctrl call command binlogrouter cdc-sync <service> cancel
```

`cdc-sync conf=<file>` copies tables from a MariaDB server into Exasol and adds
them to the replicated tables. It is used both for the first load of a new
target and to add tables while replication runs. Only one job can run at a
time.

The source must be a replica of the primary the binlogrouter replicates from,
and it must not change during the copy: stop its replication and set it
`read_only`. The copy refuses to start if replication is running on the source,
and fails if the GTID position of the source changes during the copy. The
binlogrouter must still have the binary logs from the position of the source
onwards, so the binlogrouter must be replicating before the source
replication is stopped.

The copy is described in a JSON file on the MaxScale host:
```
{
  "source": {
    "host": "10.0.0.7",
    "port": 3306,
    "user": "copier",
    "password": "secret"
  },
  "schemas": [
    "shop",
    {"schema": "stats", "tables": ["daily", "monthly"]}
  ]
}
```
* `port` is optional, the default is 3306.
* A schema given as a string is copied in full; with `tables`, only those tables
  are copied.

The file is read when `cdc-sync` is run, so an error in it fails the command.
It is then copied into the binlog directory as `sync.conf`, readable only by
MaxScale, and removed when the job ends; later changes to the original file do
not affect the job.

`cdc-sync` is refused if:
* the binlogrouter is not replicating from the primary,
* a `cdc-start gtid=<gtid>` has not yet reached Exasol,
* the source is not frozen, or the binary logs do not reach back to its
  position,
* a table is not on the source, for example because it is a view,
* a table is in [`odbc_insert_only_tables`](#odbc_insert_only_tables), whose
  retained rows the copy would lose,
* a table would still be excluded after the copy by a `schema.*` in
  [`odbc_exclude_tables`](#odbc_exclude_tables).

`cdc-sync` starts Exasol CDC if it is stopped.

### First Load

When Exasol has no replication position, the tables are copied first, and
replication then starts from the position of the source.

### Adding Tables

When Exasol already has a position, the copy runs next to the replication of the
other tables. A table in the file that was already replicated is dropped in
Exasol and copied again. When the copy is done, the changes made to the copied
tables since the position of the source are applied from the binary logs; the
replication of the other tables pauses meanwhile. Once the copied tables have
caught up, all tables are replicated together.

The binary log that contains the position of the source is kept from purge
until then, so the binary logs may grow while a large copy runs.

### The Table Lists

When the job is done, the copied tables are added to
[`odbc_include_tables`](#odbc_include_tables), unless it is empty, and removed
from [`odbc_exclude_tables`](#odbc_exclude_tables). The lists are saved as a
runtime change of the service, which overrides the configuration file at the
next start of MaxScale.

With
[persist\_runtime\_changes](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/global-settings.md#persist_runtime_changes)`=false`,
the lists are kept in `cdc-state.json` instead and override the configuration
at every start. A warning at startup shows the lists in effect; copying them
into the configuration file is up to the user.

### Failures

If the copy fails, replication of the other tables continues and the job waits,
with the error in the `sync` object of the [diagnostics](#monitoring). Fix the
cause and run `cdc-sync <service>` without arguments to copy again, or cancel
the job with `cdc-sync <service> cancel`. Only a job that is copying can be
cancelled. Tables of a cancelled job that were replicated before it started
have missed changes since, so they are added to `odbc_exclude_tables` and named
in a warning; sync them again to replicate them.

The job survives a restart of MaxScale and continues where it was. A table that
already exists in Exasol is copied again, unless it has more than 10000 rows
and the same number of rows as in the source and either this job copied it or
it was not replicated before. Such a table is left as is, so a copy that runs
again does not copy the large tables that it already completed.

## Users and Grants

### Copying Users

```
maxctrl call command binlogrouter cdc-copy-users <service> host=<host> [port=<port>]
```
Copies the users and roles of a MariaDB server into Exasol, with their grants.
The `user` and `password` of the service are used for connecting to the server.
Users and roles that already exist in Exasol are skipped. **From MaxScale
26.10.1,** the copy is one transaction: if it fails, no users or roles are
left in Exasol.

The progress is shown as `copy_users` in the [diagnostics](#monitoring).

### Replicating Users

With [odbc\_manage\_user\_grants](#odbc_manage_user_grants), `CREATE USER`,
`DROP USER`, `CREATE ROLE`, `DROP ROLE`, `GRANT` and `REVOKE` are replicated,
and from MaxScale 26.10.1 also `RENAME USER` and
`REVOKE ALL PRIVILEGES, GRANT OPTION`.

* The host part of a user is dropped: `'bob'@'%'` and `'bob'@'10.0.0.1'` are
  both the user `bob` in Exasol.
* Privileges without an Exasol equivalent are ignored.
* Passwords are not replicated: MariaDB stores only password hashes, so users
  get a random password in Exasol.
* **From MaxScale 26.10.1,** a `GRANT ... IDENTIFIED BY` creates the user in
  Exasol if it does not exist there, as MariaDB does.
* **From MaxScale 26.10.1,** a user, role or privilege change that Exasol
  rejects, such as revoking a privilege that is not held, is logged as a
  warning and replication continues, unless Exasol rolled back the
  transaction.

## DDL

Replicated:
* `CREATE DATABASE`, `DROP DATABASE`
* `CREATE TABLE`, `CREATE TABLE ... LIKE`, `DROP TABLE`, `TRUNCATE TABLE`,
  `RENAME TABLE`
* `ALTER TABLE ... ADD [COLUMN]`, `DROP [COLUMN]`, `RENAME COLUMN`
* From MaxScale 26.10.1:
  * `CREATE OR REPLACE DATABASE` and `CREATE OR REPLACE TABLE`
  * `ALTER TABLE ... MODIFY`, `CHANGE` and `RENAME TO`
  * `ADD [COLUMN] IF NOT EXISTS` and `DROP [COLUMN] IF EXISTS`
  * An `ALTER TABLE` with several changes, such as `ADD c INT, DROP d`

Ignored, as they have no effect on Exasol:
* Indexes, keys and constraints: `ADD INDEX`, `ADD KEY`, `ADD UNIQUE`,
  `ADD PRIMARY KEY`, `ADD FOREIGN KEY`, `ADD CONSTRAINT`, `ADD CHECK`, their
  `DROP` forms, and `RENAME INDEX`
* `ALTER COLUMN ... SET DEFAULT` and `DROP DEFAULT`
* Table options such as `ENGINE`, `COMMENT`, `AUTO_INCREMENT`, `ROW_FORMAT`,
  `CHARSET`, `COLLATE`, `ALGORITHM` and `LOCK`, and `FORCE` and `ORDER BY`

A changed column type is converted as in [Type Mapping](#type-mapping); Exasol
must be able to convert the existing values to it.

**Not supported.** These statements are ignored, so the table in Exasol may no
longer match the one in MariaDB. Replication may then stop at a later row
that does not fit. An ignored `ALTER TABLE` or `CREATE TABLE` on a replicated
table is logged as a warning.
* Partition operations
* `ALTER USER`, `SET PASSWORD`
* Views, triggers, stored routines, events and sequences

## Table Names

**From MaxScale 26.10.1.** The binlogrouter reads `lower_case_table_names`
from the primary. When it is `1`, the primary writes table names to the binary
logs in lower case, so the table lists and the tables in a `cdc-sync` file are
lower-cased to match. Exasol CDC does not start before the value is known, which
is the case once the binlogrouter has connected to the primary.

If a new primary has a different `lower_case_table_names`, the error is logged
and Exasol CDC stops, as the table names no longer match those already
replicated.

## Type Mapping

| MariaDB | Exasol |
|---|---|
| `TINYINT`, `SMALLINT`, `MEDIUMINT`, `INT`, `BIGINT`, `YEAR`, `BIT` | `DECIMAL(n,0)` |
| `DECIMAL(p,s)`, at most 36 digits | `DECIMAL(p,s)` |
| `DECIMAL(p,s)`, more than 36 digits | `DOUBLE`, from MaxScale 26.10.1 |
| `FLOAT`, `DOUBLE` | `DOUBLE` |
| `DATE` | `DATE` |
| `DATETIME`, `TIMESTAMP` | `TIMESTAMP`; `TIMESTAMP` in UTC |
| `TIME` | `TIMESTAMP` counted from 1970-01-01 00:00:00 |
| `CHAR(n)`, `VARCHAR(n)` | `CHAR(n)`, `VARCHAR(n)` |
| `TEXT`, `JSON` | `VARCHAR(2000000)` |
| `ENUM`, `SET` | `VARCHAR` |
| `BINARY`, `VARBINARY`, `BLOB`, `INET4`, `INET6`, `UUID` | `VARCHAR`, always `NULL` |
| Spatial types | `GEOMETRY`, always `NULL` |

An empty string is stored as `NULL`, as Exasol does not distinguish the two.

**From MaxScale 26.10.1**, values that Exasol cannot store no longer stop
replication:
* Text in a character set other than UTF-8 is converted to UTF-8. A column in a
  character set the operating system cannot convert, such as `keybcs2`, is
  stored as `NULL` with a warning.
* A zero date or timestamp, such as `0000-00-00` or `2024-00-15`, is stored as
  `NULL`.
* A `DOUBLE` beyond ±1.7976e308, the largest value Exasol stores, is stored as
  ±1.7976e308 with a warning.
* Text longer than 2,000,000 characters is cut to 2,000,000 characters with a
  warning.
* A `CHAR(0)`, `VARCHAR(0)`, `ENUM('')` or `SET('')` column is created with
  length 1.

## Errors

If a transaction cannot be applied, Exasol CDC first finds out which
transaction failed, which can take a moment. Then:
* With [odbc\_stop\_on\_error](#odbc_stop_on_error)`=true`, replication stops
  and the GTID and the error of the transaction are logged. Fix the cause and
  run `cdc-start`, or drop the errored transaction with `cdc-start skip-diagnosed-error`.
* With `odbc_stop_on_error=false`, the transaction is skipped with a warning and
  replication continues. The data in Exasol then differs from MariaDB.

**From MaxScale 26.10.1,** the transaction replication stopped at is shown as
`diagnosed_error` in the [diagnostics](#monitoring). If the error cannot be
fixed, or is acceptable, `cdc-start <service> skip-diagnosed-error` drops that
transaction and continues with the next one. The dropped transaction is logged
as a warning with its error, and the data in Exasol then differs from MariaDB.
Only the diagnosed transaction can be dropped:
* `skip-diagnosed-error` is refused if replication has not stopped at a
  diagnosed error.
* The diagnosis is not kept over a restart of MaxScale. Run `cdc-start` to
  diagnose the error again.
* `cdc-start` without `skip-diagnosed-error` clears the diagnosis.

If Exasol cannot be reached, MaxScale retries until it can; the `state` is
`connecting` meanwhile.

## Monitoring

The state of Exasol CDC is in the `CDC` object of the service diagnostics,
`maxctrl show service <service>`:

| Field | Meaning |
|---|---|
| `state` | `stopped`, `copying`, `connecting` or `replicating` |
| `sync` | The `cdc-sync` job, if there is one, see below |
| `diagnosed_error` | The transaction replication stopped at, with `gtid`, `table`, `operation` and `odbc_error`, see [Errors](#errors); from MaxScale 26.10.1 |
| `stats.cycles` | Batches applied |
| `stats.rows` | Rows applied |
| `stats.rows_per_cycle` | Average rows per batch |
| `stats.rows_last_60s` | Rows applied in the last minute |
| `stats.replication_lag_ms` | Age of the oldest change in MariaDB that is not yet in Exasol |
| `stats.cdc_lag_avg_ms` | Average time from reading a row to it being in Exasol |
| `stats.cycle_time_avg_ms` | Average time to apply a batch |
| `copy_users` | Progress of `cdc-copy-users` |

The `sync` object, **from MaxScale 26.10.1:**

| Field | Meaning |
|---|---|
| `phase` | `copying`, `replaying` or `merged` |
| `entries` | The tables of the `cdc-sync` file |
| `copy_end_gtid` | The GTID position of the source |
| `current_gtid` | The position the copied tables are caught up to before they are replicated with the others |
| `copied` | The tables copied so far |
| `include`, `exclude` | The table lists once the job is done |
| `copy_error` | Why the copy failed, see [Failures](#failures) |

Statistics per table, and the `sync` object:
```
maxctrl call command binlogrouter cdc-stats <service>
maxctrl call command binlogrouter cdc-reset-stats <service>
```

## Examples

```
[CDC-Service]
type=service
router=binlogrouter
user=maxuser
password=maxpwd
cluster=MariaDB-Monitor
select_master=true
server_id=7000
odbc_connection_string=DRIVER=/usr/lib64/maxscale/exasol/current/lib/libexaodbc.so;EXAHOST=exasoldb:8563;UID=cdc_user;PWD=cdc_password
odbc_include_tables=shop.*
odbc_case=insensitive
```

First start, copying the database:
```
maxctrl call command binlogrouter cdc-sync CDC-Service conf=/etc/maxscale/copy.json
```

Later, adding the tables of another schema, with `/etc/maxscale/stats.json`
listing `"schemas": ["stats"]`:
```
maxctrl call command binlogrouter cdc-sync CDC-Service conf=/etc/maxscale/stats.json
```

## Limitations

* A table without a primary key replicates incorrectly when it has identical
  rows: duplicates collapse into one row, and deleting one of them deletes all.
* Binary data (`BINARY`, `VARBINARY`, `BLOB`, `UUID`, `INET4`, `INET6`) and
  spatial data are stored as `NULL`.
* Binary logs compressed by the server (`log_bin_compress=ON`) are not
  supported. Compression of the binlogrouter's own files,
  [compression\_algorithm](maxscale-binlogrouter.md#compression_algorithm)`=zstandard`,
  can be used freely.
* `DECIMAL` values with more than 36 digits are stored as `DOUBLE`, so they
  lose precision.
* The DDLs listed under [DDL](#ddl) as not supported are ignored.
* `ALTER TABLE ... DROP COLUMN` stops replication when the column is part of a
  multi-column primary key, or when the table had no primary key when Exasol
  CDC created it.
* `RENAME TABLE` into another database stops replication.
* A `cdc-sync` copy fails on a table with a zero date, a `DOUBLE` beyond
  ±1.7976e308, text longer than 2,000,000 characters, or a
  `DECIMAL ... UNSIGNED` column.
* [config\_sync\_cluster](../../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/global-settings.md#config_sync_cluster)
  is not supported.

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
