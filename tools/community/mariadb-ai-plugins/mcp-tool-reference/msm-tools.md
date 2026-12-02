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

The MCP server serves the following 16 `msm.*` tools. The last three need a connection, so the server offers them only when it also serves the `db.*` group.

| Tool | Description |
| --- | --- |
| `msm.create_project` | Creates a schema project directory, `<schema>.msm.project/`. |
| `msm.import_workbench_model` | Creates a schema project from a MySQL Workbench model, with its EER diagrams. |
| `msm.list_projects` | Lists the schema projects of the project list. |
| `msm.get_project_information` | Returns the project's settings and versions, and the deployment scripts that are missing or belong to no release. |
| `msm.set_development_version` | Sets the version in section 910 of the development script. |
| `msm.get_section_sql_content` | Reads one section of a script. |
| `msm.set_section_sql_content` | Writes one section of a script. |
| `msm.set_schema_statements` | Adds, changes, and drops schema objects and MariaDB REST Service endpoints from plain `CREATE` and `DROP` statements. |
| `msm.edit_schema` | Changes schema objects by structured edits, such as one column's definition or a rename. |
| `msm.get_schema_diagrams` | Reads the diagrams: a summary, one diagram with the schema snapshot, or every row. |
| `msm.edit_schema_diagram` | Creates, lays out, edits, sets, renames, or removes a diagram. |
| `msm.prepare_release` | Takes a snapshot of the development script and creates the update script. |
| `msm.generate_deployment_script` | Creates the deployment script that creates or upgrades the schema. |
| `msm.deploy_schema` | Deploys a schema version to a server. |
| `msm.list_live_schema_objects` | Lists the objects of a schema on a server that `msm.import_live_schema` can import. |
| `msm.import_live_schema` | Creates a schema project from a schema on a server, as a background task. |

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

## msm.import_workbench_model

Creates a schema project from a MySQL Workbench model (`.mwb`) and adds it to the project list. It never imports into an existing project.

* Section 140 receives the tables, the foreign keys, and the model's rows as `INSERT` statements. A foreign key that closes a cycle goes into the `140-20` breakout file as `ALTER TABLE ... ADD CONSTRAINT`.
* Section 150 receives the views, routines, triggers, and events, made idempotent.
* Section 170 receives the roles and their `GRANT` statements.
* User-defined types are replaced by their SQL definition.
* The schema snapshot is made from that SQL, and then the model's EER diagrams are added: tables, views, routine groups, notes, and images, with their connections.
* Scripts attached to the model aren't imported.

| Argument | Description |
| --- | --- |
| `model_path` | The `.mwb` file. Must be in an allowed path. |
| `target_path` | Where to create the project. Must be in an allowed path. The project gets the name of the model's schema. |
| `schema` | Optional. The schema of the model to import. Required when the model has more than one. |
| `copyright_holder`, `copyrights`, `year_of_creation`, `license`, `overwrite_existing`, `enforce_target_path` | Optional. As for `msm.create_project`. |

The result has `project_path`, `schema`, the numbers of `tables`, `views`, `routines`, `triggers`, `events`, `roles`, and `inserted_rows`, the names of the `diagrams`, `scripts_not_imported`, `warnings`, and the `files` written. The warnings name what was left out, such as a foreign key to a table of another schema, a figure that shows no object of the schema, or an image larger than 512 KB or past 4 MB of images in one diagram. The import needs `mariadb-lsp`; without it, the call is refused before any directory is created.

## msm.list_projects

Lists the schema projects of the project list. The tool takes no arguments. Each entry has the project's `project_path`, its `schema_name`, whether the directory still `exists`, its `development_version` and `last_released_version`, and the `folder`, `caption`, and `color` it is listed with. The MCP server lists only the projects that agents may work on.

## msm.get_project_information

Returns the project's settings from `msm.project.json` and its versions. Versions are given as `"x.y.z"`.

| Argument | Description |
| --- | --- |
| `schema_project_path` | The path of the schema project directory. Default: the working directory. Must be in an allowed path. |

