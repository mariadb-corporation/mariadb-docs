---
description: >-
  Manage a database schema as a versioned project with MariaDB Schema
  Management and the msm tools of the mariadb-shell MCP server.
---

# Versioned Schemas with Schema Management

<!--
  SYNCED: this page is maintained in mariadb-corporation/ai-plugins, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-ai-plugins/).
  Make every change in mariadb-corporation/ai-plugins. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

MariaDB Schema Management (MSM) manages a database schema as a versioned project. A project contains a development script, a snapshot of each released version, an update script for each release, and generated deployment scripts. A deployment script creates the schema on a new server, or upgrades an existing schema to the version of the release.

## Requirements

* The `dev` plugin. The schema management skills aren't part of the `sql` plugin.
* The project directory on the [allowed-paths list](../configuring-the-mcp-server/README.md#allowed-paths).
* For deployment, a connection to the target server, or a [sandbox](sandbox-instances.md).

## Skills and Tools

| Skills | Tools |
| --- | --- |
| `mariadb-schema-management`, `mariadb-schema-management-create`, `mariadb-schema-management-develop`, `mariadb-schema-management-diagrams`, `mariadb-schema-management-referenced-schemas`, `mariadb-schema-management-release`, `mariadb-schema-management-deploy` | [`msm.*`](../mcp-tool-reference/msm-tools.md), `db.connect` |

## Create a Project

Ask the agent to create a schema project. It calls `msm.create_project`, which creates a `<schema>.msm.project/` directory. To bring a schema that already exists on a server under version control, the agent lists its objects and creates the project from them with the `live` source of `msm.import_schema`. To migrate a MySQL Workbench model, the agent creates the project from the `.mwb` file with the `workbench` source of the same tool, which also brings over the model's EER diagrams.

## Develop the Schema

The agent adds, replaces, changes, and drops tables, sequences, views, routines, triggers, and events with `msm.set_schema_statements`, which takes plain `CREATE` and `DROP` statements and puts each into the right section of the development script. Once the project has a release, the tool keeps the `ALTER TABLE` and `DROP` statements that a deployed server needs for the next update script. A changed `CREATE TABLE` must be the complete definition of the table, and a renamed column is named in the `renames` argument so that its data is kept.

The agent writes MariaDB REST Service endpoints into section 180 with the same tool, from `CREATE REST` and `DROP REST` statements that name their service and schema. It adds a laid-out schema diagram with the `create` action of `msm.edit_schema_diagram`, and keeps it current with the `layout` action. To change one column, key, or name, the agent can send a structured edit to `msm.edit_schema` instead of the whole `CREATE TABLE`.

For a diagram open in the MariaDB VS Code extension, ask the agent things like "move the orders table to the left", "put orders and customers on a new layer Sales", or "make customers.email VARCHAR(320)". The agent changes the diagram with the `edit` action of `msm.edit_schema_diagram`, which moves, resizes, and restyles figures and adds notes and layers, and the extension redraws the diagram from the project's files. The edit is made against the diagram's hash, so a change that the user made in the extension meanwhile is never overwritten: the agent reads the diagram again and redoes its change.

The agent edits the other sections, such as base data and grants, one section at a time, reading it with `msm.get_project` and writing it with `msm.set_section_sql_content`. See [Script Sections](../mcp-tool-reference/msm-tools.md#script-sections) for what belongs in each section.

## Release a Version

1. `msm.run_release_action` with the action `prepare` takes a snapshot of the development script and creates the update script, with the statements that `msm.set_schema_statements` kept.
2. The agent completes the update script with the changes made by hand and the data backfills, in section 240, with the removed procedures and functions, in section 260, and with revoked privileges, in section 270. New and changed views, routines, roles, grants, and REST endpoints stay in the development script, because the deployment script runs them in full on every deployment.
3. `msm.run_release_action` with the action `generate_script` generates the deployment script.

{% hint style="danger" %}
Complete the update script before generating the deployment script. A script generated too early creates the schema correctly on an empty server but doesn't upgrade an existing installation correctly.
{% endhint %}

## Deploy a Version

`msm.deploy_schema` applies a version to a server through an open `db.connect` connection, optionally taking a backup first.

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
