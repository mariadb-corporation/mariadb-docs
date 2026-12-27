---
description: >-
  Reference for GridGain 9 user privileges, listing every action and object,
  the protected built-in roles, and the object permission hierarchy.
---

# User Permissions and Roles

{% hint style="info" %}
This feature is only available as a part of GridGain 9 Enterprise and Ultimate editions.
{% endhint %}

## User Privileges

Privileges consist of two components: an action and an object. An action refers to a type of operation that is permitted to be carried out on an object:

## List of Actions

Actions with **Has Selector** set to `yes` can be limited to a specific **object** by using a selector: the `ON` clause of `GRANT PRIVILEGES`, or the `--on` option of the CLI.
The object is identified by its name, such as a schema, table, view, sequence, or deployment unit. For example, `GRANT PRIVILEGES READ_SCHEMA ON MY_SCHEMA TO analyst` limits `READ_SCHEMA` to the `MY_SCHEMA` schema.

The selector is always optional. If you omit it, the privilege applies to all objects in the cluster. For example, `GRANT PRIVILEGES CREATE_TABLE TO analyst` lets `analyst` create tables in every schema.

Actions with **Has Selector** set to `no`, such as `READ_CLUSTER_CONFIG`, are cluster-wide. Granting them with a selector fails.

Some actions also have a **self** form: users can perform them on their own jobs, queries, user record, or tokens without being granted the action. The action descriptions below say when this applies.

Actions marked _Available since_ a version are not recognized by earlier releases. On those releases, a `GRANT PRIVILEGES` statement that names such an action fails as a whole.

### Cluster Configuration

