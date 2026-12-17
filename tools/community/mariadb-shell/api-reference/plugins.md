---
description: >-
  Plugin to manage MariaDB Shell plugins
---

# plugins

This global object exposes a list of shell extensions to manage MariaDB Shell plugins

Use plugins.about() to get more information about writing MariaDB Shell plugins.

## Objects and Classes

| Name | Description |
| --- | --- |
| [`plugins.repositories`](plugins/plugins-repositories.md) | Manages the registry of plugin repositories. |

## Functions

| Function | Description |
| --- | --- |
| [`about()`](#about) | Prints detailed information about the MariaDB Shell plugin support. |
| [`details()`](#details) | Gives detailed information about a MariaDB Shell plugin. |
| [`info()`](#info) | Prints basic information about the plugin manager. |
| [`install()`](#install) | Installs a MariaDB Shell plugin. |
| [`list()`](#list) | Lists all available MariaDB Shell plugins. |
| [`uninstall()`](#uninstall) | Uninstalls a MariaDB Shell plugin. |
| [`update()`](#update) | Updates MariaDB Shell plugins. |
| [`version()`](#version) | Returns the version number of the plugin manager. |

## about()

Prints detailed information about the MariaDB Shell plugin support.

```python
plugins.about()
```

### Returns

None

## details()

Gives detailed information about a MariaDB Shell plugin.

```python
plugins.details([name][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `name` | String - The name of the plugin. |
| `kwargs` | Dictionary - Optional parameters. |

### Returns

None or plugin information

The kwargs parameter accepts the following options:

* interactive: Bool - Whether user input is accepted.

## info()

Prints basic information about the plugin manager.

```python
plugins.info()
```

### Returns

None

## install()

Installs a MariaDB Shell plugin.

```python
plugins.install([name][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `name` | String - The name of the plugin. |
| `kwargs` | Dictionary - Optional parameters. |

This function download and install a plugin

### Returns

None or plugin information

The kwargs parameter accepts the following options:

* version: String - If specified, that specific version of the plugin will be installed.
* force\_install: Bool - It set to true will first remove the plugin if it already exists.
* return\_object: Bool - Whether to return the object.
* interactive: Bool - Whether user input is accepted.
* printouts: Bool - Whether information should be printed.
* raise\_exceptions: Bool -  Whether exceptions are raised.

## list()

Lists all available MariaDB Shell plugins.

```python
plugins.list([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Optional parameters. |

This function will list all all available plugins in the registered plugin repositories. To add a new plugin repository use the plugins.repositories.add() function.

### Returns

None or a list of dicts representing the plugins

The kwargs parameter accepts the following options:

* return\_formatted: Bool - If set to true, a list object is returned.
* interactive: Bool - Whether user input is accepted.

## uninstall()

Uninstalls a MariaDB Shell plugin.

```python
plugins.uninstall([name][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `name` | String - The name of the plugin. |
| `kwargs` | Dictionary - Optional parameters. |

This function uninstall a plugin

### Returns

None or plugin information

The kwargs parameter accepts the following options:

* interactive: Bool - Whether user input is accepted.
* printouts: Bool - Whether information should be printed.
* raise\_exceptions: Bool -  Whether exceptions are raised.

## update()

Updates MariaDB Shell plugins.

```python
plugins.update([name][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `name` | String - The name of the plugin. |
| `kwargs` | Dictionary - Optional parameters. |

This function updates on or all plugins

### Returns

None or plugin information

The kwargs parameter accepts the following options:

* interactive: Bool - Whether user input is accepted.
* raise\_exceptions: Bool -  Whether exceptions are raised.

## version()

Returns the version number of the plugin manager.

```python
plugins.version()
```

### Returns

str
