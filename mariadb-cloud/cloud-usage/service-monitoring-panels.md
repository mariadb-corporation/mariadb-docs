---
description: >-
  MariaDB Cloud Service Monitoring panels in the Portal show ratios of SQL
  command types and other runtime metrics for a service over a selected time
  interval.
---

# Service Monitoring Panels

The available panels are :

<figure><img src="../.gitbook/assets/service-monitoring.png" alt=""><figcaption><p>Service Monioring</p></figcaption></figure>

## Current SQL Commands (service)

This panel shows the ratio between the types of SQL statements executed by the service during the selected time interval.

## CPU Load (service, status)

This panel shows the CPU usage for each server node during the selected time interval.

## QPS (service, status)

This panel shows the queries per second (QPS) executed by the server node during the selected time interval.

## Connections (service)

This panel shows the number of used and aborted connections for each ES node, along with the max\_connections value.

## Replicas status

This panel shows summarized values for certain replication-related metadata to help determine if any replica ES nodes encountered replication issues during the selected time interval.

## Replicas lags

This panel shows average values for certain replication-related metadata to help determine if the replica ES nodes are currently lagging behind the primary ES node.

## Disk Size of Data

This panel shows the amount of storage space used (as the usage percentage, actual size, and total size) by each server node.

## Disk Size of Logs

This panel shows the amount of storage space used by each server node during the selected time interval.

<figure><img src="../.gitbook/assets/storage-lags.png" alt=""><figcaption><p>Monitoring—Lags</p></figcaption></figure>

## GTID Replication Position (service, replicas)

This panel shows the Global Transaction ID (GTID) for each ES node during the selected time interval.

## Seconds Behind Primary

This panel shows the average number of seconds that the replica ES nodes lagged behind the primary ES node during the selected time interval.

## Exec Primary Log Position

This panel shows the current binary log position of the replica SQL thread for each ES node during the selected time interval.

## Read Primary Log Position

This panel shows the current binary log position of the replica I/O thread for each ES node during the selected time interval.

## Flow Control Pause %

This panel shows the proportion of time that replication was paused by flow control for each node during the selected time interval. Enterprise Cluster services only.

## Flow Control Messages Sent

This panel shows the rate at which each node sent flow-control messages during the selected time interval. Enterprise Cluster services only.

## Replication Queue Depth Received

This panel shows the depth of the local receive queue for each node during the selected time interval. Enterprise Cluster services only.

## Write Conflicts

This panel shows the rate of certification failures and brute-force aborts for each node during the selected time interval. Enterprise Cluster services only.

## Max Galera Replication Latency

This panel shows the highest observed write-set replication latency, in seconds, for each node during the selected time interval. Enterprise Cluster services only.

## Transactions

This panel shows the rate of write-sets received and replicated by each node during the selected time interval. Enterprise Cluster services only.

## Writeset Traffic

This panel shows the volume of write-set data received and replicated by each node during the selected time interval. Enterprise Cluster services only.

## Galera Nodes

This panel lists each node (instance) in the cluster with its status, whether it accepts queries, its local state, whether flow control is active, its cluster status, and whether it is connected to the cluster. Enterprise Cluster services only.

<figure><img src="../.gitbook/assets/queries.png" alt=""><figcaption><p>Monitoring—Queries</p></figcaption></figure>

## Top Command Counters (service, queries)

This panel shows the top 30 statement types that were most frequently executed by all ES nodes during the selected time interval.

## Top Command Counters (server)

This panel shows the top 30 statement types that were most frequently executed by the ES node during the selected time interval.

## Top Command Counters Hourly (service)

This panel shows the top 30 statement types that were most frequently executed by all ES nodes in 1-hour intervals over the past 24 hours.

## Top Command Counters Hourly (server)

This panel shows the top 30 statement types that were most frequently executed by the ES node in 1-hour intervals over the past 24 hours.

## MariaDB QPS

This panel shows the number of queries per second (QPS) executed by all ES nodes during the selected time interval.

## MariaDB Slow Queries (service, queries)

