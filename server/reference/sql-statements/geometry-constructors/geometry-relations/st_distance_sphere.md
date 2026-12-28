---
description: >-
  Calculates the spherical distance between two points or geometries. Uses a
  spherical earth model to determine the minimum distance in meters.
---

# ST\_DISTANCE\_SPHERE

## Syntax

```bnf
ST_DISTANCE_SPHERE(g1,g2[,r])
```

## Description

Returns the spherical distance in meters between two geometries (point or multipoint) on a sphere. The optional radius _r_ is in meters, must be positive, and defaults to the Earth's radius (6370986 meters) if not specified. If an argument is `NULL`, `NULL` is returned. If an argument is not valid geometry data, error 3037 (`ER_GIS_INVALID_DATA`) is returned. If a geometry is not a Point or MultiPoint, error 3034 (`ER_GIS_UNSUPPORTED_ARGUMENT`) is returned.

## Example

```sql
SET @zenica   = ST_GeomFromText('POINT(17.907743 44.203438)');
SET @sarajevo = ST_GeomFromText('POINT(18.413076 43.856258)');
SELECT ST_Distance_Sphere(@zenica, @sarajevo);
+----------------------------------------+
| ST_Distance_Sphere(@zenica, @sarajevo) |
+----------------------------------------+
|                      55878.59337591705 |
+----------------------------------------+

SELECT ST_Distance_Sphere(@zenica, @sarajevo, 6370986);
+-------------------------------------------------+
| ST_Distance_Sphere(@zenica, @sarajevo, 6370986) |
+-------------------------------------------------+
|                               55878.59337591705 |
+-------------------------------------------------+

SELECT ST_Distance_Sphere(@zenica, @sarajevo, 200);    
+---------------------------------------------+
| ST_Distance_Sphere(@zenica, @sarajevo, 200) |
+---------------------------------------------+
|                           1.754158410516584 |
+---------------------------------------------+
```

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
