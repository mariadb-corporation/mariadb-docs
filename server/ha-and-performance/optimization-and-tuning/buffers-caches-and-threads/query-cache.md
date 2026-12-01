---
description: >-
  Complete MariaDB performance optimization guide. Complete reference for query
  tuning, indexing strategies, and configuration improvements for production
  use.
---

# Query Cache

The query cache stores results of `SELECT` queries so that if the identical query is received in future, the results can be quickly returned.

This is extremely useful in high-read, low-write environments (such as most websites). It does not scale well in environments with high throughput on multi-core machines, so it is disabled by default.

Note that the query cache cannot be enabled in certain environments. See [Limitations](query-cache.md#limitations).

## Setting Up the Query Cache

Unless MariaDB has been specifically built without the query cache, the query cache will always be available, although inactive. The [have\_query\_cache](../../../server-management/variables-and-modes/server-system-variables.md#have_query_cache) server variable will show whether the query cache is available.

```sql
SHOW VARIABLES LIKE 'have_query_cache';
+------------------+-------+
| Variable_name    | Value |
+------------------+-------+
| have_query_cache | YES   |
+------------------+-------+
```

If this is set to `NO`, you cannot enable the query cache unless you rebuild or reinstall a version of MariaDB with the cache available.

To see if the cache is enabled, view the [query\_cache\_type](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_type) server variable. It is disabled by default — enable it by setting `query_cache_type` to `ON`:

```sql
SET GLOBAL query_cache_type = ON;
```

`ON` is one of three values the variable accepts. See [Query Cache Types](query-cache.md#query-cache-types) below for all of them, and for the difference between the global and the session value.

The [query\_cache\_size](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_size) is set to 1MB by default. Set the cache to a larger size if needed, for example:

```sql
SET GLOBAL query_cache_size = 2000000;
```

The `query_cache_type` is automatically set to `ON` if the server is started with the `query_cache_size` set to a non-zero (and non-default) value.

See [Limiting the size of the Query Cache](query-cache.md#limiting-the-size-of-the-query-cache) below for details.

## Query Cache Types

The [query\_cache\_type](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_type) server variable takes three values. Each can be given by name or by the equivalent number, so `SET GLOBAL query_cache_type = ON` and `SET GLOBAL query_cache_type = 1` are the same statement. The name is what gets reported back:

| Value    | Number | Behavior                                                                                                                                                                                              |
| -------- | ------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `OFF`    | `0`    | Results are neither stored in nor retrieved from the query cache. This is the default.                                                                                                                 |
| `ON`     | `1`    | Every cacheable query is stored and retrieved, except one that specifies [SQL\_NO\_CACHE](query-cache.md#sql_no_cache-and-sql_cache).                                                                   |
| `DEMAND` | `2`    | Only a query that specifies [SQL\_CACHE](query-cache.md#sql_no_cache-and-sql_cache) is stored and retrieved. Every other query bypasses the cache.                                                      |

Any other value is rejected:

```sql
SET GLOBAL query_cache_type = 3;
ERROR 1231 (42000): Variable 'query_cache_type' can't be set to the value of '3'
```

`ON` and `DEMAND` both still require memory to store results in. If [query\_cache\_size](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_size) is `0`, setting `query_cache_type` to `ON` or `DEMAND` is accepted without error but nothing is cached.

See [Queries Stored in the Query Cache](query-cache.md#queries-stored-in-the-query-cache) for the conditions a query must meet to be cacheable at all.

### Global and Session Values

`query_cache_type` has both a global and a session value, and it is the **session** value that decides how a given connection uses the cache. A connection inherits the global value when it opens, so `SET GLOBAL` on its own affects only connections opened afterwards:

```sql
SELECT @@global.query_cache_type, @@session.query_cache_type;
+---------------------------+----------------------------+
| @@global.query_cache_type | @@session.query_cache_type |
+---------------------------+----------------------------+
| ON                        | ON                         |
+---------------------------+----------------------------+

SET GLOBAL query_cache_type = DEMAND;

SELECT @@global.query_cache_type, @@session.query_cache_type;
+---------------------------+----------------------------+
| @@global.query_cache_type | @@session.query_cache_type |
+---------------------------+----------------------------+
| DEMAND                    | ON                         |
+---------------------------+----------------------------+
```

Set both to change the current connection as well:

```sql
SET GLOBAL query_cache_type = DEMAND;
SET SESSION query_cache_type = DEMAND;
```

A session can move between `ON` and `DEMAND` as it likes, and can always set its own value to `OFF` to opt out of a cache that is enabled globally. It cannot opt *in* while the cache is globally disabled:

```sql
SET SESSION query_cache_type = ON;
ERROR 1925 (HY000): Query cache is globally disabled and you can't enable it only for this session
```

A session set to `OFF` neither stores results nor reads results stored by other sessions, and `SQL_CACHE` in a query does not override it.

`query_cache_type` is one of the variables that cannot be set for the duration of a single statement with [SET STATEMENT](../../../reference/sql-statements/administrative-sql-statements/set-commands/set-statement.md):

```sql
SET STATEMENT query_cache_type = OFF FOR SELECT 1;
ERROR 1971 (42000): The system variable query_cache_type cannot be set in SET STATEMENT.
```

## How the Query Cache Works

When the query cache is enabled and a new `SELECT` query is processed, the query cache is examined to see if the query appears in the cache.

Queries are considered identical if they use the same database, same protocol version and same default character set. Prepared statements are always considered as different to non-prepared statements, see [Query cache internal structure](query-cache.md#query-cache-internal-structure) for more info.

If the identical query is not found in the cache, the query will be processed normally and then stored, along with its result set, in the query cache. If the query is found in the cache, the results will be pulled from the cache, which is much quicker than processing it normally.

Queries are examined in a case-sensitive manner, so :

```sql
SELECT * FROM t
```

Is different from :

```sql
SELECT * from t
```

Comments are also considered and can make the queries differ, so :

```sql
/* retry */SELECT * FROM t
```

Is different from :

```sql
/* retry2 */SELECT * FROM t
```

See the [query\_cache\_strip\_comments](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_strip_comments) server variable for an option to strip comments before searching.

Each time changes are made to the data in a table, all affected results in the query cache are cleared. It is not possible to retrieve stale data from the query cache.

When the space allocated to query cache is exhausted, the oldest results will be dropped from the cache.

When using `query_cache_type=ON`, and the query specifies `SQL_NO_CACHE` (case-insensitive), the server will not cache the query and will not fetch results from the query cache.

When using `query_cache_type=DEMAND` and the query specifies `SQL_CACHE`, the server will cache the query.

## Queries Stored in the Query Cache

If the [query\_cache\_type](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_type) system variable is set to `ON`, all queries fitting the size constraints will be stored in the cache unless they contain a `SQL_NO_CACHE` clause, or are of a nature that caching makes no sense, for example making use of a function that returns the current time. Queries with `SQL_NO_CACHE` will not attempt to acquire query cache lock.

If any of the following functions are present in a query, it will not be cached. Queries with these functions are sometimes called 'non-deterministic' — don't get confused with the use of this term in other contexts.

|                                                                                                                        |                                                                                                                                           |
| ---------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| [BENCHMARK()](../../../reference/sql-functions/secondary-functions/information-functions/benchmark.md)                 | [CONNECTION\_ID()](../../../reference/sql-functions/secondary-functions/information-functions/connection_id.md)                           |
| [CONVERT\_TZ()](../../../reference/sql-functions/date-time-functions/convert_tz.md)                                    | [CURDATE()](../../../reference/sql-functions/date-time-functions/curdate.md)                                                              |
| [CURRENT\_DATE()](../../../reference/sql-functions/date-time-functions/current_date.md)                                | [CURRENT\_TIME()](../../../reference/sql-functions/date-time-functions/current_time.md)                                                   |
| [CURRENT\_TIMESTAMP()](../../../reference/sql-functions/date-time-functions/current_timestamp.md)                      | [CURTIME()](../../../reference/sql-functions/date-time-functions/curtime.md)                                                              |
| [DATABASE()](../../../reference/sql-functions/secondary-functions/information-functions/database.md)                   | [ENCRYPT()](../../../reference/sql-functions/secondary-functions/encryption-hashing-and-compression-functions/encrypt.md) (one parameter) |
| [FOUND\_ROWS()](../../../reference/sql-functions/secondary-functions/information-functions/found_rows.md)              | [GET\_LOCK()](../../../reference/sql-functions/secondary-functions/miscellaneous-functions/get_lock.md)                                   |
| [LAST\_INSERT\_ID()](../../../reference/sql-functions/secondary-functions/information-functions/last_insert_id.md)     | [LOAD\_FILE()](../../../reference/sql-functions/string-functions/load_file.md)                                                            |
| [MASTER\_POS\_WAIT()](../../../reference/sql-functions/secondary-functions/miscellaneous-functions/master_pos_wait.md) | [NOW()](../../../reference/sql-functions/date-time-functions/now.md)                                                                      |
| [RAND()](../../../reference/sql-functions/numeric-functions/rand.md)                                                   | [RELEASE\_LOCK()](../../../reference/sql-functions/secondary-functions/miscellaneous-functions/release_lock.md)                           |
| [SLEEP()](../../../reference/sql-functions/secondary-functions/miscellaneous-functions/sleep.md)                       | [SYSDATE()](../../../reference/sql-functions/date-time-functions/sysdate.md)                                                              |
| [UNIX\_TIMESTAMP()](../../../reference/sql-functions/date-time-functions/unix_timestamp.md) (no parameters)            | [USER()](../../../reference/sql-functions/secondary-functions/information-functions/user.md)                                              |
| [UUID()](../../../reference/sql-functions/secondary-functions/miscellaneous-functions/uuid.md)                         | [UUID\_SHORT()](../../../reference/sql-functions/secondary-functions/miscellaneous-functions/uuid_short.md)                               |

A query will also not be added to the cache if:

* It is of the form:
  * SELECT SQL\_NO\_CACHE ...
  * SELECT ... INTO OUTFILE ...
  * SELECT ... INTO DUMPFILE ...
  * SELECT ... FOR UPDATE
  * SELECT \* FROM ... WHERE autoincrement\_column IS NULL
  * SELECT ... LOCK IN SHARE MODE
* It uses TEMPORARY table
* It uses no tables at all
* It generates a warning
* The user has a column-level privilege on any table in the query
* It accesses a table from INFORMATION\_SCHEMA, mysql or the performance\_schema database
* It makes use of user or local variables
* It makes use of stored functions
* It makes use of user-defined functions
* It is inside a transaction with the SERIALIZABLE isolation level
* It is querying a table inside a transaction after the same table executed a query cache invalidation using `INSERT`, `UPDATE` or `DELETE`

The query itself can also specify that it is not to be stored in the cache by using the `SQL_NO_CACHE` attribute. Query-level control is an effective way to use the cache more optimally.

It is also possible to specify that _no_ queries must be stored in the cache unless the query requires it. To do this, the [query\_cache\_type](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_type) server variable must be set to `DEMAND`. Then, only queries with the `SQL_CACHE` attribute are cached.

## Limiting the Size of the Query Cache

There are two main ways to limit the size of the query cache. First, the overall size in bytes is determined by the [query\_cache\_size](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_size) server variable. About 40KB is needed for various query cache structures.

The query cache size is allocated in 1024 byte-blocks, thus it should be set to a multiple of 1024.

The query result is stored using a minimum block size of [query\_cache\_min\_res\_unit](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_min_res_unit). Check two conditions to use a good value of this variable: Query cache insert result blocks with locks, each new block insert lock query cache, a small value will increase locks and fragmentation and waste less memory for small results, a big value will increase memory use wasting more memory for small results but it reduce locks. Test with your workload for fine tune this variable.

If the [strict mode](../../../server-management/variables-and-modes/sql_mode.md) is enabled, setting the query cache size to an invalid value will cause an error. Otherwise, it will be set to the nearest permitted value, and a warning will be triggered.

```sql
SHOW VARIABLES LIKE 'query_cache_size';
+------------------+----------+
| Variable_name    | Value    |
+------------------+----------+
| query_cache_size | 67108864 |
+------------------+----------+

SET GLOBAL query_cache_size = 8000000;
Query OK, 0 rows affected, 1 warning (0.03 sec)

SHOW VARIABLES LIKE 'query_cache_size';
+------------------+---------+
| Variable_name    | Value   |
+------------------+---------+
| query_cache_size | 7999488 |
+------------------+---------+
```

The ideal size of the query cache is very dependent on the specific needs of each system. Setting a value too small will result in query results being dropped from the cache when they could potentially be reused later. Setting a value too high could result in reduced performance due to lock contention, as the query cache is locked during updates.

The second way to limit the cache is to have a maximum size for each set of query results. This prevents a single query with a huge result set taking up most of the available memory and knocking a large number of smaller queries out of the cache. This is determined by the [query\_cache\_limit](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_limit) server variable.

If you attempt to set a query cache that is too small (the amount depends on the architecture), the resizing will fail and the query cache will be set to zero, for example :

```sql
SET GLOBAL query_cache_size=40000;
Query OK, 0 rows affected, 2 warnings (0.03 sec)

SHOW WARNINGS;
+---------+------+-----------------------------------------------------------------+
| Level   | Code | Message                                                         |
+---------+------+-----------------------------------------------------------------+
| Warning | 1292 | Truncated incorrect query_cache_size value: '40000'             |
| Warning | 1282 | Query cache failed to set size 39936; new query cache size is 0 |
+---------+------+-----------------------------------------------------------------+
```

## Examining the Query Cache

A number of status variables provide information about the query cache.

```sql
SHOW STATUS LIKE 'Qcache%';
+-------------------------+----------+
| Variable_name           | Value    |
+-------------------------+----------+
| Qcache_free_blocks      | 1158     |
| Qcache_free_memory      | 3760784  |
| Qcache_hits             | 31943398 |
| Qcache_inserts          | 42998029 |
| Qcache_lowmem_prunes    | 34695322 |
| Qcache_not_cached       | 652482   |
| Qcache_queries_in_cache | 4628     |
| Qcache_total_blocks     | 11123    |
+-------------------------+----------+
```

`Qcache_inserts` contains the number of queries added to the query cache, `Qcache_hits` contains the number of queries that have made use of the query cache, while `Qcache_lowmem_prunes` contains the number of queries that were dropped from the cache due to lack of memory.

The above example could indicate a poorly performing cache. More queries have been added, and more queries have been dropped, than have actually been used.

Results returned by the query cache count towards `Com_select` (see [MDEV-4981](https://jira.mariadb.org/browse/MDEV-4981)).

The [QUERY\_CACHE\_INFO plugin](../../../reference/plugins/other-plugins/query-cache-information-plugin.md) creates the [QUERY\_CACHE\_INFO](../../../reference/system-tables/information-schema/information-schema-tables/information-schema-query_cache_info-table.md) table in the [INFORMATION\_SCHEMA](../../../reference/system-tables/information-schema/), allowing you to examine the contents of the query cache.

## Query Cache Fragmentation

The Query Cache uses blocks of variable length, and over time may become fragmented. A high `Qcache_free_blocks` relative to `Qcache_total_blocks` may indicate fragmentation. [FLUSH QUERY CACHE](../../../reference/sql-statements/administrative-sql-statements/flush-commands/flush-query-cache.md) will defragment the query cache without dropping any queries :

```sql
FLUSH QUERY CACHE;
```

After this, there will only be one free block :

```sql
SHOW STATUS LIKE 'Qcache%';
+-------------------------+----------+
| Variable_name           | Value    |
+-------------------------+----------+
| Qcache_free_blocks      | 1        |
| Qcache_free_memory      | 6101576  |
| Qcache_hits             | 31981126 |
| Qcache_inserts          | 43002404 |
| Qcache_lowmem_prunes    | 34696486 |
| Qcache_not_cached       | 655607   |
| Qcache_queries_in_cache | 4197     |
| Qcache_total_blocks     | 8833     |
+-------------------------+----------+
```

## Emptying and Disabling the Query Cache

To empty or clear all results from the query cache, use [RESET QUERY CACHE](../../../reference/sql-statements/administrative-sql-statements/reset.md). [FLUSH TABLES](../../../reference/sql-statements/administrative-sql-statements/flush-commands/flush.md) will have the same effect.

Setting [query\_cache\_type](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_type) to `OFF`, or [query\_cache\_size](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_size) to `0`, will disable the query cache. To free up the most resources, set both when you wish to disable caching.

## Limitations

* The query cache needs to be disabled in order to use [OQGRAPH](../../../server-usage/storage-engines/oqgraph-storage-engine/).
* The query cache is not used by the [Spider](../../../server-usage/storage-engines/spider/) storage engine (amongst others).
* All cache lookups and inserts serialize on a single internal mutex (see [Timeout and Mutex Contention](query-cache.md#timeout-and-mutex-contention)). On modern multi-core systems, contention on this mutex under concurrent access usually outweighs any benefit from caching, which is why MariaDB doesn't recommend enabling the query cache on current hardware.

## LOCK TABLES and the Query Cache

The query cache can be used when tables have a write lock (which may seem confusing since write locks should avoid table reads). This behaviour can be changed by setting the [query\_cache\_wlock\_invalidate](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_wlock_invalidate) system variable to `ON`, in which case each write lock will invalidate the table query cache. Setting to `OFF`, the default, means that cached queries can be returned even when a table lock is being held. For example:

```sql
1> SELECT * FROM T1
+---+
| a |
+---+
| 1 |
+---+
-- Here the query is cached

-- From another connection execute:
2> LOCK TABLES T1 WRITE;

-- Expected result with: query_cache_wlock_invalidate = OFF
1> SELECT * FROM T1
+---+
| a |
+---+
| 1 |
+---+
-- read from query cache


-- Expected result with: query_cache_wlock_invalidate = ON
1> SELECT * FROM T1
-- Waiting Table Write Lock
```

## Transactions and the Query Cache

The query cache handles transactions. Internally a flag (`FLAGS_IN_TRANS`) is set to `0` when a query was executed outside a transaction, and to 1 when the query was inside a transaction ([begin](../../../reference/sql-statements/programmatic-compound-statements/begin-end.md) / [COMMIT](../../../reference/sql-statements/transactions/commit.md) / [ROLLBACK](../../../reference/sql-statements/transactions/rollback.md)). This flag is part of the "query cache hash", in others words one query inside a transaction is different from a query outside a transaction.

Queries that change rows ([INSERT](../../../reference/sql-statements/data-manipulation/inserting-loading-data/insert.md) / [UPDATE](../../../reference/sql-statements/data-manipulation/changing-deleting-data/update.md) / [DELETE](../../../reference/sql-statements/data-manipulation/changing-deleting-data/delete.md) / [TRUNCATE](../../../reference/sql-functions/numeric-functions/truncate.md)) inside a transaction will invalidate all queries from the table, and turn off the query cache to the changed table. Transactions that don't end with `COMMIT` / `ROLLBACK` check that even without `COMMIT` / `ROLLBACK`, the query cache is turned off to allow row level locking and consistency level.

Examples:

```sql
SELECT * FROM T1 <first INSERT TO query cache, USING FLAGS_IN_TRANS=0>
+---+
| a |
+---+
| 1 |
+---+
```

```sql
BEGIN;
SELECT * FROM T1 <first INSERT TO query cache, USING FLAGS_IN_TRANS=1>
+---+
| a |
+---+
| 1 |
+---+
```

```sql
SELECT * FROM T1 <result FROM query cache, USING FLAGS_IN_TRANS=1>
+---+
| a |
+---+
| 1 |
+---+
```

```sql
INSERT INTO T1 VALUES(2);  <invalidate queries FROM TABLE T1 AND disable query cache TO TABLE T1>
```

```sql
SELECT * FROM T1 <don't USE query cache, a normal query FROM innodb TABLE>
+---+
| a |
+---+
| 1 |
| 2 |
+---+
```

```sql
SELECT * FROM T1 <don't USE query cache, a normal query FROM innodb TABLE>
+---+
| a |
+---+
| 1 |
| 2 |
+---+
```

```sql
COMMIT;  <query cache IS now turned ON TO T1 TABLE>
```

```sql
SELECT * FROM T1 <first INSERT TO query cache, USING FLAGS_IN_TRANS=0>
+---+
| a |
+---+
| 1 |
+---+
```

```sql
SELECT * FROM T1 <result FROM query cache, USING FLAGS_IN_TRANS=0>
+---+
| a |
+---+
| 1 |
+---+
```

## Query Cache Internal Structure

Internally, each flag that can change a result using the same query is a different query. For example, using the latin1 charset and using the utf8 charset with the same query are treated as different queries by the query cache.

Some fields that differentiate queries are (from "Query\_cache\_query\_flags" internal structure) :

* query (string)
* current database schema name (string)
* client long flag (0/1)
* client protocol 4.1 (0/1)
* protocol type (internal value)
* more results exists (protocol flag)
* in trans (inside transaction or not)
* autocommit ([autocommit](../../../server-management/variables-and-modes/server-system-variables.md#autocommit) session variable)
* pkt\_nr (protocol flag)
* character set client ([character\_set\_client](../../../server-management/variables-and-modes/server-system-variables.md#character_set_client) session variable)
* character set results ([character\_set\_results](../../../server-management/variables-and-modes/server-system-variables.md#character_set_results) session variable)
* collation connection ([collation\_connection](../../../server-management/variables-and-modes/server-system-variables.md#collation_connection) session variable)
* limit ([sql\_select\_limit](../../../server-management/variables-and-modes/server-system-variables.md#sql_select_limit) session variable)
* time zone ([time\_zone](../../../server-management/variables-and-modes/server-system-variables.md#time_zone) session variable)
* sql\_mode ([sql\_mode](../../../server-management/variables-and-modes/server-system-variables.md#sql_mode) session variable)
* max\_sort\_length ([max\_sort\_length](../../../server-management/variables-and-modes/server-system-variables.md#max_sort_length) session variable)
* group\_concat\_max\_len ([group\_concat\_max\_len](../../../server-management/variables-and-modes/server-system-variables.md#group_concat_max_len) session variable)
* default\_week\_format ([default\_week\_format](../../../server-management/variables-and-modes/server-system-variables.md#default_week_format) session variable)
* div\_precision\_increment ([div\_precision\_increment](../../../server-management/variables-and-modes/server-system-variables.md#div_precision_increment) session variable)
* lc\_time\_names ([lc\_time\_names](../../../server-management/variables-and-modes/server-system-variables.md#lc_time_names) session variable)

## Timeout and Mutex Contention

When searching for a query inside the query cache, a `try_lock` function waits with a timeout of 50ms. If the lock fails, the query isn't executed via the query cache. This timeout is hard-coded ([MDEV-6766](https://jira.mariadb.org/browse/MDEV-6766) include two variables to tune this timeout).

From the sql\_cache.cc, function "try\_lock" using `TIMEOUT` :

```c
struct timespec waittime;
        set_timespec_nsec(waittime,(ulong)(50000000L));  /* Wait for 50 msec */
        int res= mysql_cond_timedwait(&COND_cache_status_changed,
                                      &structure_guard_mutex, &waittime);
        if (res == ETIMEDOUT)
          break;
```

When inserting a query inside the query cache or aborting a query cache insert (using the [KILL](../../../reference/sql-statements/administrative-sql-statements/kill.md) command for example), a try\_lock function waits until the query cache returns; no timeout is used in this case.

When two processes execute the same query, only the last process stores the query result. All other processes increase the [Qcache\_not\_cached](../../../server-management/variables-and-modes/server-status-variables.md#qcache_not_cached) status variable.

## SQL\_NO\_CACHE and SQL\_CACHE

There are two aspects to the query cache: placing a query in the cache, and retrieving it from the cache.

1. Adding a query to the query cache. This is done automatically for cacheable queries (see ([Queries Stored in the Query Cache](query-cache.md#queries-stored-in-the-query-cache)) when the [query\_cache\_type](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_type) system variable is set to `ON` and the query contains no `SQL_NO_CACHE` clause, or when the [query\_cache\_type](../../../server-management/variables-and-modes/server-system-variables.md#query_cache_type) system variable is set to `DEMAND`, and the query contains the `SQL_CACHE` clause.
2. Retrieving a query from the cache. This is done after the server receives the query and before the query parser. In this case one point should be considered:

When using `SQL_NO_CACHE`, it should be after the first `SELECT` hint:

```sql
SELECT SQL_NO_CACHE .... FROM (SELECT SQL_CACHE ...) AS temp_table
```

Don't use it like this:

```sql
SELECT SQL_CACHE .... FROM (SELECT SQL_NO_CACHE ...) AS temp_table
```

The second query will be checked. The query cache only checks if `SQL_NO_CACHE`/`SQL_CACHE` exists after the first `SELECT`. (More info at [MDEV-6631](https://jira.mariadb.org/browse/MDEV-6631))

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
