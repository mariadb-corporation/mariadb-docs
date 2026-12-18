---
description: >-
  Official PURGE BINARY LOGS syntax: delete binlogs using TO 'log_name' or
  BEFORE datetime_expr, replica read constraints, and SHOW BINARY LOGS commands.
---

# PURGE BINARY LOGS

## Syntax

```bnf
PURGE { BINARY | MASTER } LOGS
    { TO 'log_name' | BEFORE datetime_expr }
```

![Railroad diagram of PURGE BINARY LOGS — equivalent to the BNF above](../../../.gitbook/assets/purge-binary-logs-railroad.svg)

## Description

The `PURGE BINARY LOGS` statement deletes all the [binary log](../../../server-management/server-monitoring-logs/binary-log/) files listed in the log index file prior to the specified log file name or date. `BINARY` and `MASTER` are synonyms. Deleted log files are also removed from the list recorded in the index file, so that the given log file becomes the first in the list.

The datetime expression is in the format `YYYY-MM-DD hh:mm:ss`.

If a connected replica is still reading one of the binary log files that the statement would delete, the statement stops at that file. Older files are deleted, and that file and all later ones are kept. The statement does not fail. From [MariaDB 11.4.3](https://jira.mariadb.org/browse/MDEV-34504), it returns note 1375, which names the first file it kept, for example `Binary log 'mariadb-bin.000005' is not purged because it is in use by a slave thread`. Earlier releases stop without any message. Use [SHOW BINARY LOGS](show/show-binary-logs.md) to check which files remain.

However, if the replica is not connected and has yet to read from a log file you delete, the file will be deleted, but the replica will be unable to continue replicating once it connects again.

From [MariaDB 11.4.3](https://jira.mariadb.org/browse/MDEV-34504), `PURGE BINARY LOGS` ignores [slave\_connections\_needed\_for\_purge](../../../ha-and-performance/standard-replication/replication-and-binary-log-system-variables.md#slave_connections_needed_for_purge), the minimum number of connected replicas that [automatic purging](../../../server-management/server-monitoring-logs/binary-log/using-and-maintaining-the-binary-log.md#purging-log-files) requires. In MariaDB 11.4.1 and 11.4.2, `PURGE BINARY LOGS BEFORE` observed that limit while `PURGE BINARY LOGS TO` did not. With the [InnoDB-based binary log](../../../server-management/server-monitoring-logs/binary-log/innodb-based-binary-log.md), `PURGE BINARY LOGS` observed the limit until [MariaDB 12.3.4 and 13.1.2](https://jira.mariadb.org/browse/MDEV-41214), and failed with an error when fewer replicas were connected.

{% hint style="info" %}
**Fixed in MariaDB 11.4.14, 11.8.10, 12.3.4, and 13.1.2** ([MDEV-41214](https://jira.mariadb.org/browse/MDEV-41214)).

In earlier releases from MariaDB 11.4.3, a manual purge could inherit an automatic purge's refusal. Once an automatic purge had been refused for a file because too few replicas had processed it, a manual purge of that same file was refused as well, and note 1375 reported the file as the current active binary log even when it was not.

The server clears that state when a replica moves on to a new binary log file, or when [slave\_connections\_needed\_for\_purge](../../../ha-and-performance/standard-replication/replication-and-binary-log-system-variables.md#slave_connections_needed_for_purge) or [max\_binlog\_total\_size](../../../ha-and-performance/standard-replication/replication-and-binary-log-system-variables.md#max_binlog_total_size) is assigned a value, even the value it already has. Assigning either one does not clear it while [binlog\_expire\_logs\_seconds](../../../ha-and-performance/standard-replication/replication-and-binary-log-system-variables.md#binlog_expire_logs_seconds) is non-zero, because the assignment retries the automatic purge, and that retry is refused for the same file again. On an affected release, set `binlog_expire_logs_seconds` to `0` first if you need to purge such a file manually.
{% endhint %}

This statement has no effect if the server was not started with the [--log-bin](../../../ha-and-performance/standard-replication/replication-and-binary-log-system-variables.md#log_bin) option to enable binary logging.

To list the binary log files on the server, use [SHOW BINARY LOGS](show/show-binary-logs.md). To see which files they are reading, use [SHOW REPLICA STATUS](show/show-replica-status.md). You can only delete the files that are older than the oldest file that is used by the slaves.

To delete all binary log files, use [RESET MASTER](replication-statements/reset-master.md). To move to a new log file (for example if you want to remove the current log file), use [FLUSH LOGS](flush-commands/flush.md) before you execute `PURGE LOGS`.

If the [expire\_logs\_days](../../../ha-and-performance/standard-replication/replication-and-binary-log-system-variables.md#expire_logs_days) server system variable is not set to 0, the server automatically deletes binary log files after the given number of days. From MariaDB 10.6, the [binlog\_expire\_logs\_seconds](../../../ha-and-performance/standard-replication/replication-and-binary-log-system-variables.md#binlog_expire_logs_seconds) variable allows more precise control over binlog deletion, and takes precedence if both are non-zero.

Requires the [BINLOG ADMIN](../account-management-sql-statements/grant.md#binlog-admin) privilege.

## Examples

```sql
PURGE BINARY LOGS TO 'mariadb-bin.000063';
```

```sql
PURGE BINARY LOGS BEFORE '2013-04-21';
```

```sql
PURGE BINARY LOGS BEFORE '2013-04-22 09:55:22';
```

## See Also

* [Using and Maintaining the Binary Log](../../../server-management/server-monitoring-logs/binary-log/using-and-maintaining-the-binary-log.md)
* [FLUSH LOGS](flush-commands/flush.md).

<sub>_This page is licensed: GPLv2, originally from_</sub> [<sub>_fill\_help\_tables.sql_</sub>](https://github.com/MariaDB/server/blob/main/scripts/fill_help_tables.sql)

{% @marketo/form formId="4316" %}
