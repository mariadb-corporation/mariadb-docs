---
description: >-
  Create, change, list, and drop REST schemas, which map a database schema into
  a REST service, and show the statement that recreates a REST schema.
---

# REST Schemas

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-rest-service/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

A REST schema of the MariaDB REST Service (MRS) maps a database schema into a REST service. It is the parent of the [REST views](rest-views.md) and [REST procedures and functions](rest-routines.md) that expose the objects of the database schema.

## CREATE REST SCHEMA

The `CREATE REST SCHEMA` statement creates a new REST schema or replaces an existing one. Each REST schema maps directly to a database schema and allows the database schema objects (tables, views, and stored routines) to be exposed through REST endpoints.

{% hint style="info" %}
Adding a REST schema to a REST service doesn't expose any database schema objects through REST by itself. To expose a database schema object, run the corresponding [`CREATE REST VIEW`](rest-views.md#create-rest-view), [`CREATE REST PROCEDURE`](rest-routines.md#create-rest-procedure), or [`CREATE REST FUNCTION`](rest-routines.md#create-rest-function) statement.
{% endhint %}

Each REST schema belongs to a REST service, which has to be created first. One REST service can hold many REST schemas. Without a service request path, the REST schema is created in the current REST service, see [USE REST](rest-metadata.md#use-rest).

Each REST schema can have its own options.

`CREATE OR REPLACE` updates an existing REST schema in place. The schema keeps its ID and its REST objects. Its database schema and options become those of the statement: an option the statement leaves out gets the value a new REST schema would get. The database schema can only change while the REST schema has no REST objects, because a REST object names only its table or routine and would then point at the other database's one. To move a REST schema with its objects to another database schema, drop the REST schema and create it again. `CREATE REST SCHEMA IF NOT EXISTS` leaves an existing REST schema unchanged.

### Syntax

```antlr
createRestSchemaStatement:    (
        CREATE OR REPLACE REST SCHEMA
        | CREATE REST SCHEMA (
            IF NOT EXISTS
        )?
    ) schemaRequestPath? (
        ON SERVICE? serviceRequestPath
    )? FROM schemaName restSchemaOptions?
;

restSchemaOptions: (
        enabledDisabledPrivate
        | authenticationRequired
        | itemsPerPage
        | jsonOptions
        | comments
        | metadata
    )+
;
```

`createRestSchemaStatement ::=`

![Railroad diagram of createRestSchemaStatement](../../../.gitbook/assets/mariadb-rest-service/sql/createRestSchemaStatement.svg)

`restSchemaOptions ::=`

![Railroad diagram of restSchemaOptions](../../../.gitbook/assets/mariadb-rest-service/sql/restSchemaOptions.svg)

For `serviceRequestPath`, see [CREATE REST SERVICE](rest-services.md#building-a-service-request-path). `authenticationRequired` is described under [Requiring Authentication](rest-views.md#requiring-authentication), `comments` under [REST Service Comments](rest-services.md#rest-service-comments), and `metadata` under [REST Service Metadata](rest-services.md#rest-service-metadata).

### Examples

The following example creates a REST schema `/sakila` on the REST service `/myService`.

```sql
CREATE OR REPLACE REST SCHEMA /sakila ON SERVICE /myService
    FROM `sakila`
    COMMENT "The sakila schema";
```

### Enabling or Disabling a REST Object

The `enabledDisabledPrivate` option specifies whether the REST schema is enabled, disabled, or private when it is created. The same option applies to [REST views](rest-views.md#create-rest-view), [REST procedures and functions](rest-routines.md), and [content sets and files](rest-content.md).

Setting a REST schema to private disables public access through HTTPS, but keeps the schema available for private access from MRS scripts.

```antlr
enabledDisabledPrivate:
    ENABLED
    | DISABLED
    | PRIVATE
;
```

`enabledDisabledPrivate ::=`

![Railroad diagram of enabledDisabledPrivate](../../../.gitbook/assets/mariadb-rest-service/sql/enabledDisabledPrivate.svg)

### Specifying the Default Page Size

The `itemsPerPage` option specifies the default number of items returned for queries run against this REST schema.

```antlr
itemsPerPage:
    ITEMS PER PAGE itemsPerPageNumber
;
```

`itemsPerPage ::=`

![Railroad diagram of itemsPerPage](../../../.gitbook/assets/mariadb-rest-service/sql/itemsPerPage.svg)

You can also specify the number of items per page for each REST object individually.

### REST Schema JSON Options

The [`jsonOptions`](rest-metadata.md#rest-configuration-json-options) set a number of specific options for the schema. Specify the `MERGE` keyword to merge the given options with the existing options. Without `MERGE`, the given options replace all existing options.

The options can include the following JSON keys.

* `defaultStaticContent`: serves the same purpose as described in [REST Configuration JSON Options](rest-metadata.md#rest-configuration-json-options).
* `defaultRedirects`: serves the same purpose as described in [REST Configuration JSON Options](rest-metadata.md#rest-configuration-json-options).
* `directoryIndexDirective`: serves the same purpose as described in [REST Configuration JSON Options](rest-metadata.md#rest-configuration-json-options).
* `sqlQuery`: see [REST Service JSON Options](rest-services.md#rest-service-json-options).

All other keys are ignored and can store custom metadata about the schema. Include a unique prefix in custom keys, so that future MRS options don't overwrite them.

### REST Schema Comments and Metadata

The comments hold a description of the REST schema, of up to 512 characters. See [REST Service Comments](rest-services.md#rest-service-comments).

The metadata holds any JSON data. A front end can consume it to render certain attributes dynamically, for example a specific icon or color. See [REST Service Metadata](rest-services.md#rest-service-metadata).

## ALTER REST SCHEMA

The `ALTER REST SCHEMA` statement changes an existing REST schema. It uses the same `restSchemaOptions` as the [`CREATE REST SCHEMA`](#create-rest-schema) statement, which describes them. `FROM` changes the database schema only while the REST schema has no REST objects.

### Syntax

```antlr
alterRestSchemaStatement:
    ALTER REST SCHEMA schemaRequestPath? (
        ON SERVICE? serviceRequestPath
    )? (
        NEW REQUEST PATH newSchemaRequestPath
    )? (FROM schemaName)? restSchemaOptions?
;
```

`alterRestSchemaStatement ::=`

![Railroad diagram of alterRestSchemaStatement](../../../.gitbook/assets/mariadb-rest-service/sql/alterRestSchemaStatement.svg)

### Examples

The following example changes the request path of the REST schema `/sakila` of the REST service `/myService` to `/myPublicService`.

```sql
ALTER REST SCHEMA /sakila ON SERVICE /myService
    NEW REQUEST PATH /myPublicService;
```

## DROP REST SCHEMA

The `DROP REST SCHEMA` statement drops an existing REST schema. With `IF EXISTS`, it does nothing when the REST schema or the REST service it names doesn't exist, or when the server has no REST metadata at all.

With `FOR SCHEMA` (or `FOR DATABASE`), the statement drops the REST schema only while it serves the given database schema. The names are compared the way the server compares schema names. With `IF EXISTS`, a REST schema on another database schema is left alone, as a missing one is. This lets a deployment script drop a REST schema that moved to another database schema on every deployment: servers still on the old database schema drop it, and servers already moved, or new installs, keep theirs.

### Syntax

```antlr
dropRestSchemaStatement:
    DROP REST SCHEMA (
        IF EXISTS
    )? schemaRequestPath (
        FROM SERVICE? serviceRequestPath
    )? (
        FOR SCHEMA schemaName
    )?
;
```

`dropRestSchemaStatement ::=`

![Railroad diagram of dropRestSchemaStatement](../../../.gitbook/assets/mariadb-rest-service/sql/dropRestSchemaStatement.svg)

### Examples

The following example drops the REST schema `/sakila` of the REST service `/myService`.

```sql
DROP REST SCHEMA /sakila FROM SERVICE /myService;
```

The following example drops the REST schema `/app` of the REST service `/notes` only if it still serves the database schema `a`.

```sql
DROP REST SCHEMA IF EXISTS /app FROM SERVICE /notes FOR SCHEMA a;
```

## SHOW REST SCHEMAS

The `SHOW REST SCHEMAS` statement lists all REST schemas of the given or the current REST service.

### Syntax

```antlr
showRestSchemasStatement:
    SHOW REST SCHEMAS (
        (ON | FROM) SERVICE? serviceRequestPath
    )? formatClause?
;
```

`showRestSchemasStatement ::=`

![Railroad diagram of showRestSchemasStatement](../../../.gitbook/assets/mariadb-rest-service/sql/showRestSchemasStatement.svg)

With `FORMAT=JSON`, the result is one JSON array of the REST schemas; see [Lists in JSON](rest-metadata.md#lists-in-json).

### Examples

The following example lists all REST schemas of the REST service with the request path `/myService`.

```sql
SHOW REST SCHEMAS FROM SERVICE /myService;
```

## SHOW CREATE REST SCHEMA

The `SHOW CREATE REST SCHEMA` statement shows the DDL statement for the given REST schema.

### Syntax

```antlr
showCreateRestSchemaStatement:
    SHOW CREATE REST SCHEMA schemaRequestPath? (
        (ON | FROM) SERVICE? serviceRequestPath
    )? formatClause?
;
```

`showCreateRestSchemaStatement ::=`

![Railroad diagram of showCreateRestSchemaStatement](../../../.gitbook/assets/mariadb-rest-service/sql/showCreateRestSchemaStatement.svg)

For `formatClause`, see [SHOW CREATE ... FORMAT=JSON](rest-metadata.md).

### Examples

The following example shows the DDL statement for the given REST schema.

```sql
SHOW CREATE REST SCHEMA /sakila FROM /myService;
```

<sub>_This page is licensed: GPLv2_</sub>
