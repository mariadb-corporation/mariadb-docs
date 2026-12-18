---
description: >-
  Common tips and techniques for debugging and troubleshooting GridGain and Ignite
  deployments, including persistence, thin clients, GC issues, and node recovery.
---

# Troubleshooting and Debugging

This article covers some common tips and tricks for debugging and troubleshooting GridGain and Ignite deployments.

## Debugging Tools: Consistency Check Command

The `./control.sh|bat` utility includes a set of [consistency check commands](../reference/cli-tool/README.md#consistency-checks) that help with verifying internal data consistency invariants.

## Persistence Files Disappear on Restart

On some systems, the default location for Ignite persistence files might be under a `temp` folder. This can lead to situations when persistence files are removed by an operating system whenever a node process is restarted. To avoid this:

- Ensure that `WARN` logging level is enabled for GridGain. You will see a warning if the persistence files are written to the temporary directory.
- Change the location of all persistence files using the `DataStorageConfiguration` APIs, such as `setStoragePath(...)`, `setWalPath(...)`, and `setWalArchivePath(...)`

## Too Many Thin Clients Connect to Cluster

In some environments, the cluster may encounter a memory issue with an especially large number of clients. For example, if GridGain accepts a lot of client connections and then has to run a memory-intensive operation, the node may run out of memory. To avoid this:

- Track the `client.connector.ActiveSessionsCount` [metric](../reference/monitoring/generic-metrics.md#ignite-thin-client-connector) to make sure you are not getting more connections than necessary.
- Use [Java Metrics](../reference/monitoring/jmx-metrics.md) to keep track of memory usage on the node.
- Increase the amount of direct memory by setting the `MaxDirectMemorySize` JVM parameter. Specific memory requirement heavily depends on the amount of clients and the load performed by them.

If the metrics show that you are running low on memory, use the `thinClientProperty.maxConnectionsPerNode` cluster property (or the `maxConnectionsPerNode` attribute of the `ClientProcessorMXBean`) to limit the number of thin client, JDBC, and ODBC connections per node.

## Cluster Does Not Start After Field Type Changes

When developing your application, you may need to change the type of a custom
object’s field. For instance, let’s say you have object `A` with field `A.range` of
 `int` type and then you decide to change the type of `A.range` to `long` right in
 the source code. When you do this, the cluster or the application will fail to
 restart because GridGain doesn't support field/column type changes.

You can use the _experimental_ `meta` command to remove metadata that normally stores type affinity from the cluster. If you are not sure what to remove specifically, use the `list` subcommand to list all metadata types. You can specify the type to remove by ID or by name, and also specify the output folder to store a backup in. After you do so, GridGain will treat the column as a new type and continue to operate normally.

{% tabs %}
{% tab title="Unix" %}
```bash
control.sh --meta remove [--typeId <typeId>] [--typeName <typeName>] [--out <fileName>]
```
{% endtab %}

{% tab title="Windows" %}
```bash
control.bat --meta remove [--typeId <typeId>] [--typeName <typeName>] [--out <fileName>]
```
{% endtab %}
{% endtabs %}

The `meta` command is not intended for normal cluster operation and the user is responsible for fulfilling conditions for proper execution:

- Data of the removed type must not be stored in caches;
- No other operations should be performed with the type. For example, you should not delete metadata while creating a new object.

You can also, _in development_, go into the
file system and remove the `db` folder of the GridGain work directory. It holds the data, the WAL, and the type metadata (`db/marshaller` and `db/binary_meta`). If you set `storagePath`, `walPath`, or `walArchivePath`, also remove the folders they point to. This achieves a similar result to performing a `meta` command, but is less targeted.

_In production_, we still recommend adding a
new field with a different name to your object model and removing the old one. This operation is fully
supported. At the same time, the `ALTER TABLE` command can be used to add new
columns or remove existing ones at run time.

## Field Type Conflict Between Field Names That Differ in Case

Every binary field has a field ID that is calculated from the field name. The default ID mapper ignores case, so the `data` and `DATA` field names have the same field ID. Starting with GridGain 8.9.40 and 8.10.0, binary metadata is merged by field ID. The cluster rejects a field whose name differs from an existing field name only in case, if it has a different type. You may see one of the following errors:

- `BinaryObjectException: Wrong value has been set [typeName=..., fieldId=..., existingFieldName=data, fieldName=DATA, fieldType=String, assignedValueType=Timestamp]` when a binary object is built.
- `BinaryObjectException: Type '...' with typeId ... has a different/incorrect type for field 'DATA', which has the same field ID (...) as field 'data'. Expected 'String' but 'Timestamp' was provided.` when the metadata is updated, for example by an SQL `INSERT` or `UPDATE`.
- `IgniteSQLException: Cannot add column 'EXTRA' of type 'Timestamp': binary type '...' already has field 'extra' of type 'String' with the same field ID.` when an `ALTER TABLE ... ADD COLUMN` statement runs.

The error message names both fields and their types. To fix the issue, change the data model:

- Use one spelling of the field name everywhere: in the POJO, the binary object builder, `QueryEntity`, and SQL.
- Give the new field a name that differs by more than case, or the same type as the existing field.

The type of an existing field cannot be changed. If you must reuse the field name with another type, back up the binary metadata folder of every node (`<work dir>/db/binary_meta/<node folder>` by default). Then delete the data that uses the old field type and remove the type metadata with the `--meta remove` command [described above](#cluster-does-not-start-after-field-type-changes). Use the `typeId` from the error message.

{% hint style="warning" %}
Removing metadata cannot be undone. If you remove the wrong type, the stored data cannot be read until you restore the metadata folders from the backup.
{% endhint %}

As a temporary workaround, you can set the `IGNITE_BINARY_METADATA_MERGE_BY_FIELD_ID_FEATURE` system property to `false` on one of the cluster nodes (this requires a node restart).  While any node has this property set to `false`, the whole cluster merges by field name, as in earlier versions. The same applies while the cluster has a node of an earlier version, for example during a rolling upgrade from GridGain 8.9.39 to 8.9.40.

## Saving WAL Data to Disk on Corruption

The normal way to deal with data corruption is to use [maintenance mode](../gridgain8-management/cluster-maintenance/maintenance-mode.md) to resolve the corruption issue and return to normal operation. Sometimes it may lead to data  being lost, for example when the index file is restored to a state not accounting for WAL. You can enable the  `IGNITE_DUMP_PERSISTENCE_FILES_ON_DATA_CORRUPTION` system property to save all stored data to the `db/dump/<consistentId>` folder in the node work directory when corruption is detected.

{% hint style="warning" %}
This property will create a copy of all wal files written since the last [checkpoint](../architecture/storage/native-persistence.md#checkpointing) plus related partition files. Make sure you have sufficient space on the drive to create a data dump before enabling the property.
{% endhint %}

## Cleaning Up the Persistence of a Node

If the persistent data of a node is corrupted or cannot be used, you can remove it and let the node load the data again from the other nodes of the cluster.

If the node is in maintenance mode because of corrupted data files, use the `--persistence clean corrupted` command first. It removes only the files that might be corrupted. See [Maintenance Mode](../gridgain8-management/maintenance-mode.md#possible-data-corruption).

### What Is in the Persistence Folders

By default, all persistence folders are in the `db` folder of the node work directory. The `{nodeFolder}` part is the consistent ID of the node with every character other than letters and digits replaced by `_`, or `node{NN}-{UUID}` if the consistent ID is generated. See [Configuring Persistent Storage Directory](../architecture/storage/native-persistence.md#configuring-persistent-storage-directory).

If you set `storagePath`, `walPath`, or `walArchivePath`, the property sets the parent folder, and the folder of the node is inside it: `{storagePath}/{nodeFolder}`, `{walPath}/{nodeFolder}`, and `{walArchivePath}/{nodeFolder}`. The parent folder holds the folders of all nodes that use it.

| Default location | Contents | Remove to clean up the node |
|---|---|---|
| `db/{nodeFolder}` (or `{storagePath}/{nodeFolder}`) | Cache data and indexes: a `cache-{cacheName}` or `cacheGroup-{groupName}` folder for each cache or cache group, with `part-{N}.bin` and `index.bin` files and the cache configuration (`cache_data.dat`). Also the local metastorage (`metastorage`), checkpoint markers (`cp`), and the lock file of the running node. | Yes |
| `db/wal/{nodeFolder}` (or `{walPath}/{nodeFolder}`) | Write-ahead log segments. | Yes |
| `db/wal/archive/{nodeFolder}` (or `{walArchivePath}/{nodeFolder}`) | WAL archive. | Yes |
| `db/binary_meta/{nodeFolder}` | Binary type metadata of the node. When the node joins, the cluster checks its metadata against the cluster metadata and rejects the node if they conflict, so remove it together with the data. | Yes |
| `db/marshaller` | Mappings of class names to type IDs, shared by all nodes that use this work directory. | No |
| `snapshot` (in the work directory) | GridGain snapshots, if you did not set `snapshotsPath`. Snapshots taken before the cleanup keep the data of that time. | No |

The data of data center replication is not in these folders, and this procedure does not cover it.

### Removing the Data of a Node

Before you start, check that:

- Every cache on the node has at least one backup copy (`backups` is 1 or more). Data that has no copy on another node is lost when you remove it.
- All other baseline nodes are running and the cluster is active.
- The node is still in the baseline topology. Check it with the [`--baseline`](../reference/cli-tool/README.md#baseline) command. If [baseline autoadjustment for scale-down](../architecture/baseline-topology.md#separate-autoadjustment-for-scale-up-and-scale-down) is enabled, it can remove the node from the baseline while the node is stopped. The node then joins without data. Disable it while you clean up the node, or add the node back to the baseline afterwards.
- You clean up only one node at a time. If you clean up more nodes than the number of backups before the rebalancing finishes, data can be lost.

To remove the data of a node:

1. Stop the node.
2. Optionally, copy the folders that you remove to a location outside the work directory, so that you can investigate the problem later.
3. Remove the folders of the node: `db/{nodeFolder}`, `db/wal/{nodeFolder}`, `db/wal/archive/{nodeFolder}`, and `db/binary_meta/{nodeFolder}`. If you set `storagePath`, `walPath`, or `walArchivePath`, remove `{storagePath}/{nodeFolder}`, `{walPath}/{nodeFolder}`, and `{walArchivePath}/{nodeFolder}` instead of the default ones. Do not remove the parent folders, and do not remove the folders of other nodes.
4. Start the node with the same consistent ID. The node joins the baseline topology again and loads its partitions from the other nodes.
5. Wait until the rebalancing finishes before you clean up another node. See [Monitoring Rebalance Progress](monitoring-rebalance.md).
6. If any partitions were lost before or during the cleanup, reset them with `control.sh --cache reset_lost_partitions`. See [Handling Partition Loss](../architecture/rebalancing/partition-loss-policy.md#handling-partition-loss).

If the node does not have a consistent ID in its configuration, it gets a new consistent ID after the cleanup and joins as a new node. To avoid this, see [Restoring Node with Generated Consistent ID](#restoring-node-with-generated-consistent-id). If several nodes without a consistent ID share the work directory, the cleaned node takes the first free `node{NN}-{UUID}` folder it finds, which can be the folder of another node that is stopped. Start the cleaned node only when the other nodes are running, or set a consistent ID.

## Debugging GC Issues

The section contains information that may be helpful when you need to debug and
troubleshoot issues related to Java heap usage or GC pauses.

### Heap Dumps

You can configure JVM to dump the heap automatically when the `OutOfMemoryException` exception occurs.
This helps if the root cause of this exception is not clear as the dump provides a deeper look at the heap state at the moment of failure:

{% code title="Shell" %}
```bash
-XX:+HeapDumpOnOutOfMemoryError
-XX:HeapDumpPath=/path/to/heapdump
-XX:+ExitOnOutOfMemoryError
```
{% endcode %}

### Detailed GC Logs

In order to capture detailed information about GC related activities, make sure you have the settings below configured
in the JVM settings of your cluster nodes:

{% code title="Shell" %}
```bash
-XX:+ScavengeBeforeFullGC
-XX:+PrintFlagsFinal
-XX:+UnlockDiagnosticVMOptions
-Xlog:gc*,safepoint:/path/to/gc/logs/gc.log:time,uptime,level,tags:filecount=10,filesize=10M
-Xlog:gc+ergo*=trace
```
{% endcode %}

Replace `/path/to/gc/logs/` with an actual path on your file system.

For the G1 collector, the `-Xlog:gc+ergo*=trace` option provides many additional details that are purposefully not included in the basic GC log settings. Newer JDKs, such as Java 21, reject `-XX:+PrintAdaptiveSizePolicy`, and the JVM does not start.

### Performance Analysis with Flight Recorder

In cases when you need to debug performance or memory issues you can use Java Flight Recorder to continuously
collect low level runtime statistics, enabling after-the-fact incident analysis. To enable Java Flight Recorder use the
following settings:

{% code title="Shell" %}
```bash
-XX:+UnlockDiagnosticVMOptions
-XX:+DebugNonSafepoints
```
{% endcode %}

To start recording the state on a particular GridGain node use the following command:

{% code title="Shell" %}
```bash
jcmd <PID> JFR.start name=<recording_name> duration=60s filename=/var/recording/recording.jfr settings=profile
```
{% endcode %}

For Flight Recorder related details refer to Oracle's official documentation.

### JVM Pauses

Occasionally you may see an warning message about the JVM being paused for too long. It can happen during bulk loading, for example.

Adjusting the `IGNITE_JVM_PAUSE_DETECTOR_THRESHOLD` timeout setting may give the process time to finish without generating the warning. You can set the threshold via an environment variable, or pass it as a JVM argument (`-DIGNITE_JVM_PAUSE_DETECTOR_THRESHOLD=5000`) or as a parameter to ignite.sh (`-J-DIGNITE_JVM_PAUSE_DETECTOR_THRESHOLD=5000`).

The value is in milliseconds.

### Client Node Fails to Start Before Server Node

When running environments where clusters need to be brought up often, the expected behavior is to start the server node first and then have client nodes connect to it. If done in reverse, it may cause issues as the server is still starting when the client tries to get data from it. You can manually provide a readiness check by creating an AtomicLong data structure on server node after it starts, and checking for it from the client nodes:

Here is an example of server-side code:

```java
...
//loading is complete, create atomic sequence and set its value to 1
ignite.atomicLong("myAtomic", 1, true);
...
```

And the code below allows delays the client initialization until the value is retrieved:

```java
while (true) {
// try get "myAtomic" and check its value
IgniteAtomicLong atomicLong = ignite.atomicLong("myAtomic", 0, false);
if (atomicLong != null && atomicLong.get() == 1) {

        // initialization is complete
        break;
    }

    // not ready
    Thread.sleep(1000);
}
```

### Uneven Data Distribution

The default GridGain [affinity function](../architecture/data-distribution/data-partitioning.md#affinity-function) does not guarantee even data distribution. As a result, sometimes large clusters may encounter uneven data distribution across the nodes. For example, when a node leaves a 20-node cluster, some nodes may receive 10% of total cluster data, while others will not receive any additional data. This may cause performance issues with nodes that suddenly handle more data than expected.

In most cases, this can be remedied by increasing the number of partitions in your cluster. GridGain aims to reduce overhead caused by rebalancing data, so having smaller partitions means that data can be spread more evenly even in these scenarios.

If you are already in a situation of unfavorable data distribution, you can also force GridGain to redistribute data off the node by changing its consistent ID. This will trigger the rebalance process, usually resulting in a more fair distribution.

{% hint style="info" %}
While it is possible to manually modify affinity function to provide more fair results, it is generally not recommended. Minor errors in custom affinity code may cause major issues with cluster stability.
{% endhint %}

## Error When Executing COPY FROM Command

The `COPY FROM` command uses Apache Parquet, which in turn uses Snappy for data compression. Snappy depends on native libraries that are typically extracted and executed from the `/tmp` directory. If the `/tmp` directory is mounted with the `noexec` option, the `COPY FROM` command will fail. Here is how the error may look like:

{% tabs %}
{% tab title="Client" %}
```
Error: /tmp/snappy-1.1.10-b9ba72cc-cb56-4726-b38f-47bc7a207cd1-libsnappyjava.so: /tmp/snappy-1.1.10-b9ba72cc-cb56-4726-b38f-47bc7a207cd1-libsnappyjava.so: failed to map segment from shared object (state=50000,code=1)
```
{% endtab %}

{% tab title="Server" %}
```
java.lang.UnsatisfiedLinkError: /tmp/snappy-1.1.10-b9ba72cc-cb56-4726-b38f-47bc7a207cd1-libsnappyjava.so: /tmp/snappy-1.1.10-b9ba72cc-cb56-4726-b38f-47bc7a207cd1-libsnappyjava.so: failed to map segment from shared object
	at java.base/jdk.internal.loader.NativeLibraries.load(Native Method)
	at java.base/jdk.internal.loader.NativeLibraries$NativeLibraryImpl.open(NativeLibraries.java:388)
	at java.base/jdk.internal.loader.NativeLibraries.loadLibrary(NativeLibraries.java:232)
	at java.base/jdk.internal.loader.NativeLibraries.loadLibrary(NativeLibraries.java:174)
	at java.base/java.lang.ClassLoader.loadLibrary(ClassLoader.java:2394)
```
{% endtab %}
{% endtabs %}

To resolve this issue, first verify the mount options for your `/tmp` directory. Then:

- If possible, remount `/tmp` without the `noexec` option.
- Alternatively, redirect native library extraction by setting the `org.xerial.snappy.tempdir` system property. For example: `-Dorg.xerial.snappy.tempdir=/mystorage/tmp`.

## Restoring Node with Generated Consistent ID

When a node goes down without a manually specified consistent ID and the node needs a restart with cleaned-up persistence folders, you cannot reintroduce it to the cluster without additional actions - the node will be introduced as a new node and require all operations for introducing a new node to the cluster.

{% hint style="info" %}
To avoid this issue, always specify the consistent ID for your nodes.
{% endhint %}

As a workaround, you can reintroduce the new node with the consistent ID of the original node by specifying it manually in the node configuration. You must provide the consistent ID as a `UUID` object, not as a string value. Copy-pasting the UUID as a `consistentId` will not work.

The example below shows the correct way to configure a consistent ID for reintroduction:

```xml
<bean class="org.apache.ignite.configuration.IgniteConfiguration">
    <property name="consistentId">
        <bean class="java.util.UUID" factory-method="fromString">
            <!-- Replace with your node's autogenerated consistent ID -->
            <constructor-arg value="6eaafa05-1419-4462-8ed8-dfc85c790d9e"/>
        </bean>
    </property>
</bean>
```

## See Also

- [How to Debug a Hot Partition](../gridgain8-get-started/how-to-guides/debug-hot-partition.md)

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
