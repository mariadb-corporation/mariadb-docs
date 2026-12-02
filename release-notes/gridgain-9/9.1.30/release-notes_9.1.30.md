---
description: >-
  GridGain 9.1.30 adds privilege checks for cluster recovery and KILL
  statements, the GROUP_CONCAT SQL function, a Maven BOM, and automatic lease
  balancing.
  Released on 2026-12-02.
---

# GridGain 9.1.30 Release Notes

**Release date:** 2 Dec 2026

## Overview

GridGain 9.1.30 tightens authorization for cluster reset and migration, `KILL` statements, index statements, and deployment unit listing. It adds the `GROUP_CONCAT` SQL function, a Maven bill of materials for GridGain 9 artifacts, and automatic lease balancing. The .NET, C++, and ODBC clients get new options and fixes.

## Major Changes

### New Privileges for Cluster Reset and Migration

Cluster reset and migration now require the new `RESET_CLUSTER` and `MIGRATE_CLUSTER` actions. They are needed for the `recovery cluster reset` and `recovery cluster migrate` CLI commands and the matching REST endpoints. Before 9.1.30, any authenticated user could reset or migrate a cluster. A user without the privilege gets HTTP status `403`.

The built-in `system` role has these actions. Other roles, including roles that were granted all actions, do not. Grant the new actions to the roles that perform disaster recovery before you need them:

```sql
GRANT PRIVILEGES RESET_CLUSTER, MIGRATE_CLUSTER TO cluster_admin;
```

See [User Permissions and Roles](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/security/authentication-and-authorization/user-permissions-and-roles).

### Authorization for KILL Statements

`KILL QUERY` and `KILL TRANSACTION` operations now require authorization. A user can stop their own queries without additional privileges. Stopping another user's query requires `KILL_QUERY`, and any `KILL TRANSACTION` requires `KILL_TRANSACTION`. See [Operational Commands](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/reference/sql/operational-commands).

### Index Privileges Are Checked on the Table

`CREATE_INDEX` and `DROP_INDEX` are now checked on the table that the index belongs to. For `CREATE INDEX`, this is the table named in the statement. For `DROP INDEX`, it is the table that owns the index. A denied `DROP INDEX` names only the action, not the schema, table, or index.

{% hint style="warning" %}
Grants of `CREATE_INDEX` or `DROP_INDEX` on index names no longer authorize anything. Before upgrading, grant these privileges on the table, its schema, or the cluster.
{% endhint %}

```sql
GRANT PRIVILEGES CREATE_INDEX ON PUBLIC.MY_TABLE TO role1;
```

See [Role-Based Authorization](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/security/authentication-and-authorization/role-based-authorization).

## New Features

### GROUP_CONCAT SQL Function

The new `GROUP_CONCAT` aggregate function joins the non-NULL values of a group into one string:

```sql
SELECT dept, GROUP_CONCAT(name SEPARATOR '; ') FROM employees GROUP BY dept;
```

The default separator is a comma. The result is `VARCHAR(1048576)`, and longer results are cut. To change the maximum length, set the `SQL_GROUP_CONCAT_MAX_LENGTH` JVM system property or environment variable to the same value on all nodes. `DISTINCT`, `ORDER BY`, and more than one expression are not supported, and the order of values is not defined.

During a rolling upgrade, queries that use `GROUP_CONCAT` are rejected until all nodes run 9.1.30. See [Operators and Functions](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/reference/sql/operators-and-functions).

### Automatic Lease Balancing

GridGain can now balance primary replica leases across nodes automatically. Set `ignite.replication.leaseBalancingEnabled` to `true` to enable it. `leaseBalancingThresholdPercent` (default `20`) sets how uneven the distribution must be, and `leaseBalancingTimeoutMillis` (default `60000`) sets how long it must stay uneven before leases are moved. Automatic balancing is disabled by default. See [Data Partitioning](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/architecture/data-distribution/data-partitioning).

## Improvements and Fixed Issues

