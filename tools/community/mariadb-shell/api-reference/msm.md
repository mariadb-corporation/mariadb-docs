---
description: >-
  Plugin to manage database schemas.
---

# msm

This global object is used to manage database schemas.

## Objects and Classes

| Name | Description |
| --- | --- |
| [`msm.get`](msm/msm-get.md) | Used to get detailed information about the database schema project. |
| [`msm.set`](msm/msm-set.md) | Used to set database schemas project values. |

## Functions

| Function | Description |
| --- | --- |
| [`add_project()`](#add_project) | Adds an existing schema project to the project list |
| [`cd()`](#cd) | Changes the current working directory. |
| [`compare_schema()`](#compare_schema) | Compares two versions of a schema: on a server, deployed, in development or released |
| [`create_new_project_folder()`](#create_new_project_folder) | Creates a new schema project folder. |
| [`create_schema_diagram()`](#create_schema_diagram) | Adds a diagram of the schema's tables to a schema project, laid out |
| [`deploy_schema()`](#deploy_schema) | Deploys the database schema |
| [`dump_rest_sdk()`](#dump_rest_sdk) | Writes the REST client SDK of a REST service a schema project defines |
| [`edit_schema()`](#edit_schema) | Changes schema objects in the SQL of a schema project |
| [`generate_deployment_script()`](#generate_deployment_script) | Generate the deployment script for a release |
| [`import_live_schema()`](#import_live_schema) | Creates a schema project from a schema on a server |
| [`import_schema_reference()`](#import_schema_reference) | Stores the tables, sequences and views of another schema on a server in a schema project |
| [`import_workbench_model()`](#import_workbench_model) | Creates a schema project from a MySQL Workbench model (.mwb) |
| [`info()`](#info) | Returns basic information about this plugin. |
| [`layout_schema_diagram()`](#layout_schema_diagram) | Adds tables, views, sequences, routines and events to a diagram of a schema project and lays its figures out |
| [`list_extensions()`](#list_extensions) | Lists the MSM extensions the installed shell plugins offer |
| [`list_live_schema_objects()`](#list_live_schema_objects) | Lists the objects of a schema on a server that msm.importLiveSchema can import |
| [`list_projects()`](#list_projects) | Returns the schema projects in the project list |
| [`list_schema_diagrams()`](#list_schema_diagrams) | Lists the schema diagrams of a schema project |
| [`ls()`](#ls) | Shows the content of the current working directory. |
| [`online_alter_table()`](#online_alter_table) | Runs one ALTER TABLE online, the least disruptive way the server accepts |
| [`prepare_release()`](#prepare_release) | Adds a new database schema release |
| [`pwd()`](#pwd) | Returns the current working directory. |
| [`remove_project()`](#remove_project) | Removes a schema project from the project list |
| [`remove_schema_diagram()`](#remove_schema_diagram) | Removes a diagram from a schema project |
| [`rename_schema()`](#rename_schema) | Renames the schema of a project that has no release yet |
| [`rename_schema_diagram()`](#rename_schema_diagram) | Renames a diagram of a schema project |
| [`run_extension()`](#run_extension) | Runs an MSM extension on a schema project |
| [`split_sections()`](#split_sections) | Splits sections of a project's development script into breakout files by object kind |
| [`update_project()`](#update_project) | Changes how a listed schema project is filed and shown |
| [`update_schema_definition()`](#update_schema_definition) | Makes the schema snapshot of a project's diagrams again |
| [`version()`](#version) | Returns the version number of the plugin |

## add_project()

Adds an existing schema project to the project list

```python
msm.add_project(project_path[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `project_path` | String - The path to the schema project folder. |
| `kwargs` | Dictionary - Additional options. |

Adding a project that is listed already changes the details given and keeps the others.

### Returns

The project as msm.listProjects reports it.

The kwargs parameter accepts the following options:

* folder: String - The folder of the list to file the project in, such as "/Shop/Production". Defaults to the top level for a new entry.
* caption: String - The caption to show the project with.
* color: String - The color to show the project in: red, orange, yellow, green, blue or purple.
* mcp\_access: Bool - Whether LLMs may work on the project through an MCP server started without --gui. Defaults to True for a new entry.

## cd()

Changes the current working directory.

```python
msm.cd(directory)
```

| Parameter | Description |
| --- | --- |
| `directory` | String - The directory to change the current working directory to. Use .. to change to the parent directory. |

### Returns

None

## compare_schema()

Compares two versions of a schema: on a server, deployed, in development or released

```python
msm.compare_schema([schema][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `schema` | String - The schema on the server, where a side is \`deployed\`, \`live\` or \`release\`. |
| `kwargs` | Dictionary - Additional options. |

The schema's objects are read from the server (SHOW CREATE) by the mariadb-lsp binary, as a project's are from its script. By default the schema on the server is compared with what its deployment left in the schema itself, which tells what was changed by hand since; it can also be compared with a project's development snapshot or one of its releases, and two versions of a project can be compared with each other, without a server. Tables compare by their columns, indexes, foreign keys, checks and options; routines, triggers and events also by their bodies. What only spells differently on the server (types, defaults, the names and indexes it adds itself) is no difference. Nothing is written.

### Returns

The schema, the two sides compared, the version msm deployed of it on the server, the differences by kind of object (added: only on the actual side, dropped: missing there, changed: with the members that differ, expected and actual), whether the two are equal, the texts that could not be told changed from only written differently (a view's SELECT, an expression; uncertain; with a mariadb-lsp that has the \`canonical\` command, only those it could not key, each with its reason), and warnings.

The kwargs parameter accepts the following options:

* expected: String - What the schema should be: \`deployed\` (the default), the catalog the deployment left in the schema's msm\_metadata view; \`release\`, the released version the server says the schema has; \`development\`, the project's development snapshot; \`previous\`, the last release before the development version; or a release's version, x.y.z.
* actual: String - What it is: \`live\` (the default), the schema on the server; \`development\`; or a release's version.
* schema\_project\_path: String - The path to the schema project, for every side but \`deployed\` and \`live\`. Defaults to the working directory.
* substitutions: Dictionary - Where a version of the project is compared with the server or its deployed catalog, the values the schema was deployed with for the project's substitutions. Defaults to their defaults.
* objects: Dictionary - Only these objects, on both sides: lists of names by kind (tables, views, procedures, functions, triggers, events, sequences). The tables bring their triggers without a triggers list. Defaults to all.
* reference: String - One of the project's referenced schemas (a name of its schemaDependencies), compared instead of the project's own: its development state (a stored reference's file, on the objects it holds, or a linked project's development snapshot) with the schema of that name on the server. Then expected is \`development\` and actual \`live\`, and schema defaults to the reference's name.
* session: Object - The database session to use. Defaults to the global session.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

The substitutions option accepts any key/value pair.

The objects option accepts any key/value pair.

## create_new_project_folder()

Creates a new schema project folder.

```python
msm.create_new_project_folder([schema_name][, target_path][, copyright_holder][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `schema_name` | String - The name of the schema. |
| `target_path` | String - The path to the schema project folder. |
| `copyright_holder` | String - The name of the copyright holder. |
| `kwargs` | Dictionary - Additional options. |

### Returns

None

The kwargs parameter accepts the following options:

* overwrite\_existing: Bool - If the project folder already exists, overwrite it.
* allow\_special\_chars: Bool - If set to True, allows all characters.
* license: String - The license to use for the project.
* enforce\_target\_path: Bool - If set to true, the target\_path is created if it does not yet exist.
* copyrights: Array - The copyright notices of the project, for a project held by more than one copyright holder. When given, it takes the place of copyright\_holder.
* year\_of\_creation: String - The year of creation of the copyright, for a project that existed before. Defaults to the current year. It is stored in msm.project.json, where it can be changed later; the year of the last update follows by itself when a change is applied in a later year.
* add\_to\_project\_list: Bool - Whether to add the new project to the project list (see msm.listProjects). Defaults to True.

## create_schema_diagram()

Adds a diagram of the schema's tables to a schema project, laid out

```python
msm.create_schema_diagram(name[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `name` | String - The name of the new diagram. |
| `kwargs` | Dictionary - Additional options. |

The tables are laid out in layers: a table referred to by a foreign key goes above the tables referring to it, with as few crossing connections as the layout finds, and tables without foreign keys are packed in rows below. Every foreign key between two tables shown gets a connection. Views and sequences get a figure each, routines are listed on one routine group figure and events on one event group figure, placed below the tables; none of them gets connections. Objects of the schemas the project references are shown only when named in referenced; a foreign key into one of them gets a connection too. The schema snapshot is made again first where the development script changed since it was made, which needs the mariadb-lsp binary.

On the command line give the lists as JSON, for example --tables='\["customer","orders"\]'.

### Returns

The diagram's name, its number of figures and connections, and the files written.

The kwargs parameter accepts the following options:

* tables: Array - The tables to show. Defaults to all tables of the schema.
* views: Array - Views to show as well. Defaults to none.
* routines: Array - Routines (procedures and functions) to list on a routine group figure. Defaults to none.
* events: Array - Events to list on an event group figure. Defaults to none.
* sequences: Array - Sequences to show. Defaults to none.
* referenced: Dictionary - Tables, views and sequences of the schemas the project references (schemaDependencies in msm.project.json) to show, by schema, for example {"sakila": \["film", "language"\]}. Defaults to none.
* setup: Dictionary - The diagram's settings: pageSettings (paper A3, A4, A5, Letter, Legal or Tabloid, orientation portrait or landscape, marginLeft, marginTop, marginRight and marginBottom in mm, scale in diagram units per mm; A4 portrait by default), pages ({"horizontal": n, "vertical": m}, 1 x 1 by default, more where the figures need them), description, and showIndexes, showForeignKeys and showSectionNames.
* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

The referenced option accepts any key/value pair.

The setup option accepts any key/value pair.

## deploy_schema()

Deploys the database schema

```python
msm.deploy_schema([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

Deploys the given version of the database schema. If no version is given, the latest available version will be deployed.

If an existing schema version is upgraded and backups are enabled, a dump of that schema is created first, and is loaded back should the update fail. Without backups the schema is left as the failed update leaves it, so no dump is written and nothing is restored.

A log will be written during the update.

### Returns

A string containing information about the performed operation, or the dict with\_verification asks for

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.
* version: String - The version to deploy.
* backup\_directory: String - The directory to be used for backups.
* backup: Bool - Whether to dump an existing schema before updating it, so it can be restored if the update fails. Defaults to False.
* substitutions: Dictionary - The values of the substitutions the project declares in msm.project.json, e.g. {"schema\_prefix": "acme\_"}. Every /\*&lt;msm:name&gt;\*/ comment in the scripts and in the schema name is replaced with its value before the scripts run.
* online\_alter: Dictionary - This deployment's online ALTER TABLE setting, over the project's \`onlineAlter\` in msm.project.json, e.g. {"maxRebuildBytes": 1073741824} or {"enabled": false}. The keys are enabled, maxRebuildBytes, galeraMaxBytes, nboLock, maxLockedBytes, lockWait, maxRetries and tables (per table, the same keys but tables).
* check\_references: Bool - Whether to check first that the server has the other schemas' tables, views and columns the version's foreign keys and views name, refusing the deployment where one is missing (Section 010 turns the foreign key checks off, so without it the deployment succeeds without them). Defaults to the project's \`checkReferences\` setting, false where it has none.
* check\_drift: Bool - Whether to check, before an upgrade, that the schema on the server is still what the release it is on deployed (nothing changed by hand since) and that release's file what was deployed of it, refusing the upgrade where either drifted or the check cannot run (it needs mariadb-lsp, unless the deployment fingerprint shows both unchanged). Defaults to the project's \`checkDrift\` setting, false where it has none.
* verify: Bool - Whether to compare the schema on the server with the deployed release afterwards and tell the result in the message (the differences also go to the update log). Only a report, the deployment stands whatever it finds. Where it verifies, a fingerprint of the deployment is added to the msm\_metadata VIEW, which a later drift check compares first. Defaults to true.
* lsp\_path: String - The mariadb-lsp binary or its folder, for the verification. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.
* with\_verification: Bool - Whether to return a dict instead of the message alone, with the message as \`result\` and what the verification found as \`verification\` (status verified, differs or failed, version, and objects that differ, uncertain or reason); \`verification\` is left out where none ran. What the drift check found is \`driftCheck\` (status clean, version, what it compared with as \`against\`, deployed or release, how as \`method\`, fingerprint or comparison, and uncertain), where one ran.
* session: Object - The database session to use.

The substitutions option accepts any key/value pair.

The online\_alter option accepts any key/value pair.

## dump_rest_sdk()

Writes the REST client SDK of a REST service a schema project defines

```python
msm.dump_rest_sdk(service, directory[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `service` | String - The service's path as Section 180 writes it, e.g. /svc or mike,anna@/svc. |
| `directory` | String - The folder for the SDK files, made where it is missing. |
| `kwargs` | Dictionary - Additional options. |

The same files rest.dumpSdkServiceFiles writes for a service on a server, made from MSM Section 180 of the project without a server: what the REST statements define is read with the MariaDB SQL language server's binary mariadb-lsp, the columns, keys and routines from the project's schema. The folder's mrs.config.json records the project (msmProject), so the SDK can be made again from it.

### Returns

directory, files (the paths written), service, sdk\_language and warnings: what the SDK may not have as a server would give it, and REST objects left out.

The kwargs parameter accepts the following options:

* options: Dictionary - service\_url, sdk\_language (TypeScript or Python), add\_app\_base\_class and header, as rest.dumpSdkServiceFiles takes them. Those not given are the ones stored in the folder, so none makes the SDK again as it was.
* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

The options option accepts any key/value pair.

## edit_schema()

Changes schema objects in the SQL of a schema project

```python
msm.edit_schema([edits][, base_hash][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `edits` | Array - The edits in order, each an object with its op: rename\_table, rename\_view, rename\_column, rename\_routine, add\_table, drop\_table, add\_column, modify\_column, drop\_column, set\_table\_options, add\_index, drop\_index, set\_primary\_key, add\_foreign\_key, drop\_foreign\_key, add\_view, drop\_view, add\_routine, drop\_routine, with their members as the language server's docs/edit-format.md gives them (modify\_column takes new\_column, the whole column, and after or first to move it). An add op gives no at or form: msm puts a new object next to those of its kind. |
| `base_hash` | String - The source\_hash of the schema snapshot the edits were made against. They are refused when the project's snapshot was made again since. With schema, the source\_hash of that schema's entry in the snapshot's referenced\_schemas. |
| `kwargs` | Dictionary - Additional options. |

Tables, columns, indexes, keys, views and routines are changed in the CREATE statements of the development script, and the files it includes, by the MariaDB SQL language server's binary mariadb-lsp; diagrams follow renamed objects, and the schema snapshot is made again. Once the project has a release, the statements that take a deployed schema along are kept in development/&lt;schema&gt;\_update\_next.sql, whose sections msm.prepareRelease moves into the next release's update script. Everything is written, or nothing.

With schema, a schema the project refers to as a stored reference (see msm.importSchemaReference), the edits change its tables, sequences and views in development/references/&lt;schema&gt;.sql instead, and keep nothing for an update script. A table or column the project's own foreign keys point at is not renamed or dropped. A schema the project links is changed in the linked project. A foreign key the edits add into another schema needs that schema in schemaDependencies; one in a stored reference stays between its own tables.

On the command line give the edits as a JSON file with --editsFile.

### Returns

rows (the metadata VIEW afterwards), files written, migration (the statements kept for the next update script), migration\_file and notes on what was not changed.

The kwargs parameter accepts the following options:

* edits\_file: String - A JSON file holding the edits, instead of edits.
* schema: String - A schema the project refers to as a stored reference, whose objects the edits change. Defaults to the project's own schema.
* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

## generate_deployment_script()

Generate the deployment script for a release

```python
msm.generate_deployment_script([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

The file path of the deployment script

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.
* version: String - The released version to create the deployment script for. Defaults to the last release, which an interactive session is asked to confirm.
* overwrite\_existing: Bool - Whether existing files should be overwritten. Defaults to False.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin. It is needed where an update script removes REST endpoints (its Section 280) and the version has a Section 180: a removal of what the version defines again is commented out, so it keeps its id.

## import_live_schema()

Creates a schema project from a schema on a server

```python
msm.import_live_schema(schema, target_path[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `schema` | String - The schema on the server; the project gets its name. |
| `target_path` | String - The folder to create the project folder in. |
| `kwargs` | Dictionary - Additional options. |

The development script gets the CREATE statements the server gives for the schema's objects, or for the selected ones: its tables and sequences (MSM Section 140), its views, routines, triggers and events (Section 150). DEFINER clauses, the schema's own name in qualified names and the tables' AUTO\_INCREMENT counters are left out, so the project deploys anywhere under any name. A section larger than the project's maxInlineSectionSize goes into breakout files under development/sections/. Then the schema snapshot is made from that SQL by the mariadb-lsp binary. Data, users, roles and grants are not imported, nor msm's own objects.

### Returns

The project's path and schema, the numbers of tables, sequences, views, routines, triggers and events, the version msm deployed of the schema where it has one, warnings on what was left out, and the files written.

The kwargs parameter accepts the following options:

* objects: Dictionary - The objects to import, {tables, views, procedures, functions, triggers, events, sequences: \[names\]}; a kind left out imports none of it. Defaults to all objects. A trigger needs its table.
* session: Object - The database session to use. Defaults to the global session.
* copyright\_holder: String - The name of the copyright holder.
* license: String - The license to use for the project.
* copyrights: Array - The copyright notices of the project, instead of copyright\_holder.
* year\_of\_creation: String - The year of creation of the copyright. Defaults to the current year.
* overwrite\_existing: Bool - If the project folder already exists, overwrite it.
* enforce\_target\_path: Bool - Create the target\_path if it does not yet exist.
* add\_to\_project\_list: Bool - Whether to add the new project to the project list (see msm.listProjects). Defaults to True.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

The objects option accepts any key/value pair.

## import_schema_reference()

Stores the tables, sequences and views of another schema on a server in a schema project

```python
msm.import_schema_reference(schema[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `schema` | String - The schema on the server. |
| `kwargs` | Dictionary - Additional options. |

A project whose tables refer to another schema keeps that schema's objects as a stored reference: their CREATE statements in development/references/&lt;schema&gt;.sql, read for the diagrams and the foreign keys, never released or deployed. This writes that file from the schema on the server, as msm.importLiveSchema writes a project: DEFINER clauses, the schema's own name in qualified names and AUTO\_INCREMENT counters are left out, and so are foreign keys to tables the reference does not hold. The whole file is written again, so a second import refreshes it. The schema is added to the project's schemaDependencies setting where it is not there yet, and the schema snapshot's referenced schemas are made again.

### Returns

The schema, the file written, whether the schema was added to schemaDependencies, the numbers of tables, sequences and views, the files written and warnings on what was left out.

The kwargs parameter accepts the following options:

* objects: Dictionary - The objects to store, {tables, sequences, views: \[names\]}; a kind left out stores none of it. Defaults to the objects the reference holds already, and for a new one to every table and sequence.
* session: Object - The database session to use. Defaults to the global session.
* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

The objects option accepts any key/value pair.

## import_workbench_model()

Creates a schema project from a MySQL Workbench model (.mwb)

```python
msm.import_workbench_model(model_path, target_path[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `model_path` | String - The .mwb file. |
| `target_path` | String - The folder to create the project folder in. |
| `kwargs` | Dictionary - Additional options. |

The development script gets the CREATE statements of a schema of the model: its tables and foreign keys, and the rows the model holds as INSERTs (MSM Section 140), its views, routines, triggers and events (Section 150), and its roles with their GRANTs (Section 170). A section larger than the project's maxInlineSectionSize goes into breakout files under development/sections/. User-defined types are replaced by their SQL definition. Then the schema snapshot is made from that SQL by the mariadb-lsp binary, and the model's EER diagrams are added. Scripts attached to the model are not imported, they are listed.

### Returns

The project's path and schema, the numbers of tables, views, routines, triggers, events, roles and inserted rows, the diagrams, the attached scripts that were not imported, warnings on what else was left out, and the files written.

The kwargs parameter accepts the following options:

* schema: String - The schema of the model to import. Needed when the model has several.
* copyright\_holder: String - The name of the copyright holder.
* license: String - The license to use for the project.
* copyrights: Array - The copyright notices of the project, instead of copyright\_holder.
* year\_of\_creation: String - The year of creation of the copyright. Defaults to the current year.
* overwrite\_existing: Bool - If the project folder already exists, overwrite it.
* enforce\_target\_path: Bool - Create the target\_path if it does not yet exist.
* add\_to\_project\_list: Bool - Whether to add the new project to the project list (see msm.listProjects). Defaults to True.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

## info()

Returns basic information about this plugin.

```python
msm.info()
```

### Returns

str

## layout_schema_diagram()

Adds tables, views, sequences, routines and events to a diagram of a schema project and lays its figures out

```python
msm.layout_schema_diagram(name[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `name` | String - The name of the diagram. |
| `kwargs` | Dictionary - Additional options. |

By default only the figures without a position (the objects just added, or figures a document given to msm.set.schemaDiagram leaves left and top out of) are laid out, as a block below the others; with keep\_placed set to false every table, view, sequence and group figure is laid out again. Figures on a layer, notes and images keep their place. Foreign keys between tables on the diagram that are not drawn get a connection. The schema snapshot is made again first where the development script changed since it was made, which needs the mariadb-lsp binary.

On the command line give the lists as JSON, for example --tables='\["invoice"\]'.

### Returns

The diagram's name, the objects added, the figures laid out (the tables, views, sequences and groups they show), the number of connections added, and the files written.

The kwargs parameter accepts the following options:

* tables: Array - Tables to add to the diagram. Defaults to none.
* views: Array - Views to add. Defaults to none.
* routines: Array - Routines to list on the diagram's routine group figure, which is added where the diagram has none. Defaults to none.
* events: Array - Events to list on the diagram's event group figure, likewise. Defaults to none.
* sequences: Array - Sequences to add. Defaults to none.
* referenced: Dictionary - Tables, views and sequences of the schemas the project references (schemaDependencies in msm.project.json) to add, by schema, for example {"sakila": \["film"\]}. Defaults to none.
* keep\_placed: Bool - Whether figures that have a position keep it. Defaults to true.
* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

The referenced option accepts any key/value pair.

## list_extensions()

Lists the MSM extensions the installed shell plugins offer

```python
msm.list_extensions([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

An MSM extension is a function of a shell plugin that works on a schema project, e.g. one that generates audit log triggers for the tables of the schema. A plugin offers one with @plugin\_function(..., msm={...}).

### Returns

extensions: each one's id (extension), caption, description, icon, targets, the objects or object it works on, its parameters, its last\_run in the project and whether it is stale (the schema changed since); problems: why functions are not offered.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project, for the arguments of each extension's last run there. Defaults to the working directory, where it is one.
* target: String - Only the extensions offered for this target: project, schema, or the kind of an object (table, view, procedure, function, trigger, event, sequence).

## list_live_schema_objects()

Lists the objects of a schema on a server that msm.importLiveSchema can import

```python
msm.list_live_schema_objects(schema[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `schema` | String - The schema on the server. |
| `kwargs` | Dictionary - Additional options. |

### Returns

The tables (with their comments and triggers), views (with what they read), procedures, functions, triggers (with their tables), events and sequences of the schema, the version msm deployed of it where it has one, and msm's own objects, which are never imported.

The kwargs parameter accepts the following options:

* session: Object - The database session to use. Defaults to the global session.
* lsp\_path: String - The mariadb-lsp binary or its folder, which finds what each view reads. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

## list_projects()

Returns the schema projects in the project list

```python
msm.list_projects()
```

The project list holds the schema projects the user works with, each filed in a folder of the list and shown with an optional caption and color. A project is added with msm.addProject, or when msm.createNewProjectFolder creates it.

### Returns

One dict per project, sorted by project path: project\_path, the folder it is filed in ("/" for the top level), caption and color ("" for none), mcp\_access (whether LLMs may work on it), the schema\_name its settings file states (None where that cannot be read), whether the folder still exists as a project and its last\_released\_version ("x.y.z", None where it has no release or cannot be read).

## list_schema_diagrams()

Lists the schema diagrams of a schema project

```python
msm.list_schema_diagrams([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

The diagrams are kept in MSM Section 160 of the development script, the \`msm\_metadata\` VIEW, one row per EER diagram after the catalog of the schema objects the CREATE statements define. The schema snapshot, those objects with where each is written, is the project's file development/schema\_definition.json.

### Returns

schema\_definition: the snapshot's table count and whether it matches the development script as it is now (None without a snapshot), and diagrams: their names, figure and connection counts.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.

## ls()

Shows the content of the current working directory.

```python
msm.ls([path])
```

| Parameter | Description |
| --- | --- |
| `path` | String - If specified, the contents of the path relative to the current working directory will be listed. |

### Returns

A list of sub-folders of the current working directory

## online_alter_table()

Runs one ALTER TABLE online, the least disruptive way the server accepts

```python
msm.online_alter_table(schema, table, spec[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `schema` | String - The table's schema. |
| `table` | String - The table. |
| `spec` | String - Everything after ALTER TABLE &lt;table&gt;, without ALGORITHM or LOCK. |
| `kwargs` | Dictionary - Additional options. |

Tries ALGORITHM=INSTANT, then NOCOPY, INPLACE and COPY with LOCK=NONE, then a Galera NBO where allowed, then LOCK=SHARED and LOCK=EXCLUSIVE, each with explicit clauses the server either honours or refuses at once. The result says which applied the change, or NEEDS\_EXTERNAL where none did and nothing was changed.

### Returns

A dict with method, applied, reason, table\_size, galera and steps.

The kwargs parameter accepts the following options:

* options: Dictionary - The limits, with the keys of msm.project.json's onlineAlter (maxRebuildBytes, galeraMaxBytes, nboLock, maxLockedBytes, lockWait, maxRetries); the defaults for those left out.
* session: Object - The database session to use. Defaults to the global one.

The options option accepts any key/value pair.

## prepare_release()

Adds a new database schema release

```python
msm.prepare_release([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

The list of generated files

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.
* version: String - The new version to create.
* next\_version: String - The next development version.
* allow\_to\_stay\_on\_same\_version: Bool - Whether to allow to stay on the same version for further development work. Defaults to False.
* overwrite\_existing: Bool - Whether existing files should be overwritten. Defaults to False.
* lsp\_path: String - The MariaDB SQL language server's binary, mariadb-lsp, or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin. A release makes the schema snapshot of its diagrams again and fails without it. It also works out the update script's Section 280: a DROP ... IF EXISTS of every REST service, schema and object, and a REMOVE AUTH APP ... IF EXISTS of every auth app link, the previous release's Section 180 created and this one's no longer does.

## pwd()

Returns the current working directory.

```python
msm.pwd()
```

### Returns

The current working directory.

## remove_project()

Removes a schema project from the project list

```python
msm.remove_project(project_path)
```

| Parameter | Description |
| --- | --- |
| `project_path` | String - The path to the schema project folder, as listed. |

The project folder on disk is left as it is.

### Returns

The project path as it was listed.

## remove_schema_diagram()

Removes a diagram from a schema project

```python
msm.remove_schema_diagram(name[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `name` | String - The name of the diagram. |
| `kwargs` | Dictionary - Additional options. |

### Returns

The files written.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.

## rename_schema()

Renames the schema of a project that has no release yet

```python
msm.rename_schema([new_schema_name][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `new_schema_name` | String - The new name. A dry run may leave it out, to learn whether the project can be renamed at all. |
| `kwargs` | Dictionary - Additional options. |

Everything that names the schema follows: schemaName and schemaFileName in msm.project.json, the development script's file names, the USE, CREATE SCHEMA, every qualifier and the banners in its SQL and the files it includes (found by the MariaDB SQL language server's binary mariadb-lsp), the pending update script, the lines of README.md and CHANGELOG.md the template wrote, the schema snapshot of the diagrams and - where it still has msm's name for the old schema - the project folder, which the project lists follow. Everything is changed, or nothing.

A project with a release is refused: the databases deployed from it would keep the old name.

### Returns

allowed, reason (released, invalid-name, same-name, folder-exists or lsp-missing where a dry run is refused), message, project\_path (the folder afterwards), previous\_project\_path, files (written, or that would be), migration (none: there is no release), warnings and dependents (the other listed projects that link to this one and follow the rename, each with its project\_path, files and warnings).

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* dry\_run: Bool - Work the rename out and tell what it would change, without changing anything. A refusal is then answered, not raised.
* allow\_special\_chars: Bool - Allow a name that has to be quoted in SQL.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

## rename_schema_diagram()

Renames a diagram of a schema project

```python
msm.rename_schema_diagram(name, new_name[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `name` | String - The name of the diagram. |
| `new_name` | String - Its new name. |
| `kwargs` | Dictionary - Additional options. |

Only the name changes; the diagram's figures, pictures and place among the diagrams stay. The new name may not be one another diagram of the project has, in any case.

### Returns

The files written.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.

## run_extension()

Runs an MSM extension on a schema project

```python
msm.run_extension(extension[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `extension` | String - The extension's id, e.g. msmCoreExt.generateAuditLogTriggers (see msm.listExtensions). |
| `kwargs` | Dictionary - Additional options. |

The extension changes the project's files, e.g. writes a part of a section it generates. Its arguments are stored as its last run in msm.project.json, so they can be offered again.

### Returns

extension, message, the files written, warnings, the diagrams changed and the extension's own result.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* objects: Dictionary - For an extension that works on a selection of objects, the names by kind, e.g. {"tables": \["orders"\]}. Defaults to the extension's own selection.
* object: Dictionary - For an extension that works on one object, {kind, name, table?}.
* diagram: Dictionary - For an extension that works on a diagram, {name, figures: \[figure ids\]}.
* options: Dictionary - The extension's other parameters, by name.
* options\_file: String - The options as a JSON file, for the command line.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

The objects option accepts any key/value pair.

The object option accepts any key/value pair.

The diagram option accepts any key/value pair.

The options option accepts any key/value pair.

## split_sections()

Splits sections of a project's development script into breakout files by object kind

```python
msm.split_sections([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

Section 140 goes into development/sections/140-10\_tables.sql, 140-20\_table\_additions.sql and 140-30\_inserts.sql, Section 150 into 150-10\_procedures\_functions.sql, 150-20\_views.sql, 150-30\_triggers.sql and 150-40\_events.sql (routines first, as a view cannot be created before a function it calls), and Section 170 into 170\_roles.sql. Each section then includes its files by SOURCE directives. Statements keep the comments above them and their order within a file. The statements are found by the mariadb-lsp binary. A section that includes a file already, has nothing to move, or has a statement that fits no file between two that move is left as it is and reported. Every section of the template the script lacks is added. A schema snapshot of the diagrams that matched the script before is made again.

### Returns

split: the breakout files of each section split, skipped: the reason for each section left as it is, sections\_added: the template sections that were missing, files: the files written, snapshot\_updated: whether the schema snapshot was made again, and snapshot\_error: why it could not be, where it could not.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* sections: Array - The sections to split, of 140, 150 and 170 (or a comma separated string of them). Defaults to all three.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

## update_project()

Changes how a listed schema project is filed and shown

```python
msm.update_project(project_path[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `project_path` | String - The path to the schema project folder, as listed. |
| `kwargs` | Dictionary - Additional options. |

Each option left out keeps what the project has; an empty string clears it.

### Returns

The project as msm.listProjects reports it.

The kwargs parameter accepts the following options:

* folder: String - The folder of the list to move the project to; "/" is the top level.
* caption: String - The caption to show the project with.
* color: String - The color to show the project in: red, orange, yellow, green, blue or purple.
* mcp\_access: Bool - Whether LLMs may work on the project through an MCP server started without --gui.

## update_schema_definition()

Makes the schema snapshot of a project's diagrams again

```python
msm.update_schema_definition([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

The snapshot is made from the CREATE statements of the development script, with the files its SOURCE directives include, by the MariaDB SQL language server's binary mariadb-lsp. It is written to development/schema\_definition.json, its catalog (the objects without their positions) into the metadata VIEW of MSM Section 160. Diagrams lose the figures and connections of objects the schema no longer has. msm.prepareRelease does this too.

### Returns

The number of tables, views, routines, triggers, events and sequences, the diagrams that changed, the files written and warnings, e.g. about a MySQL collation MariaDB before 11.4.5 refuses; with references\_only the files written (none where every referenced schema was current) and warnings.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.
* references\_only: Bool - Only read again the referenced schemas (schemaDependencies) that changed since, e.g. after a linked project was edited; the project's own objects stay as the snapshot has them. Refused for a project without a snapshot.

## version()

Returns the version number of the plugin

```python
msm.version()
```

### Returns

str
