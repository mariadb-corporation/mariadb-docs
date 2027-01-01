---
description: >-
  The objects that MariaDB Shell makes available in Python mode: shell,
  session, mysql, util, sandbox, plugins, task, msm, msmCoreExt, mcp, dba,
  and rest, and the mysqlsh module.
---

# Global Objects

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-shell/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

When the shell starts in Python mode, or when you switch to it with `\py`, a set of global objects is ready for use without an import. To list them, run `\?`. For the members of an object, run `\? <object>` or call its `help()` method, for example `util.help()`. The [API Reference](../api-reference/README.md) has the same help for every object, function, and property. One entry of the table, the `mysqlsh` module, is not global: import it first.

| Object | Purpose |
| --- | --- |
| [`shell`](#shell) | General shell functions: connections, configuration options, credentials, reports, output, and extensions. |
| [`session`](#session) | The global session, a `ClassicSession`, or `None` when the shell is not connected. |
| [`mysql`](#mysql) | Functions for opening classic sessions and for parsing SQL and quoting identifiers. |
| [`mysqlsh`](#mysqlsh) | SSH sessions that run commands on other hosts and copy files to and from them, and setup for threads. A module to import, not a global object. |
| [`util`](#util) | The dump, load, copy, export, import, password change, and diagnostics utilities. |
| [`sandbox`](#sandbox) | Deploys and manages local MariaDB and MySQL test servers. |
| [`plugins`](#plugins) | Installs, lists, updates, and removes shell plugins. |
| [`task`](#task) | Follows and cancels the background tasks that long-running plugin functions start. |
| [`msm`](#msm) | Develops, releases, and deploys versioned database schemas. Included in the release packages. |
| [`msmCoreExt`](#msmcoreext) | The MSM extensions that come with `msm`. Included in the release packages. |
| [`mcp`](#mcp) | Configures and starts the MCP server. Included in the release packages. |
| [`dba`](#dba) | Deploys and manages MariaDB on cloud vendors. Included in the release packages. |
| [`rest`](#rest) | Generates the SDK files of the MariaDB REST Service, and dumps and loads its services. Included in the release packages. |

Plugins and the [extension object](../extending-mariadb-shell/extension-objects.md) API can register additional global objects.

## shell

The `shell` object provides functions that don't belong to a particular session or utility:

* Session management: `connect()`, `open_session()`, `get_session()`, `set_session()`, `reconnect()`, `disconnect()`, `set_current_schema()`, and `status()`. See [Sessions](sessions.md).
* URI handling: `parse_uri()` splits a connection URI into a dictionary, and `unparse_uri()` builds a URI from one.
* Configuration: the `shell.options` property reads and changes [configuration options](../customizing/configuration-options.md).
* Credentials and secrets: `store_credential()`, `list_credentials()`, `delete_credential()`, `list_credential_helpers()`, and the corresponding functions for arbitrary secrets. See [Credential Store](../connecting/credential-store.md).
* SSH tunnels: `list_ssh_connections()` lists the active tunnels. See [SSH Tunnels](../connecting/ssh-tunnels.md).
* Output: `print()`, `dump_rows()`, `enable_pager()`, and `disable_pager()`. See [Pager](../using-mariadb-shell/pager.md).
* User interaction and logging: `prompt()` asks the user for input, and `log()` writes to the [shell log](../logging-and-debugging.md).
* Extensions: the `shell.reports` property and `register_report()` ([Reports](../extending-mariadb-shell/reports.md)), `create_extension_object()`, `add_extension_object_member()`, and `register_global()` ([Extension Objects](../extending-mariadb-shell/extension-objects.md)), and `register_sql_handler()` ([SQL Handlers](../extending-mariadb-shell/sql-handlers.md)).

For every function and property, see [`shell`](../api-reference/shell.md) in the API Reference.

## session

`session` is the `ClassicSession` object of the global session. Use it to run SQL from Python:

```text
MariaDB localhost:3306 ssl  Py > session.run_sql("SELECT name, population FROM world.city ORDER BY population DESC LIMIT 3")
```

The variable changes when you connect, reconnect, call `shell.set_session()`, or disconnect.

For every property and method, see [`mysql.ClassicSession`](../api-reference/mysql/mysql-classic-session.md) in the API Reference.

## mysql

The `mysql` module opens classic sessions with `get_session()` (or its alias `get_classic_session()`), quotes and unquotes identifiers, builds and splits account names such as `'app'@'%'`, and splits, tokenizes and parses SQL text, for example `split_script()` to break a script into statements. It also provides the `ErrorCode` constants for server error codes. It is loaded automatically in interactive mode.

For every function, see [`mysql`](../api-reference/mysql.md) in the API Reference.

## mysqlsh

The `mysqlsh` module is not a global object: import it with `import mysqlsh`. It also holds `globals`, see [Using Global Objects in Python Modules](#using-global-objects-in-python-modules).

`open_ssh_session()` opens an SSH session to a host, independent of any database connection. The session runs commands there, with their exit status and output, and copies files to and from the host over SFTP. Commands need a POSIX host, such as Linux, macOS or BSD: on a Windows host they do not run. The host key must be given or accepted explicitly, and nothing is read from `~/.ssh/config` or `~/.ssh/known_hosts`:

```python
import mysqlsh

s = mysqlsh.open_ssh_session({"host": "db1.example.com", "user": "admin",
                              "keyFile": "/home/admin/.ssh/id_ed25519",
                              "acceptNewHostKey": True})
print(s.run(["systemctl", "is-active", "mariadb"]).stdout)
s.upload_file("my.cnf", "/tmp/my.cnf")
s.close()
```

`thread_init()` and `thread_end()` go around the work of a thread that a script starts, if that thread opens database sessions.

For every function and class, see [`mysqlsh`](../api-reference/mysqlsh.md) in the API Reference.

## util

The `util` object groups the shell's utilities:

| Functions | Purpose |
| --- | --- |
| `dump_instance()`, `dump_schemas()`, `dump_tables()`, `load_dump()` | Parallel logical dump and load. See [Dump and Load](../utilities/dump-and-load/). |
| `copy_instance()`, `copy_schemas()`, `copy_tables()` | Copy data directly between two servers. See [Copy Utilities](../utilities/dump-and-load/copy-utilities.md). |
| `export_table()`, `import_table()` | Export a table to a delimited file, or import delimited files into a table. See [Table Export and Import](../utilities/table-export-and-import.md). |
| `change_password()` | Change the password of an account. See [Password Change Utility](../utilities/password-change-utility.md). |
| `util.debug.collect_diagnostics()`, `collect_high_load_diagnostics()`, `collect_slow_query_diagnostics()` | Gather diagnostic information into an archive. See [Diagnostics Utilities](../utilities/diagnostics-utilities.md). |

All of these functions are also available from the operating system shell through [command line integration](../using-mariadb-shell/command-line-integration.md).

For every function, see [`util`](../api-reference/util.md) in the API Reference.

## sandbox

The `sandbox` object deploys, starts, stops, kills, and deletes local server instances for testing and development. It works with MariaDB and MySQL server binaries and detects the vendor automatically. For example, `sandbox.deploy(3310)` creates and starts an instance on port 3310. See [Sandbox Instances](../sandbox-instances.md).

For every function, see [`sandbox`](../api-reference/sandbox.md) in the API Reference.

## plugins

The `plugins` object manages plugins that extend the shell: `list()`, `install()`, `update()`, `uninstall()`, `details()`, and the `repositories` property for plugin repositories. `plugins.about()` describes how to write a plugin. See [Plugins](../extending-mariadb-shell/plugins.md).

For every function and property, see [`plugins`](../api-reference/plugins.md) in the API Reference.

## task

Some plugin functions, such as `dba.create.vendor.object()`, start a background task and return its id at once instead of waiting for the work to finish. The `task` object follows those tasks: `task.list()` lists them, optionally of one type, `task.get()` returns the state, progress, and messages of one, and `task.cancel()` asks one to stop. Tasks live in the shell process that started them, and a finished task is kept for an hour. `task` isn't available through command line integration; there, those functions wait for their task and return its result instead.

For every function, see [`task`](../api-reference/task.md) in the API Reference.

## msm

The `msm` object develops, releases, and deploys versioned database schemas. See [Schema Management](../schema-management/README.md). It is included in the release packages.

For every function, see [`msm`](../api-reference/msm.md) in the API Reference.

## msmCoreExt

The `msmCoreExt` object holds the MSM extensions that come with `msm`: functions that work on a schema project, such as giving the figures of a diagram a color, exporting an overview of a schema, or generating audit log triggers. Run one with `msm.run_extension()`, and list the installed ones with `msm.list_extensions()`. It is included in the release packages.

For every function, see [`msmCoreExt`](../api-reference/msm-core-ext.md) in the API Reference.

## mcp

The `mcp` object configures and starts the MCP server, which gives AI clients access to your servers. See [MCP Server](../mcp-server/README.md). It is included in the release packages.

For every function, see [`mcp`](../api-reference/mcp.md) in the API Reference.

## dba

The `dba` object deploys and manages MariaDB on cloud vendors: MariaDB Cloud, Hetzner, and UpCloud. Each vendor's functions are under `dba.vendor`, for example `dba.vendor.hetzner`. Some of its functions, such as `dba.create.vendor.object()`, run as background tasks; follow them with [`task`](#task). It is included in the release packages.

For every function, see [`dba`](../api-reference/dba.md) in the API Reference.

## rest

The `rest` object generates the SDK files of the [MariaDB REST Service](../../mariadb-rest-service/README.md), and dumps and loads its services, content sets, and projects. The services themselves are managed with REST SQL statements. It is included in the release packages.

For every function, see [`rest`](../api-reference/rest.md) in the API Reference.

## Using Global Objects in Python Modules

In code that the shell runs directly, such as interactive input, script files, and startup scripts, the global objects are already defined. A Python module that you import doesn't see them automatically. Import them from the `mysqlsh` package instead:

```python
from mysqlsh import globals

def table_count(schema):
    return globals.session.run_sql(
        "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = ?",
        [schema]).fetch_one()[0]
```

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
