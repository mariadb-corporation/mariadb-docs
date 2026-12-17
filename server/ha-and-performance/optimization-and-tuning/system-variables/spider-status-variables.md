---
description: >-
  Status variables for the Spider storage engine.
---

# Spider Status Variables

The following status variables are associated with the [Spider storage engine](../../../server-usage/storage-engines/spider/). See [Server Status Variables](../../../server-management/variables-and-modes/server-status-variables.md) for a complete list of status variables that can be viewed with [SHOW STATUS](../../../reference/sql-statements/administrative-sql-statements/show/show-status.md).

See also the [Full list of MariaDB options, system and status variables](../../../server-management/variables-and-modes/full-list-of-mariadb-options-system-and-status-variables.md).

#### `Spider_direct_aggregate`

* Description: Number of times direct aggregate has happened in spider. That is, in a partitioned spider table, instead of scanning individual rows in remote tables corresponding to partitions for aggregation functions like `SUM` and `COUNT`, spider forwards aggregate queries to these tables directly and aggregate the results.
* Scope: Global, Session
* Data Type: `numeric`

#### `Spider_direct_delete`

* Description: Number of times Spider has accepted a direct delete. That is, instead of reading the matching rows and deleting them one at a time, Spider sends the whole `DELETE` statement to the remote server. The counter is incremented when Spider decides that a `DELETE` statement can be sent this way, not for each row deleted. For a partitioned table, each partition can add to the count. The count is kept per connection, so both `SHOW GLOBAL STATUS` and `SHOW SESSION STATUS` show the count for the current connection.
* Scope: Global, Session
* Data Type: `numeric`
* Introduced: [MariaDB 10.3.3](https://app.gitbook.com/s/aEnK0ZXmUbJzqQrTjFyb/community-server/old-releases/10.3/10.3.3)

#### `Spider_direct_order_limit`

* Description: Number of times Spider has applied the direct order limit optimization to a `SELECT` statement. With this optimization, Spider sends the `ORDER BY` and `LIMIT` to the remote server and reads only as many rows as the `LIMIT` and `OFFSET` need. It applies only when the statement has an explicit `LIMIT` that is small enough compared to the [spider\_direct\_order\_limit](../../../server-usage/storage-engines/spider/spider-system-variables.md#spider_direct_order_limit) system variable (or the `direct_order_limit` table parameter), and does not use `SQL_CALC_FOUND_ROWS`. The count is kept per connection, so both `SHOW GLOBAL STATUS` and `SHOW SESSION STATUS` show the count for the current connection.
* Scope: Global, Session
* Data Type: `numeric`

#### `Spider_direct_update`

* Description: Number of times Spider has accepted a direct update. That is, instead of reading the matching rows and updating them one at a time, Spider sends the whole `UPDATE` statement to the remote server. The counter is incremented when Spider decides that an `UPDATE` statement can be sent this way, not for each row updated. For a partitioned table, each partition can add to the count. The count is kept per connection, so both `SHOW GLOBAL STATUS` and `SHOW SESSION STATUS` show the count for the current connection.
* Scope: Global, Session
* Data Type: `numeric`
* Introduced: [MariaDB 10.3.3](https://app.gitbook.com/s/aEnK0ZXmUbJzqQrTjFyb/community-server/old-releases/10.3/10.3.3)

#### `Spider_mon_table_cache_version`

* Description: The version of the spider monitoring table cache, always less than or equal to `Spider_mon_table_cache_version_req`. If the inequality is strict, then the cache is refreshed when the spider udf `spider_ping_table` is called. When the cache is refreshed, the value of `Spider_mon_table_cache_version` is brought up to be the same value as `Spider_mon_table_cache_version_req`.
* Scope: Global, Session
* Initial value: 0
* Data Type: `numeric`

#### `Spider_mon_table_cache_version_req`

* Description: The required version of the spider monitoring table cache. A call to the spider udf [spider\_flush\_table\_mon\_cache](../../../server-usage/storage-engines/spider/spider-functions/spider_flush_table_mon_cache.md) will cause its value to be incremented by one, thus ensuring a refresh of the cache will happen when needed.
* Scope: Global, Session
* Initial value: 1
* Data Type: `numeric`

#### `Spider_parallel_search`

* Description: Number of times Spider has run a query as a parallel search. That is, Spider starts the remote queries for a scan ahead of fetching the rows (a pre-scan), so that the scans of the partitions of a partitioned table, or the scans of a pushed-down query, can run at the same time. A query is counted at most once for each table handler. Queries are not counted when the [spider\_skip\_parallel\_search](../../../server-usage/storage-engines/spider/spider-system-variables.md#spider_skip_parallel_search) system variable (or the `skip_parallel_search` table parameter) excludes them. The count is kept per connection, so both `SHOW GLOBAL STATUS` and `SHOW SESSION STATUS` show the count for the current connection.
* Scope: Global, Session
* Data Type: `numeric`
* Introduced: [MariaDB 10.3.3](https://app.gitbook.com/s/aEnK0ZXmUbJzqQrTjFyb/community-server/old-releases/10.3/10.3.3)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
