---
description: >-
  An overview of GIS support in MariaDB Server: the OpenGIS standard, supported
  storage engines, the function categories, and the release that added each
  later feature.
---

# GIS Features

GIS stands for [Geographic Information System](https://en.wikipedia.org/wiki/Geographic_information_system).

MariaDB Server operates on spatial data based on the OpenGIS standards, particularly the [OpenGIS SFS](https://www.opengeospatial.org/standards/sfs) (Simple feature access, SQL option).

Initial support was based on version 05-134 of the standard. MariaDB implements a subset of the 'SQL with Geometry Types' environment proposed by the OGC. And the SQL environment was extended with a set of geometry types. See [Geometry Types](geometry-types.md) for the types MariaDB supports.

## Storage Engines and Indexes

Spatial columns and the spatial functions are available for [Aria](../../../server-usage/storage-engines/aria/), [MyISAM](../../../server-usage/storage-engines/myisam-storage-engine/), [InnoDB](../../../server-usage/storage-engines/innodb/), and [ARCHIVE](../../../server-usage/storage-engines/archive.md) tables.

[SPATIAL indexes](spatial-index.md) are supported on Aria, MyISAM, and InnoDB tables. InnoDB supports them from MariaDB 10.2.2.

## Spatial Functions

The spatial functions are grouped into the following categories:

| Category                                                                                                                 | What it covers                                                                                                   |
| ------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------- |
| [Geometry Constructors](../../sql-statements/geometry-constructors/geometry-constructors/)                               | Create geometries, and produce new geometries from existing ones, such as `ST_BUFFER`, `ST_UNION`, and `ST_INTERSECTION`. |
| [Geometry Properties](../../sql-statements/geometry-constructors/geometry-properties/)                                   | Return properties of a geometry, such as its type, dimension, envelope, and SRID.                                |
| [Geometry Relations](../../sql-statements/geometry-constructors/geometry-relations/)                                     | Test how two geometries relate, such as `ST_CONTAINS`, `ST_INTERSECTS`, and `ST_WITHIN`, and measure distance.   |
| [LineString Properties](../../sql-statements/geometry-constructors/linestring-properties/)                               | Properties of `LINESTRING` geometries.                                                                           |
| [Point Properties](../../sql-statements/geometry-constructors/point-properties/)                                         | Properties of `POINT` geometries.                                                                                |
| [Polygon Properties](../../sql-statements/geometry-constructors/polygon-properties/)                                     | Properties of `POLYGON` geometries.                                                                              |
| [MBR (Minimum Bounding Rectangle)](../../sql-statements/geometry-constructors/mbr-minimum-bounding-rectangle/)           | Compare the minimum bounding rectangles of geometries.                                                           |
| [WKB](../../sql-statements/geometry-constructors/wkb/)                                                                   | Convert geometries to and from Well-Known Binary.                                                                |
| [Miscellaneous GIS functions](../../sql-statements/geometry-constructors/miscellaneous-gis-functions/)                   | Other spatial functions, such as `ST_COLLECT`, `ST_ISVALID`, `ST_VALIDATE`, `ST_SIMPLIFY`, and the geohash functions. |

### Bounding Rectangles and Actual Shapes

The functions that check spatial relations either consider the actual shape of a geometry or only its minimum bounding rectangle (MBR). In older MariaDB versions, the relation functions operated only on bounding rectangles. Functions with the `ST_` prefix, in accordance with the OpenGIS requirements, consider the actual shape.

The older names have been left as they are, and they behave differently from each other:

* `DISJOINT()`, `INTERSECTS()`, and `OVERLAPS()` compare only bounding rectangles. Use [ST\_DISJOINT](../../sql-statements/geometry-constructors/geometry-relations/st_disjoint.md), [ST\_INTERSECTS](../../sql-statements/geometry-constructors/geometry-relations/st-intersects.md), and [ST\_OVERLAPS](../../sql-statements/geometry-constructors/geometry-relations/st-overlaps.md) to compare the actual shapes.
* `CONTAINS()`, `CROSSES()`, `EQUALS()`, `TOUCHES()`, and `WITHIN()` consider the actual shape, like their `ST_` equivalents.

The `MBR` functions in the MBR category are the functions to use when you want to compare bounding rectangles.

## Version History

The following table lists the release that first included each later GIS feature.

| Release | Added                                                                                                                                                                                                                      |
| ------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 5.3.3   | The `ST_` prefixed functions, including [ST\_BUFFER](../../sql-statements/geometry-constructors/geometry-constructors/st_buffer.md), [ST\_UNION](../../sql-statements/geometry-constructors/geometry-constructors/st_union.md), [ST\_INTERSECTION](../../sql-statements/geometry-constructors/geometry-constructors/st_intersection.md), [ST\_SYMDIFFERENCE](../../sql-statements/geometry-constructors/geometry-constructors/st_symdifference.md), [ST\_DIFFERENCE](../../sql-statements/geometry-constructors/geometry-relations/st_difference.md), and [ST\_DISTANCE](../../sql-statements/geometry-constructors/geometry-relations/st_distance.md). |
| 10.1.2  | [ST\_BOUNDARY](../../sql-statements/geometry-constructors/geometry-properties/st_boundary.md), [ST\_CONVEXHULL](../../sql-statements/geometry-constructors/geometry-constructors/st_convexhull.md), [ST\_ISRING](../../sql-statements/geometry-constructors/geometry-properties/st_isring.md), [ST\_POINTONSURFACE](../../sql-statements/geometry-constructors/geometry-constructors/st_pointonsurface.md), and [ST\_RELATE](../../sql-statements/geometry-constructors/geometry-properties/st_relate.md). The `GEOMETRY_COLUMNS` and `SPATIAL_REF_SYS` Information Schema tables. |
| 10.1.4  | More `ST_` aliases for the WKT and WKB conversion functions, such as `ST_MULTIPOINTFROMTEXT`.                                                                                                                              |
| 10.2.2  | [SPATIAL indexes](spatial-index.md) on InnoDB tables.                                                                                                                                                                      |
| 10.2.4  | The GeoJSON functions [ST\_ASGEOJSON](../../sql-statements/geometry-constructors/geometry-constructors/geojson-st_asgeojson.md) and [ST\_GEOMFROMGEOJSON](../../sql-statements/geometry-constructors/geometry-constructors/st_geomfromgeojson.md). |
| 10.2.38 | [ST\_DISTANCE\_SPHERE](../../sql-statements/geometry-constructors/geometry-relations/st_distance_sphere.md).                                                                                                                |
| 12.0.1  | [ST\_ISVALID](../../sql-statements/geometry-constructors/miscellaneous-gis-functions/st_isvalid.md), [ST\_VALIDATE](../../sql-statements/geometry-constructors/miscellaneous-gis-functions/st_validate.md), [ST\_SIMPLIFY](../../sql-statements/geometry-constructors/miscellaneous-gis-functions/st_simplify.md), [ST\_COLLECT](../../sql-statements/geometry-constructors/miscellaneous-gis-functions/st_collect.md), `ST_COVEREDBY`, `MBRCOVEREDBY`, and the geohash functions [ST\_GEOHASH](../../sql-statements/geometry-constructors/miscellaneous-gis-functions/st_geohash.md), [ST\_LATFROMGEOHASH](../../sql-statements/geometry-constructors/miscellaneous-gis-functions/st_latfromgeohash.md), [ST\_LONGFROMGEOHASH](../../sql-statements/geometry-constructors/miscellaneous-gis-functions/st_longfromgeohash.md), and [ST\_POINTFROMGEOHASH](../../sql-statements/geometry-constructors/miscellaneous-gis-functions/st_pointfromgeohash.md). |

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
