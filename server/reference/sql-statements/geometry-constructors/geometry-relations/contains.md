---
description: >-
  Synonym for ST_CONTAINS. Checks if the first geometry completely contains the
  second geometry, with no points of the second geometry outside the first.
---

# CONTAINS

## Syntax

```bnf
Contains(g1,g2)
```

## Description

Returns `1` or `0` to indicate whether a geometry `g1` completely contains geometry `g2`.

`CONTAINS()` is a synonym for [ST\_CONTAINS()](st-contains.md). Both functions use object shapes. To compare the bounding rectangles of the geometries, use [MBRContains()](../mbr-minimum-bounding-rectangle/mbrcontains.md).

This tests the opposite relationship to [Within()](within.md).

<sub>_This page is licensed: GPLv2, originally from_</sub> [<sub>_fill\_help\_tables.sql_</sub>](https://github.com/MariaDB/server/blob/main/scripts/fill_help_tables.sql)

{% @marketo/form formId="4316" %}