Besides the settings, the result has these fields:

| Field | Description |
| --- | --- |
| `currentDevelopmentVersion` | The version in section 910 of the development script. |
| `lastReleasedVersion` | The most recent release, or `null` before the first release. |
| `releasedVersions` | Every released version, oldest first. |
| `deploymentScriptVersions` | The versions of all generated deployment scripts, oldest first. |
| `missingDeploymentScripts` | The released versions without a deployment script. Generate each with `msm.generate_deployment_script`. |
| `unreleasedDeploymentScripts` | The deployment scripts that belong to no release. |
| `schemaDevelopmentFilePath` | The development script. |

`msm.deploy_schema` refuses to run while `missingDeploymentScripts` or `unreleasedDeploymentScripts` is not empty.

## msm.set_development_version

Sets the version in section 910 of the development script.

| Argument | Description |
| --- | --- |
| `version` | The development version, as `major.minor.patch`. |
| `schema_project_path` | The path of the schema project directory. Default: the working directory. Must be in an allowed path. |

## msm.get_section_sql_content

Reads one section of a script.

| Argument | Description |
| --- | --- |
| `file_path` | The script file. |
| `section_id` | The section number. |

## msm.set_section_sql_content

Writes one section of a script.

| Argument | Description |
| --- | --- |
| `file_path` | The script file. |
| `section_id` | The section number. |
| `sql_content` | The new section content. It replaces the whole body of the section. |

Always edit sections with `msm.get_section_sql_content` and `msm.set_section_sql_content`, so the section banners are never corrupted. To add, change, or drop a schema object or a REST endpoint, use `msm.set_schema_statements` instead. After the first release, a change made to section 140 with `msm.set_section_sql_content` gets no `ALTER TABLE` in the update script.

## msm.set_schema_statements

Puts plain SQL statements into the project, in the section and the form that each needs. The tool takes `CREATE` and `DROP` statements of tables, sequences, views, procedures, functions, triggers, and events, and of MariaDB REST Service services, schemas, views, procedures, and functions. Schema objects and REST items can be mixed in one call. Any other statement, such as `ALTER`, `RENAME`, or `SELECT`, is refused, as are `DELIMITER` lines.

| Argument | Description |
| --- | --- |
| `statements` | The SQL statements, one per item, without `DELIMITER` lines. Schema objects are named without the schema. A trailing `;` is optional. |
| `renames` | Optional. The columns renamed in the new definitions of existing tables, as `{"table": {"old column": "new column"}}`. A renamed column keeps its data. |
| `dropped_columns` | Optional. The columns whose drop is intended, as `{"table": ["column"]}`, after a call was refused because of a possible rename. |
| `expect` | Optional. One `{kind, name, table}` entry or `null` for each statement, with `table` for a trigger. A `CREATE` of a schema object that creates another object is refused before anything is written. |
| `replaces` | Optional. The REST object that the one `CREATE` of a REST object renames, as `{"kind": "object", "service": ..., "schema": ..., "object": ...}`. A service or schema can't be renamed this way. |
| `base_hash` | Optional. The `source_hash` of the schema snapshot that the caller knows. The call is refused if the snapshot was made again since. Omit it to work on the project as it is. |
| `schema_project_path` | The path of the schema project directory. Default: the working directory. Must be in an allowed path. |

The tool works as follows:

