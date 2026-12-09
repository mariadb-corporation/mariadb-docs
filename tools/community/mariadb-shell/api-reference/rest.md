---
description: >-
  Global object for the MariaDB REST Service (MRS).
---

# rest

The MariaDB REST Service is managed with REST SQL statements, e.g. CONFIGURE REST METADATA, CREATE REST SERVICE or SHOW REST SERVICES, which MariaDB Shell runs in SQL mode and through session.run\_sql() on a MariaDB server. A file of REST SQL statements is run like any SQL script, e.g. with \\source in SQL mode or with --sql -f &lt;file&gt;.

This object adds what REST SQL does not cover: the generation of the MRS SDK files and the dumping and loading of MRS services, content sets and projects.

## Objects and Classes

| Name | Description |
| --- | --- |
| [`rest.dump`](rest/rest-dump.md) | Used to dump MRS SDK files, services, projects and the audit log. |
| [`rest.get`](rest/rest-get.md) | Used to get MRS SDK code and MRS script definitions. |
| [`rest.load`](rest/rest-load.md) | Used to load REST services, content sets and MRS projects. |

## Functions

| Function | Description |
| --- | --- |
| [`version()`](#version) | Returns the version number of the plugin |

## version()

Returns the version number of the plugin

```python
rest.version()
```

### Returns

str
