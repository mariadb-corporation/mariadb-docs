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

You can use the `meta` command to remove the binary metadata of the type from the cluster. If you are not sure which type to remove, use the `list` subcommand to list all types. Specify the type by ID or by name, and use `--out` to set the file that stores the removed metadata. Before you write objects of the type again, restart the server and client nodes that used its Java class. A running node does not register the type again, and the rows it writes cannot be read.

{% hint style="warning" %}
Removing the metadata of a type makes its stored rows unreadable. This affects every cache that uses the type, including caches whose type names differ only in case. If you removed the wrong type, see [Restore Removed Binary Metadata](#restore-removed-binary-metadata).

Operations that read these rows fail with one of the following errors, depending on the GridGain version:

- If the type has no metadata:
  - `BinaryObjectException: Cannot read an object: the binary metadata of its type is missing. Restore it with 'control.sh --meta update --in <file saved by --meta remove>' [typeId=..., schemaId=...]`
  - `BinaryObjectException: Cannot find metadata for object with compact footer: [typeId=..., schemaId=...]`
- If the type was used after the removal, and its new metadata does not have the schema of the row:
  - `BinaryObjectException: Cannot read an object of type '...': the type's binary metadata has no schema for it. Restore it with 'control.sh --meta update --in <file saved by --meta remove>' [typeId=..., missingSchemaId=..., existingSchemaIds=[...]]`
  - `BinaryObjectException: Cannot find schema for object with compact footer [typeName=..., typeId=..., missingSchemaId=..., existingSchemaIds=[...]]`
{% endhint %}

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

- Data of the removed type must not be stored in any cache;
- No other operations should be performed with the type. For example, you should not delete metadata while creating a new object.

You can also, _in development_, go into the
file system and remove the following directories: `marshaller/`, `db/`, and `wal/`
located in the GridGain working directory (`db` and `wal` might be located in other
places if you have redefined their location). This achieves a similar result to performing a `meta` command, but is less targeted.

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

The type of an existing field cannot be changed. If you must reuse the field name with another type, delete all data of the type from every cache that uses it. Then remove the type metadata with the `--meta remove` command [described above](#cluster-does-not-start-after-field-type-changes). Use the `typeId` from the error message.

{% hint style="warning" %}
If you remove the wrong type, its stored data cannot be read until you [restore the removed metadata](#restore-removed-binary-metadata). Keep the file that the `--meta remove` command saves.
{% endhint %}

As a temporary workaround, you can set the `IGNITE_BINARY_METADATA_MERGE_BY_FIELD_ID_FEATURE` system property to `false` on one of the cluster nodes (this requires a node restart).  While any node has this property set to `false`, the whole cluster merges by field name, as in earlier versions. The same applies while the cluster has a node of an earlier version, for example during a rolling upgrade from GridGain 8.9.39 to 8.9.40.

## Restore Removed Binary Metadata

The `--meta remove` command saves the removed metadata to the file set with `--out`, or to `<typeId>.bin` by default. To make the stored rows readable again, pass this file to the [`--meta update`](../reference/cli-tool/README.md#meta-update) command:

{% tabs %}
{% tab title="Unix" %}
```bash
control.sh --meta update --in <fileName>
```
{% endtab %}

{% tab title="Windows" %}
```bash
control.bat --meta update --in <fileName>
```
{% endtab %}
{% endtabs %}

The command merges the file with the current metadata of the type. Rows written before and after the removal are both readable.

If you do not have this file, use the `<typeId>.bin` file from a backup of the binary metadata folder of any node (`<work dir>/db/binary_meta/<node folder>` by default).

{% hint style="warning" %}
Do not copy a backup folder over the current binary metadata folder. This drops the schemas written since the backup, and the rows that use them become unreadable.
{% endhint %}

### Field Type Changed After the Removal

The `--meta update` command fails if a field has one type in the file and another type in the current metadata. The cluster cannot store both field types, so you must choose which rows to keep. To restore the rows written before the removal:

1. Delete the rows written after the removal.
2. Remove the current metadata of the type with the `--meta remove` command. Set `--out` to a new file, so that you do not overwrite the file you are restoring from.
3. Run the `--meta update` command with the original file.

### Rows Cannot Be Read as Java Objects

The `--meta remove` command also removes the mapping between the type ID and the Java class name. The `--meta update` command does not restore this mapping. Binary objects and SQL queries work after the update, but reading rows as Java objects fails with the `Failed to resolve class name` error.

To restore the mapping:

1. Restart the server and client nodes that used the class before the removal.
2. Write an object of the class to any cache, or call `ignite.binary().registerClass(MyClass.class)`.

### Node Stays in Maintenance Mode

If a node cannot read a stored row during an index update, the node fails. On the next restart, it enters [maintenance mode](../gridgain8-management/cluster-maintenance/maintenance-mode.md) to rebuild the index. The rebuild reads the same row, so it also fails, and the node stays in maintenance mode. The node log contains the `Rebuilding index ... failed` message.

A node in maintenance mode is isolated from the cluster, so you must update its metadata separately. Perform these steps on every node that is in this state:

1. Restore the metadata on the node. Set the host and port of this node:

   {% tabs %}
   {% tab title="Unix" %}
   ```bash
   control.sh --host <host> --port <port> --meta update --in <fileName>
   ```
   {% endtab %}

   {% tab title="Windows" %}
   ```bash
   control.bat --host <host> --port <port> --meta update --in <fileName>
   ```
   {% endtab %}
   {% endtabs %}
2. Restart the node. It enters maintenance mode again and completes the index rebuild.
3. Restart the node again. It leaves maintenance mode and joins the cluster.

## Saving WAL Data to Disk on Corruption

The normal way to deal with data corruption is to use [maintenance mode](../gridgain8-management/cluster-maintenance/maintenance-mode.md) to resolve the corruption issue and return to normal operation. Sometimes it may lead to data  being lost, for example when the index file is restored to a state not accounting for WAL. You can enable the  `IGNITE_DUMP_PERSISTENCE_FILES_ON_DATA_CORRUPTION` system property to save all stored data to the `db/dump/<consistentId>` folder in the node work directory when corruption is detected.

{% hint style="warning" %}
This property will create a copy of all wal files written since the last [checkpoint](../architecture/storage/native-persistence.md#checkpointing) plus related partition files. Make sure you have sufficient space on the drive to create a data dump before enabling the property.
{% endhint %}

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

## See Also

- [How to Debug a Hot Partition](../gridgain8-get-started/how-to-guides/debug-hot-partition.md)

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