This panel shows the number of slow queries executed by all ES nodes during the selected time interval.

## MariaDB Slow Queries (server)

This panel shows the number of slow queries executed by the ES node during the selected time interval.

## MariaDB QPS and Questions

This panel shows the number of queries and questions per second executed by the ES node during the selected time interval.

## MariaDB Client Thread Activity (service)

This panel shows the number of client threads running on all ES nodes during the selected time interval.

## MariaDB Client Thread Activity (server)

This panel shows the number of client threads connected and running on the ES node during the selected time interval.

<figure><img src="../.gitbook/assets/database.png" alt=""><figcaption><p>Monitoring—Database</p></figcaption></figure>

## MaxScale Service Connections

This panel shows the number of clients connected to all MaxScale nodes during the selected time interval.

## MaxScale Server Connections

This panel shows the number of client connections open between the MaxScale node and each ES node during the selected time interval.

## MariaDB Service Connections

This panel shows the number of clients connected to the ES node during the selected time interval.

## MariaDB Aborted Connections

This panel shows the number of connections aborted by the ES node during the selected time interval.

## MariaDB Table Locks (service)

This panel shows the number of table locks requested by all ES nodes during the selected time interval.

## MariaDB Table Locks (server)

This panel shows the number of table locks requested by the ES node during the selected time interval.

## MariaDB Open Tables (service)

This panel shows the number of tables opened by the database servers on all ES nodes during the selected time interval.

## MariaDB Open Tables (server)

This panel shows the number of tables opened by the database server on the ES node during the selected time interval.

## MariaDB Table Opened

This panel shows the number of tables that have been opened by all ES nodes during the selected time interval.

<figure><img src="../.gitbook/assets/system.png" alt=""><figcaption><p>Monitoring—System</p></figcaption></figure>

## CPU Load

This panel shows the CPU usage for each server node during the selected time interval.

## Memory Usage

This panel shows memory usage details for all ES nodes during the selected time interval.

## I/O Activity - Page In

This panel shows the total number of bytes read from the ES node's file system during the selected time interval.

## I/O Activity - Page Out

This panel shows the total number of bytes written to the ES node's file system during the selected time interval.

## I/O Activity (server, system)

This panel shows the total number of bytes written to or read from the ES node's file system during the selected time interval.

## IOPS

This panel shows the number of input/output operations per second performed by the ES node during the selected time interval.

## IOPS - Page In

This panel shows the total number of reads performed from the ES node's file system during the selected time interval.

## IOPS - Page Out

This panel shows the total number of writes performed from the ES node's file system during the selected time interval.

## Network Traffic - Inbound

This panel shows the amount of data received over the network by the operating systems on all ES nodes during the selected time interval.

## Network Traffic - Outbound

This panel shows the amount of data sent over the network by the operating systems on all ES nodes during the selected time interval.

## MariaDB Network Traffic (service)

This panel shows the amount of data sent and received over the network by the database servers on all ES nodes during the selected time interval.

## MariaDB Network Traffic (server)

This panel shows the amount of data sent and received over the network by the database server on the ES node during the selected time interval.

## Network Traffic (server, status)

This panel shows the amount of data sent and received over the network by the operating system on the ES node during the selected time interval.

## MariaDB Network Usage Hourly (service)

This panel shows the amount of data sent and received over the network per hour by the database servers on all ES nodes over the past 24 hours.

## MariaDB Network Usage Hourly (server)

This panel shows the amount of data sent and received over the network per hour by the database server on the ES node over the past 24 hours.

## Network Errors (service)

This panel shows the number of network errors encountered by all ES nodes during the selected time interval.

## Network Errors (server)

This panel shows the number of network errors encountered by the ES node during the selected time interval.

## Network Packets Dropped (service)

This panel shows the number of network packets dropped by all ES nodes during the selected time interval.

## Network Packets Dropped (server)

This panel shows the number of network packets dropped by the ES node during the selected time interval.

## CPU (server, status, gauge)

This panel shows the current CPU usage for the ES node.

## RAM (server, status)