* An object that the project doesn't have is added. A table or sequence goes into section 140, and any other object goes into section 150 in a form that can run again.
* A view, procedure, function, trigger, or event that the project has is replaced where it stands. An unchanged definition is left as it is.
* A table that the project has is changed to the definition given. Its columns, keys, checks, and options change where the script defines them. Once the project has a release, the `ALTER TABLE` that a deployed server needs is kept for the next update script.
* A sequence that the project has is refused.
* A `DROP` of a schema object removes its statements. `DROP TABLE t, u` drops both tables. Once the project has a release, the `DROP` is kept for the next update script. The tool refuses to drop an object that another object needs, such as a table that a foreign key references, a sequence that a table uses, or a trigger that another trigger follows or precedes. With `IF EXISTS`, an object that the project doesn't have is skipped.
* A `CREATE REST SERVICE`, `SCHEMA`, `VIEW`, `PROCEDURE`, or `FUNCTION` is written into section 180 as `CREATE OR REPLACE`, and `IF NOT EXISTS` is refused. A schema names its service with `ON SERVICE /svc`, and an object its service and schema with `ON SERVICE /svc SCHEMA /p`. A statement that relies on `USE REST` is refused. An item that section 180 already creates is replaced where it stands, and a new item goes after the statements of its service or schema.
* A `DROP REST SERVICE`, `SCHEMA`, `VIEW`, `PROCEDURE`, or `FUNCTION` names its place in the same way, such as `DROP REST VIEW /o FROM SERVICE /svc SCHEMA /p`. It removes the item from section 180 with everything on it. The tool writes no `DROP`: the next `msm.prepare_release` writes the removal into the update script's section 280.
* All statements are one edit: either everything is written, or nothing is. A refusal names the statement, such as `Statement 2`. Without `base_hash`, the tool first makes the schema snapshot again if the script was edited by hand.

The result's `statements` has one entry for each statement, in order, with its `action`: `added`, `replaced`, `unchanged`, `dropped`, or `skipped` (a `DROP ... IF EXISTS` of an object that the project doesn't have). It also has the `files` written, the `migration` statements kept for the next update script, and `notes` on what couldn't be changed or should be checked.

{% hint style="warning" %}
A `CREATE TABLE` for an existing table must be the complete definition. A column that the definition leaves out is dropped, with its data on a deployed server, and a table option such as `ENGINE` or `DEFAULT CHARSET` that it leaves out is removed. `AUTO_INCREMENT=n` is kept. To rename a column, name it in `renames`. If a dropped column and an added column are alike apart from the name, the call is refused and nothing is written, until `renames` names the rename or `dropped_columns` confirms the drop.
{% endhint %}

## msm.edit_schema

Changes schema objects by structured edits instead of SQL. It is the shorter way to change part of a table, such as one column's type, because it doesn't need the table's complete `CREATE TABLE`. The tool changes the development script and the files it includes, where `msm.set_schema_statements` would, and once the project has a release, it keeps the same migration statements for the next update script. Renamed objects keep their data, and diagrams follow them.

| Argument | Description |
| --- | --- |
| `edits` | The edits, applied in order, each an object with its `op` and members. A later edit uses the names that an earlier one gave. |
| `base_hash` | The `source_hash` of the schema snapshot that the edits were made against, which the summary of `msm.get_schema_diagrams` returns as `schema_definition.source_hash`. The call is refused if the snapshot was made again since: read it again and redo the edits. |
| `schema_project_path` | The path of the schema project directory. Default: the working directory. Must be in an allowed path. |

The `op` of an edit takes these values: `rename_table`, `rename_view`, `rename_column`, `rename_routine`, `add_table`, `drop_table`, `add_column` (with `after` or `first`), `modify_column` (`table`, `column`, `new_column`), `drop_column`, `set_table_options` (`null` removes an option), `add_index`, `drop_index`, `set_primary_key`, `add_foreign_key`, `drop_foreign_key`, `add_view`, `replace_view`, `drop_view`, `add_routine`, `replace_routine`, `drop_routine`, `add_trigger`, `replace_trigger`, `rename_trigger`, `drop_trigger`, `add_event`, `replace_event`, `rename_event`, `drop_event`, `add_sequence`, `rename_sequence`, and `drop_sequence`. Objects are given in the shape that the schema snapshot of `msm.get_schema_diagrams` has them. A member that an object leaves out takes the snapshot's default, so `modify_column` needs the column's complete definition. A routine edit needs `kind`, `procedure` or `function`, only when both kinds have the name.

Either all edits are written or none is. The result has `rows`, the diagrams view afterwards with the new `source_hash`, the `files` written, the `migration` statements kept for the next update script, and `notes` on what the edits couldn't change.

