---
description: >-
  Manages the registry of plugin repositories.
---

# plugins.repositories

## Functions

| Function | Description |
| --- | --- |
| [`add()`](#add) | Adds a new plugin repository |
| [`list()`](#list) | Lists all registered plugin repositories |
| [`remove()`](#remove) | Removes a registered plugin repository |

## add()

Adds a new plugin repository

```python
plugins.repositories.add([url][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `url` | String - The url of a MariaDB Shell plugins repository. |
| `kwargs` | Dictionary - Optional parameters. |

By calling this function a new plugin repository can be added. The url parameter allows for the following shortcuts.

* 'example.com' expands to `https://example.com/mariadb-shell-plugins-manifest.json`
* 'example.com/plugins' expands to `https://example.com/plugins/mariadb-shell-plugins-manifest.json`
* 'github/username' expands to `https://raw.githubusercontent.com/username/mariadb-shell-plugins/master/mariadb-shell-plugins-manifest.json`
* 'github/username/repo' expands to `https://raw.githubusercontent.com/username/repo/master/mariadb-shell-plugins-manifest.json`

### Returns

None

The kwargs parameter accepts the following options:

* interactive: Bool - Whether user input is accepted.
* raise\_exceptions: Bool - Whether exceptions are raised.

## list()

Lists all registered plugin repositories

```python
plugins.repositories.list([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Optional parameters. |

This function will list all registered MariaDB Shell plugin repositories. To add a repository use the plugins.repositories.add() function.

### Returns

None or a list of dicts representing the plugins

The kwargs parameter accepts the following options:

* return\_formatted: Bool - If set to true, a list object is returned.
* raise\_exceptions: Bool - Whether exceptions are raised.

## remove()

Removes a registered plugin repository

```python
plugins.repositories.remove([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Optional parameters. |

This function will remove a shell plugin repository previously registered.

### Returns

None

The kwargs parameter accepts the following options:

* url: String - The url of a MariaDB Shell plugins repository.
* interactive: Bool - Whether user input is accepted.
* raise\_exceptions: Bool - Whether exceptions are raised.