| Name | Has Selector | Description |
|---|---|---|
|READ_CLUSTER_CONFIG|no|Allows the user to access information about cluster configuration.|
|WRITE_CLUSTER_CONFIG|no|Allows the user to change cluster configuration.|
|WRITE_SECURITY_CONFIG|no|Allows the user to change the `ignite.security` part of the cluster configuration, which holds the authentication and authorization settings. Required in addition to `WRITE_CLUSTER_CONFIG`: both privileges must be granted to change these settings. This also covers an update that replaces a parent node, such as `ignite = null`, and so wipes the security settings without naming them. Even with both privileges, a user cannot modify the `system` role. See [Protected Built-In Roles](#protected-built-in-roles). _Available since 9.1.26._|
|READ_NODE_CONFIG|no|Allows the user to access information about individual node configuration.|
|WRITE_NODE_CONFIG|no|Allows the user to change node configuration.|

### Cluster Management

| Name | Has Selector | Description |
|---|---|---|
|RENAME_CLUSTER|no|Allows the user to rename an initialized cluster. _Available since 9.1.26._|
|RESET_CLUSTER|no|Allows the user to reset the cluster management group and, optionally, repair the metastorage group with the `recovery cluster reset` command. The reset restarts the cluster. _Available since 9.1.30._|
|MIGRATE_CLUSTER|no|Allows the user to migrate the nodes of the contacted node's topology to the cluster created by a cluster reset, with the `recovery cluster migrate` command. The migration restarts these nodes. _Available since 9.1.30._|
|MANAGE_LICENSE|no|Allows the user to replace the cluster license with the REST API or the `license update` CLI command. A cluster configuration update that changes the `ignite.license` part of the configuration requires both `MANAGE_LICENSE` and `WRITE_CLUSTER_CONFIG`. The `system` role always holds this action. Other roles, including roles that were granted `ALL`, do not: grant it explicitly. See [The ALL Alias](#the-all-alias). _Available since 9.1.29._|

### Code Deployment

| Name | Has Selector | Description |
|---|---|---|
|DEPLOY_UNIT|no|Allows the user to send deployment units to the cluster.|
|UNDEPLOY_UNIT|no|Allows the user to remove deployments units from the cluster.|
|READ_UNIT|no|Allows the user to access information about deployment units: their status, versions, and the files a unit contains on a node.|

### Distributed Computing

| Name | Has Selector | Description |
|---|---|---|
|GET_JOB_STATE|no|Allows the user to access information about all jobs, and their results if any. Without this action, users can still access the jobs they started.|
|EXEC_JOB|yes|Allows the user to execute a distributed computing job. The selector is a deployment unit.|
|KILL_JOB|no|Allows the user to stop any distributed computing job. Without this action, users can still stop the jobs they started.|
|CHANGE_JOB_PRIORITY|no|Allows the user to change the priority of any distributed computing job. Without this action, users can still change the priority of the jobs they started.|

### Metrics

| Name | Has Selector | Description |
|---|---|---|
|ENABLE_METRICS|no|Allows the user to enable metrics on the cluster.|
|DISABLE_METRICS|no|Allows the user to disable metrics on the cluster.|
|LIST_METRICS|no|Allows the user to list the metric sources available on the cluster and see whether each one is enabled.|
|READ_METRICS|no|Allows the user to read metric values.|

### Access Control

| Name | Has Selector | Description |
|---|---|---|
|CREATE_USER|no|Allows the user to create more users.|
|EDIT_USER|no|Allows the user to edit the configuration of any user. Without this action, users can still edit their own user record.|
|READ_USER|no|Allows the user to access information about any user. Without this action, users can still read their own user record.|
|DROP_USER|no|Allows the user to delete users.|
|CREATE_ROLE|no|Allows the user to create roles.|
|READ_ROLE|no|Allows the user to access information about user roles.|
|DROP_ROLE|no|Allows the user to delete roles. Does not apply to [Protected Built-In Roles](#protected-built-in-roles).|
|GRANT_ROLE|no|Allows the user to grant roles to users. Does not apply to [Protected Built-In Roles](#protected-built-in-roles).|
|REVOKE_ROLE|no|Allows the user to revoke roles from users. Does not apply to [Protected Built-In Roles](#protected-built-in-roles).|
|GRANT_PRIVILEGE|no|Allows the user to assign privileges to roles.|
|REVOKE_PRIVILEGE|no|Allows user to revoke privileges from roles.|
|REVOKE_TOKEN|no|Allows the user to revoke the [JWT tokens](jwt-authentication.md) of any user. Without this action, users can still revoke their own tokens.|

### CDC Management

| Name | Has Selector | Description |
|---|---|---|
|MANAGE_CDC|no|Allows the user to manage change data capture sources and sinks, as well as start and stop the CDC process. _Available since 9.1.5._|

### Data Center Replication

| Name | Has Selector | Description |
|---|---|---|
|MANAGE_DCR|no|Allows the user to run every data center replication operation: creating, starting, stopping, flushing, and deleting replications, and also listing them and viewing their status. There is no separate read-only privilege for replication. _Available since 9.1.26._|

### Data Import and Export

| Name | Has Selector | Description |
|---|---|---|
|COPY_FROM_FILE|no|Allows the user to name a server-side filesystem path or object-store URI as the source of a `COPY` statement. Reading from a table instead requires `SELECT_FROM_TABLE` on that table. _Available since 9.1.27._|
|COPY_TO_FILE|no|Allows the user to name a server-side filesystem path or object-store URI as the target of a `COPY` statement. Writing to a table instead requires `INSERT_INTO_TABLE` and `UPDATE_TABLE` on that table. _Available since 9.1.27._|

Both privileges apply to the cluster and take no selector: they permit file access as such, not
access to a named location. Restrict which locations a user can reach with the `ignite.importExport`
[node configuration](../../reference/configuration/node-configuration-parameters.md), which must also enable file
access before either privilege has any effect.

### Distribution Zone

| Name | Has Selector | Description |
|---|---|---|
|CREATE_DISTRIBUTION_ZONE|no|Allows the user to create new distribution zones.|
|ALTER_DISTRIBUTION_ZONE|no|Allows the user to alter distribution zones.|
|DROP_DISTRIBUTION_ZONE|no|Allows the user to delete distribution zones.|

### Disaster Recovery

| Name | Has Selector | Description |
|---|---|---|
|RESET_DISTRIBUTION_STATE|no|Allows the user to reset the distribution state of distribution zones during [data recovery](../../gridgain9-management/backup-and-replication/disaster-recovery/data-recovery.md).|
|RESET_PARTITIONS|no|Allows the user to reset partitions of a distribution zone during [data recovery](../../gridgain9-management/backup-and-replication/disaster-recovery/data-recovery.md).|
|RESTART_PARTITIONS|no|Allows the user to restart partitions of a distribution zone during [data recovery](../../gridgain9-management/backup-and-replication/disaster-recovery/data-recovery.md), including a restart with storage cleanup (`recovery partitions restart --with-cleanup`). _A restart with cleanup requires this privilege since 9.1.31._|

### Rolling Upgrade

| Name | Has Selector | Description |
|---|---|---|
|ROLLING_UPGRADE|no|Allows the user to manage rolling upgrades.|

### Schema

| Name | Has Selector | Description |
|---|---|---|
|CREATE_SCHEMA|yes|Allows the user to use the `CREATE SCHEMA` SQL statement.|
|DROP_SCHEMA|yes|Allows the user to use the `DROP SCHEMA` SQL statement.|
|READ_SCHEMA|yes|Allows the user to access schema information.|

### Sequence Configuration

| Name | Has Selector | Description |
|---|---|---|
|CREATE_SEQUENCE|yes|Allows the user to create new sequences.|
|ALTER_SEQUENCE|yes|Allows the user to change sequences.|
|USE_SEQUENCE|yes|Allows the user to use sequences.|
|DROP_SEQUENCE|yes|Allows the user to drop sequences.|

### Table

| Name | Has Selector | Description |
|---|---|---|
|CREATE_TABLE|yes|Allows the user to use the `CREATE TABLE` SQL statement.|
|SELECT_FROM_TABLE|yes|Allows the user to use the `SELECT` SQL statement.|
|ALTER_TABLE|yes|Allows the user to use the `ALTER TABLE` SQL statement.|
|DROP_TABLE|yes|Allows the user to use the `DROP TABLE` SQL statement.|
|INSERT_INTO_TABLE|yes|Allows the user to use the `INSERT` SQL statement.|
|DELETE_FROM_TABLE|yes|Allows the user to use the `DELETE` SQL statement.|
|UPDATE_TABLE|yes|Allows the user to use the `UPDATE` SQL statement.|
|CREATE_INDEX|yes|Allows the user to use the `CREATE INDEX` SQL statement. See [Index Grants](#index-grants).|
|DROP_INDEX|yes|Allows the user to use the `DROP INDEX` SQL statement. See [Index Grants](#index-grants).|
|USE_INDEX|yes|Reserved. This action can be granted, but it has no effect.|
|MANAGE_RLS|yes|Allows the user to manage row-level security on a table. _Available since 9.1.25._|

### View

The view actions are reserved. They can be granted, but they have no effect.

| Name | Has Selector | Description |
|---|---|---|
|CREATE_VIEW|yes|Allows the user to create a view.|
|SELECT_FROM_VIEW|yes|Allows the user to select from the view.|
|ALTER_VIEW|yes|Allows the user to change view.|
|DROP_VIEW|yes|Allows the user to delete the view.|

### Snapshots

| Name | Has Selector | Description |
|---|---|---|
|CREATE_SNAPSHOT|no|Allows the user to create a snapshot.|
|RESTORE_SNAPSHOT|no|Allows the user to restore data from snapshot.|
|DELETE_SNAPSHOT|no|Allows the user to delete the snapshot.|
|CHECK_SNAPSHOT|no|Allows the user to access snapshot information.|

### Point-in-Time Recovery

| Name | Has Selector | Description |
|---|---|---|
|RESTORE_PITR|no|Allows the user to restore data to a specific point in time.|
|CHECK_PITR|no|Allows the user to access point-in-time recovery information.|

### Transaction Management

| Name | Has Selector | Description |
|---|---|---|
|GET_TRANSACTION_STATE|no|Allows the user to get status of running transactions.|
|KILL_TRANSACTION|no|Allows the user to stop running transactions with the [`KILL TRANSACTION`](../../reference/sql/operational-commands.md#kill-transaction) statement or the REST API.|

### Query Management

| Name | Has Selector | Description |
|---|---|---|
|EXECUTE_SQL|no|Allows the user to execute SQL statements over the [REST API](../../gridgain9-development/accessing-data/rest-api.md#running-sql) (`/management/v1/sql`). The user also needs the object privileges that each statement requires, such as `SELECT_FROM_TABLE`. SQL over JDBC, ODBC, and the client APIs is controlled by object privileges only and does not require this action. _Available since 9.1.27._|
|GET_SQL_QUERY_STATE|no|Allows the user to get status of running queries.|
|KILL_QUERY|no|Allows the user to stop any running SQL query. Without this action, users can still stop the queries they started with the [`KILL QUERY`](../../reference/sql/operational-commands.md#kill-query) statement. Stopping a query over the REST API always requires this action.|

## The ALL Alias

`ALL` grants every action at once, for example `GRANT PRIVILEGES ALL TO admin_role`. It is accepted by SQL, the REST API, and the CLI.

- `ALL` is expanded into the individual actions that exist **when the grant runs**. Actions that a later upgrade adds are not granted to the role: grant them explicitly after the upgrade.
- `ALL ON <schema>` grants only the actions that accept a schema selector: the schema, table, view, and sequence actions.

To list every action that the running version supports, use the `GET /management/v1/rbac/pg/system` REST endpoint.

## Protected Built-In Roles

GridGain protects two built-in roles: the `system` super role, which cluster initialization seeds with every action, and the internal `gridgain-system-bypass` role.

The `system` role always holds every action, including actions that a later version adds. The privileges stored in its configuration entry do not limit it, so during a rolling upgrade, an upgraded node does not deny the role the new actions.

The operations below are refused whatever letter case you use, over both SQL and the REST API:

| Operation | `system` | `gridgain-system-bypass` |
|---|---|---|
|Assign to a user|Refused|Refused|
|Revoke from a user|Refused|Refused|
|Drop|Refused|Refused|
|Create|Not applicable: the role is seeded at cluster initialization|Refused|
|Grant or revoke privileges|Refused|Not applicable: the role cannot be created|

The privilege check runs before these restrictions, except for granting or revoking privileges, so holding `GRANT_ROLE`, `REVOKE_ROLE`, or `DROP_ROLE` does not permit the operation.
The `system` role is read-only. The cluster rejects any configuration update under `ignite.security.authorization.roles.system`, including an update that deletes the role or replaces a parent node, such as `ignite = null`. The check runs after the privilege check, so it also applies to users who hold both `WRITE_SECURITY_CONFIG` and `WRITE_CLUSTER_CONFIG`. The error is:

```text
The built-in "system" role holds every privilege and is read-only; it cannot be changed through the configuration.
```

The `WRITE_SECURITY_CONFIG` action is described in [Cluster Configuration](#cluster-configuration).

A refused assignment or revocation is recorded as a [`USER_OPERATION_REFUSED`](../../gridgain9-development/messaging-and-events/events/available-events.md) event.

## Object Permission Hierarchy

Objects in GridGain 9 are organized in hierarchy:

![Permission hierarchy in GridGain 9](../../.gitbook/assets/gg9-administrators-guide-rbac.png)

Actions allowed on the object are also allowed on its children.
For example, if you have a `PUBLIC` schema and allow the `SELECT_FROM_TABLE` action on it,
the user with the role will be able to perform the `SELECT` SQL action on all tables in the `PUBLIC` schema.

### Schema-level Grants

Any action with **Has Selector** set to `yes`, except `EXEC_JOB`, can be granted on a **schema**.
The grant applies to **all existing** tables, views, and sequences in that schema and to those **created in the future**. Privileges are evaluated **at access time**.

For example, the following statement applies to all current and future tables in schema `STATICDATA`:

```sql
GRANT PRIVILEGES SELECT_FROM_TABLE ON STATICDATA TO analyst;
```

{% hint style="warning" %}
Privileges granted on a schema whose name requires quoting, such as a mixed-case name or a name with special characters like `-`, are not applied correctly. Use upper-case schema names made of letters, digits, and underscores for schemas that you secure with RBAC.
{% endhint %}

{% hint style="info" %}
A selector **without a dot** (e.g., `STATICDATA`) targets a **schema**,
and the grant covers both existing and future objects in that schema. For more details check the `role privilege grant` [command syntax](../../reference/cli-tool.md).
{% endhint %}

### Index Grants

`CREATE_INDEX` and `DROP_INDEX` are table privileges. The GridGain version determines which object the privilege is checked on. The versions behave differently, so check the tab for your version before you grant these privileges.

{% tabs %}
{% tab title="9.1.30 and later" %}
The privilege is checked on the table the index belongs to, not on the index itself. For `CREATE INDEX`, this is the table named in the statement. For `DROP INDEX`, it is the table that owns the index.

Grant the privilege on the table or on its schema:

```sql
GRANT PRIVILEGES CREATE_INDEX ON PUBLIC.MY_TABLE TO role1;
GRANT PRIVILEGES DROP_INDEX ON PUBLIC TO role2;
```

A table grant covers all indexes on that table and no others. A schema grant covers the indexes on every table in the schema. A grant that names an index, such as `PUBLIC.MY_INDEX`, does not authorize anything.

A denied `DROP INDEX` names only the action, `DROP_INDEX`, and not the schema, table, or index. If the index does not exist, the check falls back to the schema, so a table grant does not cover it.

{% hint style="warning" %}
If you upgrade from GridGain 9.1.29 or earlier and granted `CREATE_INDEX` or `DROP_INDEX` on index names, those grants no longer authorize anything. Grant the privilege on the table or its schema instead.
{% endhint %}
{% endtab %}

{% tab title="9.1.29 and earlier" %}
The privilege is checked on the index name, which is matched as if it were a table name. A grant on the table that owns the index does not authorize `CREATE INDEX` or `DROP INDEX`.

To allow index changes, grant the privilege on the schema, or on the index name:

```sql
GRANT PRIVILEGES CREATE_INDEX ON PUBLIC TO role1;
```
{% endtab %}
{% endtabs %}

{% hint style="warning" %}
In GridGain 9.1.30 and later, the check uses the table that owns the index. In GridGain 9.1.29 and earlier, the check uses the index name, so a grant on the schema or on that name authorizes the statement, regardless of which table the index belongs to.
{% endhint %}

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
