---
description: >-
  Used to get detailed information about the database schema project.
---

# msm.get

A collection of functions to get information about the database schema project.

## Functions

| Function | Description |
| --- | --- |
| [`available_licenses()`](#available_licenses) | Returns the list of available licenses |
| [`deployment_script_versions()`](#deployment_script_versions) | Returns the versions that have a deployment script |
| [`last_deployment_version()`](#last_deployment_version) | Returns the last deployment version of the database schema |
| [`last_released_version()`](#last_released_version) | Returns the last released version of the database schema |
| [`object_templates()`](#object_templates) | Returns msm's templates of the objects a client adds with msm.set.schemaStatements |
| [`online_alter_defaults()`](#online_alter_defaults) | Returns the online ALTER TABLE options msm uses where nothing is set |
| [`online_alter_settings()`](#online_alter_settings) | Returns the project's online ALTER TABLE setting, and what it gives a table |
| [`project_information()`](#project_information) | Returns information about the schema project |
| [`project_settings()`](#project_settings) | Returns information about the schema project |
| [`released_versions()`](#released_versions) | Returns the all released version of the database schema |
| [`schema_diagram_image()`](#schema_diagram_image) | Returns the picture of an image figure of a schema diagram |
| [`schema_diagrams()`](#schema_diagrams) | Returns the rows of a schema project's diagrams VIEW |
| [`schema_exists()`](#schema_exists) | Checks whether the given schema exists |
| [`schema_is_managed()`](#schema_is_managed) | Checks whether the given schema is managed by MSM |
| [`schema_version()`](#schema_version) | Returns the current version of the database schema |
| [`sql_content_from_section()`](#sql_content_from_section) | Returns the SQL content of a MSM section |

## available_licenses()

Returns the list of available licenses

```python
msm.get.available_licenses()
```

### Returns

The available licenses as a list of strings

## deployment_script_versions()

Returns the versions that have a deployment script

```python
msm.get.deployment_script_versions([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

The list of deployment script versions or None

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.

## last_deployment_version()

Returns the last deployment version of the database schema

```python
msm.get.last_deployment_version([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

The last deployment version

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.

## last_released_version()

Returns the last released version of the database schema

```python
msm.get.last_released_version([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

The last released version

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.

## object_templates()

Returns msm's templates of the objects a client adds with msm.set.schemaStatements

```python
msm.get.object_templates()
```

### Returns

templates (view, procedure, function, trigger, event, sequence: the CREATE statement,

` with string.Template placeholders) and placeholders (for each kind, those it takes:`

${name} and ${schema}, and ${table} for a trigger).

## online_alter_defaults()

Returns the online ALTER TABLE options msm uses where nothing is set

```python
msm.get.online_alter_defaults()
```

The same as the defaults of msm.get.onlineAlterSettings, without a project: for a live table's settings.

### Returns

A dict with maxRebuildBytes, galeraMaxBytes, nboLock, maxLockedBytes, lockWait and maxRetries.

## online_alter_settings()

Returns the project's online ALTER TABLE setting, and what it gives a table

```python
msm.get.online_alter_settings([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

A dict with defaults, setting, table, enabled and options.

The kwargs parameter accepts the following options:

* table: String - A table to resolve the options of.
* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.

## project_information()

Returns information about the schema project

```python
msm.get.project_information([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

A dict with information about the schema project.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.

## project_settings()

Returns information about the schema project

```python
msm.get.project_settings([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

A dict with information about the schema project.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.

## released_versions()

Returns the all released version of the database schema

```python
msm.get.released_versions([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

The list of released versions or None

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.

## schema_diagram_image()

Returns the picture of an image figure of a schema diagram

```python
msm.get.schema_diagram_image(diagram, figure_id[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `diagram` | String - The name of the diagram. |
| `figure_id` | String - The id of the ImageFigure. |
| `kwargs` | Dictionary - Additional options. |

The MCP server's msm.get\_schema\_diagrams leaves pictures out; this returns one.

### Returns

The picture, a data URL.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.

## schema_diagrams()

Returns the rows of a schema project's diagrams VIEW

```python
msm.get.schema_diagrams([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

The rows, each name, format (msm-schema/1 for the snapshot, msm-diagram/1 for a diagram) and the document.

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project. Defaults to the working directory.
* diagram: String - Only this diagram, with the schema snapshot. Defaults to all rows.

## schema_exists()

Checks whether the given schema exists

```python
msm.get.schema_exists([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

True if the schema exists

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.
* session: Object - The database session to use.

## schema_is_managed()

Checks whether the given schema is managed by MSM

```python
msm.get.schema_is_managed([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

True if the schema is managed by MSM

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.
* session: Object - The database session to use.

## schema_version()

Returns the current version of the database schema

```python
msm.get.schema_version([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Additional options. |

### Returns

The current version as string or None if not managed by MSM

The kwargs parameter accepts the following options:

* schema\_project\_path: String - The path to the schema project.
* session: Object - The database session to use.

## sql_content_from_section()

Returns the SQL content of a MSM section

```python
msm.get.sql_content_from_section(file_path, section_id)
```

| Parameter | Description |
| --- | --- |
| `file_path` | String - The path of the SQL file. |
| `section_id` | String - The id of the section. |

### Returns

The SQL content as string
