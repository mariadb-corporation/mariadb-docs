---
description: >-
  Validate and optionally return a geometry. This function checks if a geometry
  is valid according to OGC rules; it returns the geometry if valid, or NULL if
  not.
---

# ST\_Validate

{% hint style="info" %}
ST\_Validate is available from [MariaDB 12.0](https://app.gitbook.com/s/aEnK0ZXmUbJzqQrTjFyb/community-server/old-releases/12.0/what-is-mariadb-120).
{% endhint %}

## Syntax

```bnf
ST_Validate(g)
Validate(g)
```

## Description

The function checks that a given geometry is compliant with the Well-Known Binary (WKB) format and Spatial Reference System Identifier (SRID) syntax, and is geometrically valid.

It returns the geometry if it's valid. It returns `NULL` if the argument is `NULL` or the geometry is not geometrically valid. In the following cases, it returns an error:

* The argument is not geometry data (`ER_GIS_INVALID_DATA`, 3037).
* The argument is a [POINT](../geometry-constructors/point.md) whose x coordinate (longitude) is outside the interval (-180, 180], or whose y coordinate (latitude) is outside the interval \[-90, 90]. This applies to any SRID.

For polygons, the function returns interior rings in clockwise order, so the order of their points can differ from the argument.

The function is useful to filter out invalid geometry data.

`ST_Validate()` and `Validate()` are synonyms.

## Examples

A [POINT](../geometry-constructors/point.md) requires both x and y coordinates:

```sql
SELECT ST_ASTEXT(ST_VALIDATE(ST_GeomFromText('POINT(1 0)')));          
+-------------------------------------------------------+
| ST_ASTEXT(ST_VALIDATE(ST_GeomFromText('POINT(1 0)'))) |
+-------------------------------------------------------+
| POINT(1 0)                                            |
+-------------------------------------------------------+

SELECT ST_ASTEXT(ST_VALIDATE(ST_GeomFromText('POINT(1)')));  
+-----------------------------------------------------+
| ST_ASTEXT(ST_VALIDATE(ST_GeomFromText('POINT(1)'))) |
+-----------------------------------------------------+
| NULL                                                |
+-----------------------------------------------------+
```

## See Also

* [Geometry Constructors](../)
* [ST\_AsText](../wkt/st_astext.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
