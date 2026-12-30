---
description: >-
  Reference of all metrics that GridGain 9 exposes, grouped by metric source,
  with the name and meaning of each metric.
---

# Available Metrics

This topic lists all metrics available in GridGain 9.

{% hint style="info" %}
For a histogram metric, such as `RwDuration`, the unit describes the bucket ranges. The reported value is the number of measurements in each bucket, so JMX and the [`SYSTEM.METRICS`](system-views.md#metrics) view show no unit for these metrics.
{% endhint %}

## `caches.{cache_name}`

Cache operation metrics.

| Metric name | Unit | Description |
| --- | --- | --- |
| Gets | count | Total number of requests to the cache. This will be equal to the sum of the hits and misses. |
| HitPercentage | percent | The ratio of successful hits to the total number of gets, expressed as a percentage between 0 and 100. |
| Hits | count | Number of get requests that were satisfied by the cache (requested key or value exists). Contains / containsAll operations are not included in this metric. |
| MissPercentage | percent | The ratio of misses to the total number of gets, expressed as a percentage between 0 and 100. |
| Misses | count | Number of get requests that were not satisfied by the cache (requested key or value does not exist). Contains / containsAll operations are not included in this metric. |
| Puts | count | Total number of puts to the cache. |
| Removals | count | Total number of removals from the cache. |

## `client.handler`

The metrics provided by the client handler and related to active clients.

| Metric name | Unit | Description |
| --- | --- | --- |
| BytesReceived | bytes | Total number of bytes received. |
| BytesSent | bytes | Total number of bytes sent. |
| ConnectionsInitiated | count | Total number of initiated connections. |
| CursorsActive | count | Number of active cursors. |
| RequestsActive | count | Number of requests in progress. |
| RequestsFailed | count | Total number of failed requests. |
| RequestsProcessed | count | Total number of processed requests. |
| SessionsAccepted | count | Total number of accepted sessions. |
| SessionsActive | count | Number of currently active sessions. |
| SessionsRejected | count | Total number of sessions rejected due to handshake errors. |
| SessionsRejectedTimeout | count | Total number of sessions rejected due to a timeout. |
| SessionsRejectedTls | count | Total number of sessions rejected due to TLS handshake errors. |
| TransactionsActive | count | Number of active transactions. |

## `clock.service`

| Metric name | Unit | Description |
| --- | --- | --- |
| ClockSkewExceedingMaxClockSkew | milliseconds | The observed clock skew that exceeded the maximum clock skew. |

## `dcr`

{% hint style="info" %}
These metrics become available when at least one [replication](../../gridgain9-management/data-center-replication/configuring-replication.md) exists.
{% endhint %}

| Metric name | Unit | Description |
| --- | --- | --- |
| EntriesObserved | count | Total number of entries received from the source cluster. |
| EntriesSent | count | Total number of entries sent to receiver clusters. |
| ReplicationLag | milliseconds | The estimated lag between an entry being sent by the source cluster and received on the target cluster, in milliseconds. |

## `expiration`

| Metric name | Unit | Description |
| --- | --- | --- |
| DetailedExpirationMetrics |  | Detailed expiration metrics. |
| TotalDeletedExpiredRowsCount | count | Total number of deleted expired rows. |

## `index.builder`

Index builder metrics.

| Metric name | Unit | Description |
| --- | --- | --- |
| IndexesReadingStorage | count | Number of indexes that are currently reading data from storage. |
| IndexesWaitingForReplica | count | Number of indexes that are currently waiting for a replica response. |
| IndexesWaitingForTransactions | count | Number of indexes that are currently waiting for transactions to complete. |
| TotalIndexesBuilding | count | Total number of indexes the node is currently building. |
| TransactionsWaitingFor | count | Number of transactions that indexes are currently waiting for. |

## `jvm`

The metrics for GridGain Java Virtual Machine resource use.

| Metric name | Unit | Description |
| --- | --- | --- |
| gc.CollectionTime | milliseconds | The approximate total time spent on garbage collection in milliseconds, summed across all collectors. |
| gc.CollectionTimePercent | percent | Percentage of time spent on garbage collection relative to JVM uptime. |
| memory.direct.buffers.Capacity | bytes | The estimated total capacity of all buffers in the direct pool. |
| memory.direct.buffers.Max | bytes | The maximum size of direct buffer allocations. |
| memory.direct.buffers.Used | bytes | The estimated amount of memory that the JVM uses for the direct buffer pool. |
| memory.heap.Committed | bytes | The committed amount of heap memory. |
| memory.heap.FreePercent | percent | Percentage of free heap memory. |
| memory.heap.Init | bytes | The initial amount of heap memory. |
| memory.heap.Max | bytes | The maximum amount of heap memory. |
| memory.heap.Used | bytes | The currently used amount of heap memory. |
| memory.non-heap.Committed | bytes | The committed amount of non-heap memory. |
| memory.non-heap.Init | bytes | The initial amount of non-heap memory. |
| memory.non-heap.Max | bytes | The maximum amount of non-heap memory. |
| memory.non-heap.Used | bytes | The used amount of non-heap memory. |
| UpTime | milliseconds | The uptime of the Java virtual machine in milliseconds. |

## `license`

| Metric name | Unit | Description |
| --- | --- | --- |
| license.DaysToLicenseExpiration |  | Number of days left until the license expires. |
| license.MaxHeapSize | bytes | The maximum heap size allowed. Represents the sum of configured maximum heap sizes on cluster nodes (0 is unlimited). |
| license.MaxNumberOfCores | count | The maximum number of cores allowed. Represents the sum of cores used for all cluster nodes (0 is unlimited). |
| license.MaxNumberOfHosts | count | The maximum number of hosts allowed. Represents the number of hosts where cluster nodes are located (0 is unlimited). |
| license.MaxNumberOfNodes | count | The maximum number of nodes allowed. Represents the total number of nodes in the cluster topology (0 is unlimited). |
| license.MaxOffheapSize | bytes | The maximum off-heap size allowed. Represents the sum of all storage profiles' sizes on cluster nodes (0 is unlimited). |
| license.MaxRamSize | bytes | The maximum RAM size allowed. Represents the sum of available RAM on all hosts (0 is unlimited). |

## `low.watermark`

The metrics in this section track the progress of the [low watermark](../../architecture/storage/low-watermark-and-gc.md). Use them to check whether the low watermark is still advancing, and to find what is holding it back when it is not.

| Metric name | Unit | Description |
| --- | --- | --- |
| Current | milliseconds | Current low watermark, as epoch milliseconds. `0` until the first low watermark is known after node start. |
| SinceLastUpdateMillis | milliseconds | Time elapsed since the low watermark last advanced successfully, in milliseconds. Reset on node startup. |
| BlockingLockCount | count | Number of locks holding the in-flight low watermark update back. `0` when nothing holds it. |
| BlockingLockLagMillis | milliseconds | How far behind the data availability value some lock holds the low watermark, in milliseconds. |

## `messaging`

| Metric name | Unit | Description |
| --- | --- | --- |
| invokeTimeouts | count | Total number of invocation timeouts. |
| messageHandlingFailures | count | Total number of message handling failures. |
| messageRecipientNotFound | count | Total number of message recipient resolution failures. |
| slowResponses | count | Total number of responses that took longer than 100ms to generate. |

## `metastorage`

| Metric name | Unit | Description |
| --- | --- | --- |
| AvailablePeers | count | Number of available members of the Meta Storage voting set, calculated based on the current logical topology. |
| MajorityAvailable |  | `1` if the Meta Storage majority is available, `0` otherwise. Indicates whether Meta Storage can execute commands. Updated every 5 seconds. |
| IdempotentCacheSize | count | The current size of the cache of idempotent commands' results. |
| SafeTimeLag | milliseconds | Number of milliseconds the local Meta Storage SafeTime lags behind the local logical clock. |

## `mvgc`

The metrics in this section track multi-versioned storage garbage collection, which removes stale row versions below the low watermark. Use them to check whether garbage collection is keeping up with the write rate.

| Metric name | Unit | Description |
| --- | --- | --- |
| ActiveWorkers | count | Number of active garbage collection worker threads. |
| QueueSize | count | Number of stale row versions awaiting garbage collection across all partitions on this node, measured at the last low watermark update. |
| VacuumedEntriesTotal | count | Total number of stale row versions removed by garbage collection on this node. |
| LastVacuumedEntries | count | Number of stale row versions removed by the last completed garbage collection run. |
| LastVacuumedLwm | milliseconds | Low watermark reached by the last completed garbage collection run, as epoch milliseconds. |
| LastRunDurationMillis | milliseconds | Duration of the last completed garbage collection run, in milliseconds. |
| LastRunTimestamp | milliseconds | Time when the last garbage collection run started, as epoch milliseconds. |

## `os`

The metrics in this section provide information about system-level metrics.

| Metric name | Unit | Description |
| --- | --- | --- |
| AvailableProcessors | count | Number of processors available to the Java virtual machine. |
| CpuLoad | ratio | The system-wide CPU load. The value is between 0.0 and 1.0, where 0.0 means no CPU load and 1.0 means 100% CPU load. If the CPU load information is not available, a negative value is returned.<br><br>**Warning:** When running in containerized environments, Java 17 or higher is required to access this metric. On Java 11, 0.0 is reported instead. |
| LoadAverage |  | The system load average for the last minute. The system load average is the sum of the number of runnable entities queued to the available processors and the number of runnable entities running on the available processors, averaged over a period of time. The way in which the load average is calculated depends on the operating system. If the load average is not available, a negative value is returned. |

## `partition.states.zone.{zone_id}.table.{table_id}`

Partition state metrics of a distribution zone. Each metric is the number of replicas of the zone's partitions that are hosted on this node and are in a given [local partition state](../../gridgain9-management/disaster-recovery/data-recovery.md#local-partition-states).

GridGain registers one instance of this metric source for each table, and all tables of a zone report the same values. A zone without tables has no such metric source.

| Metric name | Unit | Description |
| --- | --- | --- |
| BrokenPartitionCount | count | Number of replicas in the `BROKEN` state. |
| DetachedPartitionCount | count | Number of replicas in the `DETACHED` state: they hold data but are no longer members of the partition's Raft group. |
| HealthyPartitionCount | count | Number of replicas in the `HEALTHY` state. |
| InitializingPartitionCount | count | Number of replicas that are starting (the `INITIALIZING` state). |
| InstallingSnapshotPartitionCount | count | Number of replicas installing a Raft snapshot from the leader (the `INSTALLING_SNAPSHOT` state). |
| UnavailablePartitionCount | count | Number of replicas that are stopping or have stopped (the `UNAVAILABLE` state). |

## `placement-driver`

| Metric name | Unit | Description |
| --- | --- | --- |
| AcceptedLeases | count | Number of active leases. Equals the number of replication groups for which a primary replica has been elected. |
| LeaseNegotiations | count | Number of leases currently in negotiation. Represents the number of replication groups for which the primary replica has not yet been selected. |
| ReplicationGroups | count | Total number of replication groups. Each group first appears in `LeaseNegotiations`. After the primary is elected, its entry moves to `AcceptedLeases` and is removed from `LeaseNegotiations`. |

## `raft`

| Metric name | Unit | Description |
| --- | --- | --- |
| raft.fsmcaller.disruptor.Batch | count | The histogram of the batch size to handle in the state machine for partitions. |
| raft.fsmcaller.disruptor.Stripes |  | The histogram of distribution data by stripes in the state machine for partitions. |
| raft.groups.localLeadersCount | count | Number of raft groups where this node is the leader. |
| raft.log.storage.CmgLogStorageSize | bytes | Number of bytes occupied on disk by the CMG log. |
| raft.log.storage.MetastorageLogStorageSize | bytes | Number of bytes occupied on disk by the Meta Storage group log. |
| raft.log.storage.PartitionsLogStorageSize | bytes | Number of bytes occupied on disk by the logs of persistent zone partitions groups. |
| raft.log.storage.PartitionsLogStorageSpilloutSize | bytes | Number of bytes occupied on disk by the spillout of volatile zone partitions groups logs. |
| raft.log.storage.TotalLogStorageSize | bytes | Number of bytes occupied on disk by logs of all replication groups. |
| raft.logmanager.disruptor.Batch | count | The histogram of the batch size to handle in the log for partitions. |
| raft.logmanager.disruptor.Stripes |  | The histogram of distribution data by stripes in the log for partitions. |
| raft.nodeimpl.disruptor.Batch | count | The histogram of the batch size to handle node operations for partitions. |
| raft.nodeimpl.disruptor.Stripes |  | The histogram of distribution data by stripes for node operations for partitions. |
| raft.readonlyservice.disruptor.Batch | count | The histogram of the batch size to handle read-only operations for partitions. |
| raft.readonlyservice.disruptor.Stripes |  | The histogram of distribution data by stripes for read-only operations for partitions. |
| raft.SaveMetaDuration | milliseconds | The histogram of the time taken to persist Raft metadata, in milliseconds. |

## `raft.fsmcaller.{group_id}`

State machine metrics for a single Raft group. GridGain registers one instance of this metric source for every Raft group hosted on the node, where `{group_id}` is the identifier of the group.

| Metric name | Unit | Description |
| --- | --- | --- |
| ApplyTasksSize | count | The histogram of the number of tasks in an applied batch. |
| ApplyTasksTime | milliseconds | The histogram of the time taken to apply a batch of tasks, in milliseconds. |
| CommitTime | milliseconds | The histogram of the time taken to commit a task, in milliseconds. |
| ErrorDuration | milliseconds | The histogram of the time taken to process an error task, in milliseconds. |
| FlushDuration | milliseconds | The histogram of the time taken to process a flush task, in milliseconds. |
| IdleDuration | milliseconds | The histogram of the time taken to process an idle task, in milliseconds. |
| LeaderStartDuration | milliseconds | The histogram of the time taken to process a leader start task, in milliseconds. |
| LeaderStopDuration | milliseconds | The histogram of the time taken to process a leader stop task, in milliseconds. |
| ShutdownDuration | milliseconds | The histogram of the time taken to process a shutdown task, in milliseconds. |
| SnapshotLoadDuration | milliseconds | The histogram of the time taken to load a snapshot, in milliseconds. |
| SnapshotSaveDuration | milliseconds | The histogram of the time taken to save a snapshot, in milliseconds. |
| StartFollowingDuration | milliseconds | The histogram of the time taken to process a start following task, in milliseconds. |
| StopFollowingDuration | milliseconds | The histogram of the time taken to process a stop following task, in milliseconds. |

## `raft.logmanager.{group_id}`

Raft log metrics for a single Raft group. GridGain registers one instance of this metric source for every Raft group hosted on the node.

| Metric name | Unit | Description |
| --- | --- | --- |
| AppendLogsCount | count | Total number of entries appended to the log. |
| AppendLogsDuration | milliseconds | The histogram of the time taken to append entries to the log, in milliseconds. |
| AppendLogsSize | bytes | Total size of entries appended to the log. |
| LogBytesInMemory | bytes | Estimated memory size, in bytes, of log entries currently cached in memory. |
| LogEntriesInMemory | count | Number of log entries currently cached in memory. |
| TruncateLogPrefixDuration | milliseconds | The histogram of the time taken to truncate the log prefix, in milliseconds. |
| TruncateLogSuffixDuration | milliseconds | The histogram of the time taken to truncate the log suffix, in milliseconds. |

## `raft.node.{group_id}`

Raft node metrics for a single Raft group. GridGain registers one instance of this metric source for every Raft group hosted on the node.

| Metric name | Unit | Description |
| --- | --- | --- |
| AppendEntriesBatchSize | count | The histogram of the number of entries in a successfully handled append entries request. |
| GetLeaderDuration | milliseconds | The histogram of the time taken to handle a get leader request, in milliseconds. |
| HandleAppendEntriesDuration | milliseconds | The histogram of the time taken to handle an append entries request, in milliseconds. This path includes writing to disk. |
| HeartbeatRequestDuration | milliseconds | The histogram of the time taken to handle a received heartbeat request, in milliseconds. |
| InstallSnapshotDuration | milliseconds | The histogram of the time taken to handle an install snapshot request, in milliseconds. |
| LockBlockedCount | count | Number of times the node lock was contended. |
| LockBlockedDuration | milliseconds | The histogram of the time the node lock was blocked, in milliseconds. |
| OverloadCount | count | Number of times the node apply queue was overloaded. |
| PreVoteDuration | milliseconds | The histogram of the round-trip time of a pre-vote request, in milliseconds. Measured on the sender and includes network time. |
| ReadRequestBatchSize | count | The histogram of the number of entries in a read request. |
| ReadRequestDuration | milliseconds | The histogram of the time taken to handle a read request, in milliseconds. |
| RequestVoteDuration | milliseconds | The histogram of the round-trip time of a request vote request, in milliseconds. Measured on the sender and includes network time. |

## `raft.readonlyservice.{group_id}`

Read-only request metrics for a single Raft group. GridGain registers one instance of this metric source for every Raft group hosted on the node.

| Metric name | Unit | Description |
| --- | --- | --- |
| IndexReadDuration | milliseconds | The histogram of the time taken to complete a read index operation, in milliseconds. |
| OverloadTimes | count | Number of times the read-only service was overloaded. |

## `raft.segstore.{storage_name}`

Metrics of a [Raft log storage](../../architecture/raft-consensus.md#raft-log-storage). GridGain registers one instance of this metric source for each log storage of the node:

- `raft.segstore.table-data-log` for the log storage of persistent partitions.
- `raft.segstore.meta-storage-log` for the log storage of the metastorage group.
- `raft.segstore.cluster-management-group-log` for the log storage of the cluster management group.

All log storages provide the same set of metrics:

| Metric name | Unit | Description |
| --- | --- | --- |
| CheckpointDuration | milliseconds | The histogram of checkpoint durations, in milliseconds. |
| CheckpointFileFsyncCount | count | Total number of segment file syncs during checkpoints. |
| CheckpointFileFsyncDuration | microseconds | The histogram of segment file sync durations during checkpoints, in microseconds. |
| CheckpointFsyncDuration | milliseconds | The histogram of the sync phase durations of checkpoints, in milliseconds. |
| CheckpointIndexWriteDuration | milliseconds | The histogram of the index write phase durations of checkpoints, in milliseconds. |
| CheckpointInProgress |  | `1` while a checkpoint is running, `0` otherwise. |
| CheckpointQueueBlockedTime | milliseconds | Total time, in milliseconds, that writes waited because the checkpoint queue was full. |
| CheckpointQueueSize | count | Number of segment files waiting for a checkpoint. |
| CheckpointsCount | count | Total number of finished checkpoints. |
| ConfigIndexFilesCount | count | Number of configuration index files on disk. |
| ConfigIndexFilesSize | bytes | Number of bytes occupied on disk by configuration index files. |
| GcCompactionInProgress |  | `1` while the storage frees disk space, `0` otherwise. |
| GcCompactionTime | milliseconds | Total time, in milliseconds, spent freeing disk space. |
| GcCompactionsCount | count | Total number of times the storage started freeing disk space. |
| GcCopiedBytes | bytes | Total number of bytes written to disk while freeing disk space. |
| IndexFilesCount | count | Number of index files on disk. |
| IndexFilesSize | bytes | Number of bytes occupied on disk by index files. |
| LastCheckpointDuration | milliseconds | Duration of the last checkpoint, in milliseconds. |
| LastCheckpointFsyncDuration | milliseconds | Duration of the sync phase of the last checkpoint, in milliseconds. |
| LastCheckpointIndexWriteDuration | milliseconds | Duration of the index write phase of the last checkpoint, in milliseconds. |
| LogSyncFsyncCount | count | Total number of log syncs requested by storage engines. Updated only when the storage does not sync every write. |
| LogSyncFsyncDuration | microseconds | The histogram of the durations of log syncs requested by storage engines, in microseconds. Updated only when the storage does not sync every write. |
| MaxCheckpointQueueSize | count | Capacity of the checkpoint queue. |
| RolloversCount | count | Total number of times the storage started a new segment file. |
| RolloverTime | milliseconds | Total time, in milliseconds, spent starting new segment files. |
| SegmentFilesCount | count | Number of segment files on disk. |
| SegmentFilesSize | bytes | Number of bytes occupied on disk by segment files. |
| SoftLogSizeLimit | bytes | Compaction threshold of the storage, in bytes. |
| WriteBatchFsyncCount | count | Total number of synced write batches. Updated only when the storage syncs every write. |
| WriteBatchFsyncDuration | microseconds | The histogram of write batch sync durations, in microseconds. Updated only when the storage syncs every write. |
| WrittenBytes | bytes | Total number of bytes written to segment files. |

## `raft.snapshots`

Metrics related to Raft snapshots of partition replicas.

| Metric name | Unit | Description |
| --- | --- | --- |
| IncomingSnapshots | count | Number of incoming Raft snapshots in progress. |
| IncomingSnapshotsLoadingMeta | count | Number of incoming Raft snapshots loading metadata. |
| IncomingSnapshotsLoadingMvData | count | Number of incoming Raft snapshots loading multi-versioned data. |
| IncomingSnapshotsLoadingTxMeta | count | Number of incoming Raft snapshots loading transaction metadata. |
| IncomingSnapshotsPreparingIndexForBuild | count | Number of incoming Raft snapshots preparing indexes for build. |
| IncomingSnapshotsPreparingStorages | count | Number of incoming Raft snapshots preparing storages. |
| IncomingSnapshotsWaitingCatalog | count | Number of incoming Raft snapshots waiting for catalog. |
| OutgoingSnapshots | count | Number of outgoing Raft snapshots in progress. |

## `resource.vacuum`

| Metric name | Unit | Description |
| --- | --- | --- |
| MarkedForVacuumTransactionMetaCount | count | The count of transaction metas that have been marked for vacuum. |
| SkippedForFurtherProcessingUnfinishedTransactionCount | count | The current number of unfinished transactions that are skipped by the vacuumizer for further processing. |
| VacuumizedPersistentTransactionMetaCount | count | The count of persistent transaction metas that have been vacuumized. |
| VacuumizedVolatileTxnMetaCount | count | The count of volatile transaction metas that have been vacuumized. |

## `schema.sync`

| Metric name | Unit | Description |
| --- | --- | --- |
| Waits | milliseconds | Histogram of schema synchronization wait times in milliseconds. High values may indicate Meta Storage unavailability or slowness. Includes distribution buckets from 0-1ms to 5000ms+. |

## `sql.client`

SQL client metrics.

| Metric name | Unit | Description |
| --- | --- | --- |
| OpenCursors | count | Number of currently open cursors. |

## `sql.memory`

| Metric name | Unit | Description |
| --- | --- | --- |
| Limit | bytes | The SQL memory limit (bytes). |
| MaxReserved | bytes | The maximum memory usage by SQL so far (bytes). |
| Reserved | bytes | The current memory usage by SQL (bytes). |
| StatementLimit | bytes | The memory limit per SQL statement (bytes). |

## `sql.offloading`

| Metric name | Unit | Description |
| --- | --- | --- |
| DataLimit | bytes | The SQL offloading data limit in bytes. |
| DiskUsage | bytes | The amount of space currently used by the offloading in bytes. |
| MaxDiskUsage | bytes | The maximum amount of space used by the offloading in bytes. |
| OffloadedActiveQueries | count | Number of active queries that have been spilled to disk. |
| OpenedFilesCount | count | Number of open files used for offloading. |
| TotalBytesRead | bytes | Total number of bytes read from disk by the offloading. |
| TotalBytesWritten | bytes | Total number of bytes written to disk by the offloading. |
| TotalOffloadedQueries | count | Total number of queries that have been spilled to disk. |
| TotalReadOperationsCount | count | Total number of read operations performed by the offloading. |
| TotalWriteOperationsCount | count | Total number of write operations performed by the offloading. |

## `sql.plan.cache`

Metrics for SQL cache planning.

| Metric name | Unit | Description |
| --- | --- | --- |
| Hits | count | Total number of cache plan hits. |
| Misses | count | Total number of cache plan misses. |

## `sql.queries`

| Metric name | Unit | Description |
| --- | --- | --- |
| Canceled | count | Total number of canceled queries. |
| ExceededMemoryQuota | count | Total number of queries that failed due to exceeding the memory quota. |
| Failed | count | Total number of failed queries. This metric includes all unsuccessful queries, regardless of reason. |
| Succeeded | count | Total number of successful queries. |
| TimedOut | count | Total number of queries that failed due to a time-out. |

## `storage.aipersist`

| Metric name | Unit | Description |
| --- | --- | --- |
| StorageSize | bytes | Size of the entire storage in bytes. |

## `storage.aipersist.checkpoint`

| Metric name | Unit | Description |
| --- | --- | --- |
| LastCheckpointBeforeLockDuration | milliseconds | The duration of actions before hold lock by the last checkpoint in milliseconds. |
| LastCheckpointDuration | milliseconds | The duration of the last checkpoint in milliseconds. |
| LastCheckpointFsyncDuration | milliseconds | The duration of the sync phase of the last checkpoint in milliseconds. |
| LastCheckpointLockHoldDuration | milliseconds | The duration of the last checkpoint lock hold in milliseconds. |
| LastCheckpointLockWaitDuration | milliseconds | The duration of the last checkpoint lock wait in milliseconds. |
| LastCheckpointPagesWriteDuration | milliseconds | The duration of the last checkpoint pages write in milliseconds. |
| LastCheckpointReplicatorLogSyncDuration | milliseconds | The duration of the replicator log sync phase of the last checkpoint in milliseconds. |
| LastCheckpointSplitAndSortPagesDuration | milliseconds | The duration of the split and sort dirty pages phase of the last checkpoint in milliseconds. |
| LastCheckpointTotalPagesNumber | count | Total number of pages written during the last checkpoint. |
| LastCheckpointWaitPageReplacementDuration | milliseconds | The duration of the wait page replacement phase of the last checkpoint in milliseconds. |
| ReadLockAcquisitionTime | nanoseconds | Time from requesting checkpoint read lock until acquisition in nanoseconds. |
| ReadLockHoldTime | nanoseconds | Duration between checkpoint read lock acquisition and release in nanoseconds. |
| ReadLockWaitingThreads | count | Current number of threads waiting for checkpoint read lock. |

## `storage.aipersist.consistency`

| Metric name | Unit | Description |
| --- | --- | --- |
| RunConsistentlyActiveCount | count | Current number of active runConsistently calls. |
| RunConsistentlyDuration | nanoseconds | Time spent in runConsistently closures in nanoseconds. |
| RunConsistentlyStarted | count | Total number of runConsistently invocations started. |

## `storage.aipersist.io`

| Metric name | Unit | Description |
| --- | --- | --- |
| ReadsTime | microseconds | Time spent in disk read operation in microseconds. |
| TotalBytesRead | bytes | Cumulative bytes read from disk since startup. |
| TotalBytesWritten | bytes | Cumulative bytes written to disk since startup. |
| WritesTime | microseconds | Time spent in disk write operation in microseconds. |

## `storage.aipersist.tables.{table_name}`

| Metric name | Unit | Description |
| --- | --- | --- |
| DeltaFilesSize | bytes | Total bytes occupied on disk by this node's delta files of a given table. |
| MainFileSize | bytes | Total bytes occupied on disk by this node's main partition files of a given table. |
| PagesFillFactor | ratio | Average fill factor of pages allocated by the `aipersist` storage engine for a given table, expressed as a fraction between 0.0 and 1.0. Calculated as the ratio of `TotalDataSize` to `TotalUsedSize`. |
| TotalAllocatedSize | bytes | Total size of all pages allocated by the `aipersist` storage engine for a given table, in bytes. |
| TotalDataSize | bytes | Total space occupied by data contained in pages allocated by the `aipersist` storage engine for a given table, in bytes. |
| TotalEmptySize | bytes | Total size of completely empty pages allocated by the `aipersist` storage engine for a given table, in bytes. |
| TotalUsedSize | bytes | Total size of non-empty pages allocated by the `aipersist` storage engine for a given table, in bytes. |

## `storage.aipersist.profiles.{profile}`

Each [storage profile](../../architecture/storage/README.md) with `aipersist` storage engine has an individual metrics exporter.

The metric source name depends on the GridGain version:

{% tabs %}
{% tab title="GridGain 9.2" %}

The metric source name is `storage.aipersist.profiles.{profile}`.

{% endtab %}

{% tab title="GridGain 9.1" %}

The metric source name is `storage.aipersist.{profile}`.

{% endtab %}
{% endtabs %}

| Metric name | Unit | Description |
| --- | --- | --- |
| CpEvictedPages | count | Number of evicted pages in the current checkpoint. |
| CpSyncedPages | count | Number of fsynced pages in the current checkpoint. |
| CpTotalPages | count | Number of pages in the current checkpoint. |
| CpWriteSpeed | count_per_second | The checkpoint write speed, in pages per second. The value is averaged over the last 3 checkpoints plus the current one. |
| CpWrittenPages | count | Number of written pages in the current checkpoint. |
| CurrDirtyRatio | ratio | The current ratio of dirty pages (dirty vs total), expressed as a fraction. The fraction is computed for each segment in the current region, and the highest value becomes "current." |
| DirtyPages | count | The current number of dirty pages in memory. |
| LastEstimatedSpeedForMarkAll | count_per_second | The last estimated speed of marking all clean pages dirty to the end of a checkpoint, in pages per second. |
| LoadedPages | count | The current number of pages loaded in memory. |
| MarkDirtySpeed | count_per_second | The speed of marking pages dirty, in pages per second. The value is averaged over the last 3 fragments, 0.25 sec each, plus the current fragment, 0–0.25 sec (0.75–1.0 sec total). |
| MaxSize | bytes | The maximum in-memory region size in bytes. |
| PageCacheHits | count | Number of times a page was found in the page cache. |
| PageCacheMisses | count | Number of times a page was not found in the page cache and had to be loaded from disk. |
| PageReplacements | count | Number of times a page was replaced (evicted) from the page cache. |
| PagesFillFactor | ratio | Average fill factor of pages allocated by the `aipersist` storage engine, expressed as a fraction between 0.0 and 1.0. Calculated as the ratio of `TotalDataSize` to `TotalUsedSize`. |
| PagesRead | count | Number of pages read from disk since the last restart. |
| PagesWritten | count | Number of pages written to disk since the last restart. |
| SpeedBasedThrottlingPercentage | ratio | The fraction of throttling time within average marking time (e.g., "quarter" = 0.25). |
| TargetDirtyRatio | ratio | The ratio of dirty pages (dirty vs total), expressed as a fraction. Throttling starts when this ratio is reached. |
| ThrottleParkTime | nanoseconds | The park (sleep) time for the write operation, in nanoseconds. The value is averaged over the last 3 fragments, 0.25 sec each, plus the current fragment, 0–0.25 sec (0.75–1.0 sec total). It defines park periods for either the checkpoint buffer protection or the clean page pool protection. |
| TotalAllocatedSize | bytes | Total size of all pages allocated by the `aipersist` storage engine, in bytes. |
| TotalDataSize | bytes | Total space occupied by data contained in pages allocated by the `aipersist` storage engine, in bytes. |
| TotalEmptySize | bytes | Total size of completely empty pages allocated by the `aipersist` storage engine, in bytes. |
| TotalUsedSize | bytes | Total size of non-empty pages allocated by the `aipersist` storage engine, in bytes. |

## `storage.partition.table.{table_id}.partition.{partition_id}`

{% hint style="info" %}
Per-partition storage metrics. Disabled by default.
{% endhint %}

| Metric name | Unit | Description |
| --- | --- | --- |
| DeltaFilesSize | bytes | Bytes occupied on disk by the delta files of the partition. |
| MainFileSize | bytes | Bytes occupied on disk by the main partition file. |

## `tables.{table_name}`

Table metrics.

| Metric name | Unit | Description |
| --- | --- | --- |
| RoReads | count | Total number of reads performed within read-only transactions. |
| RwReads | count | Total number of reads performed within read-write transactions. |
| Writes | count | Total number of write operations for this table. |

## `thread.pools.{thread-pool-executor-name}`

| Metric name | Unit | Description |
| --- | --- | --- |
| ActiveCount | count | The approximate number of threads that are actively executing tasks. For striped thread pools, the top-level value is the sum across all stripes. |
| ConcurrencyLevel | count | Concurrency level of the striped thread pool executor. |
| CompletedTaskCount | count | The approximate total number of tasks that have completed execution. |
| CorePoolSize | count | The core number of threads. |
| IdleCount | count | The approximate number of threads that are idle (`MaximumPoolSize` minus `ActiveCount`). For striped thread pools, the top-level value is the sum across all stripes. |
| KeepAliveTime | milliseconds | The thread keep-alive time, which is the amount of time threads in excess of the core pool size may remain idle before being terminated. |
| LargestPoolSize | count | The largest number of threads that have ever simultaneously been in the pool. |
| MaximumPoolSize | count | The maximum allowed number of threads. |
| PoolSize | count | The current number of threads in the pool. |
| QueueSize | count | The current size of the execution queue. For striped thread pools, the top-level value is the sum across all stripes. |
| TaskCount | count | The approximate total number of tasks that have been scheduled for execution. |

{% hint style="info" %}
For striped thread pools, only a subset of these metrics is exposed at the top level; the rest are available per stripe under the prefix `stripe.<index>.` (for example, `stripe.0.CompletedTaskCount`).
{% endhint %}

| Metric | Top-level (aggregated across stripes) | Per-stripe (`stripe.<index>.<metric>`) |
| --- | --- | --- |
| `ConcurrencyLevel` | Yes | No |
| `ActiveCount` | Yes (sum) | Yes |
| `IdleCount` | Yes (sum) | No |
| `QueueSize` | Yes (sum) | Yes |
| `CompletedTaskCount` | No | Yes |
| `CorePoolSize` | No | Yes |
| `KeepAliveTime` | No | Yes |
| `LargestPoolSize` | No | Yes |
| `MaximumPoolSize` | No | Yes |
| `PoolSize` | No | Yes |
| `TaskCount` | No | Yes |

## `topology.cluster`

Metrics for the cluster topology.

| Metric name | Unit | Description |
| --- | --- | --- |
| ClusterId |  | The unique identifier of the cluster. |
| ClusterName |  | The unique name of the cluster. |
| TotalNodes | count | Total number of nodes in the logical topology. |

## `topology.local`

Metrics with node information.

| Metric name | Unit | Description |
| --- | --- | --- |
| NetworkAddress |  | Network address of the local node. |
| NetworkPort |  | Network port of the local node. |
| NodeId |  | The unique identifier of the node. |
| NodeName |  | The unique name of the node. |
| NodeVersion |  | The GridGain version on the node. |

## `transactions`

Transaction metrics.

| Metric name | Unit | Description |
| --- | --- | --- |
| PendingWriteIntents | count | Total number of unresolved write intents across all local partitions on this node. |
| RoCommits | count | Total number of read-only transaction commits. |
| RoDuration | milliseconds | The histogram representation of read-only transaction latency. |
| RoRollbacks | count | Total number of read-only transaction rollbacks. |
| RwCommits | count | Total number of read-write transaction commits. |
| RwDuration | milliseconds | The histogram representation of read-write transaction latency. |
| RwRollbacks | count | Total number of read-write transaction rollbacks. |
| TotalCommits | count | Total number of transaction commits. |
| TotalRollbacks | count | Total number of transaction rollbacks. |

## `upgrade.rolling`

| Metric name | Unit | Description |
| --- | --- | --- |
| InitialVersion |  | Initial cluster version. |
| State |  | State of the rolling upgrade. Indicates whether a rolling upgrade is in progress or not. |
| TargetVersion |  | Target cluster version. May be `null` or empty if no upgrade is in progress. |
| UpgradedNodes |  | Set of node IDs that have been upgraded. |
| NotUpgradedNodes |  | Set of node IDs that have not been upgraded yet. |

## `zones.{zone_name}`

| Metric name | Unit | Description |
| --- | --- | --- |
| LocalUnrebalancedPartitionsCount | count | Number of partitions that should be moved to this node. |
| TotalUnrebalancedPartitionsCount | count | Total number of partitions that should be moved to a new owner. |

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
