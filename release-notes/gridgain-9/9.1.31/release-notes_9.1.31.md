---
description: >-
  GridGain 9.1.31 adds full snapshots of in-memory tables, requires
  RESTART_PARTITIONS for partition restarts with cleanup, and moves the DR
  tombstones table to its own zone.
  Released on 2026-12-23.
---

# GridGain 9.1.31 Release Notes

**Release date:** 23 Dec 2026

## Overview

GridGain 9.1.31 is a maintenance release that adds support for full snapshots of in-memory tables, as well as adding multiple improvements for DR connector and permissions management.

## Major Changes

### Partition Restart with Cleanup Requires RESTART_PARTITIONS

Restarting partitions with storage cleanup, by using the `recovery partitions restart --with-cleanup` command or the matching REST endpoint, now requires the `RESTART_PARTITIONS` privilege. Before 9.1.31, this operation was not checked. Grant the privilege to the roles that perform data recovery. See [User Permissions and Roles](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/security/authentication-and-authorization/user-permissions-and-roles).


### DR Connector Tombstones Table in Its Own Zone

When the tombstones table `PUBLIC._DR_TOMBSTONES` does not exist, the DR connector now creates the `DR_SYSTEM_ZONE` distribution zone (8 partitions, 3 replicas) and creates the table in that zone. If authorization is enabled, the connector user needs the privileges to create the zone and the table. An existing tombstones table stays in its current zone, and the connector writes a warning to its log if that zone is not `DR_SYSTEM_ZONE`. See [Data Center Replication from GridGain 8](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/gridgain9-management/migration-guides/migration-from-gridgain-8/dcr-from-gridgain-8).

## New Features

### Full Snapshots of In-Memory Tables

Full snapshots now include tables that are stored on the in-memory storage engine. Incremental snapshots of these tables are not supported. See [Data Snapshots](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/gridgain9-management/backup-and-replication/snapshots/data-snapshots).

## Improvements and Fixed Issues

| Issue ID | Category | Description |
| --- | --- | --- |
| GG-54931 | Cluster Storage Engine | Fixed empty data pages of the in-memory storage engine not being reused, so that the memory region counted them as used. |
| GG-54741 | Cluster Data Replication | The DR connector creates its tombstones table in the new `DR_SYSTEM_ZONE` distribution zone. |
| GG-54730 | General | A commit of a transaction that was rolled back because of its timeout or a failed operation now fails instead of reporting success. |
| GG-54661 | Cluster Storage Engine | Fixed an `aipersist` issue where a node under heavy write load could stop saving data to disk during a rebalance. Operations then hung or failed with "Timeout on waiting for lock acquisition". |
| GG-54593 | Cluster Security | Fixed row-level security policies referencing the wrong columns after a column was dropped from their table. |
| GG-54587 | Cluster Storage Engine | Fixed an `aipersist` issue where committing the removal of a row could corrupt the storage on all replicas, so that nodes failed to restart. |
| GG-54525 | General | Fixed a Raft group losing availability under load after a leader change. |
| GG-54325 | Cluster Metrics & Monitoring | Fixed OTLP metrics export failing when a metric had no description. |
| GG-54238 | Cluster Storage Engine | Fixed a rare index build hang. |
| GG-53998 | CLI Tool | CLI privilege commands now accept every action that the server supports. |
| GG-53917 | Distributed Computing | Compute job classes are now initialized on the compute executor. |
| GG-53635 | General | Fixed data streamer batches into cache tables, and cache-only transactions that wrote no data, being counted in the transaction metrics. |
| GG-53559 | Cluster Data Replication | CDC: A write to a GridGain 9 table that fails with a transient error is now retried instead of failing the replication. Added the `TableSink.stopRetries()` method. |
| GG-53229 | Cluster Data Snapshots and Recovery | Fixed snapshot buffers not being released when a snapshot was cancelled. |
| GG-52738 | Platforms & Clients | .NET: `ICompute.SubmitBroadcastAsync` now sends jobs to all target nodes or partitions in parallel and does not throw when one submit fails. The failed job's `IJobExecution` returns the error, and the other jobs continue to run. |
| GG-52503 | General | Fixed a transaction aborted by recovery while its coordinator was still alive leaving its locks held on some partitions, which blocked other transactions. |
| GG-52312 | General | Fixed a read-only read briefly returning no row for a key that was deleted and re-inserted in one transaction, right after that transaction committed. |
| GG-52217 | Platforms & Clients | .NET: Fixed the data streamer sending `Remove` items to the wrong partition when the key columns are not the first columns of the table. |
| GG-52097 | General | Fixed restarting a partition on the node that holds its primary replica taking about 60 seconds, during which the partition had no primary replica. |
| GG-52022 | Cluster Data Snapshots and Recovery | Fixed a partition without a leader being reported as `AVAILABLE`, and partition reset refusing to recover it. |
| GG-52005 | General | A transaction commit now fails immediately when the primary replica of one of its partitions changes, instead of waiting for its pending writes to be replicated. |
| GG-50154 | Cluster Security | Restarting partitions with cleanup now requires the `RESTART_PARTITIONS` privilege. |
| GG-45437 | Cluster Data Snapshots and Recovery | Full snapshots now include tables on the in-memory storage engine. Incremental snapshots of these tables are not supported. |

## Upgrade Information

You can upgrade to current GridGain version from previous releases. Below is a list of versions that are compatible with the current version. Compatibility with other versions is not guaranteed. If you are on a version that is not listed, contact GridGain for information on upgrade options.

`9.1.21`, `9.1.22`, `9.1.23`, `9.1.24`, `9.1.25`, `9.1.26`, `9.1.27`, `9.1.28`, `9.1.29`, `9.1.30`

When updating from older versions, we recommend updating to version `9.1.21` first, before performing an update to current version.

{% hint style="warning" %}
If you created [row-level security](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/security/row-level-security) policies on a GridGain 9.1.30 or earlier cluster, you must save them again after the upgrade. See [Rolling Upgrade](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/gridgain9-management/upgrade/rolling-upgrade).
{% endhint %}

## Known Limitations

### Data Restoration After Data Rebalance

Currently, data rebalance may cause partition distribution to change and cause issues with snapshots and data recovery. In particular:

- It is currently not possible to restore a `LOCAL` snapshot if data rebalance happened after snapshot creation. This will be addressed in one of the upcoming releases.
- It is currently not possible to perform point-in-time recovery if data rebalance happened after table creation. This will be addressed in one of the upcoming releases.

## We Value Your Feedback

Your comments and suggestions are always welcome. You can reach us here: https://mariadb.com/support/.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
