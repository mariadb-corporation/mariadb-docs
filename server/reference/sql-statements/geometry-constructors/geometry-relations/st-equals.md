---
description: >-
  Checks if two geometries are spatially equal, meaning they contain exactly the
  same point set. Returns 1 if they are equal, 0 otherwise.
---

# ST\_EQUALS

## Syntax

```bnf
ST_EQUALS(g1,g2)
```

## Description

Returns `1` or `0` to indicate whether geometry _`g1`_ is spatially equal to geometry _`g2`_.

`ST_EQUALS()` uses object shapes. [EQUALS()](equals.md) is a synonym. To compare the bounding rectangles of the geometries, use [MBREqual()](../mbr-minimum-bounding-rectangle/mbrequal.md).

## Examples

```sql
SET @g1 = ST_GEOMFROMTEXT('LINESTRING(174 149, 176 151)');

SET @g2 = ST_GEOMFROMTEXT('LINESTRING(176 151, 174 149)');

SELECT ST_EQUALS(@g1,@g2);
+--------------------+
| ST_EQUALS(@g1,@g2) |
+--------------------+
|                  1 |
+--------------------+
```

```sql
SET @g1 = ST_GEOMFROMTEXT('POINT(0 2)');

SET @g2 = ST_GEOMFROMTEXT('POINT(2 0)');

SELECT ST_EQUALS(@g1,@g2);
+--------------------+
| ST_EQUALS(@g1,@g2) |
+--------------------+
|                  0 |
+--------------------+
```

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
