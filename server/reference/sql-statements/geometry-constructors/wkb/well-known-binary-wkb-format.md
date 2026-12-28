---
description: >-
  Understand the standard binary format for geometry. This overview explains how
  WKB represents spatial data types for storage and exchange.
---

# Well-Known Binary (WKB) Format

WKB stands for Well-Known Binary, a format for representing geographical and geometrical data.

WKB uses 1-byte unsigned integers, 4-byte unsigned integers, and 8-byte double-precision numbers.

* The first byte indicates the byte order. 00 for big endian, or 01 for little endian.
* The next 4 bytes indicate the geometry type. Values from 1 to 7 indicate whether the type is Point, LineString, Polygon, MultiPoint, MultiLineString, MultiPolygon, or GeometryCollection respectively.
* The 8-byte floats represent the coordinates.

Take the following example, a sequence of 21 bytes each represented by two hex digits:

```
000000000140000000000000004010000000000000
```

It consists of the following parts:

| Bytes | Hex digits | Meaning |
| --- | --- | --- |
| 1 | `00` | It's big endian. |
| 2 - 5 | `00000001` | It's a POINT. |
| 6 - 13 | `4000000000000000` | The X coordinate is 2.0. |
| 14 - 21 | `4010000000000000` | The Y coordinate is 4.0. |

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
