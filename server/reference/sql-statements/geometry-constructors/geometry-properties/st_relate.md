---
description: >-
  Tests if two geometries are spatially related according to a given DE-9IM
  intersection matrix pattern.
---

# ST\_RELATE

## Syntax

```bnf
ST_Relate(g1, g2, i)
```

## Description

Returns true if Geometry `g1` is spatially related to Geometry `g2` by testing for intersections between the interior, boundary and exterior of the two geometries as specified by the values in intersection matrix pattern `i`.

The pattern is a string of nine characters. Each one specifies a condition for one intersection:

| Character | Condition |
| --- | --- |
| `T` | The intersection is not empty. |
| `F` | The intersection is empty. |
| `*` | The intersection is not checked. |
| `0`, `1`, `2` | Same as `T`. The dimension of the intersection is not checked. |

If the pattern has a different length or contains any other character (including lowercase letters), the return value is `NULL`.

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
