---
description: >-
  Debugging and diagnostic utilities.
---

# util.debug

## Functions

| Function | Description |
| --- | --- |
| [`collect_diagnostics()`](#collect_diagnostics) | Collects server diagnostics information |
| [`collect_high_load_diagnostics()`](#collect_high_load_diagnostics) | Collects server high load diagnostics information |
| [`collect_slow_query_diagnostics()`](#collect_slow_query_diagnostics) | Collects server diagnostics and profiling information for a slow query |

## collect_diagnostics()

Collects server diagnostics information

```python
util.debug.collect_diagnostics(path[, options])
```

| Parameter | Description |
| --- | --- |
| `path` | String - path to write the zip file with diagnostics information. |
| `options` | Dictionary - Optional arguments. |

A zip file containing diagnostics information collected from the server connected to.

The following information is collected

General - Error logs from performance\_schema (if available) - Shell logs, configuration options and hostname where it is executed - InnoDB locks and metrics - InnoDB storage engine status and metrics - Names of tables without a Primary Key - Slow queries (if enabled) - Performance Schema configuration

When the \`hostInfo\` option is enabled, various other OS level information from the host is collected using various diagnostic utilities. In Linux and macos, sudo is used to execute some of them.

Replication - Replication related tables in performance\_schema - Replication status information

Schema Statistics - Number of schema objects (sys.schema\_table\_overview) - Top 20 biggest tables with index, blobs and partitioning information

Connected to a member of a MySQL InnoDB Cluster, it also collects the cluster metadata schema and its contents, the cluster accounts and their grants, and the cluster status. With the \`allMembers\` option, it collects the same information from the other members of the cluster too, plus the output of ping for 5s to each of them.

The options parameter accepts the following options:

* allMembers: Bool - If true and connected to a member of a MySQL InnoDB Cluster, also collects information from the other members, plus ping stats. Default false.
* innodbMutex: Bool - If true, also collects output of SHOW ENGINE INNODB MUTEX. Disabled by default, as this command can have some impact on production performance.
* schemaStats: Bool - If true, collects schema size statistics. Default false.
* slowQueries: Bool - If true, collects slow query information. Requires slow\_log to be enabled and configured for TABLE output. Default false.
* ignoreErrors: Bool - If true, ignores query errors during collection. Default false.
* hostInfo: Bool - If true and the target server is localhost, collects various host diagnostics info. Default true.
* customSql: Array - Custom list of SQL statements to execute.
* customShell: Array - Custom list of shell commands to execute.

## collect_high_load_diagnostics()

Collects server high load diagnostics information

```python
util.debug.collect_high_load_diagnostics(path[, options])
```

| Parameter | Description |
| --- | --- |
| `path` | String - path to write the zip file with diagnostics information. |
| `options` | Dictionary - Optional arguments. |

A zip file containing diagnostics information collected from the server connected to.

The following information is collected

General - Error logs from performance\_schema or error log file (if available) - Shell configuration options and hostname where it is executed - Names of tables without a Primary Key - Benchmark info (SELECT BENCHMARK()) - Process list, open tables, host cache - System info collected from the OS (if connected to localhost)

When the \`hostInfo\` option is enabled, various other OS level information from the host is collected using various diagnostic utilities. In Linux and macos, sudo is used to execute some of them.

Schema Statistics - Number of schema objects (sys.schema\_table\_overview) - Full list of tables with basic stats - Top 20 biggest tables with index, blobs and partitioning information - Stored procedure and function stats

The following performance metrics are collected multiple times, as specified by the \`iterations\` option.

* InnoDB locks and metrics - InnoDB storage engine status and metrics - InnoDB buffer pool stats - InnoDB transaction info

If the \`pfsInstrumentation\` option is set to a value other than 'current', additional PERFORMANCE\_SCHEMA instruments and consumers are enabled for the duration of the collection. If set to 'full', all instruments and consumers are enabled. If set to 'medium', non-history consumers and instruments other than wait/synch/% are enabled. Enabling additional instrumentation may provide additional insights, at the cost of an larger impact on server performance.

The options parameter accepts the following options:

* iterations: Integer - Number of iterations to collect perf stats (default 2).
* delay: Integer - Number of seconds to wait between iterations (default 5min).
* innodbMutex: Bool - If true, also collects output of SHOW ENGINE INNODB MUTEX. Disabled by default, as this command can have some impact on production performance.
* pfsInstrumentation: String - One of current, medium, full. Controls whether additional PERFORMANCE\_SCHEMA instruments and consumers are temporarily enabled (default 'current').
* hostInfo: Bool - If true and the target server is localhost, collects various host diagnostics info. Default true.
* customSql: Array - Custom list of SQL statements to execute. If the statement is prefixed with \`before:\` or nothing, it will be executed once, before the metrics collection loop. If prefixed with \`after:\`, it will be executed after the loop. If prefixed with \`during:\`, it will be executed once for each iteration of the collection loop.
* customShell: Array - Custom list of shell commands to execute. If the command is prefixed with \`before:\` or nothing, it will be executed once, before the metrics collection loop. If prefixed with \`after:\`, it will be executed after the loop. If prefixed with \`during:\`, it will be executed once for each iteration of the collection loop.

## collect_slow_query_diagnostics()

Collects server diagnostics and profiling information for a slow query

```python
util.debug.collect_slow_query_diagnostics(path, query[, options])
```

| Parameter | Description |
| --- | --- |
| `path` | String - path to write the zip file with diagnostics information. |
| `query` | String - query to be analyzed. |
| `options` | Dictionary - Optional arguments. |

A zip file containing diagnostics information collected from the server connected to.

The given query is executed once. Performance metrics are collected during execution of the query.

The following information is collected, in addition to what's collected by \`util.debug.collectHighLoadDiagnostics()\`

* EXPLAIN output of the query - Optimizer trace of the query - DDL of tables used in the query - Warnings generated by the query

If the \`pfsInstrumentation\` option is set to a value other than 'current', additional PERFORMANCE\_SCHEMA instruments and consumers are enabled for the duration of the collection. If set to 'full', all instruments and consumers are enabled. If set to 'medium', non-history consumers and instruments other than wait/synch/% are enabled. Enabling additional instrumentation may provide additional insights, at the cost of an larger impact on server performance.

When the \`hostInfo\` option is enabled, various other OS level information from the host is collected using various diagnostic utilities. In Linux and macos, sudo is used to execute some of them.

The options parameter accepts the following options:

* delay: Integer - Number of seconds to wait between collection iterations (default 15s).
* innodbMutex: Bool - If true, also collects output of SHOW ENGINE INNODB MUTEX. Disabled by default, as this command can have some impact on production performance.
* pfsInstrumentation: String - One of current, medium, full. Controls whether additional PERFORMANCE\_SCHEMA instruments and consumers are temporarily enabled (default 'current').
* hostInfo: Bool - If true and the target server is localhost, collects various host diagnostics info. Default true.
* customSql: Array - Custom list of SQL statements to execute. If the statement is prefixed with \`before:\` or nothing, it will be executed once, before the metrics collection loop. If prefixed with \`after:\`, it will be executed after the loop. If prefixed with \`during:\`, it will be executed once for each iteration of the collection loop.
* customShell: Array - Custom list of shell commands to execute. If the command is prefixed with \`before:\` or nothing, it will be executed once, before the metrics collection loop. If prefixed with \`after:\`, it will be executed after the loop. If prefixed with \`during:\`, it will be executed once for each iteration of the collection loop.
