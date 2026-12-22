---
description: >-
  START TRANSACTION WITH CONSISTENT SNAPSHOT gives a snapshot that is consistent
  across storage engines and the binary log, for non-blocking backups that
  provision replicas.
---

# Consistent Snapshots and the Binary Log

`START TRANSACTION WITH CONSISTENT SNAPSHOT` takes a snapshot in every storage engine that supports it, such as [InnoDB](../../server-usage/storage-engines/innodb/) and [MyRocks](../../server-usage/storage-engines/myrocks/), and in the binary log, all at the same moment. The server holds the lock that orders commits while it does so (the same commit ordering that [group commit](../../server-management/server-monitoring-logs/binary-log/group-commit-for-the-binary-log.md) uses), so no transaction can commit in between. This has two uses:

* A query sees the same committed transactions in all storage engines.
* The binary log position that matches the snapshot can be read, without blocking the server. This is how a logical backup that provisions a new replica gets its replication position.

For what the option does within InnoDB, and when InnoDB creates a read view without it, see [InnoDB Read Views and WITH CONSISTENT SNAPSHOT](../../reference/sql-statements/transactions/innodb-read-views-and-consistent-snapshot.md).

## Consistency Across Storage Engines

Within a single transactional storage engine, a snapshot is always consistent. Across storage engines, it is consistent only if the transaction takes it with `WITH CONSISTENT SNAPSHOT`. For example, suppose these two transactions run at the same time, and `innodb_table` and `rocksdb_table` use InnoDB and MyRocks:

Transaction T1:

```sql
BEGIN;
SET @t = NOW();
UPDATE innodb_table SET a = @t WHERE id = 5;
UPDATE rocksdb_table SET b = @t WHERE id = 5;
COMMIT;
```

Transaction T2:

```sql
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION WITH CONSISTENT SNAPSHOT;
SELECT t1.a, t2.b
  FROM innodb_table t1 INNER JOIN rocksdb_table t2 ON t1.id = t2.id
 WHERE t1.id = 5;
```

T2 always sees the same value for `innodb_table.a` and `rocksdb_table.b`: either both from before T1 or both from after it. Without `WITH CONSISTENT SNAPSHOT`, each engine creates its snapshot when the transaction first reads from it, so T2 could see the change T1 made in one engine but not in the other.

MyRocks supports `WITH CONSISTENT SNAPSHOT` at `REPEATABLE READ` only, and returns an error at other isolation levels. InnoDB ignores the option, with a warning, at `READ UNCOMMITTED`.

## The Binary Log Position of a Snapshot

Two status variables give the binary log position that matches a snapshot: [Binlog\_snapshot\_file](replication-and-binary-log-status-variables.md#binlog_snapshot_file) and [Binlog\_snapshot\_position](replication-and-binary-log-status-variables.md#binlog_snapshot_position).

```sql
START TRANSACTION WITH CONSISTENT SNAPSHOT;
SHOW STATUS LIKE 'binlog_snapshot%';
```

```
+--------------------------+--------------------+
| Variable_name            | Value              |
+--------------------------+--------------------+
| Binlog_snapshot_file     | mariadb-bin.000012 |
| Binlog_snapshot_position | 4711               |
+--------------------------+--------------------+
```

The position is the one at which the snapshot was taken, however many transactions commit afterward. [SHOW BINLOG STATUS](../../reference/sql-statements/administrative-sql-statements/show/show-binlog-status.md) always shows the position of the last committed transaction instead. In a session that hasn't taken a consistent snapshot, the two variables show that same current position.

To get the matching GTID position, pass the file and position to [BINLOG\_GTID\_POS()](../../reference/sql-functions/secondary-functions/information-functions/binlog_gtid_pos.md).

## Provisioning a Replica Without Blocking

{% hint style="warning" %}
None of this works with the [InnoDB-based binary log](../../server-management/server-monitoring-logs/binary-log/innodb-based-binary-log.md). It doesn't accept file and position for replication, and it doesn't have `BINLOG_GTID_POS()` to convert them to a GTID position (see its [limitations](../../server-management/server-monitoring-logs/binary-log/innodb-based-binary-log.md#replication-positioning)). `mariadb-dump --single-transaction --master-data` fails on it with error 4247, and the dump contains neither the `CHANGE MASTER TO` statement nor any table data ([MDEV-43235](https://jira.mariadb.org/browse/MDEV-43235)). To provision a replica without blocking the primary, use [mariadb-backup](../../server-management/server-monitoring-logs/binary-log/innodb-based-binary-log.md#setting-up-a-replica-from-backup) instead.
{% endhint %}

To provision a new replica from a logical dump of the primary:

1. On the primary, run `START TRANSACTION WITH CONSISTENT SNAPSHOT`.
2. In the same transaction, read the data, and read `Binlog_snapshot_file` and `Binlog_snapshot_position`.
3. Load the data on the new replica, and point it at that position with [CHANGE MASTER TO](../../reference/sql-statements/administrative-sql-statements/replication-statements/change-master-to.md). For GTID replication, convert the position with `BINLOG_GTID_POS()` first.

None of this blocks the primary. Without the two status variables, the binary log position has to be read under `FLUSH TABLES WITH READ LOCK`, which can stall the server for a long time: it blocks new queries until every update that has already started has finished.

### mariadb-dump

[mariadb-dump](../../clients-and-utilities/backup-restore-and-import-clients/mariadb-dump.md) does these steps when you combine [--single-transaction](../../clients-and-utilities/backup-restore-and-import-clients/mariadb-dump.md#single-transaction) with [--master-data](../../clients-and-utilities/backup-restore-and-import-clients/mariadb-dump.md#master-data):

```bash
mariadb-dump --single-transaction --master-data ...
```

It writes the `CHANGE MASTER TO` statement with the snapshot's position into the dump, and, with [--gtid](../../clients-and-utilities/backup-restore-and-import-clients/mariadb-dump.md#gtid), the GTID position from `BINLOG_GTID_POS()`. It still takes `FLUSH TABLES WITH READ LOCK` if you also use `--flush-logs` or `--lock-all-tables`, or if the server doesn't provide the two status variables.

## See Also

* [START TRANSACTION](../../reference/sql-statements/transactions/start-transaction.md)
* [InnoDB Read Views and WITH CONSISTENT SNAPSHOT](../../reference/sql-statements/transactions/innodb-read-views-and-consistent-snapshot.md)
* [MyRocks and START TRANSACTION WITH CONSISTENT SNAPSHOT](../../server-usage/storage-engines/myrocks/myrocks-and-start-transaction-with-consistent-snapshot.md)
* [Replication and Binary Log Status Variables](replication-and-binary-log-status-variables.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
