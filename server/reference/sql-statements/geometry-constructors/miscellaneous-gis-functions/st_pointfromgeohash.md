---
description: >-
  Create a Point geometry from a Geohash. This function decodes a Geohash string
  into a Point object representing the location's center.
---

# ST\_PointFromGeoHash

{% hint style="info" %}
ST\_PointFromGeoHash is available from [MariaDB 12.0](https://app.gitbook.com/s/aEnK0ZXmUbJzqQrTjFyb/community-server/old-releases/12.0/what-is-mariadb-120).
{% endhint %}

## Syntax

```bnf
ST_PointFromGeoHash(geohash, srid)
PointFromGeoHash(geohash, srid)
```

## Description

Takes a given `geohash` string and returns a point where the x is the longitude and the y is the latitude.

The latitude is returned as a numeric value in the interval \[-90, 90]. The longitude is returned as a numeric value in the interval \[-180, 180].

If an argument is NULL, the return value is NULL. If `geohash` is not a valid geohash string, an `ER_WRONG_VALUE_FOR_TYPE` error (1411) is returned. If an argument has the wrong data type, an `ER_GIS_INVALID_DATA` error (3037) is returned.

`ST_PointFromGeoHash()` and `PointFromGeoHash()` are synonyms.

## Examples

```sql
SELECT ST_ASTEXT(ST_POINTFROMGEOHASH("s00twy01mtw037m",0));
+-----------------------------------------------------+
| ST_ASTEXT(ST_POINTFROMGEOHASH("s00twy01mtw037m",0)) |
+-----------------------------------------------------+
| POINT(1 1)                                          |
+-----------------------------------------------------+

SELECT ST_ASTEXT(ST_POINTFROMGEOHASH(ST_GEOHASH(180,90,20),0));
+---------------------------------------------------------+
| ST_ASTEXT(ST_POINTFROMGEOHASH(ST_GEOHASH(180,90,20),0)) |
+---------------------------------------------------------+
| POINT(180 90)                                           |
+---------------------------------------------------------+
```

## See Also

* [ST\_GeoHash](st_geohash.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
