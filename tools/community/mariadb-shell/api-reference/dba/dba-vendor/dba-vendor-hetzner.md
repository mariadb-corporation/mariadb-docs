---
description: >-
  Hetzner Cloud: CoreCompute.
---

# dba.vendor.hetzner

Creates and manages Hetzner Cloud objects for MariaDB. The same functions are reached through the dba functions with the vendor name 'hetzner'. Create an API token in the Hetzner Console (https://console.hetzner.com): open the project, then Security &gt; API tokens &gt; Generate API token, with Read & Write permission to create objects. A token belongs to one project, so store one per project.

## Functions

| Function | Description |
| --- | --- |
| [`create_object()`](#create_object) | Starts creating one Hetzner Cloud object as a background task. |
| [`delete_object()`](#delete_object) | Starts deleting one Hetzner Cloud object as a background task. |
| [`feature_set()`](#feature_set) | Returns the feature sets Hetzner Cloud implements. |
| [`list_objects()`](#list_objects) | Lists the deployed Hetzner Cloud objects of a type. |
| [`object_info()`](#object_info) | Returns what of an object type Hetzner Cloud offers to create. |
| [`object_settings_info()`](#object_settings_info) | Returns the settings to create a Hetzner Cloud object type with, for a dialog. |
| [`object_status()`](#object_status) | Returns the current status of one Hetzner Cloud object. |
| [`object_support()`](#object_support) | Returns the object types Hetzner Cloud supports. |
| [`update_object()`](#update_object) | Starts changing one Hetzner Cloud object as a background task. |
| [`validate_object_settings()`](#validate_object_settings) | Checks the settings to create a Hetzner Cloud object with, before it is created. |

## create_object()

Starts creating one Hetzner Cloud object as a background task.

```python
dba.vendor.hetzner.create_object(object_type, settings[, project])
```

| Parameter | Description |
| --- | --- |
| `object_type` | String - The standardized object type, e.g. vms. |
| `settings` | Dictionary - The object's settings, see dba.list.vendor.objectSupport(). |
| `project` | String - The project to create it in. |

Returns the id of a task at once; follow it with task.get(taskId). It ends once the object is ready to use, with the object as its result.

### Returns

The task\_id and status of the task.

The settings parameter accepts any key/value pair.

## delete_object()

Starts deleting one Hetzner Cloud object as a background task.

```python
dba.vendor.hetzner.delete_object(object_type, object_name[, project])
```

| Parameter | Description |
| --- | --- |
| `object_type` | String - The standardized object type, e.g. vms. |
| `object_name` | String - The object's name or id. |
| `project` | String - The project it belongs to. |

Returns the id of a task at once; follow it with task.get(taskId). It ends once the object is gone.

### Returns

The task\_id and status of the task.

## feature_set()

Returns the feature sets Hetzner Cloud implements.

```python
dba.vendor.hetzner.feature_set()
```

### Returns

A list of ManagedService and/or CoreCompute.

## list_objects()

Lists the deployed Hetzner Cloud objects of a type.

```python
dba.vendor.hetzner.list_objects(object_type[, tags][, project])
```

| Parameter | Description |
| --- | --- |
| `object_type` | String - The standardized object type, e.g. vms. |
| `tags` | Only objects with these tags: a dict, a list of key=value strings or a comma-separated string of them. |
| `project` | String - The project to list. |

### Returns

A list of objects.

## object_info()

Returns what of an object type Hetzner Cloud offers to create.

```python
dba.vendor.hetzner.object_info(object_type[, project])
```

| Parameter | Description |
| --- | --- |
| `object_type` | String - The standardized object type, e.g. vms. |
| `project` | String - The project whose API key to use. |

For VMs the sizes (architecture, cores, RAM, disk, included traffic and prices), locations and images; for the other types what applies to them.

### Returns

A dict of lists.

## object_settings_info()

Returns the settings to create a Hetzner Cloud object type with, for a dialog.

```python
dba.vendor.hetzner.object_settings_info(object_type[, project])
```

| Parameter | Description |
| --- | --- |
| `object_type` | String - The standardized object type, e.g. vms. |
| `project` | String - The project whose API key to use. |

Each setting with its position, section, caption, description, type, whether it is required, its range, whether it can be changed once deployed, and the values Hetzner Cloud offers to choose from.

### Returns

A dict: vendor, display\_name, object\_type, groups and settings.

## object_status()

Returns the current status of one Hetzner Cloud object.

```python
dba.vendor.hetzner.object_status(object_type, object_name[, project])
```

| Parameter | Description |
| --- | --- |
| `object_type` | String - The standardized object type, e.g. vms. |
| `object_name` | String - The object's name or id. |
| `project` | String - The project it belongs to. |

### Returns

The object, with its current status.

## object_support()

Returns the object types Hetzner Cloud supports.

```python
dba.vendor.hetzner.object_support()
```

### Returns

One dict per standardized object type, with its description, feature set and the operations supported on it.

## update_object()

Starts changing one Hetzner Cloud object as a background task.

```python
dba.vendor.hetzner.update_object(object_type, object_name, settings[, project])
```

| Parameter | Description |
| --- | --- |
| `object_type` | String - The standardized object type, e.g. vms. |
| `object_name` | String - The object's name or id. |
| `settings` | Dictionary - The settings to change. |
| `project` | String - The project it belongs to. |

Takes only the settings to change; objectSettingsInfo() marks those that can change is\_updatable. Returns the id of a task at once; follow it with task.get(taskId). It ends once the object is ready again, with the object as its result.

### Returns

The task\_id and status of the task.

The settings parameter accepts any key/value pair.

## validate_object_settings()

Checks the settings to create a Hetzner Cloud object with, before it is created.

```python
dba.vendor.hetzner.validate_object_settings(object_type, settings[, project][, object_name])
```

| Parameter | Description |
| --- | --- |
| `object_type` | String - The standardized object type, e.g. vms. |
| `settings` | Dictionary - The settings, as createObject or updateObject takes them. |
| `project` | String - The project to create it in, or that it is in. |
| `object_name` | String - The name or id of the object to change. |

With an object name, the settings to change that object with instead, as updateObject takes them.

### Returns

A dict: valid, errors and warnings, each problem with a message and the keys of the settings it is about.

The settings parameter accepts any key/value pair.
