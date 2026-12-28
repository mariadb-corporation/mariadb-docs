---
description: >-
  Complete EXPLAIN statement reference: SELECT/UPDATE/DELETE syntax, EXTENDED
  and PARTITIONS options, FORMAT=JSON output, EXPLAIN FOR CONNECTION usage.
---

# EXPLAIN

## Syntax

```bnf
{EXPLAIN | DESCRIBE | DESC} tbl_name [col_name | wildcard]
```

or

```sql
{EXPLAIN | DESCRIBE | DESC} [EXTENDED [ALL] | PARTITIONS | FORMAT={JSON | TRADITIONAL}]
  {SELECT select_options | INSERT insert_options | REPLACE replace_options
   | UPDATE update_options | DELETE delete_options}
```

or

```sql
EXPLAIN [FORMAT=JSON] FOR CONNECTION <connection_id>
```

## Overview

The `EXPLAIN` statement can be used either as a synonym for [DESCRIBE](../describe.md), or as a way to obtain information about how MariaDB executes a `SELECT` (including `SELECT ... INTO`), `INSERT`, `REPLACE`, `UPDATE`, or `DELETE` statement:

* `'EXPLAIN tbl_name'` is synonymous with [DESCRIBE](../describe.md) or [SHOW COLUMNS ... FROM _mytable_](../show/show-columns.md).
* When you precede one of these statements with the keyword `EXPLAIN` (or its synonyms `DESCRIBE` and `DESC`), MariaDB displays information from the optimizer about the query execution plan. That is, MariaDB explains how it would process the statement, including information about how tables are joined and in which order. `EXPLAIN EXTENDED` can be used to provide additional information.
* `FORMAT=JSON` produces the plan [in JSON form](explain-format-json.md). `FORMAT=TRADITIONAL` is the default tabular output.
* `EXPLAIN PARTITIONS` is useful only when examining queries involving partitioned tables. For details, see [Partition pruning and selection](../../../../server-usage/partitioning-tables/partition-pruning-and-selection.md).
* The [ANALYZE statement](analyze-statement.md) is similar to `EXPLAIN`, but it runs the query rather than only estimating the execution path. Hence, the `ANALYZE` statement provides both estimated and real execution statistics. This includes the `r_rows` and `r_filtered` columns, which reflect the actual number of rows evaluated and filtered during query execution.
* `EXPLAIN` output can be printed in the [slow query log](../../../../server-management/server-monitoring-logs/slow-query-log/). See [EXPLAIN in the Slow Query Log](../../../../server-management/server-monitoring-logs/slow-query-log/explain-in-the-slow-query-log.md) for details.
* `EXPLAIN FOR CONNECTION` is an alias for `SHOW EXPLAIN FOR`.

[SHOW EXPLAIN](../show/show-explain.md) shows the output of a running statement. In some cases, its output can be closer to reality than `EXPLAIN`.

The [ANALYZE statement](analyze-statement.md) runs a statement and returns information about its execution plan. It also shows additional columns, to check how much the optimizer's estimation about filtering and found rows are close to reality.

There is an online [EXPLAIN Analyzer](../../../../clients-and-utilities/analyzing-tools/explain-analyzer.md) that you can use to share `EXPLAIN` and `EXPLAIN EXTENDED` output with others.

`EXPLAIN` can acquire metadata locks in the same way that `SELECT` does, as it needs to know table metadata and, sometimes, data as well.

## A Simple Example

Before the individual columns are described, here is what `EXPLAIN` output looks like for a simple two-table join. Reading a whole plan first makes the column-by-column reference below easier to follow. Here `t0` holds 10 rows and `t1` has a unique index on column `a`:

```sql
EXPLAIN SELECT t0.a, t1.b FROM t0, t1 WHERE t0.a = t1.a;
```

```
+------+-------------+-------+--------+---------------+------+---------+-----------+------+-------------+
| id   | select_type | table | type   | possible_keys | key  | key_len | ref       | rows | Extra       |
+------+-------------+-------+--------+---------------+------+---------+-----------+------+-------------+
|    1 | SIMPLE      | t0    | ALL    | NULL          | NULL | NULL    | NULL      | 10   | Using where |
|    1 | SIMPLE      | t1    | eq_ref | a             | a    | 5       | test.t0.a | 1    |             |
+------+-------------+-------+--------+---------------+------+---------+-----------+------+-------------+
```

