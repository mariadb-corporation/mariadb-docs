---
description: >-
  Returns 0 for any valid geometry value, including an empty geometry
  collection, and NULL for a NULL or invalid value.
---

# ST\_ISEMPTY

## Syntax

```bnf
ST_IsEmpty(g)
IsEmpty(g)
```

## Description

IsEmpty is a function defined by the OpenGIS specification, but is not fully implemented by MariaDB or MySQL.

Since MariaDB and MySQL do not support GIS EMPTY values such as POINT EMPTY, as implemented it simply returns `0` if the geometry value _`g`_ is valid (including `GEOMETRYCOLLECTION EMPTY`), and `NULL` if it is `NULL` or invalid. It never returns `1`.

`ST_IsEmpty()` and `IsEmpty()` are synonyms.

<sub>_This page is licensed: GPLv2, originally from_</sub> [<sub>_fill\_help\_tables.sql_</sub>](https://github.com/MariaDB/server/blob/main/scripts/fill_help_tables.sql)

{% @marketo/form formId="4316" %}
