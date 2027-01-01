---
description: >-
  Reference for the sandbox tools of the mariadb-shell MCP server, which list deployable MariaDB Server versions and deploy, list, start, stop, and delete local instances.
---

# sandbox Tools

<!--
  SYNCED: this page is maintained in mariadb-corporation/ai-plugins, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-ai-plugins/).
  Make every change in mariadb-corporation/ai-plugins. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

The `sandbox.*` tools deploy and manage local MariaDB Server instances for development and testing. For an introduction, see [Sandbox Instances](../features/sandbox-instances.md).

## Overview

| Tool | Description |
| --- | --- |
| `sandbox.run_action` | Deploys, starts, stops, kills, or deletes an instance. |
| `sandbox.get_info` | Lists the instances with their versions and status, or the server versions that can be deployed. |

An argument that the chosen action or detail doesn't take is refused by name.

## sandbox.run_action

Deploys, starts, stops, kills, or deletes an instance.

| Argument | Description |
| --- | --- |
| `action` | `deploy`, `start`, `stop`, `kill`, or `delete`. |
| `port` | The instance's port. |
| `sandbox_dir` | The sandbox directory. Must be in an allowed path. Leave empty for the default sandbox location. |
| `password` | For `deploy` and `stop`. Leave empty. A deployment then sets a random `root` password, and `stop` uses the stored one where it needs it. Pass a password to `deploy` only when the user asks for a particular one. An empty string leaves `root` without a password, so that with the default `allow_root_from` anyone who can reach the port can log in. |
| `server_version` | For `deploy`. A version such as `11.8.9`, `11.8` for the latest patch release of that series, or `11` for the latest release of that major version. `sandbox.get_info` lists the versions on offer. Leave empty for the server on the `PATH`. Can't be combined with `mariadbd_path`. |
| `mariadbd_path` | For `deploy` and `start`. The `mariadbd` binary, or its installation directory. To start a server that `deploy` found or downloaded for `server_version`, pass the path that its message names. |
| `mariadbd_options` | For `deploy`. Additional options for the `[mysqld]` section, as `option=value` strings. |
| `allow_root_from` | For `deploy`. The host pattern for a remote `root` account. Default: `%`. An empty string skips creating the account. |
| `server_id` | For `deploy`. The instance's `server_id`. |
| `ssl` | For `deploy`. Whether to generate certificates and enable TLS. Default: `False`, so that `openssl` isn't needed. `True` requires `openssl`. |
| `openssl_path` | For `deploy`. The `openssl` executable, or its directory. |
| `timeout` | For `deploy`, `start`, and `stop`. Seconds to wait. Default: `60`. |

Every action returns a `message` and `restd`, with one entry for each REST Daemon of the sandbox: its `directory`, `port`, `url`, `status`, and `log_path`, and an `error` where the daemon failed. The action on the instance is done even when a daemon fails.

### Deploy

Creates and starts an instance, and registers its connection with the MCP server.

The action deploys a standalone instance of the server on the `PATH`, of the server at `mariadbd_path`, or of the requested `server_version`, sets its `root` password, and leaves it running. For a `server_version`, it uses the server on the `PATH` if that satisfies the request, then a copy that was already downloaded, and otherwise downloads the package first, which is a few hundred megabytes. MariaDB Server therefore doesn't need to be installed.

The instance is registered as a connection for its `root` account, with the password kept in the secret store. It appears in `db.list_connections`, and the agent works with it through the `db.*` tools. The returned message confirms the deployment and names the server version when one was requested. For a server that was found or downloaded for `server_version`, the message also names the `mariadbd_path` to pass to the `start` action later.

### Start

Restarts an existing instance with its data intact, and then its REST Daemons, if it has any.

### Stop

Shuts an instance down gracefully, its REST Daemons first.

### Kill

Stops an instance forcefully, and its REST Daemons. The fallback when the `stop` action doesn't work.

### Delete

Removes an instance with its REST Daemons, and the connection that the deployment registered. Refuses a running instance. Stop or kill it first.

## sandbox.get_info

Lists the instances with their versions and status, or the server versions that can be deployed. The tool is read only.

| Argument | Description |
| --- | --- |
| `detail` | What to read: `instances` (default), `instance`, or `available_versions`. The result holds the answer under this name. |
| `port` | For `instances`, optional: the port of a single instance to report. For `instance`, required. |
| `sandbox_dir` | For `instances` and `instance`. The sandbox directory to look in. Must be in an allowed path. Leave empty for the default sandbox location. An instance deployed with a `sandbox_dir` is found only there. |
| `mariadbd_path` | For `instance`. The `mariadbd` binary, or its installation directory. |
| `series` | For `available_versions`. A series such as `11.8` or `11`. |

### Instances

`instances` returns one entry for each instance, ordered by port, with its `port`, its server `version` as major.minor.patch (`null` if it can't be determined), and its `status`, `running` or `stopped`. Listing every instance asks each one for its version and probes its port, so pass a port to check a single instance, for example after starting, stopping, or deploying it. With a port that no sandbox uses, the list is empty.

`instance` returns the one instance on `port`, and adds its `vendor`, `MariaDB` or `MySQL` (`null` if it can't be determined). It returns `null` when no sandbox uses the port.

### Available Versions

`available_versions` lists the server versions that the `deploy` action can install. Without a `series`, it lists the newest patch release of each series. With a series, it lists every release in that series. Only packages built for the current platform are listed, and every listed version can be deployed.

## Common Failures

| Symptom | Cause |
| --- | --- |
| The `deploy` action doesn't return. | The sandbox directory isn't on the allowed-paths list. |
| The deploy fails on TLS. | `ssl` is `True` and `openssl` isn't installed. |

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
