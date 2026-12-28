---
description: >-
  Define a connection to a remote server. This command registers server details
  for use with the FEDERATED or SPIDER storage engines.
---

# CREATE SERVER

## Syntax

```bnf
CREATE [OR REPLACE] SERVER [IF NOT EXISTS] server_name
    FOREIGN DATA WRAPPER wrapper_name
    OPTIONS (option [, option] ...)

option: <= MariaDB 11.6
  { HOST character-literal
  | DATABASE character-literal
  | USER character-literal
  | PASSWORD character-literal
  | SOCKET character-literal
  | OWNER character-literal
  | PORT numeric-literal }

option: >= MariaDB Enterprise Server 11.4 / Community Server 11.7
  { HOST character-literal
  | DATABASE character-literal
  | USER character-literal
  | PASSWORD character-literal
  | SOCKET character-literal
  | OWNER character-literal
  | PORT numeric-literal
  | PORT quoted-numerical-literal
  | identifier character-literal}
```

## Description

This statement creates the definition of a server for use with the [Spider](../../../../server-usage/storage-engines/spider/), [Connect](../../../../server-usage/storage-engines/connect/), [FEDERATED](../../../../server-usage/storage-engines/federated-storage-engine.md), or [FederatedX](../../../../server-usage/storage-engines/federatedx-storage-engine/) storage engine. The `CREATE SERVER` statement creates a new row in the [servers](../../../system-tables/the-mysql-database-tables/mysql-servers-table.md) table within the mysql database. This statement requires the [FEDERATED ADMIN](../../account-management-sql-statements/grant.md#federated-admin) privilege.

The server\_name should be a unique reference to the server. Server definitions are global within the scope of the server, it is not possible to qualify the server definition to a specific database. server\_name has a maximum length of 64 characters (names longer than 64 characters are silently truncated), and is case-insensitive. You may specify the name as a quoted string.

The wrapper\_name may be quoted with single quotes. The storage engines use these values:

* `mysql`
* `mariadb`

Other names are accepted and stored, but not checked. With `mysql`, you must specify at least one of the `HOST` and `SOCKET` options.

For each option you must specify either a character literal or numeric literal. Character literals are UTF-8 and default to a blank (empty) string. Values that exceed the maximum length are silently truncated. The maximum length depends on the option:

| Option | Maximum Length (Characters) |
| --- | --- |
| `HOST` | 2048 |
| `OWNER` | 512 |
| `USER` | 128 |
| `SOCKET` | 108 |
| `DATABASE`, `PASSWORD` | 64 |

If `PORT` is not specified, it defaults to `3306` for the `mysql` wrapper, and to `0` for other wrappers.

**Note**: The `OWNER` option is not applied, and has no effect on the ownership or operation of the server connection that is created.

The `CREATE SERVER` statement creates an entry in the [mysql.servers](../../../system-tables/the-mysql-database-tables/mysql-servers-table.md) table that can later be used with the `CREATE TABLE` statement when creating a [Spider](../../../../server-usage/storage-engines/spider/), [Connect](../../../../server-usage/storage-engines/connect/), [FederatedX](../../../../server-usage/storage-engines/federatedx-storage-engine/) or [FEDERATED](../../../../server-usage/storage-engines/federated-storage-engine.md) table. The options that you specify will be used to populate the columns in the mysql.servers table. The table columns are `Server_name`, `Host`, `Db`, `Username`, `Password`, `Port`, `Socket`, `Wrapper`, and `Owner`. From MariaDB Enterprise Server 11.4 and Community Server 11.7, there is also an `Options` column, which stores the options in JSON format.

Note: When used with the Spider storage engine, connection information provided via `CREATE SERVER` may be overridden by table-level or engine-defined parameters. For information on connection configuration and precedence rules, see the [Spider Storage Engine Core Concepts](../../../../server-usage/storage-engines/spider/spider-storage-engine-core-concepts.md) page.

[DROP SERVER](../drop/drop-server.md) removes a previously created server definition.

`CREATE SERVER` is not written to the [binary log](../../../../server-management/server-monitoring-logs/binary-log/), irrespective of the [binary log format](../../../../server-management/server-monitoring-logs/binary-log/binary-log-formats.md) being used and therefore will not replicate.

[Galera](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/3VYeeVGUV4AMqrA3zwy7/) replicates the `CREATE SERVER`, [ALTER SERVER](../alter/alter-server.md) and [DROP SERVER](../drop/drop-server.md) statements.

For valid identifiers to use as server names, see [Identifier Names](../../../sql-structure/sql-language-structure/identifier-names.md).

{% tabs %}
{% tab title="Current" %}
{% hint style="info" %}
From Community Server (CS) 11.7 / Enterprise Server (ES) 11.4:
{% endhint %}

The [SHOW CREATE SERVER](../../administrative-sql-statements/show/show-create-server.md) statement can be used to show the `CREATE SERVER` statement that created a given server definition.
{% endtab %}

{% tab title="< CS 11.7 / ES 11.4" %}
{% hint style="info" %}
Before Community Server (CS) 11.7 / Enterprise Server (ES) 11.4:
{% endhint %}

The [SHOW CREATE SERVER](../../administrative-sql-statements/show/show-create-server.md) statement cannot be used to show the `CREATE SERVER` statement that created a given server definition.
{% endtab %}
{% endtabs %}

#### OR REPLACE

If the optional `OR REPLACE` clause is used, it acts as a shortcut for:

```sql
DROP SERVER IF EXISTS name;
CREATE SERVER server_name ...;
```

#### IF NOT EXISTS

If the `IF NOT EXISTS` clause is used, MariaDB will return a warning instead of an error if the server already exists. Cannot be used together with `OR REPLACE`.

## Examples

```sql
CREATE SERVER s
FOREIGN DATA WRAPPER mariadb
OPTIONS (USER 'Remote', HOST '192.168.1.106', DATABASE 'test');
```

`OR REPLACE` and `IF NOT EXISTS`:

```sql
CREATE SERVER s 
FOREIGN DATA WRAPPER mariadb 
OPTIONS (USER 'Remote', HOST '192.168.1.106', DATABASE 'test');
ERROR 1476 (HY000): Cannot create foreign server 's' as it already exists

CREATE OR REPLACE SERVER s 
FOREIGN DATA WRAPPER mariadb 
OPTIONS (USER 'Remote', HOST '192.168.1.106', DATABASE 'test');
Query OK, 0 rows affected (0.00 sec)

CREATE SERVER IF NOT EXISTS s 
FOREIGN DATA WRAPPER mariadb 
OPTIONS (USER 'Remote', HOST '192.168.1.106', DATABASE 'test');
Query OK, 0 rows affected, 1 warning (0.00 sec)

SHOW WARNINGS;
+-------+------+-------------------------------------------------------+
| Level | Code | Message                                               |
+-------+------+-------------------------------------------------------+
| Note  | 1476 | Cannot create foreign server 's' as it already exists |
+-------+------+-------------------------------------------------------+
```

## See Also

* [Identifier Names](../../../sql-structure/sql-language-structure/identifier-names.md)
* [ALTER SERVER](../alter/alter-server.md)
* [DROP SERVER](../drop/drop-server.md)
* [Spider Storage Engine](../../../../server-usage/storage-engines/spider/)
* [Connect Storage Engine](../../../../server-usage/storage-engines/connect/)
* [mysql.servers table](../../../system-tables/the-mysql-database-tables/mysql-servers-table.md)
* [SHOW CREATE SERVER](../../administrative-sql-statements/show/show-create-server.md)

<sub>_This page is licensed: GPLv2, originally from_</sub> [<sub>_fill\_help\_tables.sql_</sub>](https://github.com/MariaDB/server/blob/main/scripts/fill_help_tables.sql)

{% @marketo/form formId="4316" %}