This panel shows the current memory usage details for the ES node.

## RAM (server, status, graph)

This panel shows memory usage details for the ES node during the selected time interval.

## Buffer Pool Size of Total RAM

This panel shows the current size of the InnoDB buffer pool for the ES node in two units: the absolute size and the percentage of the server's usable memory.

## Used Connections

This panel shows the current number of client connections as a percentage of the ES node's max\_connections value.

## InnoDB Data / sec (server, status)

This panel shows the number of bytes per second read and written by InnoDB during the selected time interval.

## Rows / sec

This panel shows the total number of rows written and read per second by the ES node during the selected time interval.

## MariaDB Connections

This panel shows the number of client connections to the ES node during the selected time interval.

## MariaDB Opened Files / sec

This panel shows the number of files opened per second by the database server on the ES node during the selected time interval.

## MariaDB Open Files

This panel shows the number of files opened by the database server on the ES node during the selected time interval.

## MariaDB Transaction Handlers / sec

This panel shows the number of transaction-related handlers created by the ES node during the selected time interval.

## Temporary Objects Created

This panel shows the number of temporary tables created by the ES node during the selected time interval.

## MariaDB Thread Cache

This panel shows the number of threads created and cached for reuse on the ES node during the selected time interval.

## MariaDB Table Open Cache Status

This panel shows the activity of the table open cache on the ES node during the selected time interval.

## MariaDB Table Definition Cache

This panel shows how many table definitions were cached by the ES node during the selected time interval.

## Memory Distribution

This panel shows memory usage details for the ES node during the selected time interval.

## MariaDB Memory Overview

This panel shows how much memory the ES node used for the InnoDB buffer pool, InnoDB log buffer, MyISAM key buffer, and query cache during the selected time interval.

## Memory (server, performance)

This panel shows memory usage details for the MaxScale node during the selected time interval.

## RW/sec (server, cluster)

This panel shows the number of read and write operations per second that were handled by the threads on the MaxScale node during the selected time interval.

## Threads

This panel shows the number of threads currently used by the MaxScale node.

## MaxScale Modules

This panel lists the modules installed on the MaxScale node.

## MaxScale Hangups (server, performance)

This panel shows the number of client connections closed by the MaxScale node during the selected time interval.

## Errors (server, performance)

This panel shows the number of errors encountered by threads on the MaxScale node during the selected time interval.

## Event Queue Length (server, performance)

This panel shows the total event queue length for all threads on the MaxScale node during the selected time interval.

## MaxScale Descriptors (server, cluster)

This panel shows the number of descriptors used by the MaxScale node during the selected time interval.

## Max Time in Queue (server, cluster)

This panel shows the longest time the MaxScale node waited for an I/O event during the selected time interval.

## MaxScale Connections

This panel shows the number of clients connected to the MaxScale node during the selected time interval.

## Database Server Connections

This panel shows the number of database server connections open between the MaxScale node and each ES node during the selected time interval.

## Resident (server, cluster)

This panel shows the current resident set size (RSS) of the MaxScale process.

## Stack size (server, cluster)

This panel shows the current stack size of the MaxScale node.

The following panels appear on the **Query Result Cache** view, available when the [Query Result Cache](../quickstart/query-cache-gridgain-8.md) add-on is enabled on the service. Select the cache node (or **Query Result Cache** in the top-right) on the Monitoring tab to open it.

<figure><img src="../.gitbook/assets/gg8-cache-monitoring-panel-1.png" alt=""><figcaption><p>Monitoring—Query Result Cache</p></figcaption></figure>

<figure><img src="../.gitbook/assets/gg8-cache-monitoring-panel-2.png" alt=""><figcaption><p>Monitoring—Query Result Cache</p></figcaption></figure>

## Cache Hit Ratio

This panel shows the ratio of cache hits to total lookups (gets) for the query result cache during the selected time interval.

## Cache Throughput

This panel shows the number of cache gets, hits, and misses per second during the selected time interval.

## Cache Entries

This panel shows the number of entries currently held in the query result cache.

