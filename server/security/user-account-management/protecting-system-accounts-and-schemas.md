---
description: >-
  Protect designated accounts and schemas from changes by other sessions with
  the --system-users and --system-schemas options in MariaDB Enterprise Server.
---

# Protecting System Accounts and Schemas

{% hint style="info" %}
From Enterprise Server (ES) 10.6.28-25, 11.4.14-11, 11.8.10-7 and 12.3.4-2. These options are available in [MariaDB Enterprise Server](../../editions-and-compatibility/mariadb-enterprise-server-differences/README.md) only.
{% endhint %}

Normally, an account that holds a privilege such as `CREATE USER`, or `ALL PRIVILEGES ON *.*`, can drop or change any other account and write to any schema, including the grant tables in `mysql`. This is a problem for service accounts that a deployment depends on, such as a `maxscale` account, where an accidental or unauthorized `DROP USER` or a direct `DELETE` on the account tables breaks the service. The privilege system has no way to protect one account or schema from an otherwise-privileged account.

Two startup options let an operator designate **system accounts** and **system schemas**:

* [--system-users](#system-users) lists accounts that only system accounts can manage.
* [--system-schemas](#system-schemas) lists schemas that only system accounts can write to.

A session that is not a system account is denied, whatever privileges it holds, even `ALL PRIVILEGES ON *.* WITH GRANT OPTION`. The privilege system itself is unchanged: no privilege is added, masked or removed, and a system account is not restricted by these options. Each denial increments the [Access\_denied\_errors](../../server-management/variables-and-modes/server-status-variables.md#access_denied_errors) status variable.

{% hint style="info" %}
These system accounts are unrelated to the `system user` shown in the `User` column of `SHOW PROCESSLIST` for internal server threads.
{% endhint %}

## Enabling the Options

Set both options at server startup, for example in an option file:

```ini
[mariadbd]
system-users=root@localhost,root@127.0.0.1,root@::1,maxscale@%
system-schemas=mysql,sky
```

Neither option is a system variable. They don't appear in `SHOW VARIABLES`, `SET GLOBAL` fails with `Unknown system variable`, and changing them requires a restart. With neither option set, server behavior is unchanged.

Because the lists are not exposed through SQL, the option values are the only way to see which accounts and schemas are protected.

List every account that needs to manage system accounts or write to system schemas. That includes the bootstrap accounts `root@localhost`, `root@127.0.0.1` and `root@::1`, and the accounts that backup, monitoring and upgrade tools use. The list may name accounts that don't exist yet. For example, list the three `root` accounts before the first start: [bootstrap](../../server-management/starting-and-stopping-mariadb/mariadbd-options.md#bootstrap) with `mariadb-install-db` runs as a system session, and `root`, once created, is a system account that can create the other accounts.

{% hint style="warning" %}
The options protect different things, and each works on its own. `--system-users` stops account statements but not direct writes to the grant tables, and `--system-schemas` does not protect accounts. To protect accounts completely, set both and list `mysql` in `--system-schemas`.
{% endhint %}

## --system-users

`--system-users=user@host[,user@host...]`

* Each entry is a full `user@host` pair in ASCII, without spaces, quotes (`'`, `"`, `` ` ``) or a second `@`. Wildcards are not interpreted: the entry is compared as a string with the host pattern stored in the account, so `maxscale@%` matches the account `'maxscale'@'%'`, not every `maxscale` account.
* The user part is case-sensitive; the host part is not.
* Entries need not exist when the server starts, so `root@localhost` can be listed before `root` is created.
* [mariadb.sys@localhost](roles/system-users-roles-and-privileges.md), the definer of the `mysql.user` view, is always a system account when the option is set. It doesn't need to be listed. This keeps the `mysql.user` view working when `mysql` is a [system schema](#system-schemas): statements on the view write `mysql.global_priv` as `mariadb.sys@localhost`, which is a system account.
* A session is a system session when the account it authenticated as is listed. This is the account that [CURRENT\_USER()](../../reference/sql-functions/secondary-functions/information-functions/current_user.md) returns, not the one that `USER()` returns, and it is the host pattern stored in the account that is compared, never the address the client connects from. A session that connects from `127.0.0.1` as an account created as `sysadmin3@'127.%'` is a system session if `sysadmin3@127.%` is listed.

If an entry is malformed, the server refuses to start and logs an error such as:

```
Invalid --system-users entry 'a b@c': expected ASCII user@host without spaces or quotes
```

### What Is Protected

A session that is not a system session cannot do any of the following to a system account, even with `CREATE USER` or `GRANT OPTION`:

* [CREATE USER](../../reference/sql-statements/account-management-sql-statements/create-user.md) (including `IF NOT EXISTS` and `OR REPLACE`), [ALTER USER](../../reference/sql-statements/account-management-sql-statements/alter-user.md) (whatever it changes, such as the password, the authentication plugin, account locking, password expiry or resource limits), [DROP USER](../../reference/sql-statements/account-management-sql-statements/drop-user.md) and [RENAME USER](../../reference/sql-statements/account-management-sql-statements/rename-user.md), whether the system account is the source or the target.
* [SET PASSWORD](../../reference/sql-statements/account-management-sql-statements/set-password.md) `FOR`, and [SET DEFAULT ROLE](../../reference/sql-statements/account-management-sql-statements/set-default-role.md) `... FOR`.
* [GRANT](../../reference/sql-statements/account-management-sql-statements/grant.md) and [REVOKE](../../reference/sql-statements/account-management-sql-statements/revoke.md) at any level (global, database, table, column, procedure or function), including `REVOKE ALL PRIVILEGES, GRANT OPTION FROM`, `GRANT PROXY` and `REVOKE PROXY` (on either side), and granting or revoking a role to or from a system account.
* Create a stored routine, trigger, view or event with a system account as `DEFINER`, or change a routine of a system account to `SQL SECURITY DEFINER`.
* From ES 12.3.4-2, where [SET SESSION AUTHORIZATION](../../reference/sql-statements/account-management-sql-statements/set-session-authorization.md) exists, switch the session to a system account. The check runs against the account the session has before the switch, so only a system account can become another system account.

The statement fails with `ER_ACCESS_DENIED_ERROR` (error 1045, SQLSTATE `28000`), whatever other privileges the session has. This is the same code as the generic access-denied error, so the message text identifies the cause:

```sql
DROP USER maxscale;
```

```
ERROR 28000: Access denied: 'maxscale'@'%' is a system account and can only be managed or used by a system account
```

Names are compared as the [mysql.global\_priv](../../reference/system-tables/the-mysql-database-tables/mysql-global_priv-table.md) table compares them:

* Trailing spaces are ignored, so `DROP USER 'maxscale '@'%'` is denied.
* A name without a host means the account at host `%`.

A system account can run any of these statements against any system account, including itself and other system accounts. It can drop a system account, and rename one to a name that is not listed. The renamed account is then no longer protected.

A `SQL SECURITY DEFINER` routine of a system account acts as that account, so a session that can execute it can do what the routine does, but nothing more.

Other accounts are unaffected: a non-system session can still create, alter, rename and drop ordinary accounts.

### Who Is a System Session

* Sessions that authenticated as a listed account (and `mariadb.sys@localhost`).
* Server bootstrap, for example [mariadb-install-db](../../clients-and-utilities/deployment-tools/mariadb-install-db.md), and statements in an [init\_file](../../server-management/variables-and-modes/server-system-variables.md#init_file).
* The applier of a [Galera Cluster](../../architecture/topologies/galera-cluster/README.md).
* The default-channel replica applier. Inside a trigger or stored function that it runs again, the security context of the routine's definer decides instead.
* Internal connections of the server and of plugins.

Replication on a **named channel** (see [multi-source replication](../../ha-and-performance/standard-replication/multi-source-replication.md)) is not a system session, because it may replicate from an untrusted primary. A statement that targets a system account arriving through such a channel is denied like one from a client.

The [event scheduler](../../server-usage/triggers-events/event-scheduler/README.md) and ordinary client tools, such as [mariadb-upgrade](../../clients-and-utilities/deployment-tools/mariadb-upgrade.md) and backup and restore clients, are not exempt. An event runs as its `DEFINER`, so it is allowed only if the definer is a system account. Run these tools as a system account.

With [--skip-grant-tables](../../server-management/starting-and-stopping-mariadb/mariadbd-options.md#skip-grant-tables), nothing is checked until `FLUSH PRIVILEGES` loads the grant tables.

## --system-schemas

`--system-schemas=schema[,schema...]`

* Requires `--system-users`. The server refuses to start if `--system-schemas` is set and `--system-users` is not.
* Entries must be lowercase ASCII, without spaces, quotes or `@`. An uppercase entry is refused, because a schema name is compared as it is stored and an entry such as `Sky` would look protected without being so.
* Names are compared following [lower_case_table_names](../../server-management/variables-and-modes/server-system-variables.md#lower_case_table_names). With `lower_case_table_names=1`, `SKY` is the same schema as `sky` and is protected. With `lower_case_table_names=0`, `SKY` is another schema and is not protected.
* A listed schema need not exist yet. A non-system session cannot create a schema with a listed name.
* The options are independent. `--system-users` does not turn on schema protection, and `--system-schemas` does not protect accounts. To keep a system account from being changed through direct writes to the grant tables, enable both and list `mysql`.

A non-system session cannot write to or change objects in a system schema, regardless of its privileges. Holding `SUPER`, a global grant or a wildcard grant does not matter. The statement fails with `ER_DBACCESS_DENIED_ERROR` (error 1044, SQLSTATE `42000`), as it does for any other write to a system schema:

```sql
INSERT INTO mysql.db (host, db, user) VALUES ('a', 'b', 'c');
```

```
ERROR 42000: Access denied: `mysql` is a system schema and can only be changed by a system account
```

### What Is Denied

* `INSERT`, `REPLACE`, `UPDATE`, `DELETE`, `DELETE HISTORY`, [TRUNCATE TABLE](../../reference/sql-statements/table-statements/truncate-table.md) and [LOAD DATA](../../reference/sql-statements/data-manipulation/inserting-loading-data/load-data-into-tables-or-index/load-data-infile.md) on a table or view in a system schema, including multi-table statements, `INSERT ... SELECT` into it and `nextval()` on its sequences.
* `CREATE`, `ALTER`, `DROP`, `RENAME` and `CREATE`/`DROP INDEX` for tables, views, triggers, routines and events in a system schema; `RENAME TABLE` into or out of one; `ALTER DATABASE` and `DROP DATABASE`.
* [ANALYZE TABLE](../../reference/sql-statements/table-statements/analyze-table.md), [OPTIMIZE TABLE](../../ha-and-performance/optimization-and-tuning/optimizing-tables/optimize-table.md) and [REPAIR TABLE](../../reference/sql-statements/table-statements/repair-table.md) on its tables. [CHECK TABLE](../../reference/sql-statements/table-statements/check-table.md) and `CHECKSUM TABLE` only read, so they work.
* [LOCK TABLES](../../reference/sql-statements/transactions/lock-tables.md) on its tables, and creating a temporary table with a name in a system schema.
* A foreign key from another table to a system-schema table, and converting a partition to or from a table there.
* A [MERGE](../../server-usage/storage-engines/merge.md) table whose `UNION` list includes a system-schema table (`CREATE TABLE`, `ALTER TABLE ... UNION` and `CREATE TABLE ... LIKE`). See [Limitations](#limitations) for `MERGE` tables that already exist.
* `GRANT` on a system schema.
* When `mysql` is listed, [INSTALL PLUGIN](../../reference/sql-statements/administrative-sql-statements/plugin-sql-statements/install-plugin.md), `UNINSTALL PLUGIN`, [INSTALL SONAME](../../reference/sql-statements/administrative-sql-statements/plugin-sql-statements/install-soname.md), `UNINSTALL SONAME` and [CREATE FUNCTION ... SONAME](../../server-usage/user-defined-functions/create-function-udf.md).

Objects that a non-system account owns are checked as that account when they run, including inside a [stored routine](../../server-usage/stored-routines/stored-procedures/create-procedure.md) with `SQL SECURITY DEFINER`, which runs as its definer. A routine defined by a non-system account gets no exemption. A trigger or stored function that writes to a system schema fails when it fires or is called, and a `SQL SECURITY INVOKER` view in the account's own schema over a system table cannot be used to write to it.

Views ([CREATE VIEW](../../server-usage/views/create-view.md)) are checked too. If a non-system session writes through a view of its own that reaches a view in a system schema, such as `mysql.user` (a view over `mysql.global_priv`), the system-schema view is checked as a system-schema object, even if its definer is a system account. Reading through such views is allowed.

### What Still Works

* Reading: `SELECT` on system-schema tables, and `CALL` of its routines.
* Calling a `SQL SECURITY DEFINER` routine that a system account defined, even when the routine writes to a system schema, because it runs as the system account. This lets a service give ordinary accounts a controlled way to change a system schema.
* Writing to the account's own schemas, including `INSERT ... SELECT`, `CREATE TABLE ... SELECT` and `UPDATE` that read from a system schema.
* Account statements and `CREATE SERVER`, which write system tables internally. `SET PASSWORD FOR` and `SET DEFAULT ROLE FOR` need `CREATE USER` instead of `UPDATE` on `mysql`. `ANALYZE TABLE` of the account's own tables works, including the statistics it writes.

`SHOW EVENTS`, `SHOW CREATE TRIGGER` and `INFORMATION_SCHEMA.EVENTS` check the `EVENT` and `TRIGGER` privileges, which are denied. Triggers and events in a system schema are therefore not visible to non-system sessions.

### Backups

A non-system account can dump a system schema with [mariadb-dump](../../clients-and-utilities/backup-restore-and-import-clients/mariadb-dump.md), because reading is unchanged. Use `--single-transaction` or `--skip-lock-tables`, since `LOCK TABLES` on a system-schema table is denied:

```bash
mariadb-dump --user=tenant --single-transaction --databases sky
```

The triggers of a system schema are not visible to a non-system account, so they are left out of the dump. The account's own schemas are dumped as usual, with their triggers.

Restoring a dump that writes to a system schema fails for a non-system account, as intended.

## Limitations

* There is no SQL-level list of system accounts or schemas, and no reload without a restart. In a [Galera Cluster](../../architecture/topologies/galera-cluster/README.md) or replicated topology, start all nodes with identical options; the server doesn't check this.
* A system account is not protected from other system accounts.
* `--system-users` does not stop writes to the grant tables. Use `--system-schemas=mysql` together with it.
* Don't grant `REPLICATION SLAVE ADMIN` or `SUPER` to non-system accounts. A session with either can repoint the default replication channel with [CHANGE MASTER](../../reference/sql-statements/administrative-sql-statements/replication-statements/change-master-to.md), and the default-channel applier is a system session, so the statements it applies are not checked.
* A system account's updatable `SQL SECURITY DEFINER` view over system tables acts as that account for anyone who can write to the view, so a session can write the underlying system tables through it. Create such views as `SQL SECURITY INVOKER`, make them non-updatable (for example with `DISTINCT`, `GROUP BY` or aggregates), or create them in a system schema. Prefer stored routines with fixed logic over writable views. Review such views and routines that existed before you enabled the options.
* A [MERGE](../../server-usage/storage-engines/merge.md) table that exists before `--system-schemas` is enabled, or that a system account creates in a schema non-system accounts can write to, with a system-schema table in its `UNION` list, stays writable. A non-system account with the right privileges on the `MERGE` table can still `INSERT` (if `INSERT_METHOD` is set) and `UPDATE` through it, and the rows change in the system-schema table. The check runs only when the `UNION` list is created or altered. Before enabling the option, list the `MERGE` tables, check the `UNION` clause of each in `SHOW CREATE TABLE`, and drop or fix any with a child in a system schema:

  ```sql
  SELECT table_schema, table_name
    FROM information_schema.tables
   WHERE engine = 'MRG_MyISAM';
  ```
* A connection is checked as the account it matched, not as the listed pattern, and only the exact listed `user@host` is protected. A non-system account can therefore create, or rename an account to, the same user name with a different host pattern. If that pattern is more specific than the listed one, a connection from inside its range authenticates as the new account and not as the listed one. For example, with `svc@127.%` listed and an account `svc@127.0.0.1`, a connection from `127.0.0.1` as `svc` runs as `svc@127.0.0.1`, which is not a system session, and its statements on `svc@127.%` or other system accounts are denied. This is an availability problem, not a privilege escalation: the new account does not become a system account, but the listed service is not recognized from that range, including for its own account changes, and no error names the cause. The same happens with an account that already existed when you added the entry, and the server starts normally. Before adding an entry, check [mysql.global\_priv](../../reference/system-tables/the-mysql-database-tables/mysql-global_priv-table.md) for other accounts with the same user name, and keep the host part of each entry identical to the host of the account that connects.
* Physical restore with [mariadb-backup](../../server-usage/backup-and-restore/mariadb-backup/mariadb-backup-overview.md) `--copy-back` or `--move-back` copies files into the data directory without connecting to the server, so these options don't apply to it.
* List every account that needs access, such as bootstrap, backup, monitoring and upgrade accounts. Restoring a logical dump that contains system accounts or schemas fails unless it runs as a system account.

## See Also

* [mariadbd options](../../server-management/starting-and-stopping-mariadb/mariadbd-options.md#system-users)
* [Account Locking](account-locking.md)
* [System Users, Roles and Privileges](roles/system-users-roles-and-privileges.md)
* [GRANT](../../reference/sql-statements/account-management-sql-statements/grant.md)
* [CREATE USER](../../reference/sql-statements/account-management-sql-statements/create-user.md)
* [MariaDB Enterprise Server differences](../../editions-and-compatibility/mariadb-enterprise-server-differences/README.md)
