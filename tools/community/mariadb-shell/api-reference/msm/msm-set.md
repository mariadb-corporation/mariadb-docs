---
description: >-
  Used to set database schemas project values.
---

# msm.set

A collection of functions to set database schemas project values.

## Functions

| Function | Description |
| --- | --- |
| [`development_version()`](#development_version) | Sets the development version inside the development/schema\_next.sql file |
| [`project_settings()`](#project_settings) | Changes settings of a schema project's msm.project.json |
| [`schema_diagram()`](#schema_diagram) | Adds a diagram to a schema project, or replaces the one of the same name |
| [`schema_statements()`](#schema_statements) | Puts SQL statements of schema objects and REST items into a schema project |
| [`section_sql_content()`](#section_sql_content) | Sets the SQL content of a MSM section of a file |

## development_version()

Sets the development version inside the development/schema\_next.sql file

```python
msm.set.development_version([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

None

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.
* version: String - The new version to create.

## project_settings()

Changes settings of a schema project's msm.project.json

```python
msm.set.project_settings(settings[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `settings` | Dictionary - The settings to change: copyrights (a list of {holder, yearOfCreation, yearOfLastUpdate, tracksUpdates}), license (BSD, GPL-2.0, MIT, None or CUSTOM), customLicense (the text of a CUSTOM license; placeholders ${copyright\_notices}, ${copyright\_holder}, ${year}), onlineAlter, substitutions, maxInlineSectionSize, schemaDependencies (the schemas the project's objects reference, each a schema name, whose objects are stored in development/references, or {schema, project} linking another MSM project by its relative path), checkReferences (true: msm.deploySchema checks the referenced schemas' tables and columns before it runs the scripts), checkDrift (true makes msm.deploySchema refuse an upgrade of a schema that is no longer what its release deployed). schemaName and schemaFileName cannot be changed here; msm.renameSchema renames the schema. |
| `kwargs` | Dictionary - Additional options. |

Only the keys given change; null removes an optional one (customLicense, onlineAlter, substitutions, maxInlineSectionSize, schemaDependencies, checkReferences, checkDrift). A value replaces the stored one as a whole. Everything is checked first, and nothing is written when anything is refused. Changed copyright years, holders or a changed license are brought into the notices and license blocks of the development files; released files stay as released. A schema no longer in schemaDependencies loses its figures on the diagrams, and a stored reference that goes (or becomes a linked project) loses its file in development/references.

### Returns

The files written or deleted. With preview, removed\_schemas (each with schema, origin, project, file (the stored reference's file that is deleted), diagrams (name, figures, connections: what each loses), foreign\_keys and views (the project's own that use the schema)) and warnings (also for a schema read from a new source, a stored reference becoming a linked project or a link to another folder, naming the diagrams whose figures of it follow the new source's objects).

The settings parameter accepts any key/value pair.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* lsp\_path: String - The MariaDB SQL language server binary to make the schema snapshot again with. Defaults to looking for it.
* preview: Bool - Check the settings and write nothing; tell what removing referenced schemas would do instead.

## schema_diagram()

Adds a diagram to a schema project, or replaces the one of the same name

```python
msm.set.schema_diagram([document][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `document` | Dictionary - The diagram, an msm-diagram/1 document: format, name, layers, figures and connections. |
| `kwargs` | Dictionary - Additional options. |

On the command line give the document as a JSON file with --documentFile, or one option per member with each value as JSON, for example --format=msm-diagram/1 --name=Main --layers='\[\]' --figures='\[...\]' --connections='\[\]'.

### Returns

The files written.

The document parameter accepts any key/value pair.

The kwargs parameter accepts the following options:

* document\_file: String - A JSON file holding the diagram, instead of document.
* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* base\_hash: String - The hash of the stored diagram the document was made from; refused when the stored diagram has another. Defaults to replacing whatever is stored.

## schema_statements()

Puts SQL statements of schema objects and REST items into a schema project

```python
msm.set.schema_statements([statements][, base_hash][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `statements` | Array - The statements, one SQL string each. |
| `base_hash` | String - The source\_hash of the schema snapshot the caller knows, as for msm.editSchema. Left out, the change is made against the project as it is, its snapshot made again first where it no longer matches the script. |
| `kwargs` | Dictionary - Additional options. |

Each statement is one CREATE or DROP of a table, sequence, view, procedure, function, trigger or event, named without its schema, or one CREATE or DROP of a REST service, schema, view, procedure or function. The MariaDB SQL language server's binary mariadb-lsp says which each one is, and msm decides where it goes and in what form.

An object the project lacks is added (a table or sequence in MSM Section 140, the others in Section 150, written to be run again). A view, routine, trigger or event the project has is replaced where it stands; one whose definition is unchanged is left as it is. A table the project has is changed to the definition given: its columns, keys, checks and options are changed where the script defines them, and once the project has a release, the ALTER TABLE a deployed server needs is kept for the next update script. A sequence the project has is refused. A DROP removes the object's statements (DROP TABLE t, u both; with IF EXISTS, one the project lacks is left out); once released, the DROP is kept for the update script.

A CREATE or DROP of a table, sequence or view qualified with a schema the project refers to as a stored reference (CREATE TABLE sakila.film ...) goes into that reference's file, development/references/&lt;schema&gt;.sql, and keeps nothing for an update script. A schema the project links is changed in the linked project. A foreign key of the project's own table into a schema the project refers to (REFERENCES sakila.film) is checked against that schema's tables; one into a schema it does not refer to is refused.

REST statements go into MSM Section 180: a REST schema names its service (ON SERVICE /svc), an object its service and schema (ON SERVICE /svc SCHEMA /schema, FROM for a DROP). A CREATE is written as CREATE OR REPLACE and replaces an item the section has where it stands; a DROP removes every statement of the item and of what is on it.

All statements are one change: everything is written, or nothing, and the schema snapshot is made again once.

A column a table's new definition lacks is dropped, with its data on a deployed server: a rename has to be given in renames. Where a dropped and an added column are alike apart from the name, the edit is refused unless renames names the rename or dropped\_columns confirms the drop.

On the command line give the statements as a JSON file with --statementsFile.

### Returns

What msm.editSchema returns (rows, files, migration, migration\_file, notes), rest\_notes (notes on the REST changes), removed (the file and line of each REST statement a DROP removed) and statements: for each one, in order, its action (added, replaced,

` unchanged, dropped, or skipped for a DROP IF EXISTS of nothing) and what it is about:`

kind and name, file, line (1-based), replaced and changed for a CREATE of a schema object; kind, names and skipped for a DROP of schema objects (both with schema for a stored reference's); kind, service, schema, object (and file, line, replaced for a CREATE) for a REST item.

The kwargs parameter accepts the following options:

* statements\_file: String - A JSON file holding the statements, instead of statements.
* expect: Array - One {kind, name, table, schema} or null per statement. A CREATE of a schema object that creates another object (a trigger on another table, an object of another schema than schema, by default the project's) is refused before anything is written.
* renames: Dictionary - {table: {old column: new column}}: the columns renamed in the new definitions of tables the project has.
* dropped\_columns: Dictionary - {table: \[column\]}: the columns whose drop is meant where a dropped and an added column look like a rename.
* replaces: Dictionary - {kind: "object", service, schema, object}: the REST object the one CREATE of a REST object renames. Its statements go, and the renamed one takes its place.
* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* lsp\_path: String - The mariadb-lsp binary or its folder. By default it is looked for next to the shell, on the PATH and in ~/.local/bin.

The renames option accepts any key/value pair.

The dropped\_columns option accepts any key/value pair.

The replaces option accepts any key/value pair.

## section_sql_content()

Sets the SQL content of a MSM section of a file

```python
msm.set.section_sql_content(file_path, section_id, sql_content)
```

| Parameter | Description |
| --- | --- |
| `file_path` | String - The path of the SQL file. |
| `section_id` | String - The id of the section. |
| `sql_content` | String - The sql content to set. |

### Returns

None
