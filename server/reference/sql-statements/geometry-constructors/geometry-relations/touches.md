---
description: >-
  Synonym for ST_TOUCHES. Checks if two geometries touch at their boundaries
  without their interiors intersecting.
---

# TOUCHES

## Syntax

```bnf
Touches(g1,g2)
```

## Description

Returns `1` or `0` to indicate whether `g1` spatially touches `g2`. Two geometries spatially touch if the interiors of the geometries do not intersect, but the boundary of one of the geometries intersects either the boundary or the interior of the other.

`TOUCHES()` is a synonym for [ST\_TOUCHES()](st-touches.md). Both functions use object shapes. [MBRTouches()](../mbr-minimum-bounding-rectangle/mbrtouches.md) is another synonym.

<sub>_This page is licensed: GPLv2, originally from_</sub> [<sub>_fill\_help\_tables.sql_</sub>](https://github.com/MariaDB/server/blob/main/scripts/fill_help_tables.sql)

{% @marketo/form formId="4316" %}