```json
{"op": "modify_column", "table": "customers", "column": "email",
 "new_column": {"name": "email", "type": "VARCHAR(320)", "nullable": false}}
```

## Schema Diagram Tools

Section 160 of the development script holds the `msm_schema_diagrams` view. It has one `schema_definition` row with a snapshot of the schema objects that the `CREATE` statements define, and one row for each diagram. The `create` and `layout` actions make the snapshot again first where the development script changed.

| Tool | Arguments | Description |
| --- | --- | --- |
| `msm.get_schema_diagrams` | `schema_project_path`, `diagram`, `all_rows` | Read only. Without `diagram` and `all_rows`, returns the summary: the snapshot's table count, whether it is current, and its `source_hash`, and each diagram's name, counts of figures and connections, and `hash`. With `diagram`, returns that diagram, with its `hash`, and the snapshot. With `all_rows` set to `True`, returns every row. The picture of an image figure is left out. |
| `msm.edit_schema_diagram` | `action`, `diagram`, `tables`, `views`, `sequences`, `routines`, `events`, `keep_placed`, `document`, `edits`, `base_hash`, `new_name`, `schema_project_path` | Changes a diagram. Each action takes only its own arguments, and the tool refuses an argument that belongs to another action, naming the arguments the action takes. Every answer has the `files` written and, except for `remove`, the diagram's `hash` afterwards. |

The `action` argument of `msm.edit_schema_diagram` takes these values:

| Action | Arguments | Description |
| --- | --- | --- |
| `create` | `diagram`, `tables`, `views`, `sequences`, `routines`, `events` | Adds a diagram, laid out, of the given tables (default: all tables) and of the views, sequences, routines, and events named. Every foreign key between two tables shown gets a connection. |
| `layout` | `diagram`, `tables`, `views`, `sequences`, `routines`, `events`, `keep_placed` | Adds the objects named to a diagram and lays out the figures without a position. With `keep_placed` set to `False`, the tool lays out every figure again. |
| `edit` | `diagram`, `edits`, `base_hash` | Changes the stored diagram by edits, applied in order. Either all edits are written or none is. The result's `changed` has one `{type, id, action}` entry for each figure, layer, or connection, with `type` `figure`, `layer`, or `connection` and `action` `added`, `changed`, or `removed`. |
| `set` | `document`, `base_hash` | Adds a diagram from an `msm-diagram/1` document, or replaces the diagram of that name. The document carries the name, so `diagram` is refused. A figure without a position is placed by the `layout` action. Use it to replace a whole document; use `edit` for other changes. |
| `rename` | `diagram`, `new_name` | Renames a diagram. A name that another diagram has, compared case-insensitively, is refused. |
| `remove` | `diagram` | Removes a diagram. |

The `set` and `edit` actions take `base_hash`, the diagram's `hash` from `msm.get_schema_diagrams` or from the last answer. If the stored diagram has another hash, because someone changed it since, the call is refused with "The diagram `X` changed since the version the change was made against": read it again and redo the change. Without `base_hash`, the change applies to the diagram as stored.

### Diagram Edits

The `edit` action names figures by the object that they show: a table, view, or sequence figure by its table, view, or sequence name, and a REST object figure by its `restObject` path. A note, image, or group figure goes by its name. Any figure can also be named by its `id`. A name that more than one figure has is refused, naming their ids. Layers go by name or id.

Coordinates are page coordinates, where `left` grows to the right and `top` grows downwards, also for figures on a layer. The page grows to fit what moved or was added, and a layer that figures are put on grows to cover them. Neither ever shrinks. Adding schema objects to a diagram is done with the `layout` action.

