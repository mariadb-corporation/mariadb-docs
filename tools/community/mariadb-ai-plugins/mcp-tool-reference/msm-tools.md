---
description: >-
  Reference for the msm tools of the mariadb-shell MCP server, which manage versioned schema projects, releases, and deployments with MariaDB Schema Management.
---

# msm Tools

<!--
  SYNCED: this page is maintained in mariadb-corporation/ai-plugins, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-ai-plugins/).
  Make every change in mariadb-corporation/ai-plugins. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

The `msm.*` tools manage database schemas with MariaDB Schema Management (MSM). With these tools, the agent creates, imports, and edits versioned schema projects, prepares releases, and generates and deploys the scripts that create or upgrade a schema. See [Versioned Schemas with Schema Management](../features/versioned-schemas-with-schema-management.md) for the workflow.

## Overview

The MCP server serves the following 11 `msm.*` tools. The server offers `msm.deploy_schema` and `msm.compare_schema` only when it also serves the `db.*` group, because they work with a connection. `msm.compare_schema` needs one only when a side of the comparison is on a server. The `live` and `reference` sources of `msm.import_schema` need a connection too.

Three tools do more than one thing, chosen by an argument: `msm.get_project` by `detail`, `msm.run_release_action` by `action`, and `msm.import_schema` by `source`. Each choice takes its own arguments. An argument that the choice doesn't take is refused by name.

