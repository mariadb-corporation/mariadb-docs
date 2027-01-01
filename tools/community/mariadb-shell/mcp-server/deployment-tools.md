---
description: >-
  Design, deploy, and operate MariaDB topologies on containers, Proxmox VE, and
  cloud vendors through the MariaDB MCP server, and manage vendor objects.
---

# Deployment Tools

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-shell/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

The `dba` tools of the MCP server deploy MariaDB on your own container engine, on a Proxmox VE cluster, and at cloud vendors. They work at two levels:

* **Topologies.** A topology is a project file, `<name>.topology.json`, that describes a whole deployment: a set of MariaDB servers with async replication or Galera Cluster, the other components, and the targets to deploy it to. The tools create and change the file, deploy it, and operate what they deployed.
* **Vendor objects.** Single objects at a vendor, such as a MariaDB Cloud service, a VM, or a volume.

The server never provides the `dba` group in [multi-tenant mode](multi-tenant-mode.md), because its API keys would give every user access to the same vendor accounts.

## Tools

| Tool | Does | Arguments |
| --- | --- | --- |
| `dba.get_topology` | Reads a project file with its validation findings, what a topology can be built from, or the [package repository](#package-repository). `detail` is `document` (the default), `options`, `packages`, or `package_updates`. | `topology_path`, `detail` |
| `dba.edit_topology` | Creates a project file or changes one. `action` is `create`, `edit`, or `set`. | `action`, `topology_path`, `name`, `kind`, `nodes`, `version`, `edits`, `document`, `base_hash`, `dry_run` |
| `dba.get_deployment` | Reads a deployment, or lists the deployments of this machine. `detail` is `status` (the default), `plan`, `resources`, `history`, or `logs`. | `topology_path`, `target`, `deployment_id`, `vendor`, `project`, `detail`, `component`, `lines`, `limit`, `before` |
| `dba.run_action` | Starts an action on a deployment, or on the package repository, as a background task. See [Running Actions](#running-actions). | `action`, `topology_path`, `target`, `deployment_id`, `set`, `node`, `component`, `options`, `confirm` |
| `dba.get_vendor_info` | Reads about vendors and their objects. See [Vendor Objects](#vendor-objects). | `detail`, `vendor_name`, `object_type`, `object_name`, `project`, `feature_set`, `tags` |
| `dba.change_vendor_object` | Creates or deletes an object at a vendor as a background task, or checks its settings. See [Vendor Objects](#vendor-objects). | `action`, `vendor_name`, `object_type`, `object_name`, `settings`, `project`, `dry_run` |

An agent follows a background task with `task.get`, and stops it with `task.cancel`. The server provides these tools together with the `dba` group.

An agent can read and write project files only in the directories that you allowed, as described in [Configuring Access](configuring-access.md).

## Running Actions

`dba.run_action` takes the project file and one of its targets, or the ID of a deployment. The arguments that belong to one action only go in `options`. For each action, `dba.get_topology` with `detail` set to `options` lists the options, what the action applies to, and whether this version offers it.

| Action | Does |
| --- | --- |
| `deploy` | Creates, changes, and deletes what the project file asks for. |
| `delete` | Deletes the deployment. See [Deleting a Deployment](#deleting-a-deployment). |
| `start`, `stop`, `restart`, `kill` | Control the deployment, a database set, a node, or a component. `kill` applies to a node or a component only, and ends it without a clean shutdown, to simulate a failure. |
| `switchover`, `failover` | Move the writer of a set while all members are up, or promote a replica after the primary is gone. |
| `recover` | Restores a Galera set that lost its quorum or was fully stopped. |
| `rebuild` | Wipes a member's data and seeds it again. |
| `upgrade` | Upgrades the servers one at a time, within their release series. |
| `benchmark` | Runs the OLTP workloads of sysbench against a set. |
| `backup`, `restore` | Dump a set to an S3 bucket, and load a dump into a set. |

Which actions a target offers depends on the kind of set and on the vendor. `dba.get_deployment` lists them for each set.

### Deleting a Deployment

The `delete` action deletes everything that carries the deployment's label at the vendor. The call must confirm what it deletes:

| Argument | Value |
| --- | --- |
| `confirm` | The name of the deployment, `<topology>/<target>`. |
| `confirm_project` in `options` | At a cloud vendor, the vendor's project that the deployment is in. |
| `delete_data` in `options` | `true` to delete the data volumes too. Without it, they are kept, and the next deployment of the target uses them again. |
| `confirm_delete_data` in `options` | With `delete_data`, the name of the deployment again. |

{% hint style="info" %}
The server asks you to confirm, using the MCP elicitation feature, before an agent deletes a deployment or destroys data in another way: when it rebuilds a member, restores a dump over existing objects, or removes or replaces packages in the repository. If the MCP client can't ask, or you decline, nothing is changed.
{% endhint %}

### Package Repository

Deployments install MariaDB Server and its companions from a package repository: a folder, or an S3 bucket for machines that can't download packages themselves. `dba.get_topology` lists its packages with `detail` set to `packages`, and newer releases with `package_updates`. `dba.run_action` changes it with the actions `fetch_packages`, `add_packages`, `copy_packages`, `verify_packages`, and `remove_packages`.

You set the repository, and whether downloads are allowed, with `mcp setup`:

```bash
mariadb-shell -- mcp setup --setDbaPackageRepository=/srv/mariadb-packages --dbaPackageDownloads=false
```

## Vendor Objects

`dba.get_vendor_info` reads one `detail`:

| Detail | Returns | Needs |
| --- | --- | --- |
| `vendors` (the default) | The vendors, and the projects that an API key is stored for. | |
| `object_types` | The types of objects, such as `vms`, `volumes`, or `managed_mariadb_services`, or with `vendor_name` those that a vendor supports. | |
| `offers` | What a vendor offers of a type, such as sizes with prices, locations, and images. | `vendor_name`, `object_type` |
| `settings` | The settings to create an object with, and the values to choose from. | `vendor_name`, `object_type` |
| `objects` | The deployed objects of a type. | `vendor_name`, `object_type` |
| `status` | The status of one object. | `vendor_name`, `object_type`, `object_name` |

`dba.change_vendor_object` takes the `action` `create`, `update`, or `delete`. With `dry_run`, `create` and `update` only check the settings against what the vendor offers. An agent can check an update this way, but can't make it.

A MariaDB server created with the tool, such as a MariaDB Cloud service, is stored as a connection that `db.connect` opens. The agent never sees its password. Deleting the server also deletes the stored connection.

### API Keys

Each vendor except the container engine needs an API key, which you store yourself. The key is read from standard input, from an environment variable, or from a prompt, never from the command line:

```bash
mariadb-shell -- mcp setup --setDbaApiKey=hetzner --dbaApiKeyStdin < hetzner-token.txt
```

To store keys for several projects of one vendor, add `--dbaProject=<name>`.

### Costs

By default, an agent creates and deletes only pay-per-use objects at their smallest, with no fixed charge, such as a MariaDB Cloud serverless service with the smallest storage size. Such an object isn't free: it costs what it uses beyond the vendor's free allowance. To let agents create and delete objects with fixed or larger costs, such as VMs, run:

```bash
mariadb-shell -- mcp setup --allowDbaBilledObjects=true
```

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
