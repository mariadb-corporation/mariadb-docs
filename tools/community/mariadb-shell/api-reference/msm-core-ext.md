---
description: >-
  The MSM extensions that come with msm.
---

# msmCoreExt

Each works on an MSM schema project: run one with msm.runExtension("msmCoreExt.&lt;name&gt;"), from the MSM Projects view of the VS Code extension, or through MCP (msm.run\_extension).

## Functions

| Function | Description |
| --- | --- |
| [`color_figures()`](#color_figures) | Gives the figures selected on a diagram a colour. |
| [`export_schema_overview()`](#export_schema_overview) | Exports a human readable overview of a schema, in Markdown or HTML. |
| [`generate_audit_log_triggers()`](#generate_audit_log_triggers) | Generates the audit log triggers of an MSM schema project. |

## color_figures()

Gives the figures selected on a diagram a colour.

```python
msmCoreExt.color_figures(schema_project_path[, diagram][, color])
```

| Parameter | Description |
| --- | --- |
| `schema_project_path` | String - The path to the schema project. |
| `diagram` | Dictionary - The diagram and the figures selected on it. |
| `color` | String - The colour, written \#RRGGBB. Defaults to \#FF0000. |

### Returns

A message and the figures coloured.

The diagram parameter accepts any key/value pair.

## export_schema_overview()

Exports a human readable overview of a schema, in Markdown or HTML.

```python
msmCoreExt.export_schema_overview(schema_project_path, directory[, objects][, format][, file_name])
```

| Parameter | Description |
| --- | --- |
| `schema_project_path` | String - The path to the schema project. |
| `directory` | String - The folder to write the overview into; a relative one is the project folder's. It is made where it is missing. |
| `objects` | Dictionary - The objects to cover, {kind: \[names\]}. Defaults to every object of the schema. |
| `format` | String - markdown (the default) or html. |
| `file_name` | String - The file's name. Defaults to &lt;schema&gt;\_overview.md or .html. |

Lists the schema's objects by kind, with a table of contents. Each object comes with its COMMENT, the comment lines written above its statement in the script, what it is made of (a table's columns, indexes and foreign keys, a routine's parameters, a trigger's table and event, an event's schedule) and its CREATE statement as the script writes it. The HTML page needs no other file: it filters the objects by name and folds their statements. Nothing of the project changes.

### Returns

A message and the file written.

The objects parameter accepts any key/value pair.

## generate_audit_log_triggers()

Generates the audit log triggers of an MSM schema project.

```python
msmCoreExt.generate_audit_log_triggers(schema_project_path[, objects][, row_id_type][, file_name])
```

| Parameter | Description |
| --- | --- |
| `schema_project_path` | String - The path to the schema project. |
| `objects` | Dictionary - The tables to audit, {"tables": \[names\]}, in the order their triggers are written. Defaults to every table. |
| `row_id_type` | String - The type of the row id columns of a new audit\_log table: UUID, BIGINT or VARCHAR(255). An existing table keeps its own. Defaults to UUID. |
| `file_name` | String - The breakout file in development/sections. Defaults to the file of the last run, else 150-50\_audit\_log\_triggers.sql. |

Creates the audit\_log table where the schema has none, then writes an AFTER INSERT, AFTER UPDATE and AFTER DELETE trigger for each audited table into a breakout file of Section 150, which the extension owns and writes again on every run. Each trigger logs the table, the kind of change, the old and the new row as JSON, the row's id, the session user and the time. A table whose comment contains no\_audit\_log is never audited.

### Returns

A message, the warnings and the tables audited.

The objects parameter accepts any key/value pair.