| Op | Members | Description |
| --- | --- | --- |
| `move_figures` | `figures`, and `dx` and `dy`, or `left` and `top` | Moves figures by a distance, or to a place. Moved to a place, the figures keep their arrangement, and its top left corner goes there. |
| `resize_figure` | `figure`, `width`, `height` | Sets a figure's size; `width` or `height` can be left out. |
| `set_figure` | `figure`, and any of `color`, `upright`, `depth`, `expanded`, `columnsExpanded`, `indicesExpanded`, `foreignKeysExpanded`, `triggersExpanded`, `name`, `text` | Changes a figure's settings. `name` is for a note, image, or group figure, and `text` for a note. |
| `remove_figures` | `figures` | Removes figures and their connections. The objects stay in the schema. |
| `add_note` | `text`, `left`, `top`, and optionally `width`, `height`, `color` | Adds a note. |
| `add_layer` | `name`, and optionally `color`, `figures`, `left`, `top`, `width`, `height` | Adds a layer. Give the rectangle with all four of `left`, `top`, `width`, and `height`, or give `figures` alone, and the layer is their bounding box plus a margin. With neither, the op is refused. |
| `set_layer` | `layer`, and any of `name`, `color`, `left`, `top`, `width`, `height` | Changes a layer. Its figures stay where they are on the page. |
| `move_layer` | `layer`, `dx`, `dy` | Moves a layer with its figures. |
| `remove_layer` | `layer` | Removes a layer. Its figures stay where they are on the page. |
| `put_on_layer` | `figures`, `layer` | Puts figures on a layer, or with `layer` set to `null`, takes them off any layer. They stay where they are on the page. |
| `set_connection` | `table`, `foreignKey`, and any of `visible`, `caption`, `middleSegmentOffset`, `drawSplit` | Changes the connection of a foreign key, named by the table that owns it. The diagram must have that connection; the `layout` action adds missing ones. |

```json
[{"op": "move_figures", "figures": ["orders"], "dx": -300, "dy": 0},
 {"op": "add_layer", "name": "Sales", "figures": ["orders", "customers"]}]
```

## msm.prepare_release

Takes a snapshot of the development script and, from the second release on, creates the update script from the previous release. The update script receives the migration statements that `msm.set_schema_statements` kept, and section 280 receives the removal of every REST service, schema, object, and auth app link that the previous release's section 180 created and this release's doesn't. The release fails if the schema snapshot can't be made from the development script.

| Argument | Description |
| --- | --- |
| `version` | The version to release. |
| `next_version` | The next development version. |
| `schema_project_path` | The path of the schema project directory. Default: the working directory. Must be in an allowed path. |
| `allow_to_stay_on_same_version` | Whether to allow the development to stay on the same version. Default: `False`. |
| `overwrite_existing` | Whether to replace existing files. Default: `False`. |

## msm.generate_deployment_script

Creates the deployment script that creates or upgrades the schema.

| Argument | Description |
| --- | --- |
| `version` | The version to generate. |
| `schema_project_path` | The path of the schema project directory. Default: the working directory. Must be in an allowed path. |
| `overwrite_existing` | Whether to replace an existing script. Default: `False`. |

{% hint style="danger" %}
Run `msm.prepare_release`, then complete the update script, and only then run `msm.generate_deployment_script`. The update script holds only the changes made with `msm.set_schema_statements`. Changes made by hand, data backfills, removed procedures and functions (section 260), and revoked privileges (section 270) must be added to it. A script generated before the update script is complete creates the schema correctly on an empty server but doesn't upgrade an existing installation correctly.
{% endhint %}

## msm.deploy_schema

Deploys a schema version to a server. If the schema exists, it is upgraded to the version. The tool refuses to run while a released version has no deployment script or a deployment script belongs to no release, and the refusal names the versions. Check both lists with `msm.get_project_information` first.

| Argument | Description |
| --- | --- |
| `connection_id` | A connection ID returned by `db.connect`. |
| `version` | Optional. The version to deploy. Default: the latest version that has a deployment script. |
| `schema_project_path` | The path of the schema project directory. Default: the working directory. Must be in an allowed path. |
| `backup` | Whether to dump an existing schema before the upgrade, so it can be restored if the upgrade fails. Default: `False`. |
| `backup_directory` | Where to write the backup. |
| `online_alter` | Optional. The online `ALTER TABLE` limits for this deployment, which take precedence over the project's `onlineAlter` setting. The keys are `enabled`, `maxRebuildBytes`, `galeraMaxBytes`, `nboLock`, `maxLockedBytes`, `lockWait`, `maxRetries`, and `tables`. |