## Off-Heap Used

This panel shows the percentage of the cache node's off-heap memory currently in use.

## Data Region Memory

This panel shows the memory allocated to the cache data region against its maximum size during the selected time interval.

## Evictions / sec

This panel shows the rate of entries evicted from the query result cache. Sustained non-zero values indicate the cache is over capacity and least-recently-used entries are being dropped.

## Cache Nodes

This panel appears on the service-wide view only. It shows the number of cache server nodes in the cluster topology. A value below the expected node count indicates a node has left the topology.

## Eviction Rate

This panel appears on an individual cache node's view rather than the service-wide one. It charts over the selected time interval the same eviction metric that **Evictions / sec** reports as a single figure.

## MariaDB Exa (Exasol)

On a service with MariaDB Exa enabled, the monitoring view includes an **Exasol** dashboard for the Exa node. It has these panels:

* **Memory:** the memory of the Exasol node. The database RAM lines show the RAM that Exasol recommends, holds for data, and uses for temporary results. The used (RSS) memory and max available memory lines cover the whole container, so they also count the operating system and other processes. A new database can show no recommended or persistent database RAM at first.
* **Recommended Database RAM:** the database RAM that Exasol recommends for maximum performance.
* **CPU Usage:** the current CPU usage of the Exasol node.
* **Memory Usage:** the used (RSS) memory of the Exasol node as a percentage of its max available memory.
* **Database Storage:** the size of the Exasol data over the selected interval, split into raw size (uncompressed), compressed size, index size, multicopy data, and swap data. Multicopy data is the extra copies that Exasol keeps for open transactions and for read and write collisions, and it grows with long uncommitted transactions. Swap data is intermediate query results that did not fit into the database RAM. When it grows, queries slow down, and the node may need more RAM.
* **Compression Ratio:** the raw data size divided by the compressed data size. A higher value means better compression.
* **SQL Statements per Minute:** the number of read, write, and other statements per minute over the last 5 minutes.
* **Concurrent Queries:** the largest number of queries that ran at the same time in the last 5 minutes.

## Replication to Exa (CDC)

On a service with MariaDB Exa enabled, **Service overview** has a **CDC** tab that shows how changes from MariaDB reach Exa. The **Lags** panel also has a **Replication lag to Exasol** chart. It shows the age of the oldest MariaDB transaction that isn't in Exasol yet.

The **CDC** tab has these panels:

* **Replication lag:** the replication lag to Exasol over the selected interval.
* **State:** the current state of the CDC process: **Stopped**, **Copying** (the first copy of the data), **Connecting**, **Replicating**, or **Unknown** when the CDC process reports no state.
* **Initial copy progress:** the progress of the first copy of the data into Exasol. It shows 100% once the first copy is done and the CDC process replicates.
* **Users copy:** the state of the last copy of the MariaDB users into Exasol: **Running**, **Done**, **Failed**, or **Unknown**.
* **Rows in the last 60 s:** the number of rows the CDC process committed to Exasol in the last 60 seconds.
* **Rows replicated (rows/s):** the number of rows per second that the CDC process commits to Exasol.
* **Average lag and cycle time:** the average lag is the time from the first buffered row of an update cycle to its commit. The average cycle time is the time from the start of an update cycle to its commit.
* **Update cycles (per min):** the number of update cycles per minute that the CDC process committed to Exasol.

## MariaDB Exa alerts

MariaDB Cloud adds three default warning alerts to services with MariaDB Exa enabled. Each fires when its condition holds for 30 minutes:

| Alert | Condition |
| ----- | --------- |
| Exasol memory < 10% of raw data size | The instance memory of the Exa node is below 10% of the raw data size. |
| Exasol index size > instance memory | The index size is larger than the instance memory. |
| Exasol recommended RAM > 2x instance memory | The database RAM that Exasol recommends is more than twice the instance memory. |

When an alert fires, consider scaling the Exa node to a bigger size. See [Scaling MariaDB Exa](../quickstart/htap-mariadb-exa.md#scaling-mariadb-exa).

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
