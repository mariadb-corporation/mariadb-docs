---
description: >-
  When InnoDB creates a transaction's read view at each isolation level, and how
  START TRANSACTION WITH CONSISTENT SNAPSHOT moves it to the start of the
  transaction.
---

# InnoDB Read Views and WITH CONSISTENT SNAPSHOT

`START TRANSACTION WITH CONSISTENT SNAPSHOT` (or `BEGIN WITH CONSISTENT SNAPSHOT`) begins a new transaction and, for InnoDB, creates its read view at once. A plain `START TRANSACTION` or `BEGIN` creates no read view: InnoDB creates it later, when the transaction first needs it. This page explains when that happens at each isolation level, and what difference the snapshot option makes. For the syntax, see [START TRANSACTION](start-transaction.md).

## The InnoDB Read View

InnoDB uses MVCC (Multi-Version Concurrency Control) for concurrent access to data. A core part of MVCC is the read view.

A read view is a snapshot of the database at one moment. A transaction that reads through a read view sees only the changes that were committed when the read view was created. It doesn't see changes by transactions that hadn't committed yet, or by transactions that started later.

`WITH CONSISTENT SNAPSHOT` changes when the read view is created:

| Statement                                  | When InnoDB creates the read view                                             |
| ------------------------------------------ | ----------------------------------------------------------------------------- |
| `START TRANSACTION`                        | Later, when the transaction first needs it. See the next section.             |
| `START TRANSACTION WITH CONSISTENT SNAPSHOT` | When the statement runs, before any other statement of the transaction. |

## Behavior at Each Isolation Level

<table><thead><tr><th width="160">Isolation level</th><th>Read view without the option</th><th>Effect of WITH CONSISTENT SNAPSHOT</th></tr></thead><tbody><tr><td><code>REPEATABLE READ</code></td><td>The first consistent (non-locking) read creates the read view, and the transaction uses it until it ends. If the transaction starts with an <code>UPDATE</code>, <code>DELETE</code> or locking read, that statement works on the latest committed version of the rows.</td><td>The read view is created when the transaction starts, and the transaction uses it until it ends.</td></tr><tr><td><code>SERIALIZABLE</code></td><td>The read view is created when the first statement that accesses an InnoDB table starts (<a href="https://jira.mariadb.org/browse/MDEV-36330">MDEV-36330</a>, from MariaDB 10.6.23, 10.11.14, 11.4.8, 11.8.3, and 12.0.2). Before those releases, the behavior was the same as at <code>REPEATABLE READ</code>.</td><td>The read view is created when the transaction starts.</td></tr><tr><td><code>READ COMMITTED</code></td><td>Each statement creates its own read view, which is closed when the statement ends.</td><td>The read view created when the transaction starts is used by the first statement only. Later statements create their own read views.</td></tr><tr><td><code>READ UNCOMMITTED</code></td><td>No read view is used. Reads see uncommitted changes ("dirty reads").</td><td>None. The option is ignored, with a warning.</td></tr></tbody></table>

