---
description: >-
  Manage distributed transactions. This section covers XA statements for
  coordinating two-phase commits across multiple resources.
---

# XA Transactions

## Overview

The MariaDB XA implementation is based on the X/Open CAE document Distributed Transaction Processing: The XA Specification. This document is published by The Open Group and available at [c193.htm](https://www.opengroup.org/public/pubs/catalog/c193.htm).

XA transactions are designed to allow distributed transactions, where a transaction manager (the application) controls a transaction which involves multiple resources. Such resources are usually DBMSs, but could be resources of any type. The whole set of required transactional operations is called a global transaction. Each subset of operations which involve a single resource is called a local transaction. XA used a 2-phases commit (2PC). With the first commit, the transaction manager tells each resource to prepare an effective commit, and waits for a confirm message. The changes are not still made effective at this point. If any of the resources encountered an error, the transaction manager will rollback the global transaction. If all resources communicate that the first commit is successful, the transaction manager can require a second commit, which makes the changes effective.

In MariaDB, XA transactions can only be used with storage engines that support them. At least [InnoDB](../../../server-usage/storage-engines/innodb/), [SPIDER](../../../server-usage/storage-engines/spider/) and [MyRocks](../../../server-usage/storage-engines/myrocks/) support them. XA transactions are always supported.

Like regular transactions, XA transactions create [metadata locks](metadata-locking.md) on accessed tables.

XA transactions require [REPEATABLE READ](../administrative-sql-statements/set-commands/set-transaction.md#repeatable-read) as a minimum isolation level. However, distributed transactions should always use [SERIALIZABLE](../administrative-sql-statements/set-commands/set-transaction.md#serializable).

Trying to start more than one XA transaction at the same time produces a 1400 error ([SQLSTATE](../programmatic-compound-statements/programmatic-compound-statements-diagnostics/sqlstate.md) 'XAE09'). The same error is produced when attempting to start an XA transaction while a regular transaction is in effect. Trying to start a regular transaction while an XA transaction is in effect produces a 1399 error ([SQLSTATE](../programmatic-compound-statements/programmatic-compound-statements-diagnostics/sqlstate.md) 'XAE07').

The [statements that cause an implicit COMMIT](sql-statements-that-cause-an-implicit-commit.md) for regular transactions produce a 1400 error ([SQLSTATE](../programmatic-compound-statements/programmatic-compound-statements-diagnostics/sqlstate.md) 'XAE09') if a XA transaction is in effect.

## Internal XA vs External XA

XA transactions are an overloaded term in MariaDB. If a [storage engine](../../../server-usage/storage-engines/) is XA-capable, it can mean one or both of these:

* It supports MariaDB's internal two-phase commit API. This is transparent to the user. Sometimes this is called "internal XA", since MariaDB's internal [transaction coordinator log](../../../server-management/server-monitoring-logs/transaction-coordinator-log/) can handle coordinating these transactions.
* It supports XA transactions, with the `XA START`, `XA PREPARE`, `XA COMMIT`, etc. statements. Sometimes this is called "external XA", since it requires the use of an external transaction coordinator to use this feature properly.

## Transaction Coordinator Log

If you have two or more XA-capable storage engines enabled, then a transaction coordinator log must be available.

There are two implementations of the transaction coordinator log:

* Binary log-based transaction coordinator log
* Memory-mapped file-based transaction coordinator log

If the [binary log](../../../server-management/server-monitoring-logs/binary-log/) is enabled on a server, then the server will use the binary log-based transaction coordinator log. Otherwise, it will use the memory-mapped file-based transaction coordinator log.

See [Transaction Coordinator Log](../../../server-management/server-monitoring-logs/transaction-coordinator-log/) for more information.

## Syntax

```bnf
XA {START|BEGIN} xid [JOIN|RESUME]

XA END xid [SUSPEND [FOR MIGRATE]]

XA PREPARE xid

XA COMMIT xid [ONE PHASE]

XA ROLLBACK xid

XA RECOVER [FORMAT=['RAW'|'SQL']]

xid: gtrid [, bqual [, formatID ]]
```

The BNF documents six XA statements together; each gets its own diagram.

![Railroad diagram of XA START / XA BEGIN](../../../.gitbook/assets/xa-start-begin-railroad.svg)

![Railroad diagram of XA END](../../../.gitbook/assets/xa-end-railroad.svg)

![Railroad diagram of XA PREPARE](../../../.gitbook/assets/xa-prepare-railroad.svg)

![Railroad diagram of XA COMMIT](../../../.gitbook/assets/xa-commit-railroad.svg)

![Railroad diagram of XA ROLLBACK](../../../.gitbook/assets/xa-rollback-railroad.svg)

![Railroad diagram of XA RECOVER](../../../.gitbook/assets/xa-recover-railroad.svg)

![Railroad diagram of xid](../../../.gitbook/assets/xa-transactions-xid-railroad.svg)

The interface to XA transactions is a set of SQL statements starting with `XA`. Each statement changes a transaction's state, determining which actions it can perform. A transaction which does not exist is in the `NON-EXISTING` state.

When trying to execute an operation which is not allowed for the transaction's current state, an error is produced:

```sql
XA COMMIT 'test' ONE PHASE;
ERROR 1399 (XAE07): XAER_RMFAIL: The command cannot be executed when global transaction is in the  ACTIVE state

XA COMMIT 'test2';
ERROR 1399 (XAE07): XAER_RMFAIL: The command cannot be executed when global transaction is in the  NON-EXISTING state
```

### XA START

```sql
XA {START|BEGIN} xid [JOIN|RESUME]
```

`XA START` (or `BEGIN`) starts a transaction and defines its `xid` (a transaction identifier). The new transaction will be in `ACTIVE` state.

The `xid` can have 3 components, though only the first one is mandatory. `gtrid` is a quoted string representing a global transaction identifier. `bqual` is a quoted string representing a local transaction identifier. `formatID` is an unsigned integer indicating the format used for the first two components; if not specified, defaults to 1. MariaDB does not interpret in any way these components, and only uses them to identify a transaction. `xid`s of transactions in effect must be unique.

Using the `JOIN` or `RESUME` keywords causes an error to be returned.

```sql
XA START 'test' RESUME;
ERROR 1398 (XAE05): XAER_INVAL: Invalid arguments (or unsupported command)
XA START 'test' JOIN;
ERROR 1398 (XAE05): XAER_INVAL: Invalid arguments (or unsupported command)
```

An exception to this is that `XA START xid RESUME` will resume the transaction if the `xid` is the same as the previous `xid` used in `XA END xid`. This simply undoes the `XA END` and moves it from the `IDLE` state back into `ACTIVE`.

```sql
XA START 'test';
INSERT INTO t VALUES (1,2);
XA END 'test';
XA START 'test' RESUME; -- This reverts the XA END and continues the transaction
INSERT INTO t VALUES (3,4);
XA END 'test';
XA PREPARE 'test';
XA COMMIT 'test';
```

### XA END

```sql
XA END xid [SUSPEND [FOR MIGRATE]]
```

`XA END` declares that the specified `ACTIVE` transaction is finished and it changes its state to `IDLE`. `SUSPEND [FOR MIGRATE]` has no effect.

### XA PREPARE

```sql
XA PREPARE xid
```

`XA PREPARE` prepares an `IDLE` transaction for commit, changing its state to `PREPARED`. Prepared transactions are stored persistently and will survive disconnects and server crashes, and must be explicitly committed or rolled back.

Prepared transactions were automatically rolled back on client disconnect, but were not rolled back if the server was crashed or killed. This violated XA guarantees and could have caused inconsistent data, if the transaction in question was already irrevocably committed in another XA participant.

### XA COMMIT

```sql
XA COMMIT xid [ONE PHASE]
```

`XA COMMIT` definitely commits and terminates a transaction which has already been `PREPARED`. If the `ONE PHASE` clause is specified, this statements performs a 1-phase commit on an `IDLE` transaction.

### XA ROLLBACK

```sql
XA ROLLBACK xid
```

`XA ROLLBACK` rolls back and terminates an `IDLE` or `PREPARED` transaction.

### XA RECOVER

```sql
XA RECOVER [FORMAT=['RAW'|'SQL']]
```

The `XA RECOVER` statement shows information about all transactions which are in the `PREPARED` state. It does not matter which connection created the transaction: if it has been `PREPARED`, it appears. But this does not mean that a connection can commit or rollback a transaction which was started by another connection. Note that transactions using a 1-phase commit are never in the `PREPARED` state, so they cannot be shown by `XA RECOVER`.

`XA RECOVER` produces four columns:

```sql
XA RECOVER;
+----------+--------------+--------------+------+
| formatID | gtrid_length | bqual_length | data |
+----------+--------------+--------------+------+
|        1 |            4 |            0 | test |
+----------+--------------+--------------+------+
```

You can use `XA RECOVER FORMAT='SQL'` to get the data in a human readable form that can be directly copy-pasted into `XA COMMIT` or `XA ROLLBACK`. This is particularly useful for binary `xid` generated by some transaction coordinators.

`formatID` is the `formatID` part of `xid`.

`data` are the `gtrid` and `bqual` parts of `xid`, concatenated.

`gtrid_length` and `bqual_length` are the lengths of `gtrid` and `bqual`, respectively.

## Examples

2-phases commit:

```sql
XA START 'test';

INSERT INTO t VALUES (1,2);

XA END 'test';

XA PREPARE 'test';

XA COMMIT 'test';
```

1-phase commit:

```sql
XA START 'test';

INSERT INTO t VALUES (1,2);

XA END 'test';

XA COMMIT 'test' ONE PHASE;
```

Human-readable:

```sql
xa start '12\r34\t67\v78', 'abc\ndef', 3;

INSERT t1 values (40);

xa end '12\r34\t67\v78', 'abc\ndef', 3;

xa prepare '12\r34\t67\v78', 'abc\ndef', 3;

xa recover format='RAW';
+----------+--------------+--------------+--------------------+
| formatID | gtrid_length | bqual_length | data               |
+----------+--------------+--------------+--------------------+
34      67v78abc       11 |            7 | 12
def |
+----------+--------------+--------------+--------------------+

xa recover format='SQL';
+----------+--------------+--------------+-----------------------------------------------+
| formatID | gtrid_length | bqual_length | data                                          |
+----------+--------------+--------------+-----------------------------------------------+
|        3 |           11 |            7 | X'31320d3334093637763738',X'6162630a646566',3 |
+----------+--------------+--------------+-----------------------------------------------+

xa rollback X'31320d3334093637763738',X'6162630a646566',3;
```

## Known Issues

### MariaDB Galera Cluster

XA transaction support with Galera replication depends on the product:

* **MariaDB Community Server** does not support XA transactions with Galera replication. When Galera replication is enabled, `XA START` fails with the error `This version of MariaDB doesn't yet support 'XA transactions with Galera replication'` (SQLSTATE 42000). This check was added in MariaDB 10.4.18 and 10.5.9, and is present in all later series.
* **MariaDB Enterprise Server** supports XA transactions with Galera replication from [MariaDB Enterprise Server 10.6.4-1](https://app.gitbook.com/s/aEnK0ZXmUbJzqQrTjFyb/enterprise-server/10.6/10.6.4-1), and in all later versions, including 11.x and 12.3. In MariaDB Enterprise Cluster:
  * XA transactions work with every `wsrep_sst_method`.
  * A prepared XA transaction is replicated to all nodes, so you can run `XA COMMIT` or `XA ROLLBACK` from a different node.
  * A prepared XA transaction is kept if the node restarts or the cluster is rebooted.

<!-- DOCS-7260: Jan Lindstrom answered these in #galera on 2026-12-09 (yes to sst methods, replication to all nodes, kept across restart, supported from 10.6.4-1 incl. 11.x and 12.3). The Enterprise source is consistent with the replication and restore points: sql/xa.cc in origin/12.3-enterprise has wsrep_xa_detach, wsrep_commit_or_rollback_by_xid and wsrep_trans_xa_attach (wsrep_restore_prepared_transaction). JTA: Jan "does not know", so nothing is documented about JTA. -->

The `wsrep` plugin in Galera builds is a replication plugin, so it is not considered an XA-capable storage engine. See [Transaction Coordinator Log Overview: MariaDB Galera Cluster](../../../server-management/server-monitoring-logs/transaction-coordinator-log/transaction-coordinator-log-overview.md#mariadb-galera-cluster) for more information.

### Incompatibility with XA behavior

{% hint style="warning" %}
`XA PREPARE` persists the XA transaction following the XA Specification. If an application disconnects after `XA PREPARE`, the XA transaction stays in the `PREPARE`d state until it is committed or rolled back, and does not roll back automatically.
{% endhint %}

If rollback-at-disconnect is desired, it is better to use a normal (non-XA) transaction rather than XA.

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
