---
description: >-
  Synonym for ST_EQUALS. Checks if two geometries are spatially equal, meaning
  they contain exactly the same point set.
---

# EQUALS

## Syntax

```bnf
Equals(g1,g2)
```

## Description

Returns `1` or `0` to indicate whether _`g1`_ is spatially equal to _`g2`_.

`EQUALS()` is a synonym for [ST\_EQUALS()](st-equals.md). Both functions use object shapes. To compare the bounding rectangles of the geometries, use [MBREqual()](../mbr-minimum-bounding-rectangle/mbrequal.md).

<sub>_This page is licensed: GPLv2, originally from_</sub> [<sub>_fill\_help\_tables.sql_</sub>](https://github.com/MariaDB/server/blob/main/scripts/fill_help_tables.sql)

{% @marketo/form formId="4316" %}
