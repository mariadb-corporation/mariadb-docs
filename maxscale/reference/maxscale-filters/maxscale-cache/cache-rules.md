---
description: >-
  How to write cache filter rules in JSON that decide which results the cache
  stores and when it uses them, with qualified names and regexp matching.
---

# MaxScale Cache Rules

The cache filter's rules decide what is cached and when a cached result is used. The rules file is set with the [rules](cache-settings.md#rules) setting.

The caching rules are expressed as a JSON object or as an array of JSON objects.

There are two decisions to be made regarding the caching; in what circumstances should data be stored to the cache and in what circumstances should the data in the cache be used.

Expressed in JSON this looks as follows

```
{
    store: [ ... ],
    use: [ ... ]
}
```

or, in case an array is used, as

```
[
    {
        store: [ ... ],
        use: [ ... ]
    },
    { ... }
]
```

The `store` field specifies in what circumstances data should be stored to the cache and the `use` field specifies in what circumstances the data in the cache should be used. In both cases, the value is a JSON array containing objects.

If an array of rule objects is specified, then, when looking for a rule that matches, the `store` field of each object are evaluated in sequential order until a match is found. Then, the `use` field of that object is used when deciding whether data in the cache should be used.

**From MaxScale 26.10.1,** a rules object may also contain an `exclude`
field that specifies what must never be stored to the cache, and the rules
can be expressed in a third way, as an object with exclude rules that are
common to a number of rules objects. See
[When Not to Store](cache-rules.md#when-not-to-store).

## When to Store

By default, if no rules file have been provided or if the `store` field is missing from the object, the results of all queries will be stored to the cache, subject to `max_resultset_rows` and `max_resultset_size` cache filter parameters.

By providing a `store` field in the JSON object, the decision whether to store the result of a particular query to the cache can be controlled in a more detailed manner. The decision to cache the results of a query can depend upon

* the database,
* the table,
* the column, or
* the query itself.

Each entry in the `store` array is an object containing three fields,

```
{
    "attribute": <string>,
    "op": <string>
    "value": <string>
}
```

where,

* the attribute can be `database`, `table`, `column` or `query`,
* the op can be `=`, `!=`, `like` or `unlike`, and
* the value a string.

If _op_ is `=` or `!=` then _value_ is used as a string; if it is `like` or `unlike`, then _value_ is interpreted as a _pcre2_ regular expression. Note though that if _attribute_ is `database`, `table` or `column`, then the string is interpreted as a name, where a dot `.` denotes qualification or scoping.

The objects in the `store` array are processed in order. If the result of a comparison is _true_, no further processing will be made and the result of the query in question will be stored to the cache.

If the result of the comparison is _false_, then the next object is processed. The process continues until the array is exhausted. If there is no match, then the result of the query is not stored to the cache.

Note that as the query itself is used as the key, although the following queries

```
SELECT * FROM db1.tbl
```

and

```
USE db1;
SELECT * FROM tbl
```

target the same table and produce the same results, they will be cached separately. The same holds for queries like

```
SELECT * FROM tbl WHERE a = 2 AND b = 3;
```

and

```
SELECT * FROM tbl WHERE b = 3 AND a = 2;
```

as well. Although they conceptually are identical, there will be two cache entries.

Note that if a column has been specified in a rule, then a statement will match _irrespective_ of where that particular column appears. For instance, if a rule specifies that the result of statements referring to the column _a_ should be cached, then the following statement will match

```
SELECT a FROM tbl;
```

and so will

```
SELECT b FROM tbl WHERE a > 5;
```

### Qualified Names

When using `=` or `!=` in the rule object in conjunction with `database`,`table` and `column`, the provided string is interpreted as a name, that is, dot (`.`) denotes qualification or scope.

In practice that means that if _attribute_ is `database` then _value_ may not contain a dot, if _attribute_ is `table` then _value_ may contain one dot, used for separating the database and table names respectively, and if _attribute_ is `column` then _value_ may contain one or two dots, used for separating table and column names, or database, table and column names.

Note that if a qualified name is used as a _value_, then all parts of the name must be available for a match. MaxScale may not always be capable of deducing in what table a particular column is. If that is the case, then a value like `tbl.field` may not necessarily be a match even if the field is `field` and the table actually is `tbl`.

### Implication of the default database

If the rules concerns the `database`, then only if the statement refers to _no_ specific database, will the default database be considered.

### Regexp Matching

The string used for matching the regular expression contains as much information as there is available. For instance, in a situation like

```
USE somedb;
SELECT fld FROM tbl;
```

the string matched against the regular expression will be `somedb.tbl.fld`.

### Examples

Cache all queries targeting a particular database.

```
{
    "store": [
        {
            "attribute": "database",
            "op": "=",
            "value": "db1"
        }
    ]
}
```

Cache all queries _not_ targeting a particular table

```
{
    "store": [
        {
            "attribute": "table",
            "op": "!=",
            "value": "tbl1"
        }
    ]
}
```

That will exclude queries targeting table _tbl1_ irrespective of which database it is in. To exclude a table in a particular database, specify the table name using a qualified name.

Note that a statement that refers to several tables matches such a rule if
_any_ of the tables is not _tbl1_. That is, the result of a statement that
joins _tbl1_ with some other table will be stored to the cache. To
reliably prevent the data of a table from being cached, use an
[exclude](cache-rules.md#when-not-to-store) rule.

```
{
    "store": [
        {
            "attribute": "table",
            "op": "!=",
            "value": "db1.tbl1"
        }
    ]
}
```

Cache all queries containing a WHERE clause

```
{
    "store": [
        {
            "attribute": "query",
            "op": "like",
            "value": ".*WHERE.*"
        }
    ]
}
```

Note that this will actually cause all queries that contain WHERE anywhere, to be cached.

## When Not to Store

{% hint style="info" %}
This functionality is available from MaxScale 26.10.1.
{% endhint %}

By providing an `exclude` field in the JSON object, it can be specified
what must never be stored to the cache, irrespective of what the `store`
field specifies.

```
{
    store: [ ... ],
    exclude: [ ... ],
    use: [ ... ]
}
```

The entries in the `exclude` array are objects of the same kind as the
ones in the `store` array, that is, the attribute can be `database`,
`table`, `column` or `query` and the op can be `=`, `!=`, `like` or
`unlike`.

The `exclude` array is processed before the `store` array. The objects are
processed in order and if the result of a comparison is _true_, then the
result of the query will not be stored to the cache, and the cache will
not be consulted either. Only if no object in the `exclude` array matches,
is the `store` array processed.

If the `store` field is missing, then the results of all queries, except
the excluded ones, are stored to the cache.

### Statements Referring to Several Tables

A statement matches a rule if _any_ of the tables it refers to matches.
Consequently, if a table is excluded using `=` or `like`, then all
statements that refer to that table are excluded, also when the table is
joined with other tables or referred to in a subquery.

For the same reason, if `!=` or `unlike` is used, then a statement is
excluded if it refers to at least one table that is different from the
value or that does not match the regular expression. That can be used for
specifying what tables may be cached; a result is stored only if _all_
tables of the statement are allowed ones. Note that if `unlike` is used,
then also statements that do not refer to any table at all are excluded.

### Statements That Cannot Be Parsed

If the `exclude` array contains a rule whose attribute is `database`,
`table` or `column` and MaxScale is not able to fully parse a statement,
then it is not known what the statement accesses. In that case the
statement is excluded.

### Limitations

Only the names that appear in the statement are known to MaxScale. If a
statement refers to a view or calls a stored function, then the tables
accessed by the view or the function are not known and can thus not cause
the statement to be excluded.

A regular expression is case-sensitive, unless it specifies otherwise.
For instance, `(?i)^db1\.tmp_` matches irrespective of the case.

### Common Exclude Rules

If an array of rule objects is used, then the `exclude` field of an object
concerns that object only. If an object excludes a statement, then the
next object in the array is considered and the result will be cached, if
the `store` field of that object matches.

To exclude something irrespective of which rule object matches, the rules
can be expressed as an object that contains an `exclude` field and a
`rules` field, whose value is an array of rule objects.

```
{
    exclude: [ ... ],
    rules: [
        {
            store: [ ... ],
            exclude: [ ... ],
            use: [ ... ]
        },
        { ... }
    ]
}
```

The common `exclude` array is processed first. If it matches, then the
result of the query will not be stored to the cache. Otherwise the rule
objects in the `rules` array are considered in sequential order, as if
they had been specified as an array.

An object that contains a `rules` field may not contain a `store` or a
`use` field.

Note that when the rules are shown, for instance with `maxctrl show
filter`, the common exclude rules are shown as the first rules of the
`exclude` array of each rule object.

### Examples

Cache everything, except queries referring to the table _orders_ or the
table _audit_ of the database _db1_.

```
{
    "exclude": [
        {
            "attribute": "table",
            "op": "=",
            "value": "db1.orders"
        },
        {
            "attribute": "table",
            "op": "=",
            "value": "db1.audit"
        }
    ]
}
```

Cache queries referring to the column _a_, unless they refer to a table
in the database _db1_ whose name starts with _tmp\__, irrespective of
case.

```
{
    "store": [
        {
            "attribute": "column",
            "op": "=",
            "value": "a"
        }
    ],
    "exclude": [
        {
            "attribute": "table",
            "op": "like",
            "value": "(?i)^db1\\.tmp_"
        }
    ]
}
```

Cache only queries where all tables are in the database _db1_.

```
{
    "exclude": [
        {
            "attribute": "table",
            "op": "unlike",
            "value": "^db1\\."
        }
    ]
}
```

Never cache queries referring to the table _orders_, irrespective of
which rule object matches.

```
{
    "exclude": [
        {
            "attribute": "table",
            "op": "=",
            "value": "orders"
        }
    ],
    "rules": [
        {
            "store": [
                {
                    "attribute": "database",
                    "op": "=",
                    "value": "db1"
                }
            ],
            "use": [
                {
                    "attribute": "user",
                    "op": "!=",
                    "value": "admin"
                }
            ]
        },
        {
            "store": [
                {
                    "attribute": "database",
                    "op": "=",
                    "value": "db2"
                }
            ]
        }
    ]
}
```

## When to Use

By default, if no rules file have been provided or if the `use` field is missing from the object, all users may be returned data from the cache.

By providing a `use` field in the JSON object, the decision whether to use data from the cache can be controlled in a more detailed manner. The decision to use data from the cache can depend upon

* the user.

Each entry in the `use` array is an object containing three fields,

```
{
    "attribute": <string>,
    "op": <string>
    "value": <string>
}
```

where,

* the attribute can be `user`,
* the op can be `=`, `!=`, `like` or `unlike`, and
* the value a string.

If _op_ is `=` or `!=` then _value_ is interpreted as a MariaDB account string, that is, `%` means indicates wildcard, but if _op_ is `like` or`unlike` it is simply assumed _value_ is a pcre2 regular expression.

For instance, the following are equivalent:

```
{
    "attribute": "user",
    "op": "=",
    "value": "'bob'@'%'"
}

{
    "attribute": "user",
    "op": "like",
    "value": "bob@.*"
}
```

Note that if _op_ is `=` or `!=` then the usual assumptions apply, that is, a value of `bob` is equivalent with `'bob'@'%'`. If _like_ or _unlike_ is used, then no assumptions apply, but the string is used verbatim as a regular expression.

The objects in the `use` array are processed in order. If the result of a comparison is _true_, no further processing will be made and the data in the cache will be used, subject to the value of `ttl`.

If the result of the comparison is _false_, then the next object is processed. The process continues until the array is exhausted. If there is no match, then data in the cache will not be used.

Note that `use` is relevant only if the query is subject to caching, that is, if all queries are cached or if a query matches a particular rule in the `store` array.

### Examples

Use data from the cache for all users except `admin` (actually `'admin'@'%'`), regardless of what host the `admin` user comes from.

```
{
    "use": [
        {
            "attribute": "user",
            "op": "!=",
            "value": "admin"
        }
    ]
}
```

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