The point at which the read view is created matters for [innodb\_snapshot\_isolation](../../../server-usage/storage-engines/innodb/innodb-system-variables.md#innodb_snapshot_isolation): while it is `ON`, a change that another transaction commits before the read view is created isn't detected as a conflict. See [SET TRANSACTION](../administrative-sql-statements/set-commands/set-transaction.md#innodb_snapshot_isolation).

## Example

The application checks an account balance, and there is a delay in its logic between starting the transaction and reading the balance. The isolation level is the default, `REPEATABLE READ`.

```sql
CREATE TABLE accounts (
    id INT PRIMARY KEY,
    balance DECIMAL(10, 2)
) ENGINE=InnoDB;

INSERT INTO accounts VALUES (1, 1000.00);
```

### Without WITH CONSISTENT SNAPSHOT

Two sessions run at the same time:

<table><thead><tr><th width="111.34375">Timeline</th><th>Session 1 (Application checking balance)</th><th>Session 2 (An external deposit)</th></tr></thead><tbody><tr><td>T1</td><td><code>START TRANSACTION;</code></td><td></td></tr><tr><td>T2</td><td><code>-- Application logic causes a 2-second delay</code> <code>DO SLEEP(2);</code></td><td><code>START TRANSACTION;</code></td></tr><tr><td>T3</td><td></td><td><code>UPDATE accounts SET balance = 1500.00 WHERE id = 1;</code></td></tr><tr><td>T4</td><td></td><td><code>COMMIT;</code></td></tr><tr><td>T5</td><td><code>SELECT balance FROM accounts WHERE id = 1;</code></td><td></td></tr><tr><td>T6</td><td><code>COMMIT;</code></td><td></td></tr></tbody></table>

The read view for session 1 is created at T5, by the `SELECT`. Session 2 committed at T4, so the `SELECT` sees the new balance, `1500.00`. This might not be what the application wants if it meant to see the balance as it was at T1.

### With WITH CONSISTENT SNAPSHOT

<table><thead><tr><th width="104.4765625">Timeline</th><th>Session 1 (Application checking balance)</th><th>Session 2 (An external deposit)</th></tr></thead><tbody><tr><td>T1</td><td><code>START TRANSACTION WITH CONSISTENT SNAPSHOT;</code></td><td></td></tr><tr><td>T2</td><td><code>-- Application logic causes a 2-second delay</code> <code>DO SLEEP(2);</code></td><td><code>START TRANSACTION;</code></td></tr><tr><td>T3</td><td></td><td><code>UPDATE accounts SET balance = 1500.00 WHERE id = 1;</code></td></tr><tr><td>T4</td><td></td><td><code>COMMIT;</code></td></tr><tr><td>T5</td><td><code>SELECT balance FROM accounts WHERE id = 1;</code></td><td></td></tr><tr><td>T6</td><td><code>COMMIT;</code></td><td></td></tr></tbody></table>

The read view for session 1 is created at T1. Session 2 commits at T4, but the `SELECT` at T5 still reads through the read view from T1, so it sees the old balance, `1000.00`.

### Conflicting UPDATE Statements

The read view also decides whether InnoDB detects a write-write conflict. This example starts with a balance of `1000.00` again. Session 1 now withdraws money instead of reading the balance, and [innodb\_snapshot\_isolation](../../../server-usage/storage-engines/innodb/innodb-system-variables.md#innodb_snapshot_isolation) is `ON` in session 1. That is the default from MariaDB 11.6.2.

| Timeline | Session 1 (Withdrawal)                                           | Session 2 (An external deposit)                                  |
| -------- | ---------------------------------------------------------------- | ---------------------------------------------------------------- |
| T1       | `START TRANSACTION WITH CONSISTENT SNAPSHOT;`                    |                                                                  |
| T2       |                                                                  | `START TRANSACTION;`                                             |
| T3       |                                                                  | `UPDATE accounts SET balance = balance + 500 WHERE id = 1;` |
| T4       |                                                                  | `COMMIT;`                                                        |
| T5       | `UPDATE accounts SET balance = balance - 200 WHERE id = 1;` |                                                                  |

The `UPDATE` at T5 fails with [ER\_CHECKREAD](../../error-codes/mariadb-error-codes-1000-to-1099/e1020.md), because session 2 changed the row after the read view of session 1 was created:

```sql
ERROR 1020 (HY000): Record has changed since last read in table 'accounts'; try restarting transaction
```

InnoDB rolls back the whole transaction of session 1, as it does after a deadlock. The balance is `1500.00`. If the application runs the transaction again, it gets a new read view, the `UPDATE` succeeds, and the balance is `1300.00`.

If session 2 hasn't committed yet when session 1 runs its `UPDATE`, the `UPDATE` waits for the row lock. It fails with the same error when session 2 commits.

The `UPDATE` at T5 succeeds, without an error, in these cases:

* Session 1 starts with a plain `START TRANSACTION`. It has no read view at T5, so the `UPDATE` works on the latest committed version of the row.
* `innodb_snapshot_isolation` is `OFF` in session 1. The `UPDATE` changes the latest committed version of the row, even though a `SELECT` just before it would still return the old balance, `1000.00`.

In both cases, the balance is `1300.00` after session 1 commits. That is correct here, because the `UPDATE` calculates the new balance from the current one. If the application had read `1000.00` and then written `800.00`, the deposit would be lost.

## Other Storage Engines and the Binary Log

`WITH CONSISTENT SNAPSHOT` takes the snapshot in every storage engine that supports it, and in the binary log, at the same moment. A query then sees the same committed transactions in all those engines, and the binary log position of the snapshot can be read. See [Consistent Snapshots and the Binary Log](../../../ha-and-performance/standard-replication/enhancements-for-start-transaction-with-consistent-snapshot.md).

## See Also

* [START TRANSACTION](start-transaction.md)
* [SET TRANSACTION](../administrative-sql-statements/set-commands/set-transaction.md)
* [Consistent Snapshots and the Binary Log](../../../ha-and-performance/standard-replication/enhancements-for-start-transaction-with-consistent-snapshot.md)
* [MyRocks and START TRANSACTION WITH CONSISTENT SNAPSHOT](../../../server-usage/storage-engines/myrocks/myrocks-and-start-transaction-with-consistent-snapshot.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