The rows are listed in join order, top to bottom. MariaDB scans all of `t0` (`type: ALL`, 10 rows), and for each row it looks up the single matching row in `t1` through the unique `a` index (`type: eq_ref`, 1 row); the `ref` column shows that the lookup value comes from `test.t0.a`. The columns shown here are described in the next section.

## Columns in EXPLAIN ... SELECT

| Column name    | Description                                                                                         |
| -------------- | --------------------------------------------------------------------------------------------------- |
| id             | Sequence number that shows in which order tables are joined.                                        |
| select\_type   | What kind of `SELECT` the table comes from.                                                         |
| table          | Alias name of table. Materialized temporary tables for sub queries are named `<subquery#>`          |
| type           | How rows are found from the table (join type).                                                      |
| possible\_keys | keys in table that could be used to find rows in the table                                          |
| key            | The name of the key that is used to retrieve rows. `NULL` means no key was used.                    |
| key\_len       | How many bytes of the key that was used (shows if we are using only parts of the multi-column key). |
| ref            | The reference that is used as the key value.                                                        |
| rows           | An estimate of how many rows we will find in the table for each key lookup.                         |
| Extra          | Extra information about this join.                                                                  |

Here are descriptions of the values for some of the more complex columns in `EXPLAIN ... SELECT`:

### Select\_type Column

The `select_type` column can have the following values:

| Value                | Description                                                                                                                                                                                     | Comment                                                                                                                                                                              |
| -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| DEPENDENT SUBQUERY   | The `SUBQUERY` is `DEPENDENT`.                                                                                                                                                                  |                                                                                                                                                                                      |
| DEPENDENT UNION      | The `UNION` is `DEPENDENT`.                                                                                                                                                                     |                                                                                                                                                                                      |
| DERIVED              | The `SELECT` is `DERIVED` from the `PRIMARY`.                                                                                                                                                   |                                                                                                                                                                                      |
| INSERT | The statement is an `INSERT` or `REPLACE`. This row shows the table that rows are inserted into. | |
| MATERIALIZED         | The `SUBQUERY` is [MATERIALIZED](../../../../ha-and-performance/optimization-and-tuning/query-optimizations/optimization-strategies/semi-join-materialization-strategy.md).                     | Materialized tables will be populated at first access and will be accessed by the primary key (= one key lookup). Number of rows in `EXPLAIN` shows the cost of populating the table |
| PRIMARY              | The `SELECT` is in the outermost query, but there is also a `SUBQUERY` within it.                                                                                                               |                                                                                                                                                                                      |
| SIMPLE               | It is a simple `SELECT` query without any `SUBQUERY` or `UNION`.                                                                                                                                |                                                                                                                                                                                      |
| SUBQUERY             | The `SELECT` is a `SUBQUERY` of the `PRIMARY`.                                                                                                                                                  |                                                                                                                                                                                      |
| UNCACHEABLE SUBQUERY | The `SUBQUERY` is `UNCACHEABLE`.                                                                                                                                                                |                                                                                                                                                                                      |
| UNCACHEABLE UNION    | The `UNION` is `UNCACHEABLE`.                                                                                                                                                                   |                                                                                                                                                                                      |
| UNION                | The `SELECT` is a `UNION` of the `PRIMARY`.                                                                                                                                                     |                                                                                                                                                                                      |
| UNION RESULT         | The result of the `UNION`.                                                                                                                                                                      |                                                                                                                                                                                      |
| LATERAL DERIVED      | The `SELECT` uses a [Lateral Derived optimization](../../../../ha-and-performance/optimization-and-tuning/query-optimizations/optimizations-for-derived-tables/lateral-derived-optimization.md) |                                                                                                                                                                                      |
| PUSHED SELECT        | The whole `SELECT` was pushed down to the storage engine, so there is no server-side plan.                                                                                                      | See [Understanding and Influencing Optimizer Decisions](../../../../ha-and-performance/optimization-and-tuning/understanding-and-influencing-optimizer-decisions.md).                |
| PUSHED DERIVED       | The derived table was pushed down to the storage engine.                                                                                                                                        | See [Understanding and Influencing Optimizer Decisions](../../../../ha-and-performance/optimization-and-tuning/understanding-and-influencing-optimizer-decisions.md).                |
| PUSHED UPDATE        | A multi-table `UPDATE` was pushed down to the storage engine as a whole. Shown from MariaDB 13.2.1.                                                                                             | See [Pushdown of multi-table UPDATE and DELETE](../../../../server-usage/storage-engines/federatedx-storage-engine/about-federatedx.md#pushdown-of-multi-table-update-and-delete). |
| PUSHED DELETE        | A multi-table `DELETE` was pushed down to the storage engine as a whole. Shown from MariaDB 13.2.1.                                                                                             | See [Pushdown of multi-table UPDATE and DELETE](../../../../server-usage/storage-engines/federatedx-storage-engine/about-federatedx.md#pushdown-of-multi-table-update-and-delete). |

### Type Column

This column contains information on how the table is accessed.

| Value                | Description                                                                                                                                                                                                                                                                                                         |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ALL                  | A full table scan is done for the table (all rows are read). This is bad if the table is large and the table is joined against a previous table! This happens when the optimizer could not find any usable index to access rows.                                                                                    |
| const                | There is only one possibly matching row in the table. The row is read before the optimization phase and all columns in the table are treated as constants.                                                                                                                                                          |
| eq\_ref              | A unique index is used to find the rows. This is the best possible plan to find the row.                                                                                                                                                                                                                            |
| access\_type\|filter | The join type is combined with the [Rowid Filtering Optimization](../../../../ha-and-performance/optimization-and-tuning/query-optimizations/rowid-filtering-optimization.md): `ref\|filter`, `eq_ref\|filter`, `range\|filter`. `filter` never appears alone. See [Rowid Filter Notation](#rowid-filter-notation). |
| fulltext             | A fulltext index is used to access the rows.                                                                                                                                                                                                                                                                        |
| index\_merge         | A 'range' access is done for several index and the found rows are merged. The key column shows which keys are used.                                                                                                                                                                                                 |
| index\_subquery      | This is similar as ref, but used for sub queries that are transformed to key lookups.                                                                                                                                                                                                                               |
| index                | A full scan over the used index. Better than `ALL` but still bad if index is large and the table is joined against a previous table.                                                                                                                                                                                |
| range                | The table will be accessed with a key over one or more value ranges.                                                                                                                                                                                                                                                |
| ref\_or\_null        | Like 'ref' but in addition another search for the 'null' value is done if the first value was not found. This happens usually with sub queries.                                                                                                                                                                     |
| ref                  | A non unique index or prefix of an unique index is used to find the rows. Good if the prefix doesn't match many rows.                                                                                                                                                                                               |
| system               | The table has 0 or 1 rows.                                                                                                                                                                                                                                                                                          |
| unique\_subquery     | This is similar as eq\_ref, but used for sub queries that are transformed to key lookups                                                                                                                                                                                                                            |

### Extra Column

This column consists of one or more of the following values, separated by ';'

_Note that some of these values are detected after the optimization phase._

The optimization phase can do the following changes to the `WHERE` clause:

* Add the expressions from the `ON` and `USING` clauses to the `WHERE` clause.
* Constant propagation: If there is `column=constant`, replace all column instances with this constant.
* Replace all columns from '`const`' tables with their values.
* Remove the used key columns from the `WHERE` (as this will be tested as part of the key lookup).
* Remove impossible constant sub expressions. For example `WHERE '(a=1 and a=2) OR b=1'` becomes `'b=1'`.
* Replace columns with other columns that has identical values: Example: `WHERE` `a=b` and `a=c` may be treated as `'WHERE a=b and a=c and b=c'`.
* Add extra conditions to detect impossible row conditions earlier. This happens mainly with `OUTER JOIN` where we in some cases add detection of `NULL` values in the `WHERE` (Part of '`Not exists`' optimization). This can cause an unexpected '`Using where`' in the Extra column.
* For each table level we remove expressions that have already been tested when we read the previous row. Example: When joining tables `t1` with `t2` using the following `WHERE 't1.a=1 and t1.a=t2.b'`, we don't have to test `'t1.a=1'` when checking rows in `t2` as we already know that this expression is true.

| Value                                                | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| ---------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Const row not found                                  | The table was a system table (a table with should exactly one row), but no row was found.                                                                                                                                                                                                                                                                                                                                                                            |
| Distinct                                             | If distinct optimization (remove duplicates) was used. This is marked only for the last table in the `SELECT`.                                                                                                                                                                                                                                                                                                                                                       |
| Full scan on NULL key                                | The table is a part of the sub query and if the value that is used to match the sub query will be `NULL`, we will do a full table scan.                                                                                                                                                                                                                                                                                                                              |
| Impossible HAVING                                    | The used `HAVING` clause is always false so the `SELECT` will return no rows.                                                                                                                                                                                                                                                                                                                                                                                        |
| Impossible WHERE noticed after reading const tables. | The used `WHERE` clause is always false so the `SELECT` will return no rows. This case was detected after we had read all 'const' tables and used the column values as constant in the `WHERE` clause. For example: `WHERE const_column=5 and const_column` had a value of 4.                                                                                                                                                                                        |
| Impossible WHERE                                     | The used `WHERE` clause is always false so the `SELECT` will return no rows. For example: `WHERE 1=2`                                                                                                                                                                                                                                                                                                                                                                |
| No matching min/max row                              | During early optimization of `MIN()`/`MAX()` values it was detected that no row could match the `WHERE` clause. The `MIN()`/`MAX()` function will return `NULL`.                                                                                                                                                                                                                                                                                                     |
| no matching row in const table                       | The table was a const table (a table with only one possible matching row), but no row was found.                                                                                                                                                                                                                                                                                                                                                                     |
| No tables used                                       | The `SELECT` was a sub query that did not use any tables. For example a there was no `FROM` clause or a `FROM DUAL` clause.                                                                                                                                                                                                                                                                                                                                          |
| Not exists                                           | Stop searching after more row if we find one single matching row. This optimization is used with `LEFT JOIN` where one is explicitly searching for rows that doesn't exists in the `LEFT JOIN TABLE`. Example: `SELECT * FROM t1 LEFT JOIN t2 on (...) WHERE t2.not_null_column IS NULL`. As `t2.not_null_column` can only be `NULL` if there was no matching row for on condition, we can stop searching if we find a single matching row.                          |
| Open\_frm\_only                                      | For information\_schema tables. Only the frm (table definition file was opened) was opened for each matching row.                                                                                                                                                                                                                                                                                                                                                    |
| Open\_full\_table                                    | For information\_schema tables. A full table open for each matching row is done to retrieve the requested information. (Slow)                                                                                                                                                                                                                                                                                                                                        |
| Range checked for each record (index map: ...)       | This only happens when there was no good default index to use but there may some index that could be used when we can treat all columns from previous table as constants. For each row combination the optimizer will decide which index to use (if any) to fetch a row from this table. This is not fast, but faster than a full table scan that is the only other choice. The index map is a bitmask that shows which index are considered for each row condition. |
| Scanned 0/1/all databases                            | For information\_schema tables. Shows how many times we had to do a directory scan.                                                                                                                                                                                                                                                                                                                                                                                  |
| Select tables optimized away                         | All tables in the join was optimized away. This happens when we are only using `COUNT(*)`, `MIN()` and `MAX()` functions in the `SELECT` and we where able to replace all of these with constants.                                                                                                                                                                                                                                                                   |
| Skip\_open\_table                                    | For information\_schema tables. The queried table didn't need to be opened.                                                                                                                                                                                                                                                                                                                                                                                          |
| Unique row not found                                 | The table was detected to be a const table (a table with only one possible matching row) during the early optimization phase, but no row was found.                                                                                                                                                                                                                                                                                                                  |
| Using filesort                                       | Filesort is needed to resolve the query. This means an extra phase where we first collect all columns to sort, sort them with a disk based merge sort and then use the sorted set to retrieve the rows in sorted order. If the column set is small, we store all the columns in the sort file to not have to go to the database to retrieve them again.                                                                                                              |
| Using index                                          | Only the index is used to retrieve the needed information from the table. There is no need to perform an extra seek to retrieve the actual record.                                                                                                                                                                                                                                                                                                                   |
| Using index condition                                | Like 'Using where' but the where condition is pushed down to the table engine for internal optimization at the index level.                                                                                                                                                                                                                                                                                                                                          |
| Using index condition(BKA)                           | Like 'Using index condition' but in addition we use batch key access to retrieve rows.                                                                                                                                                                                                                                                                                                                                                                               |
| Using index for group-by                             | The index is being used to resolve a `GROUP BY` or `DISTINCT` query. The rows are not read. This is very efficient if the table has a lot of identical index entries as duplicates are quickly jumped over.                                                                                                                                                                                                                                                          |
| Using intersect(...)                                 | For index\_merge joins. Shows which index are part of the intersect.                                                                                                                                                                                                                                                                                                                                                                                                 |
| Using join buffer                                    | We store previous row combinations in a row buffer to be able to match each row against all of the rows combinations in the join buffer at one go.                                                                                                                                                                                                                                                                                                                   |
| Using rowid filter                                   | A [rowid filter](#rowid-filter-notation) built from a second index is checked before rows are read from the table.                                                                                                                                                                                                                                                                                                                                    |
| Using sort\_union(...)                               | For index\_merge joins. Shows which index are part of the union.                                                                                                                                                                                                                                                                                                                                                                                                     |
| Using temporary                                      | A temporary table is created to hold the result. This typically happens if you are using `GROUP BY`, `DISTINCT` or `ORDER BY`.                                                                                                                                                                                                                                                                                                                                       |
| Using where                                          | A `WHERE` expression (in additional to the possible key lookup) is used to check if the row should be accepted. If you don't have 'Using where' together with a join type of `ALL`, you are probably doing something wrong!                                                                                                                                                                                                                                          |
| Using where; FirstMatch(_mytable_)                   | When one matching record combination has been found, shortcut the execution and jump back to the _mytable_ table. See [this page](../../../../ha-and-performance/optimization-and-tuning/query-optimizations/optimization-strategies/firstmatch-strategy.md) for details on the `FirstMatch` Strategy.                                                                                                                                                               |
| Using where with pushed condition                    | Like 'Using where' but the where condition is pushed down to the table engine for internal optimization at the row level.                                                                                                                                                                                                                                                                                                                                            |
| Using buffer                                         | The `UPDATE` statement will first buffer the rows, and then run the updates, rather than do updates on the fly. See [Using Buffer UPDATE Algorithm](using-buffer-update-algorithm.md) for a detailed explanation.                                                                                                                                                                                                                                                    |

### Rowid Filter Notation

When the optimizer applies the [Rowid Filtering Optimization](../../../../ha-and-performance/optimization-and-tuning/query-optimizations/rowid-filtering-optimization.md), it adds no row of its own to the `EXPLAIN` output. Instead, it annotates the row of the table the filter applies to:

| Column   | Example value                | Meaning                                                                                                      |
| -------- | ---------------------------- | ------------------------------------------------------------------------------------------------------------ |
| type     | `ref\|filter`                | The join type used for the lookup, followed by the literal `filter`.                                         |
| key      | `i_l_orderkey\|i_l_shipdate` | The key used for the lookup, followed by the key the filter was built from.                                   |
| key\_len | `4\|4`                       | The key length used from each of those two indexes. Tabular `EXPLAIN` only — `FORMAT=JSON` does not show it.  |
| rows     | `4 (2%)`                     | The row estimate, followed by the selectivity the optimizer expects from the filter. In this case the server expects to find 4 rows in the table and 4\*0.02 = 0.08 rows to be accepted on average. |
| Extra    | `Using rowid filter`         | Added to the values already listed for the row.                                                              |

The selectivity percentage in the `rows` column is shown only when a rowid filter is actually applied to that table; rows without a filter show the plain row estimate with no percentage.

{% hint style="info" %}
**Selectivity** is the fraction of a table's rows that a condition is expected to match, expressed here as a percentage. A filter with 2% selectivity is expected to accept 2 rows in every 100 — the lower the percentage, the more selective the filter, and the more work it saves. For a rowid filter the optimizer computes it as the number of rows its index range scan is estimated to match, divided by the total number of rows in the table.
{% endhint %}

For example, with the `dbt3_s001` dataset, the row for `lineitem` reads:

```sql
EXPLAIN SELECT o_orderkey, l_linenumber, l_shipdate, o_totalprice
  FROM orders JOIN lineitem ON o_orderkey=l_orderkey
  WHERE l_shipdate BETWEEN '1997-01-01' AND '1997-01-31'
    AND o_totalprice BETWEEN 200000 AND 230000\G
```

```
*************************** 2. row ***************************
           id: 1
  select_type: SIMPLE
        table: lineitem
         type: ref|filter
possible_keys: PRIMARY,i_l_shipdate,i_l_orderkey,i_l_orderkey_quantity
          key: i_l_orderkey|i_l_shipdate
      key_len: 4|4
          ref: dbt3_s001.orders.o_orderkey
         rows: 4 (2%)
        Extra: Using where; Using rowid filter
```

The filter here was built from `i_l_shipdate`; only rows it accepts are read from `lineitem`.

{% hint style="warning" %}
The percentage is rounded to a whole number, so a highly selective filter can display `(0%)`. This means the optimizer expects the filter to accept fewer than 0.5% of the rows.
{% endhint %}

The [ANALYZE statement](analyze-statement.md#rowid-filter-notation) annotates `r_rows` the same way, but its percentage is the selectivity actually observed during execution rather than the estimate.

[EXPLAIN FORMAT=JSON](explain-format-json.md) does not use this notation. It reports the filter as a `rowid_filter` object instead, with the expected selectivity in a `selectivity_pct` member.

Rowid filtering is controlled by the `rowid_filter` flag in [optimizer\_switch](../../../../server-management/variables-and-modes/server-system-variables.md#optimizer_switch) and is enabled by default.

## EXPLAIN EXTENDED

The `EXTENDED` keyword adds another column, _filtered_, to the output. This is a percentage estimate of the table rows that will be filtered by the condition.

An `EXPLAIN EXTENDED` will always throw a warning, as it adds extra _Message_ information to a subsequent [SHOW WARNINGS](../show/show-warnings.md) statement. This includes what the `SELECT` query would look like after optimizing and rewriting rules are applied and how the optimizer qualifies columns and tables.

With `EXPLAIN EXTENDED ALL`, the message also shows the nesting level of each `SELECT`. For example, `/* select#2/1 */` marks the second `SELECT`, at nesting level 1.

## Examples

As synonym for `DESCRIBE` or `SHOW COLUMNS FROM`:

```sql
DESCRIBE city;
+------------+----------+------+-----+---------+----------------+
| Field      | Type     | Null | Key | Default | Extra          |
+------------+----------+------+-----+---------+----------------+
| Id         | int(11)  | NO   | PRI | NULL    | auto_increment |
| Name       | char(35) | YES  |     | NULL    |                |
| Country    | char(3)  | NO   | UNI |         |                |
| District   | char(20) | YES  | MUL |         |                |
| Population | int(11)  | YES  |     | NULL    |                |
+------------+----------+------+-----+---------+----------------+
```

A simple set of examples to see how `EXPLAIN` can identify poor index usage:

```sql
CREATE TABLE IF NOT EXISTS `employees_example` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `first_name` varchar(30) NOT NULL,
  `last_name` varchar(40) NOT NULL,
  `position` varchar(25) NOT NULL,
  `home_address` varchar(50) NOT NULL,
  `home_phone` varchar(12) NOT NULL,
  `employee_code` varchar(25) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `employee_code` (`employee_code`),
  KEY `first_name` (`first_name`,`last_name`)
) ENGINE=Aria;

INSERT INTO `employees_example` 
  (`first_name`, `last_name`, `position`, `home_address`, `home_phone`, `employee_code`)
  VALUES
  ('Mustapha', 'Mond', 'Chief Executive Officer', '692 Promiscuous Plaza', '326-555-3492', 'MM1'),
  ('Henry', 'Foster', 'Store Manager', '314 Savage Circle', '326-555-3847', 'HF1'),
  ('Bernard', 'Marx', 'Cashier', '1240 Ambient Avenue', '326-555-8456', 'BM1'),
  ('Lenina', 'Crowne', 'Cashier', '281 Bumblepuppy Boulevard', '328-555-2349', 'LC1'),
  ('Fanny', 'Crowne', 'Restocker', '1023 Bokanovsky Lane', '326-555-6329', 'FC1'),
  ('Helmholtz', 'Watson', 'Janitor', '944 Soma Court', '329-555-2478', 'HW1');

SHOW INDEXES FROM employees_example;
+-------------------+------------+---------------+--------------+---------------+-----------+-------------+----------+--------+------+------------+---------+---------------+
| Table             | Non_unique | Key_name      | Seq_in_index | Column_name   | Collation | Cardinality | Sub_part | Packed | Null | Index_type | Comment | Index_comment |
+-------------------+------------+---------------+--------------+---------------+-----------+-------------+----------+--------+------+------------+---------+---------------+
| employees_example |          0 | PRIMARY       |            1 | id            | A         |           7 |     NULL | NULL   |      | BTREE      |         |               |
| employees_example |          0 | employee_code |            1 | employee_code | A         |           7 |     NULL | NULL   |      | BTREE      |         |               |
| employees_example |          1 | first_name    |            1 | first_name    | A         |        NULL |     NULL | NULL   |      | BTREE      |         |               |
| employees_example |          1 | first_name    |            2 | last_name     | A         |        NULL |     NULL | NULL   |      | BTREE      |         |               |
+-------------------+------------+---------------+--------------+---------------+-----------+-------------+----------+--------+------+------------+---------+---------------+
```

`SELECT` on a primary key:

```sql
EXPLAIN SELECT * FROM employees_example WHERE id=1;
+------+-------------+-------------------+-------+---------------+---------+---------+-------+------+-------+
| id   | select_type | table             | type  | possible_keys | key     | key_len | ref   | rows | Extra |
+------+-------------+-------------------+-------+---------------+---------+---------+-------+------+-------+
|    1 | SIMPLE      | employees_example | const | PRIMARY       | PRIMARY | 4       | const | 1    |       |
+------+-------------+-------------------+-------+---------------+---------+---------+-------+------+-------+
```

The type is _const_, which means that only one possible result could be returned.\
Now, returning the same record but searching by their phone number:

```sql
EXPLAIN SELECT * FROM employees_example WHERE home_phone='326-555-3492';
+------+-------------+-------------------+------+---------------+------+---------+------+------+-------------+
| id   | select_type | table             | type | possible_keys | key  | key_len | ref  | rows | Extra       |
+------+-------------+-------------------+------+---------------+------+---------+------+------+-------------+
|    1 | SIMPLE      | employees_example | ALL  | NULL          | NULL | NULL    | NULL | 6    | Using where |
+------+-------------+-------------------+------+---------------+------+---------+------+------+-------------+
```

Here, the type is _All_, which means no index could be used. Looking at the rows count, a full table scan (all six rows) had to be performed in order to retrieve the record. If it's a requirement to search by phone number, an index will have to be created.

[SHOW EXPLAIN](../show/show-explain.md) example:

```sql
SHOW EXPLAIN FOR 1;
+------+-------------+-------+-------+---------------+------+---------+------+---------+-------------+
| id   | select_type | table | type  | possible_keys | key  | key_len | ref  | rows    | Extra       |
+------+-------------+-------+-------+---------------+------+---------+------+---------+-------------+
|    1 | SIMPLE      | tbl   | index | NULL          | a    | 5       | NULL | 1000107 | Using index |
+------+-------------+-------+-------+---------------+------+---------+------+---------+-------------+
1 row in set, 1 warning (0.00 sec)
```

### Example of `ref_or_null` Optimization

```sql
SELECT * FROM table_name
  WHERE key_column=expr OR key_column IS NULL;
```

`ref_or_null` is something that often happens when you use subqueries with `NOT IN` as then one has to do an extra check for `NULL` values if the first value didn't have a matching row.

## See Also

* [ANALYZE Statement](analyze-statement.md)
* [SHOW EXPLAIN](../show/show-explain.md)
* [Ignored Indexes](../../../../ha-and-performance/optimization-and-tuning/optimization-and-indexes/ignored-indexes.md)

<sub>_This page is licensed: GPLv2, originally from_</sub> [<sub>_fill\_help\_tables.sql_</sub>](https://github.com/MariaDB/server/blob/main/scripts/fill_help_tables.sql)

{% @marketo/form formId="4316" %}