| Issue ID | Category | Description |
| --- | --- | --- |
| GG-54184 | Cluster Security | Row-level security now applies to rows written by uncommitted transactions in full table scans. |
| GG-54167 | General | Fixed transactions left in the `FINISHING` state when the commit partition rejected a rollback as stale. |
| GG-54119 | Cluster SQL Engine | Fixed partition calculation for full rows whose key columns are in a different order than in the table. |
| GG-54091 | Cluster SQL Engine | Added the `GROUP_CONCAT` SQL function. |
| GG-53955 | Platforms & Clients | Added the `TABLE_SCAN` client protocol operation. |
| GG-53906 | Cluster Data Replication | Fixed a bug that could make DCR lose source deletes after a restart. |
| GG-53819 | Cluster Data Replication | Fixed DCR full state transfer never completing. |
| GG-53770 | Cluster SQL Engine | Fixed a `ClassCastException` after widening the type of a column that has a default value. |
| GG-53768 | Cluster SQL Engine | `COPY` rejects S3 locations that contain `?` or `#`, or that have no object key. Such locations previously addressed a different object or failed with an internal error. |
| GG-53748 | Cluster SQL Engine | Cancelling a `COPY` statement or reaching its query timeout now stops the copy and discards its partial output. |
| GG-53697 | Cluster SQL Engine | `COPY` now accepts the documented `ignoreLeadingWhiteSpace` CSV property. |
| GG-53664 | Cluster Storage Engine | Fixed a rare index build hang. |
| GG-53470 | General | Fixed a rare short loss of replica availability. |
| GG-53336 | General | An implicit transaction (a single-statement operation run without an explicit transaction) is now retried automatically when it is killed under contention, instead of failing with a "transaction killed" error. |
| GG-53319 | Cluster Storage Engine | Nodes can now evict rows from backup replicas when their primary replicas have none to evict. |
| GG-53316 | Cluster SQL Engine | Fixed using `DECIMAL` numbers of maximum precision in SQL. Decimal division by zero is now reported as an error. |
| GG-53296 | Builds and Deliveries | Added the `org.gridgain:gridgain9-bom` bill of materials. |
| GG-53254 | Cluster Security | The built-in `system` role now holds every action, including actions added during a rolling upgrade, and cannot be changed in the cluster configuration. |
| GG-53182 | Cluster Storage Engine | Delta file compaction now waits until a partition has several delta files, which reduces the amount of data written. |
| GG-53075 | Cluster SQL Engine | Fixed wrong results of partition pruning with duplicated partitions or negated predicates. |
| GG-53061 | Platforms & Clients | ODBC: The connection is kept alive during long requests. A connection lost during a transaction reports SQLSTATE `08007`. |
| GG-53017 | Cluster SQL Engine | A failed `COPY` export no longer leaves partially written output. |
| GG-52989 | Platforms & Clients | C++: A connection to a paused or unreachable node is now closed after the heartbeat timeout. |
| GG-52915 | Platforms & Clients | Java client: Fixed a direct transaction error when the primary connection is not available. |
| GG-52857 | Builds and Deliveries | Updated snappy-java to 1.1.10.12 (CVE-2026-116590, CVE-2026-108106, CVE-2026-108104). |
| GG-52808 | Cluster Security | `ALTER POLICY` and `DROP POLICY` now fail if the policy's table changes between authorization and execution. |
| GG-52739 | Platforms & Clients | Java client: Fixed a read in a direct transaction, retried after a node failure, leaving a lock that blocked writes. |
| GG-52598 | Cluster Security | `KILL QUERY` and `KILL TRANSACTION` are now authorized. Users can stop their own queries; stopping other users' queries requires `KILL_QUERY`, and `KILL TRANSACTION` requires `KILL_TRANSACTION`. |
| GG-52597 | Cluster Security | Cluster reset and migration now require the new `RESET_CLUSTER` and `MIGRATE_CLUSTER` privileges. |
| GG-52596 | Cluster Security | Listing the files of a deployment unit now requires `READ_UNIT`. |
| GG-52587 | Cluster Security | `CREATE_INDEX` and `DROP_INDEX` are now checked on the table that owns the index. Grants on index names no longer authorize these statements. |
| GG-52414 | General | Fixed a data consistency issue with implicit single-partition writes during a rebalance. |
| GG-52006 | General | The placement driver metrics `AcceptedLeases` and `LeaseNegotiations` now count active leases instead of expired ones. |
| GG-51828 | General | Fixed a race in single-replica zones where a rebalance could destroy the only copy of a partition. |
| GG-51824 | General | Fixed an error that hid the real cause when a Raft group failed to start because of corrupted Raft metadata, and that blocked retries. |
| GG-51733 | Platforms & Clients | C++: Added the experimental `connections_per_node` extension client setting, so concurrent requests to one node can use several connections. |
| GG-51728 | General | A read-write transaction that committed without writes no longer leaves read locks that stall writers until a node restart. |
| GG-51522 | Platforms & Clients | .NET: Fixed the ADO.NET driver storing `byte`, `ushort`, and `uint` parameter values above 127, 32767, and 2147483647 as negative numbers. |
| GG-51273 | General | Fixed `CREATE INDEX` hanging after a client transaction rolled back or lost its connection. |
| GG-51163 | Platforms & Clients | C++: Network I/O can now run on several threads, set with `set_network_thread_count`. |
| GG-51026 | Platforms & Clients | .NET: Fixed the `AutoFlushInterval` calculation for the data streamer with a receiver. |
| GG-50020 | Platforms & Clients | .NET: Added `IDataStreamerReceiverContext.Partition`. |
| GG-50019 | General | Added `DataStreamerReceiverContext.partition()`. |
| GG-48259 | Platforms & Clients | .NET: Added `ContinuousQueryOptions.Partitions` to run a continuous query on only some partitions of a table. |
| GG-47922 | General | Added automatic lease balancing. |
| GG-46961 | Platforms & Clients | C++: Added long polling for continuous queries. |

## Upgrade Information

You can upgrade to current GridGain version from previous releases. Below is a list of versions that are compatible with the current version. Compatibility with other versions is not guaranteed. If you are on a version that is not listed, contact GridGain for information on upgrade options.

`9.1.21`, `9.1.22`, `9.1.23`, `9.1.24`, `9.1.25`, `9.1.26`, `9.1.27`, `9.1.28`, `9.1.29`

When updating from older versions, we recommend updating to version `9.1.21` first, before performing an update to current version.

## Known Limitations

### Data Restoration After Data Rebalance

Currently, data rebalance may cause partition distribution to change and cause issues with snapshots and data recovery. In particular:

- It is currently not possible to restore a `LOCAL` snapshot if data rebalance happened after snapshot creation. This will be addressed in one of the upcoming releases.
- It is currently not possible to perform point-in-time recovery if data rebalance happened after table creation. This will be addressed in one of the upcoming releases.

## We Value Your Feedback

Your comments and suggestions are always welcome. You can reach us here: https://mariadb.com/support/.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
