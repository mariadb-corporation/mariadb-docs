---
description: >-
  The global objects, modules and classes that MariaDB Shell provides in Python mode, with every function and property.
---

# API Reference

These pages describe the objects that MariaDB Shell makes available in Python mode, and the objects of the plugins included in the release packages. They are generated from the help built into the shell, which you can also read in the shell itself: run `\? <name>`, for example `\? util.dump_instance`, or call the `help()` method of an object, for example `util.help("dump_instance")`. For an introduction to these objects, with examples and links to the guides that use them, see [Global Objects](../getting-started/global-objects.md).

Names follow the Python convention: functions and properties use snake\_case. Keys of option dictionaries keep their camelCase names, for example `{"threads": 8}`.

## Global Objects

| Name | Description |
| --- | --- |
| [`shell`](shell.md) | Gives access to general purpose functions and properties. |
| [`session`](mysql/mysql-classic-session.md) | The global session, a `mysql.ClassicSession`, or `None` when the shell is not connected. |
| [`util`](util.md) | Global object that groups miscellaneous tools like dump, load, copy, and table import and export. |
| [`sandbox`](sandbox.md) | Deploy and manage local MariaDB and MySQL server sandbox instances. |
| [`plugins`](plugins.md) | Plugin to manage MariaDB Shell plugins |
| [`msm`](msm.md) | Plugin to manage database schemas. |
| [`mcp`](mcp.md) | Hosts the MCP Server functionality for the MariaDB AI Plugins. |
| [`dba`](dba.md) | Deploys and manages MariaDB Server and MariaDB Galera Cluster deployments. |
| [`msmCoreExt`](msm-core-ext.md) | The MSM extensions that come with msm. |
| [`rest`](rest.md) | Global object for the MariaDB REST Service (MRS). |
| [`task`](task.md) | Follow and cancel background tasks. |

## Modules

| Name | Description |
| --- | --- |
| [`mysql`](mysql.md) | Encloses the functions and classes available to interact with a MariaDB server. |
| [`mysqlsh`](mysqlsh.md) | Functions for scripts and plugins: SSH sessions to other hosts, and setup for threads. |
