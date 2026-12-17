---
description: >-
  Used to get MRS SDK code and MRS script definitions.
---

# rest.get

A collection of functions to get MRS SDK code and MRS script definitions

## Functions

| Function | Description |
| --- | --- |
| [`file_mrs_script_definitions()`](#file_mrs_script_definitions) | Returns the MRS Scripts definitions for the given file |
| [`folder_mrs_script_definitions()`](#folder_mrs_script_definitions) | Returns the MRS Scripts definitions for the given folder |
| [`folder_mrs_script_language()`](#folder_mrs_script_language) | Checks if the given path contains MRS Scripts |
| [`runtime_management_code()`](#runtime_management_code) | Returns the SDK service classes source for the given language |
| [`sdk_base_classes()`](#sdk_base_classes) | Returns the SDK base classes source for the given language |
| [`sdk_options()`](#sdk_options) | Reads the SDK service option file located in a given directory |
| [`sdk_service_classes()`](#sdk_service_classes) | Returns the SDK service classes source for the given language |

## file_mrs_script_definitions()

Returns the MRS Scripts definitions for the given file

```python
rest.get.file_mrs_script_definitions(path[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `path` | String - The path to check. |
| `kwargs` | Dictionary - Additional options. |

### Returns

A Dict with the MRS Scripts definitions or None if the lastModification matches the one of the file

The kwargs parameter accepts the following options:

* language: String - The language the MRS Scripts are written in.

## folder_mrs_script_definitions()

Returns the MRS Scripts definitions for the given folder

```python
rest.get.folder_mrs_script_definitions(path[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `path` | String - The path to check. |
| `kwargs` | Dictionary - Additional options. |

### Returns

A Dict with the MRS Scripts definitions

The kwargs parameter accepts the following options:

* ignore\_list: String - The list of file patterns to ignore, separated by comma.
* language: String - The language the MRS Scripts are written in.
* send\_gui\_message: Object - The function to send a message to he GUI.

## folder_mrs_script_language()

Checks if the given path contains MRS Scripts

```python
rest.get.folder_mrs_script_language(path[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `path` | String - The path to check. |
| `kwargs` | Dictionary - Additional options. |

### Returns

"TypeScript" or None

The kwargs parameter accepts the following options:

* ignore\_list: String - The list of file patterns to ignore, separated by comma.

## runtime_management_code()

Returns the SDK service classes source for the given language

```python
rest.get.runtime_management_code([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Options to determine what should be generated. |

### Returns

The SDK base classes source

The kwargs parameter accepts the following options:

* session: Object - The database session to use.

## sdk_base_classes()

Returns the SDK base classes source for the given language

```python
rest.get.sdk_base_classes([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Options to determine what should be generated. |

### Returns

The SDK base classes source

The kwargs parameter accepts the following options:

* sdk\_language: String - The SDK language to generate.
* prepare\_for\_runtime: Bool - Prepare code to be used in Monaco at runtime.
* session: Object - The database session to use.

## sdk_options()

Reads the SDK service option file located in a given directory

```python
rest.get.sdk_options(directory)
```

| Parameter | Description |
| --- | --- |
| `directory` | String - The directory where the mrs.config.json file is stored. |

### Returns

The SDK options stored in that directory otherwise None

## sdk_service_classes()

Returns the SDK service classes source for the given language

```python
rest.get.sdk_service_classes([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Options to determine what should be generated. |

### Returns

The SDK base classes source

The kwargs parameter accepts the following options:

* service\_id: String - The id of the service.
* service\_url: String - The url of the service.
* sdk\_language: String - The SDK language to generate.
* prepare\_for\_runtime: Bool - Prepare code to be used in Monaco at runtime.
* session: Object - The database session to use.
