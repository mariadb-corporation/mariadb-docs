---
description: >-
  Checks if geometry A is covered by geometry B. Returns 1 if no point of A lies
  outside B, 0 otherwise.
---

# ST\_COVEREDBY

{% hint style="info" %}
ST\_CoveredBy is available from [MariaDB 12.0](https://app.gitbook.com/s/aEnK0ZXmUbJzqQrTjFyb/community-server/old-releases/12.0/what-is-mariadb-120). Don't use it before MariaDB 12.3.2, because it doesn't work correctly there ([MDEV-39449](https://jira.mariadb.org/browse/MDEV-39449)).
{% endhint %}

## Syntax

```bnf
ST_CoveredBy(g1,g2)
CoveredBy(g1,g2)
```

## Description

Returns `1` or `0` to indicate whether geometry _`g1`_ is covered by geometry _`g2`_. Returns `NULL` if an argument is `NULL`.

`ST_CoveredBy()` uses object shapes. To compare the bounding rectangles of the geometries, use [MBRCoveredBy()](../mbr-minimum-bounding-rectangle/mbrcoveredby.md).

`ST_CoveredBy()` and `CoveredBy()` are synonyms.

{% hint style="warning" %}
The function returns `0` if _`g1`_ reaches the border of the bounding rectangle of _`g2`_, even if _`g1`_ is covered by _`g2`_. For example, it returns `0` for two identical geometries. In this case, use [ST\_WITHIN()](st-within.md). See [MDEV-44601](https://jira.mariadb.org/browse/MDEV-44601).
{% endhint %}

## Examples

```sql
SET @g1 = ST_GeomFromText('POINT(5 5)');
SET @g2 = ST_GeomFromText('POLYGON((0 0,0 10,10 10,10 0,0 0))');

SELECT ST_CoveredBy(@g1,@g2);
+-----------------------+
| ST_CoveredBy(@g1,@g2) |
+-----------------------+
|                     1 |
+-----------------------+

SET @g1 = ST_GeomFromText('POINT(5 15)');

SELECT ST_CoveredBy(@g1,@g2);
+-----------------------+
| ST_CoveredBy(@g1,@g2) |
+-----------------------+
|                     0 |
+-----------------------+
```

## See Also

* [ST\_WITHIN](st-within.md)
* [MBRCoveredBy](../mbr-minimum-bounding-rectangle/mbrcoveredby.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
