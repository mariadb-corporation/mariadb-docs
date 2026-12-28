---
description: >-
  Understand the Well-Known Text (WKT) format. This section describes the
  standard ASCII representation for exchanging geometric data.
---

# WKT Definition

## Description

The Well-Known Text (WKT) representation of Geometry is designed to exchange geometry data in ASCII form. Examples of the basic geometry types include:

| Geometry Types                                                       |
| -------------------------------------------------------------------- |
| [POINT](../geometry-constructors/point.md)                           |
| [LINESTRING](../geometry-constructors/linestring.md)                 |
| [POLYGON](../geometry-constructors/polygon.md)                       |
| [MULTIPOINT](../geometry-constructors/multipoint.md)                 |
| [MULTILINESTRING](../geometry-constructors/multilinestring.md)       |
| [MULTIPOLYGON](../geometry-constructors/multipolygon.md)             |
| [GEOMETRYCOLLECTION](../geometry-constructors/geometrycollection.md) |
| [GEOMETRY](../../../sql-structure/geometry/geometry-types.md)        |

`GEOMETRY` is the general type for all of the others. It has no WKT representation of its own.

## See Also

* [Geometry Types](../../../sql-structure/geometry/geometry-types.md)

<sub>_This page is licensed: GPLv2, originally from_</sub> [<sub>_fill\_help\_tables.sql_</sub>](https://github.com/MariaDB/server/blob/main/scripts/fill_help_tables.sql)

{% @marketo/form formId="4316" %}