An upgrade runs each `ALTER TABLE` in the least disruptive way that the server accepts: `INSTANT`, then `NOCOPY`, `INPLACE`, and `COPY` with `LOCK=NONE`, and then with a lock.

## msm.list_live_schema_objects

Lists the objects of a schema on a server that `msm.import_live_schema` can import: tables with their triggers, views with the objects that each reads, procedures, functions, triggers, events, and sequences. The result also has `schema_version`, the version that MSM deployed of the schema, or `null`.

| Argument | Description |
| --- | --- |
| `connection_id` | A connection ID returned by `db.connect`. |
| `schema` | The schema on the server. |

## msm.import_live_schema

Creates a schema project from a schema on a server. The development script receives the `CREATE` statements of the schema's objects, without `DEFINER` clauses, the schema's name, and `AUTO_INCREMENT` counters. Data, users, roles, grants, and MSM's own objects aren't imported. The server isn't changed.

| Argument | Description |
| --- | --- |
| `connection_id` | A connection ID returned by `db.connect`. |
| `schema` | The schema on the server. The project gets its name. |
| `target_path` | Where to create the project. Must be in an allowed path. |
| `objects` | Optional. The objects to import, as `{tables, views, procedures, functions, triggers, events, sequences: [names]}`. A kind that is left out imports none. Default: all objects. |
| `copyright_holder`, `copyrights`, `year_of_creation`, `license`, `overwrite_existing`, `enforce_target_path`, `folder`, `caption`, `color` | Optional. As for `msm.create_project`. |

The import runs as a background task and returns a `task_id`. Follow it with `task.get` and stop it with `task.cancel`. A cancelled import leaves no project behind.

## Script Sections

| Create script | Update script | Contents |
| --- | --- | --- |
| 130 | 230 | Helper routines, with names prefixed `msm_`. |
| 140 | 240 | Non-idempotent statements: tables, sequences, and base data. In an update script, all `ALTER` statements, data backfills, and every `DROP` of a table, sequence, view, trigger, or event that the new version no longer has. |
| 150 | 260 | Idempotent statements: views, procedures, functions, triggers, and events. Section 260 holds only the `DROP PROCEDURE IF EXISTS` and `DROP FUNCTION IF EXISTS` of the routines that the new version no longer has. |
| 160 | — | The schema snapshot and diagrams. Written by MSM; never edit this section. |
| 170 | 270 | Authorization. Section 170: `CREATE ROLE IF NOT EXISTS` and `GRANT`. Section 270: only `REVOKE` and `DROP ROLE`. |
| 180 | 280 | Optional MariaDB REST Service endpoints, with `CREATE OR REPLACE REST` statements. Section 280 removes the endpoints that the new version no longer has, and `msm.prepare_release` fills it. |
| 190 | 290 | Removal of the `msm_` helpers. |

Sections 140, 240, 170, and 270 become the body of a stored procedure in the generated script. Write them as plain statements terminated by `;`, without `DELIMITER` or `USE`, and use dynamic SQL for conditional DDL. Sections 130, 150, 160, 180, 230, 260, 280, 190, and 290 are emitted at the top level and use `DELIMITER %%` for routine bodies.

The deployment script runs the target version's sections 150, 170, and 180 in full on every deployment, after the table changes. New and changed views, routines, roles, grants, and REST endpoints therefore reach upgraded schemas without any statement in the update script. The update script only needs what these sections can't express: table changes and the `DROP` of removed objects in section 240, the `DROP` of removed routines in section 260, and `REVOKE` or `DROP ROLE` in section 270. Update scripts created by an older version of MSM have a section 250, which isn't deployed. Leave it empty.

{% hint style="warning" %}
Don't grant privileges in section 270. On an upgrade, it runs before section 170, so a role that is new in the version doesn't exist yet, and the deployment fails with error 1133.
{% endhint %}

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
