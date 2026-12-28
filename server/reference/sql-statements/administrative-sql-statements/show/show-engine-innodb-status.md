---
description: >-
  View extensive status information for the InnoDB engine. This statement
  displays details on deadlocks, buffer pool usage, and I/O activity.
---

# SHOW ENGINE INNODB STATUS

## Syntax

```bnf
SHOW ENGINE INNODB STATUS
```

`SHOW ENGINE INNODB STATUS` is a specific form of the [SHOW ENGINE](show-engine.md) statement that displays the [InnoDB Monitor](../../../../server-usage/storage-engines/innodb/innodb-monitors.md) output, which is extensive InnoDB information which can be useful in diagnosing problems.

The following sections are displayed

* Status: Shows the timestamp, monitor name and the number of seconds, or the elapsed time between the current time and the time the InnoDB Monitor output was last displayed. The per-second averages are based upon this time.
* BACKGROUND THREAD: srv\_master\_thread lines show work performed by the main background thread.
* SEMAPHORES: This section is always empty. The heading is only kept for tools that parse the output.
* LATEST FOREIGN KEY ERROR: Only shown if there has been a foreign key constraint error, it displays the failed statement and information about the constraint and the related tables.
* LATEST DETECTED DEADLOCK: Only shown if there has been a deadlock, it displays the transactions involved in the deadlock and the statements being executed, held and required locked and the transaction rolled back to.
* TRANSACTIONS: The output of this section can help identify lock contention, as well as reasons for the deadlocks.
* FILE I/O: InnoDB thread information as well as pending I/O operations and I/O performance statistics.
* INSERT BUFFER: Status of the InnoDB insert buffer (old name for the [change buffer](../../../../server-usage/storage-engines/innodb/innodb-change-buffering.md)), including the number of each type of operation performed. Only shown before MariaDB 11.0, where the change buffer was removed. In MariaDB 10.6, this section is combined with the next one, under the heading INSERT BUFFER AND ADAPTIVE HASH INDEX.
* ADAPTIVE HASH INDEX: Status and performance of the adaptive hash index. Only shown if the adaptive hash index is enabled.
* LOG: InnoDB log information, including current log sequence number, how far the log has been flushed to disk, the position at which InnoDB last took a checkpoint, pending writes and write performance statistics.
* BUFFER POOL AND MEMORY: Information on buffer pool pages read and written, which allows you to see the number of data file I/O operations performed by your queries. See [InnoDB Buffer Pool](../../../../server-usage/storage-engines/innodb/innodb-buffer-pool.md) for more. Similar information is also available from the [INFORMATION\_SCHEMA.INNODB\_BUFFER\_POOL\_STATS](../../../system-tables/information-schema/information-schema-tables/information-schema-innodb-tables/information-schema-innodb_buffer_pool_stats-table.md) table.
* ROW OPERATIONS: Information about the main thread, including the number and performance rate for each type of row operation.

If the [innodb\_status\_output\_locks](../../../../server-usage/storage-engines/innodb/innodb-system-variables.md) system variable is set to `1`, extended lock information will be displayed.

Example output (MariaDB 13.1):

```
=====================================
2026-12-28 16:32:48 0x16de03000 INNODB MONITOR OUTPUT
=====================================
Per second averages calculated from the last 54 seconds
-----------------
BACKGROUND THREAD
-----------------
srv_master_thread loops: 0 srv_active, 387459 srv_idle
srv_master_thread log flush and writes: 387459
----------
SEMAPHORES
----------
------------
TRANSACTIONS
------------
Trx id counter 15037
Purge done for trx's n:o < 15036 undo n:o < 0 state: running but idle
History list length 0
LIST OF TRANSACTIONS FOR EACH SESSION:
---TRANSACTION (0x129e08d00), not started
0 lock struct(s), heap size 1120, 0 row lock(s)
--------
FILE I/O
--------
Pending flushes (fsync): 0
186 OS file reads, 95 OS file writes, 409 OS fsyncs
0.00 reads/s, 0 avg bytes/read, 0.00 writes/s, 0.02 fsyncs/s
---
LOG
---
Log sequence number 139633693
Log flushed up to   139633693
Pages flushed up to 139148380
Last checkpoint at  139148356
----------------------
BUFFER POOL AND MEMORY
----------------------
Total large memory allocated 167772160
Dictionary memory allocated 858936
Buffer pool size   8032
Free buffers       7395
Database pages     637
Old database pages 215
Modified db pages  497
Percent of dirty pages(LRU & free pages): 6.187
Max dirty pages percent: 90.000
Pending reads 0
Pending writes: LRU 0, flush list 0
Pages made young 0, not young 0
0.00 youngs/s, 0.00 non-youngs/s
Pages read 155, created 482, written 0
0.00 reads/s, 0.00 creates/s, 0.00 writes/s
Buffer pool hit rate 1000 / 1000, young-making rate 0 / 1000 not 0 / 1000
Pages read ahead 0.00/s, evicted without access 0.00/s, Random read ahead 0.00/s
LRU len: 637, unzip_LRU len: 0
I/O sum[0]:cur[0], unzip sum[0]:cur[0]
--------------
ROW OPERATIONS
--------------
0 read views open inside InnoDB
state: sleeping
----------------------------
END OF INNODB MONITOR OUTPUT
============================
```

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
