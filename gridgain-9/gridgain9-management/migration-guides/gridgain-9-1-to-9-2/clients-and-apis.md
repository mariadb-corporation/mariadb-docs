---
description: >-
  Client and API changes in the GridGain 9.1 to 9.2 upgrade: Java 21, removed Java APIs, data center replication REST fields, C++ and .NET column names, decimal columns and AVG, and masked CDC secrets.
---

# Client and API Changes

GridGain 9.2 requires Java 21 for the Java client and the libraries that embed it, removes the `PartitionManager` API and the `RecordSupportInternal` class, renames fields in the data center replication REST API, reads C++ and .NET column names as SQL identifiers, changes the type of the `DECIMAL` columns that clients create, and masks secrets in the change data capture (CDC) REST API and CLI.

## Client Libraries Need Java 21

The Java thin client, the JDBC driver, the Spring and Hibernate integrations, and the Kafka Connect connectors need Java 21 or later in the JVM that runs them. See [Java 21 or Later](platform-and-packaging.md#java-21-or-later) and [Project Setup](../../../gridgain9-development/project-setup.md).

Upgrade the cluster before the clients, because an older client keeps working against a newer server. See [Client Upgrade](../../upgrade/client-upgrade.md).

## PartitionManager Removed

The deprecated `PartitionManager` interface and the `Table.partitionManager()` method are removed. Use `PartitionDistribution`, which has the same methods, including the `Async` variants. `Table.partitionDistribution()` already exists in 9.1.31, so you can change the code before the upgrade. See [Table API](../../../gridgain9-development/table-api.md) and [Data Partitioning](../../../architecture/storage/data-partitioning.md).

In Java, change the call and the declared type:

```java
// 9.1
PartitionManager manager = table.partitionManager();

// 9.2
PartitionDistribution distribution = table.partitionDistribution();
```

In .NET, `ITable.PartitionManager` and `IPartitionManager` are removed. Use `ITable.PartitionDistribution` and `IPartitionDistribution`, which keep the method names. `IPartitionDistribution` also has `GetPrimaryReplicasAsync(IClusterNode)` and `GetPartitionsAsync()`, which are available since 9.1.31.

The C++ and Python clients do not have this API.

## RecordSupportInternal Removed

The class `org.apache.ignite.table.mapper.RecordSupportInternal` is removed. It was an internal class, so most applications are not affected. If yours imports it, replace it with the JDK methods: `Class.isRecord()`, `Class.getRecordComponents()`, and `clazz.getDeclaredConstructor(componentTypes)` for the canonical constructor. Java records that you use as table row types keep working. See the section on tuples, POJOs, and records in [Table API](../../../gridgain9-development/table-api.md).

## Data Center Replication REST API

This section applies if you call the data center replication REST API (`/management/v1/dcr`) directly. For data center replication, see [Data Center Replication](../../data-center-replication/README.md) and [Configuring Replication](../../data-center-replication/configuring-replication.md).

### Rename Request Fields

9.1 accepted two names for some request fields. 9.2 accepts only the current name and ignores an old one without an error, so the request is read as if the field were missing. The current names already work on 9.1.31, and responses do not change. The old names were not in the published REST specification, so most automation is not affected.

| Request | Old name | Name to use |
| --- | --- | --- |
| Create replication | `sourceClusterAuthConfig`, `sourceClusterSslConfig` | `authConfig`, `sslConfig` |
| Start and stop | `tableList` | `tables` |

### Handle Stopping Stopped Tables

If every table in a request to stop specific tables is already stopped, the request now returns status 400 with `Table '<schema.table>' is already stopped.` In 9.1 it did nothing and returned `false`. If at least one table is still replicating, the request is accepted as before. Stopping a whole replication that is already stopped returned 400 in 9.1 too. Check the state first, or handle the 400 response.

## C++ and .NET Client Column Names <a href="#cpp-and-dotnet" id="cpp-and-dotnet"></a>

This section applies if your C++ or .NET code reads or writes columns by name in a tuple (`ignite_tuple` in C++, `IgniteTuple` in .NET) or in a record or key-value binary view.

The 9.2 clients read a column name as an SQL identifier:

- An unquoted name is converted to upper case. `name` and `NAME` both mean the column `NAME`.
- A name in double quotes keeps its case. `"mixedCase"` means the column `mixedCase`. Two double quotes inside the name mean one quote.
- A name that is not a valid identifier, such as `a b` without quotes, is rejected with an `Unexpected character` error.
- In C++, `column_name()` returns the normalized name, without quotes, such as `NAME` or `mixedCase`.

A name that does not match a column fails. A write fails with `Tuple doesn't match schema: ... extraColumns=<name>`. A read fails with `Can not find column with the name '<name>' in the tuple` in C++ and with `KeyNotFoundException` in .NET. The names that stop matching:

- *C++.* A quoted lower-case name for an upper-case column, such as `"name"` for the column `NAME`, and an unquoted name for a case-sensitive column, such as `mixedCase` for the column `"mixedCase"`.
- *.NET.* An unquoted name for a case-sensitive column, such as `mixedCase` for the column `"mixedCase"`. Use `"mixedCase"` instead.

Check the names in your code. Use unquoted names for columns that you created without quotes, and quoted names with the exact case for columns that you created with quotes.

## Decimal Columns and AVG in Clients

This section applies if your code creates `DECIMAL` columns without a precision, or reads the result of `AVG` or of a division. For the rules, see [Decimal Division, AVG, and DECIMAL Defaults Changed](sql-changes.md#decimal-division-avg-and-decimal-defaults-changed).

- A column that you create with the Java catalog API from `ColumnType.DECIMAL`, or from a `BigDecimal` field without a precision, is `DECIMAL(18, 0)` in 9.2, where 9.1 gave `DECIMAL(32767, 0)`. A value with 19 or more integer digits no longer fits. The DDL that the migration tools generate for such fields has the same default. Set the precision and scale for these columns.
- The .NET LINQ provider translates `Average()` into `AVG`, so `Average()` over integer and decimal values returns fewer digits after the decimal point.

## Change Data Capture REST API and CLI

This section applies if you script the `cdc` CLI commands or call the CDC REST API (`/management/v1/cdc`). Your sources, sinks, replications, and their stored secrets are kept in an upgrade. For CDC, see [Change Data Capture](../../change-data-capture.md).

### Secrets Are Masked

9.2 shows secrets as `********` in these commands:

- The output of `cdc source list`, `cdc source status`, `cdc sink list`, and `cdc sink status`.
- The matching REST responses.

This covers properties such as `password`, `jdbc.password`, and `s3.secret-access-key`, and the password in a JDBC URL.

How to work with masked secrets:

- *Create.* `cdc source create` and `cdc sink create` reject `********` as a secret with `GG-CDC-3` (HTTP 400). Supply the real secret.
- *Update and keep the secret.* In `cdc source update` or `cdc sink update`, enter the text `********` as the value of the secret parameter, for example `--parameters password=********`. The stored secret stays.
- *Update and change the secret.* Enter the new value.

If a script reads secrets from the output or builds sources and sinks from it, supply the secrets from your own secret store.

### A Failed Replication Start Returns an Error

If the replication ends in `FAILED` after a start, 9.2 reports the failure:

| Interface | Result |
| --- | --- |
| REST | HTTP 500 with the problem code `GG-CDC-5` and the reason |
| `cdc replication start` | Prints the reason and exits with a nonzero code |
| `cdc replication status` | Prints `FAILED` and the reason |

Make your scripts check the result of the start request and handle the error.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