Two more tools, `msm.list_extensions` and `msm.run_extension`, run MSM extensions. The server offers them only where the user allows an extension. See [MSM Extensions](#msm-extensions).

| Tool | Description |
| --- | --- |
| `msm.create_project` | Creates a schema project directory, `<schema>.msm.project/`. |
| `msm.import_schema` | Creates a schema project from a schema on a server or from a MySQL Workbench model, or stores another schema in a project as a reference. |
| `msm.get_project` | Returns the project's settings and versions, the project list, or one section of a script. |
| `msm.set_section_sql_content` | Writes one section of a script. |
| `msm.set_schema_statements` | Adds, changes, and drops schema objects and MariaDB REST Service endpoints from plain `CREATE` and `DROP` statements. |
| `msm.edit_schema` | Changes schema objects by structured edits, such as one column's definition or a rename. |
| `msm.get_schema_diagrams` | Reads the diagrams: a summary, one diagram with the schema snapshot, or every row. |
| `msm.edit_schema_diagram` | Creates, lays out, edits, sets, renames, or removes a diagram. |
| `msm.run_release_action` | Sets the development version, prepares a release, or generates its deployment script. |
| `msm.deploy_schema` | Deploys a schema version to a server. |
| `msm.compare_schema` | Compares two versions of a schema: a schema on a server with its deployment or the project, two versions of the project, or a referenced schema with the server. |

## msm.create_project

Creates a schema project directory, `<schema>.msm.project/`, and adds it to the project list.

| Argument | Description |
| --- | --- |
| `schema_name` | The schema's name. |
| `target_path` | Where to create the project. Must be in an allowed path. |
| `copyright_holder` | Optional. The copyright holder for the generated files. |
| `copyrights` | Optional. The copyright notices of a project with more than one holder, used instead of `copyright_holder`. Each entry has a `holder`, a `yearOfCreation`, an optional `yearOfLastUpdate`, and a `tracksUpdates` flag. |
| `year_of_creation` | Optional. The year of creation of the copyright. Default: the current year. |
| `license` | Optional. A license name. An unrecognized name is rejected. |
| `overwrite_existing` | Whether to replace an existing project. Default: `False`. |
| `allow_special_chars` | Whether to allow all characters in the schema name. Default: `False`. |
| `enforce_target_path` | Whether to create `target_path` if it doesn't exist. Default: `False`. |
| `folder`, `caption`, `color` | Optional. The folder of the project list to file the project in, such as `/Shop`, and the caption and color to show it with. |

## msm.import_schema

Creates a schema project from a schema on a server or from a MySQL Workbench model, or stores another schema in a project as a reference. The `source` argument selects what to import:

| `source` | Required arguments | Optional arguments |
| --- | --- | --- |
| `live` | `connection_id`, `schema`, `target_path` | `objects`, `folder`, `caption`, `color`, and the arguments of a new project |
| `workbench` | `model_path`, `target_path` | `schema`, and the arguments of a new project |
| `reference` | `connection_id`, `schema` | `objects`, `schema_project_path` |

The arguments of a new project are `copyright_holder`, `copyrights`, `year_of_creation`, `license`, `overwrite_existing`, and `enforce_target_path`, as for `msm.create_project`.

The `live` and `workbench` sources always create a new project and add it to the project list. They never import into an existing project. Both need `mariadb-lsp`; without it, the call is refused before any directory is created.

### List the Objects of a Schema

With `dry_run` set to `True`, the `live` and `reference` sources import nothing and list the objects of the schema instead: tables with their triggers, views with the objects that each reads, procedures, functions, triggers, events, and sequences. The result also has `schema_version`, the version that MSM deployed of the schema, or `null`. A dry run takes only `connection_id` and `schema`. The `workbench` source has no dry run.

### Import from a Server

The `live` source creates a schema project from a schema on a server. The development script receives the `CREATE` statements of the schema's objects, without `DEFINER` clauses, the schema's name, and `AUTO_INCREMENT` counters. Data, users, roles, grants, and MSM's own objects aren't imported. The server isn't changed.

| Argument | Description |
| --- | --- |
| `connection_id` | A connection ID returned by `db.connect`. |
| `schema` | The schema on the server. The project gets its name. |
| `target_path` | Where to create the project. Must be in an allowed path. |
| `objects` | Optional. The objects to import, as `{tables, views, procedures, functions, triggers, events, sequences: [names]}`. A kind that is left out imports none. Default: all objects. |
| `folder`, `caption`, `color` | Optional. As for `msm.create_project`. |

The import runs as a background task and returns a `task_id`. Follow it with `task.get` and stop it with `task.cancel`. A canceled import leaves no project behind.

### Import a MySQL Workbench Model

The `workbench` source creates a schema project from a MySQL Workbench model (`.mwb`).

* Section 140 receives the tables, the foreign keys, and the model's rows as `INSERT` statements. A foreign key that closes a cycle goes into the `140-20` breakout file as `ALTER TABLE ... ADD CONSTRAINT`.
* Section 150 receives the views, routines, triggers, and events, made idempotent.
* Section 170 receives the roles and their `GRANT` statements.
* User-defined types are replaced by their SQL definition.
* The schema snapshot is made from that SQL, and then the model's EER diagrams are added: tables, views, routine groups, notes, and images, with their connections. Each diagram gets `showIndexes` set to `true` and the model's page settings; see [Diagram Pages and Options](#diagram-pages-and-options).
* Scripts attached to the model aren't imported.

| Argument | Description |
| --- | --- |
| `model_path` | The `.mwb` file. Must be in an allowed path. |
| `target_path` | Where to create the project. Must be in an allowed path. The project gets the name of the model's schema. |
| `schema` | Optional. The schema of the model to import. Required when the model has more than one. |

The result has `project_path`, `schema`, the numbers of `tables`, `views`, `routines`, `triggers`, `events`, `roles`, and `inserted_rows`, the names of the `diagrams`, `scripts_not_imported`, `warnings`, and the `files` written. The warnings name what was left out, such as a foreign key to a table of another schema, a figure that shows no object of the schema, or an image larger than 512 KB or past 4 MB of images in one diagram.

### Import a Reference

The `reference` source stores the tables, sequences, and views of another schema on a server in a project, as a stored reference in `development/references/<schema>.sql`. See [Referenced Schemas](#referenced-schemas).

`DEFINER` clauses, the schema's name, and `AUTO_INCREMENT` counters are left out, and so are foreign keys to tables that the reference doesn't hold. The tool writes the whole file again, so a second call refreshes the reference and discards changes made to the file since. It adds the schema to `schemaDependencies` if it isn't there yet. The server isn't changed.

| Argument | Description |
| --- | --- |
| `connection_id` | A connection ID returned by `db.connect`. |
| `schema` | The schema on the server. The project's own schema and a schema that the project links to another project are refused. |
| `objects` | Optional. The objects to store, as `{tables, sequences, views: [names]}`. A kind that is left out stores none. Default: the objects that the reference holds already, or for a new reference, every table and sequence. |
| `schema_project_path` | The path of the schema project directory. Default: the MCP server's working directory. Must be in an allowed path. |

The result has the `schema`, the reference's `file`, `dependency_added`, the numbers of `tables`, `sequences`, and `views` stored, the `files` written, and any `warnings`.

## msm.get_project

Returns the project's settings and versions, the project list, or one section of a script. The tool is read only.

| Argument | Description |
| --- | --- |
| `detail` | What to read: `project` (default), `projects`, or `section`. The result holds the answer under this name. |
| `schema_project_path` | For `project`. The path of the schema project directory. Default: the MCP server's working directory. Must be in an allowed path. |
| `file_path` | For `section`, required. The script file. |
| `section_id` | For `section`, required. The section number, such as `140`. |

### Project Settings and Versions

`project` returns the project's settings from `msm.project.json` and its versions. Versions are given as `"x.y.z"`. Besides the settings, the result has these fields:

| Field | Description |
| --- | --- |
| `currentDevelopmentVersion` | The version in section 910 of the development script. |
| `lastReleasedVersion` | The most recent release, or `null` before the first release. |
| `releasedVersions` | Every released version, oldest first. |
| `deploymentScriptVersions` | The versions of all generated deployment scripts, oldest first. |
| `missingDeploymentScripts` | The released versions without a deployment script. Generate each with the `generate_script` action of `msm.run_release_action`. |
| `unreleasedDeploymentScripts` | The deployment scripts that belong to no release. |
| `schemaDevelopmentFilePath` | The development script. |

`msm.deploy_schema` refuses to run while `missingDeploymentScripts` or `unreleasedDeploymentScripts` is not empty.

### Project List

`projects` lists the schema projects of the project list, and takes no other argument. Each entry has the project's `project_path`, its `schema_name`, whether the directory still `exists`, its `development_version` and `last_released_version`, and the `folder`, `caption`, and `color` it is listed with. The MCP server lists only the projects that agents may work on.

### Script Section

`section` returns the SQL of one section of a script, or `null` if the file has no such section.

## msm.set_section_sql_content

Writes one section of a script.

| Argument | Description |
| --- | --- |
| `file_path` | The script file. |
| `section_id` | The section number. |
| `sql_content` | The new section content. It replaces the whole body of the section. |

Always read sections with the `section` detail of `msm.get_project` and write them with `msm.set_section_sql_content`, so the section banners are never corrupted. To add, change, or drop a schema object or a REST endpoint, use `msm.set_schema_statements` instead. After the first release, a change made to section 140 with `msm.set_section_sql_content` gets no `ALTER TABLE` in the update script.

## msm.set_schema_statements

Puts plain SQL statements into the project, in the section and the form that each needs. The tool takes `CREATE` and `DROP` statements of tables, sequences, views, procedures, functions, triggers, and events, and of MariaDB REST Service services, schemas, views, procedures, and functions. Schema objects and REST items can be mixed in one call. Any other statement, such as `ALTER`, `RENAME`, or `SELECT`, is refused, as are `DELIMITER` lines.

| Argument | Description |
| --- | --- |
| `statements` | The SQL statements, one per item, without `DELIMITER` lines. Schema objects are named without the schema, except the tables, sequences, and views of a stored reference (see [Referenced Schemas](#referenced-schemas)). A trailing `;` is optional. |
| `renames` | Optional. The columns renamed in the new definitions of existing tables, as `{"table": {"old column": "new column"}}`. A renamed column keeps its data. |
| `dropped_columns` | Optional. The columns whose drop is intended, as `{"table": ["column"]}`, after a call was refused because of a possible rename. |
| `expect` | Optional. One `{kind, name, table, schema}` entry or `null` for each statement, with `table` for a trigger and `schema` for an object of a stored reference. A `CREATE` of a schema object that creates another object is refused before anything is written. |
| `replaces` | Optional. The REST object that the one `CREATE` of a REST object renames, as `{"kind": "object", "service": ..., "schema": ..., "object": ...}`. A service or schema can't be renamed this way. |
| `base_hash` | Optional. The `source_hash` of the schema snapshot that the caller knows. The call is refused if the snapshot was made again since. Omit it to work on the project as it is. |
| `schema_project_path` | The path of the schema project directory. Default: the MCP server's working directory. Must be in an allowed path. |

The tool works as follows:

* An object that the project doesn't have is added. A table or sequence goes into section 140, and any other object goes into section 150 in a form that can run again.
* A view, procedure, function, trigger, or event that the project has is replaced where it stands. An unchanged definition is left as it is.
* A table that the project has is changed to the definition given. Its columns, keys, checks, and options change where the script defines them. Once the project has a release, the `ALTER TABLE` that a deployed server needs is kept for the next update script.
* A sequence that the project has is refused.
* A `DROP` of a schema object removes its statements. `DROP TABLE t, u` drops both tables. Once the project has a release, the `DROP` is kept for the next update script. The tool refuses to drop an object that another object needs, such as a table that a foreign key references, a sequence that a table uses, or a trigger that another trigger follows or precedes. With `IF EXISTS`, an object that the project doesn't have is skipped.
* A `CREATE REST SERVICE`, `SCHEMA`, `VIEW`, `PROCEDURE`, or `FUNCTION` is written into section 180 as `CREATE OR REPLACE`, and `IF NOT EXISTS` is refused. A schema names its service with `ON SERVICE /svc`, and an object its service and schema with `ON SERVICE /svc SCHEMA /p`. A statement that relies on `USE REST` is refused. An item that section 180 already creates is replaced where it stands, and a new item goes after the statements of its service or schema.
* A `DROP REST SERVICE`, `SCHEMA`, `VIEW`, `PROCEDURE`, or `FUNCTION` names its place in the same way, such as `DROP REST VIEW /o FROM SERVICE /svc SCHEMA /p`. It removes the item from section 180 with everything on it. The tool writes no `DROP`: the next `prepare` action of `msm.run_release_action` writes the removal into the update script's section 280.
* A `CREATE` or `DROP` of a table, sequence, or view qualified with the schema of a stored reference, such as `CREATE TABLE sakila.film ...`, is written into that reference's file, and nothing is kept for an update script. A schema that the project links to another project is refused, as is one that the project doesn't refer to.
* A foreign key into a schema that the project refers to, such as `REFERENCES sakila.film (film_id)`, is checked against that schema's tables and columns. A foreign key into a schema that the project doesn't refer to is refused.
* All statements are one edit: either everything is written, or nothing is. A refusal names the statement, such as `Statement 2`. Without `base_hash`, the tool first makes the schema snapshot again if the script was edited by hand.

The result's `statements` has one entry for each statement, in order, with its `action`: `added`, `replaced`, `unchanged`, `dropped`, or `skipped` (a `DROP ... IF EXISTS` of an object that the project doesn't have). The entry of a stored reference's object also has its `schema`. It also has the `files` written, the `migration` statements kept for the next update script, and `notes` on what couldn't be changed or should be checked.

{% hint style="warning" %}
A `CREATE TABLE` for an existing table must be the complete definition. A column that the definition leaves out is dropped, with its data on a deployed server, and a table option such as `ENGINE` or `DEFAULT CHARSET` that it leaves out is removed. `AUTO_INCREMENT=n` is kept. To rename a column, name it in `renames`. If a dropped column and an added column are alike apart from the name, the call is refused and nothing is written, until `renames` names the rename or `dropped_columns` confirms the drop.
{% endhint %}

## msm.edit_schema

Changes schema objects by structured edits instead of SQL. It is the shorter way to change part of a table, such as one column's type, because it doesn't need the table's complete `CREATE TABLE`. The tool changes the development script and the files it includes, where `msm.set_schema_statements` would, and once the project has a release, it keeps the same migration statements for the next update script. Renamed objects keep their data, and diagrams follow them.

| Argument | Description |
| --- | --- |
| `edits` | The edits, applied in order, each an object with its `op` and members. A later edit uses the names that an earlier one gave. |
| `base_hash` | The `source_hash` of the schema snapshot that the edits were made against, which the summary of `msm.get_schema_diagrams` returns as `schema_definition.source_hash`. The call is refused if the snapshot was made again since: read it again and redo the edits. With `schema`, the `source_hash` of that schema's entry in the snapshot's `referenced_schemas`. |
| `schema_project_path` | The path of the schema project directory. Default: the MCP server's working directory. Must be in an allowed path. |
| `schema` | Optional. A schema that the project refers to as a stored reference, whose tables, sequences, and views the edits change in `development/references/<schema>.sql`. Default: the project's own schema. |

With `schema`, no migration is kept, edits of routines, triggers, and events are refused, and a foreign key from the reference into a third schema is refused. A table or column that one of the project's own foreign keys references isn't renamed or dropped. A schema that the project links to another project is refused with that project's path. Without `schema`, a foreign key that an edit adds into another schema needs that schema in `schemaDependencies`.

The `op` of an edit takes these values: `rename_table`, `rename_view`, `rename_column`, `rename_routine`, `add_table`, `drop_table`, `add_column` (with `after` or `first`), `modify_column` (`table`, `column`, `new_column`), `drop_column`, `set_table_options` (`null` removes an option), `add_index`, `drop_index`, `set_primary_key`, `add_foreign_key`, `drop_foreign_key`, `add_view`, `replace_view`, `drop_view`, `add_routine`, `replace_routine`, `drop_routine`, `add_trigger`, `replace_trigger`, `rename_trigger`, `drop_trigger`, `add_event`, `replace_event`, `rename_event`, `drop_event`, `add_sequence`, `rename_sequence`, and `drop_sequence`. Objects are given in the shape that the schema snapshot of `msm.get_schema_diagrams` has them. A member that an object leaves out takes the snapshot's default, so `modify_column` needs the column's complete definition. A routine edit needs `kind`, `procedure` or `function`, only when both kinds have the name.

Either all edits are written or none is. The result has `rows`, the `msm_metadata` view afterwards with the new `source_hash`, the `files` written, the `migration` statements kept for the next update script, and `notes` on what the edits couldn't change.

```json
{"op": "modify_column", "table": "customers", "column": "email",
 "new_column": {"name": "email", "type": "VARCHAR(320)", "nullable": false}}
```

## Schema Diagram Tools

Section 160 of the development script holds the `msm_metadata` view. It has one `schema_definition` row with a snapshot of the schema objects that the `CREATE` statements define, and one row for each diagram. On a server, a verified deployment adds a `deployment` row, its fingerprint (see `verify` of `msm.deploy_schema`). The `create` and `layout` actions make the snapshot again first where the development script changed. On a server deployed by an older msm the view is `msm_schema_diagrams`; msm reads either name, and an upgrade deployment drops the old view.

| Tool | Arguments | Description |
| --- | --- | --- |
| `msm.get_schema_diagrams` | `schema_project_path`, `diagram`, `all_rows` | Read only. Without `diagram` and `all_rows`, returns the summary: the snapshot's table count, whether it is current, and its `source_hash`, for a project with referenced schemas the `name`, `origin`, table count, `current`, and any `error` of each, and each diagram's name, counts of figures and connections, and `hash`. With `diagram`, returns that diagram, with its `hash`, and the snapshot. With `all_rows` set to `True`, returns every row. The picture of an image figure is left out. |
| `msm.edit_schema_diagram` | `action`, `diagram`, `tables`, `views`, `sequences`, `routines`, `events`, `referenced`, `keep_placed`, `setup`, `document`, `edits`, `base_hash`, `new_name`, `schema_project_path` | Changes a diagram. Each action takes only its own arguments, and the tool refuses an argument that belongs to another action, naming the arguments the action takes. Every answer has the `files` written and, except for `remove`, the diagram's `hash` afterwards. |

The `action` argument of `msm.edit_schema_diagram` takes these values:

| Action | Arguments | Description |
| --- | --- | --- |
| `create` | `diagram`, `tables`, `views`, `sequences`, `routines`, `events`, `referenced`, `setup` | Adds a diagram, laid out, of the given tables (default: all tables) and of the views, sequences, routines, and events named. Every foreign key between two tables shown gets a connection. `setup` takes the members of the `set_diagram` edit (see [Diagram Pages and Options](#diagram-pages-and-options)); by default the diagram has 1 × 1 A4 portrait pages, more where the figures need them. |
| `layout` | `diagram`, `tables`, `views`, `sequences`, `routines`, `events`, `referenced`, `keep_placed` | Adds the objects named to a diagram and lays out the figures without a position. With `keep_placed` set to `False`, the tool lays out every figure again. |
| `edit` | `diagram`, `edits`, `base_hash` | Changes the stored diagram by edits, applied in order. Either all edits are written or none is. The result's `changed` has one `{type, id, action}` entry for each figure, layer, or connection, with `type` `figure`, `layer`, or `connection` and `action` `added`, `changed`, or `removed`. A `set_diagram` edit adds a `{type: "diagram", id: <diagram name>, action: "changed"}` entry. |
| `set` | `document`, `base_hash` | Adds a diagram from an `msm-diagram/1` document, or replaces the diagram of that name. The document carries the name, so `diagram` is refused. A figure without a position is placed by the `layout` action. The document may carry `pageSettings`, `description`, `showIndexes`, `showForeignKeys`, and `showSectionNames`, which are stored as given; wrong `pageSettings` are refused. Use it to replace a whole document; use `edit` for other changes. |
| `rename` | `diagram`, `new_name` | Renames a diagram. A name that another diagram has, compared case-insensitively, is refused. |
| `remove` | `diagram` | Removes a diagram. |

The `set` and `edit` actions take `base_hash`, the diagram's `hash` from `msm.get_schema_diagrams` or from the last answer. If the stored diagram has another hash, because someone changed it since, the call is refused with "The diagram `X` changed since the version the change was made against": read it again and redo the change. Without `base_hash`, the change applies to the diagram as stored.

The `referenced` argument of `create` and `layout` names the tables, views, and sequences of referenced schemas to show, by schema, such as `{"sakila": ["film", "language"]}`. These objects are shown only when named. Their figures are gray and labeled `schema.name`, such as `sakila.film`. A foreign key from the project's table into one of them gets a connection, as does a foreign key between two of them. A schema that the project doesn't refer to, or a name that its objects lack, is refused before anything is written.

### Diagram Edits

The `edit` action names figures by the object that they show: a table, view, or sequence figure by its table, view, or sequence name (`schema.name` for an object of a referenced schema), and a REST object figure by its `restObject` path. A note, image, or group figure goes by its name. Any figure can also be named by its `id`. A name that more than one figure has is refused, naming their ids. Layers go by name or id.

Coordinates are page coordinates, where `left` grows to the right and `top` grows downwards, also for figures on a layer. The page grows to fit what moved or was added, a whole page at a time, so a diagram's `width` and `height` are always whole pages. A layer that figures are put on grows to cover them. Neither ever shrinks. Adding schema objects to a diagram is done with the `layout` action.

| Op | Members | Description |
| --- | --- | --- |
| `move_figures` | `figures`, and `dx` and `dy`, or `left` and `top` | Moves figures by a distance, or to a place. Moved to a place, the figures keep their arrangement, and its top left corner goes there. |
| `resize_figure` | `figure`, `width`, `height` | Sets a figure's size; `width` or `height` can be left out. |
| `set_figure` | `figure`, and any of `color`, `upright`, `depth`, `expanded`, `columnsExpanded`, `indicesExpanded`, `foreignKeysExpanded`, `triggersExpanded`, `name`, `text` | Changes a figure's settings. `name` is for a note, image, or group figure, and `text` for a note. A changed `expanded` or `*Expanded` flag sizes the figure's height again, unless the figure has `manualSizing`. |
| `remove_figures` | `figures` | Removes figures and their connections. The objects stay in the schema. |
| `add_note` | `text`, `left`, `top`, and optionally `width`, `height`, `color` | Adds a note. |
| `add_layer` | `name`, and optionally `color`, `figures`, `left`, `top`, `width`, `height` | Adds a layer. Give the rectangle with all four of `left`, `top`, `width`, and `height`, or give `figures` alone, and the layer is their bounding box plus a margin. With neither, the op is refused. |
| `set_layer` | `layer`, and any of `name`, `color`, `left`, `top`, `width`, `height` | Changes a layer. Its figures stay where they are on the page. |
| `move_layer` | `layer`, `dx`, `dy` | Moves a layer with its figures. |
| `remove_layer` | `layer` | Removes a layer. Its figures stay where they are on the page. |
| `put_on_layer` | `figures`, `layer` | Puts figures on a layer, or with `layer` set to `null`, takes them off any layer. They stay where they are on the page. |
| `set_connection` | `table`, `foreignKey`, and any of `visible`, `caption`, `middleSegmentOffset`, `drawSplit` | Changes the connection of a foreign key, named by the table that owns it (`schema.table` for a table of a referenced schema). The diagram must have that connection; the `layout` action adds missing ones. |
| `set_diagram` | any of `showIndexes`, `showForeignKeys`, `showSectionNames`, `description`, `pageSettings`, `pages` | Changes the diagram's options and pages. See [Diagram Pages and Options](#diagram-pages-and-options). |

```json
[{"op": "move_figures", "figures": ["orders"], "dx": -300, "dy": 0},
 {"op": "add_layer", "name": "Sales", "figures": ["orders", "customers"]}]
```

### Diagram Pages and Options

The `set_diagram` edit and the `setup` argument of the `create` action take the same members, all optional:

| Member | Description |
| --- | --- |
| `showIndexes`, `showForeignKeys` | Whether table cards have an Indexes or a Foreign Keys section at all. Default: `false`. |
| `showSectionNames` | Whether table and view cards head their sections. Default: `true`. Without headings, a closed section is left out. |
| `description` | The diagram's description. `""` removes it. |
| `pageSettings` | An object with `paper` (`A3`, `A4`, `A5`, `Letter`, `Legal`, or `Tabloid`), `orientation` (`portrait` or `landscape`), `marginLeft`, `marginTop`, `marginRight`, and `marginBottom` in mm, and `scale` in diagram units per mm. Members left out take MySQL Workbench's defaults: A4 portrait, margins 6.35, 6.35, 6.35, and 14.46, and scale 5. Changing the settings keeps the number of pages. |
| `pages` | `{horizontal, vertical}`, the number of pages, as whole numbers of at least 1. Refused where the figures would not fit; the error names the smallest count that fits. |

A changed `showIndexes`, `showForeignKeys`, or `showSectionNames` sizes every figure's height again, except figures with `manualSizing`. A diagram's `width` and `height` are whole pages. Without `setup`, a new diagram has 1 × 1 A4 portrait pages, more where the figures need them.

To make a diagram for printing on several pages, pass this `setup` to `create`, or send the same members in a `set_diagram` edit later:

```json
{"pageSettings": {"paper": "A3", "orientation": "landscape"},
 "pages": {"horizontal": 2, "vertical": 1}}
```

A MySQL Workbench import (the `workbench` source of `msm.import_schema`) writes `showIndexes` set to `true` and the model's page settings. A paper size that msm doesn't know gives a warning, and those diagrams get A4 portrait pages.

## msm.run_release_action

Sets the development version, prepares a release, or generates its deployment script.

| Argument | Description |
| --- | --- |
| `action` | `set_version`, `prepare`, or `generate_script`. |
| `version` | The version that the action is about, as `major.minor.patch`: the new development version, or the version to release or to generate the script for. |
| `schema_project_path` | The path of the schema project directory. Default: the MCP server's working directory. Must be in an allowed path. |
| `next_version` | For `prepare`, required. The next development version. |
| `allow_to_stay_on_same_version` | For `prepare`. Whether to allow the development to stay on the same version. Default: `False`. |
| `overwrite_existing` | For `prepare` and `generate_script`. Whether to replace existing files. Default: `False`. |

* `set_version` sets the version in section 910 of the development script.
* `prepare` takes a snapshot of the development script and, from the second release on, creates the update script from the previous release. The update script receives the migration statements that `msm.set_schema_statements` kept, and section 280 receives the removal of every REST service, schema, object, and auth app link that the previous release's section 180 created and this release's doesn't. The release fails if the schema snapshot can't be made from the development script.
* `generate_script` creates the deployment script that creates or upgrades the schema.

Each action returns the `version` and the `files` that it wrote.

{% hint style="danger" %}
Run the `prepare` action, then complete the update script, and only then run the `generate_script` action. The update script holds only the changes made with `msm.set_schema_statements`. Changes made by hand, data backfills, removed procedures and functions (section 260), and revoked privileges (section 270) must be added to it. A script generated before the update script is complete creates the schema correctly on an empty server but doesn't upgrade an existing installation correctly.
{% endhint %}

## msm.deploy_schema

Deploys a schema version to a server. If the schema exists, it is upgraded to the version. The tool refuses to run while a released version has no deployment script or a deployment script belongs to no release, and the refusal names the versions. Check both lists with `msm.get_project` first.

| Argument | Description |
| --- | --- |
| `connection_id` | A connection ID returned by `db.connect`. |
| `version` | Optional. The version to deploy. Default: the latest version that has a deployment script. |
| `schema_project_path` | The path of the schema project directory. Default: the MCP server's working directory. Must be in an allowed path. |
| `backup` | Whether to dump an existing schema before the upgrade, so it can be restored if the upgrade fails. Default: `False`. |
| `backup_directory` | Where to write the backup. |
| `online_alter` | Optional. The online `ALTER TABLE` limits for this deployment, which take precedence over the project's `onlineAlter` setting. The keys are `enabled`, `maxRebuildBytes`, `galeraMaxBytes`, `nboLock`, `maxLockedBytes`, `lockWait`, `maxRetries`, and `tables`. |
| `check_references` | Optional. Whether to check, before any script runs, that the server has the tables, views, and columns of other schemas that the version's foreign keys and views name. A deployment that lacks one is refused, naming what is missing and, for a linked project, the project to deploy first. Default: the project's `checkReferences` setting, or `False` if it isn't set. |
| `check_drift` | Optional. For an upgrade, whether to check, before any script runs, that the schema on the server is still what its release deployed and that the release's version file has not changed since. A schema deployed by an older version of MSM is compared with the release file instead. Drift fails the deployment before anything runs, naming the objects and the `msm.compare_schema` call that lists the differences. The check reads the deployment's fingerprint first and doesn't compare a side whose hashes still match; when both match, it doesn't need `mariadb-lsp`. A check that can't run also fails the deployment, for example without `mariadb-lsp` where a comparison is needed, or when the account can't read the `msm_metadata` view. A first deployment, or one already on the version, isn't checked. Default: the project's `checkDrift` setting, or `False` if it isn't set. |
| `verify` | Whether to compare the schema on the server with the deployed release once the deployment succeeded. The result is reported in the message and in `verification`: `status` `verified`, `differs` with the `objects` that differ, or `failed` with the `reason`. The deployment stands whatever it finds. The comparison needs `mariadb-lsp`; without it, the deployment isn't verified and no fingerprint is written. A verified deployment writes a fingerprint, a `deployment` row in the schema's `msm_metadata` view, that the next drift check compares first. Default: `True`. |

`check_references`, `check_drift`, and `verify` require MariaDB Shell 26.12.2 or later.

An upgrade runs each `ALTER TABLE` in the least disruptive way that the server accepts: `INSTANT`, then `NOCOPY`, `INPLACE`, and `COPY` with `LOCK=NONE`, and then with a lock.

The deployment scripts run with foreign key checks off, so without `check_references`, a deployment succeeds on a server that lacks a referenced schema's tables.

A deployment with a clean drift check returns `driftCheck` with `status` `clean`, the `version`, `against`, which is `deployed` or `release`, and `method`, which is `fingerprint` when the deployment fingerprint matched and no comparison ran, or `comparison`. `uncertain`, when present, counts the texts that the server keeps in its own form, such as view `SELECT` statements and `CHECK` and generated-column expressions, where MSM can't tell a rewrite from a change. Use `check_drift` for upgrades of shared servers, such as staging and production. An agent can't change the `checkDrift` setting. In the MariaDB VS Code extension, it is **Check for Drift Before an Upgrade** on the Project tab of Edit MSM Project.

## Referenced Schemas

A project manages one schema, but its foreign keys and views can reference the tables of other schemas, such as `REFERENCES sakila.film (film_id)`. The `schemaDependencies` setting in `msm.project.json` lists these schemas. MSM reads their objects to check such foreign keys and to show them on diagrams. It never creates them: no release, update script, or deployment script holds them. An entry of `schemaDependencies` has one of two forms:

* A name, such as `"sakila"`, is a stored reference. The project keeps the `CREATE` statements of the schema's tables, sequences, and views in `development/references/<schema>.sql`. The `reference` source of `msm.import_schema` writes the file from a server, and `msm.set_schema_statements` and `msm.edit_schema` change it.
* `{"schema": "sakila", "project": "../sakila.msm.project"}` is a linked project. MSM reads the schema's objects from the development state of that MSM project, and never writes into it from the linking project. A change to its objects is made in the linked project.

The tools refuse a change to a linked schema with this message:

```
The schema `sakila` is kept in the linked project `/path/sakila.msm.project`; change it there.
```

An agent can't link a project or change the `checkReferences` setting, because `msm.set_project_settings` serves the MariaDB VS Code extension only. These settings are on the Referenced Schemas tab of Edit MSM Project in the extension.

{% hint style="info" %}
Referenced schemas require MariaDB Shell 26.12.2 or later.
{% endhint %}

## msm.compare_schema

Compares two versions of a schema and writes nothing, on the server or in the project. By default, it compares a schema on a server with the catalog that its deployment left, to show whether the schema was changed by hand. It can also compare the schema on a server with a version of the project, or two versions of the project without a server. The tool is read only.

| Argument | Description |
| --- | --- |
| `connection_id` | A connection ID returned by `db.connect`. Required where a side is `deployed`, `live`, or `release`. |
| `schema` | The schema on the server. Required with `connection_id`. |
| `expected` | What the schema should be: `deployed` (default), the catalog that the deployment left in the schema; `release`, the released version that the server's schema has; `development`, the project's development snapshot; `previous`, the last release before the development version; or a release's version, `"x.y.z"`. |
| `actual` | What the schema is: `live` (default), the schema on the server; `development`; or a release's version, `"x.y.z"`. |
| `schema_project_path` | The path of the schema project directory, required where a side isn't `deployed` or `live`. Default: the MCP server's working directory. |
| `substitutions` | Optional. Where a version of the project is compared with `live` or `deployed`, the values that the schema was deployed with for the project's substitutions, as `msm.deploy_schema` takes them. |
| `objects` | Optional. Only these objects, on both sides, as `{tables, views, procedures, functions, triggers, events, sequences: [names]}`. The result then has `partial` set to `true`. |
| `reference` | Optional. A name in the project's `schemaDependencies`. The tool then compares that referenced schema's development state with the schema of that name on the server. `expected` must be `development` and `actual` must be `live`, which are the defaults with `reference`. `schema` defaults to the reference's name, and `substitutions` is refused. |

Tables are compared by their columns, indexes, foreign keys, checks, and options; procedures, functions, triggers, and events also by their bodies; sequences by their settings; and views by `ALGORITHM`, `SQL SECURITY`, and `CHECK OPTION`. Differences only in how the server writes a definition, such as its type names or the names it gives unnamed keys, aren't reported. MSM's own `msm_` objects are left out.

With `reference`, a stored reference is compared on the objects that it holds only, and where it differs, a warning says to import it again with the `reference` source of `msm.import_schema`. A linked project is compared on all its objects.

The result has the `schema`, the sides compared as `expected` and `actual`, `version` (the version that MSM deployed on the server, or `null`), `snapshot_current`, `source_hash` (of the development side compared), `equal`, `diff`, `uncertain`, and `warnings`, and with `reference`, `reference` with its `name`, `origin`, and `project`. `diff` has `added`, `dropped`, and `changed` for each kind of object. `uncertain` lists texts, such as a view's `SELECT`, that are written differently and may mean the same: read their `expected` and `actual` to judge them.

## MSM Extensions

An MSM extension is a function of an installed MariaDB Shell plugin that works on a schema project. An extension rewrites the files that it generates as a whole, so don't edit them by hand.

MSM ships these extensions in the `msmCoreExt` collection:

| Extension | What it does |
| --- | --- |
| `msmCoreExt.generateAuditLogTriggers` | Writes triggers that log every change of the selected tables into an `audit_log` table, and creates that table if the schema has none. |
| `msmCoreExt.exportSchemaOverview` | Writes an overview of the schema, in Markdown or as an interactive HTML page, into the folder given as `directory`. It includes each object's comments and its SQL. It changes nothing in the project. |
| `msmCoreExt.colorFigures` | Gives the figures selected on a diagram the color `color` (`#RRGGBB`). |

The MCP server that the MariaDB VS Code extension starts (`--gui`) serves every installed extension. Any other server serves only the extensions that the user allows with `mcp setup --msmExtensions=<id>[,<id>...]`, and offers the two tools only when at least one is allowed. The server reads the list when it starts.

### msm.list_extensions

Lists the MSM extensions that the server serves. The tool is read only.

| Argument | Description |
| --- | --- |
| `schema_project_path` | The path of the schema project directory, for each extension's last run there. Default: the MCP server's working directory. Outside a project, the extensions are listed without their last runs. |
| `target` | Optional. Only the extensions offered for this target: `project`, `schema`, `table`, `view`, `procedure`, `function`, `trigger`, `event`, `sequence`, or `diagram`. |

The result has `extensions` and `problems`. Each extension has its id (`extension`), `caption`, `description`, `icon`, `targets`, the `objects` (kinds) or the single `object` it works on, `diagram` (`{}` for an extension that works on a diagram), its `parameters` (`name`, `type`, `required`, `default`, `description`, `caption`, `choices`, and `input`, which is `directory` for a folder), its `last_run` in the project, and `stale`, which is `true` when the development script changed since that run. `problems` says why a plugin function with an MSM definition isn't offered.

### msm.run_extension

Runs an MSM extension on a schema project. Its arguments are stored as the extension's last run in `msm.project.json`.

| Argument | Description |
| --- | --- |
| `extension` | The extension's id, such as `msmCoreExt.generateAuditLogTriggers`. |
| `schema_project_path` | The path of the schema project directory. Default: the MCP server's working directory. Must be in an allowed path. |
| `objects` | Optional. For an extension that works on a selection, the names by kind, such as `{"tables": ["orders"]}`. Default: the extension's own default. |
| `object` | For an extension that works on one object: `{kind, name}`, and `table` for a trigger. |
| `options` | Optional. The extension's other parameters, by name. A folder parameter (`input` is `directory`) can be relative: it's taken from the project directory, and `~` is expanded. It must be in an allowed path. |
| `diagram` | For an extension that works on a diagram: `{name, figures}`, the diagram and the IDs of the figures meant. The extension also gets the objects that those figures show. An ID that the diagram doesn't have is left out, with a warning. |

The result has the `extension`, a `message`, the `files` written (including any file the extension writes outside the project), `warnings`, `diagrams` (the diagrams that the extension changed), and `result`, which is what the extension returned beyond these.

## Script Sections

| Create script | Update script | Contents |
| --- | --- | --- |
| 130 | 230 | Helper routines, with names prefixed `msm_`. |
| 140 | 240 | Non-idempotent statements: tables, sequences, and base data. In an update script, all `ALTER` statements, data backfills, and every `DROP` of a table, sequence, view, trigger, or event that the new version no longer has. |
| 150 | 260 | Idempotent statements: views, procedures, functions, triggers, and events. Section 260 holds only the `DROP PROCEDURE IF EXISTS` and `DROP FUNCTION IF EXISTS` of the routines that the new version no longer has. |
| 160 | — | The schema snapshot and diagrams. Written by MSM; never edit this section. |
| 170 | 270 | Authorization. Section 170: `CREATE ROLE IF NOT EXISTS` and `GRANT`. Section 270: only `REVOKE` and `DROP ROLE`. |
| 180 | 280 | Optional MariaDB REST Service endpoints, with `CREATE OR REPLACE REST` statements. Section 280 removes the endpoints that the new version no longer has, and the `prepare` action of `msm.run_release_action` fills it. |
| 190 | 290 | Removal of the `msm_` helpers. |

Sections 140, 240, 170, and 270 become the body of a stored procedure in the generated script. Write them as plain statements terminated by `;`, without `DELIMITER` or `USE`, and use dynamic SQL for conditional DDL. Sections 130, 150, 160, 180, 230, 260, 280, 190, and 290 are emitted at the top level and use `DELIMITER %%` for routine bodies.

The deployment script runs the target version's sections 150, 170, and 180 in full on every deployment, after the table changes. New and changed views, routines, roles, grants, and REST endpoints therefore reach upgraded schemas without any statement in the update script. The update script only needs what these sections can't express: table changes and the `DROP` of removed objects in section 240, the `DROP` of removed routines in section 260, and `REVOKE` or `DROP ROLE` in section 270. Update scripts created by an older version of MSM have a section 250, which isn't deployed. Leave it empty.

{% hint style="warning" %}
Don't grant privileges in section 270. On an upgrade, it runs before section 170, so a role that is new in the version doesn't exist yet, and the deployment fails with error 1133.
{% endhint %}

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
