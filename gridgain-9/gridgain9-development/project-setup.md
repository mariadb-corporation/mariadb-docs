---
description: >-
  Set up a Java project for GridGain 9 — add the GridGain repository and the
  client dependency, and learn which GridGain modules to add for each feature.
---

# Project Setup and Required Modules

This page describes how to set up a Java project for GridGain 9, and which GridGain modules you should add as dependencies.

## Prerequisites

{% include "../.gitbook/includes/prereqs-java.md" %}

## Adding the GridGain Repository

GridGain modules are published to the GridGain repository, not to Maven Central. Add the repository to your build before declaring any GridGain dependency.

{% tabs %}
{% tab title="Maven" %}
```xml
<repositories>
    <repository>
        <id>GridGain External Repository</id>
        <url>https://www.gridgainsystems.com/nexus/content/repositories/external</url>
    </repository>
</repositories>
```
{% endtab %}

{% tab title="Gradle" %}
```groovy
repositories {
    maven {
        url = "https://www.gridgainsystems.com/nexus/content/repositories/external"
    }
}
```
{% endtab %}
{% endtabs %}

## Adding the Client Dependency

The thin client provides the Table, Key-Value, SQL, Compute, Transactions, Catalog, and Data Streamer APIs used throughout the examples — the `org.apache.ignite.*` packages you see in the code samples. Add it as the single dependency for client applications:

{% tabs %}
{% tab title="Maven" %}
```xml
<dependency>
    <groupId>org.gridgain</groupId>
    <artifactId>ignite-client</artifactId>
    <version>9.1.28</version>
</dependency>
```
{% endtab %}

{% tab title="Gradle" %}
```groovy
implementation 'org.gridgain:ignite-client:9.1.28'
```
{% endtab %}
{% endtabs %}

All GridGain modules share the `org.gridgain` group ID and the same version number. Always declare the version that matches your cluster.

## Managing Versions With the GridGain BOM

Starting with GridGain 9.1.30, each release publishes a bill of materials (BOM), `org.gridgain:gridgain9-bom`. The BOM sets every GridGain 9 module to the version of that release. Import the BOM once, then declare GridGain dependencies without a version. All GridGain modules in your build, including the ones added as transitive dependencies, stay on the same version.

The BOM does not set versions of third-party libraries, so it does not interfere with your own dependency management. It does not cover the examples, the annotation processors, or the Migration Tools modules. Declare Migration Tools dependencies with an explicit version.

{% tabs %}
{% tab title="Maven" %}
```xml
<dependencyManagement>
    <dependencies>
        <dependency>
            <groupId>org.gridgain</groupId>
            <artifactId>gridgain9-bom</artifactId>
            <version>9.1.30</version>
            <type>pom</type>
            <scope>import</scope>
        </dependency>
    </dependencies>
</dependencyManagement>

<dependencies>
    <dependency>
        <groupId>org.gridgain</groupId>
        <artifactId>ignite-client</artifactId>
    </dependency>
</dependencies>
```
{% endtab %}

{% tab title="Gradle" %}
```groovy
dependencies {
    implementation platform('org.gridgain:gridgain9-bom:9.1.30')
    implementation 'org.gridgain:ignite-client'
}
```
{% endtab %}

{% tab title="Gradle (Kotlin)" %}
```kotlin
dependencies {
    implementation(platform("org.gridgain:gridgain9-bom:9.1.30"))
    implementation("org.gridgain:ignite-client")
}
```
{% endtab %}
{% endtabs %}

{% hint style="warning" %}
Do not import the BOM into a build that also depends on GridGain 8 artifacts. Some of them, such as `ignite-core`, share the group ID and artifact ID with GridGain 9 modules, and the BOM would set them to the GridGain 9 version.
{% endhint %}

## Required Modules

The following table lists the GridGain modules an application developer adds as dependencies. Add `ignite-client` for any thin-client application; add the other modules only when you use the corresponding feature or integration.

| Artifact ID | Add it when you use | Reference |
| --- | --- | --- |
| `ignite-client` | Table API, Key-Value API, SQL API, Compute, Transactions, Catalog, Data Streamer, Continuous Queries — any thin-client application. | [Java Client](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/CjGYMsT2MVP4nd3IyW2L/gridgain-9/clients/java) |
| `ignite-jdbc` | The JDBC driver to connect over SQL. | [JDBC Driver](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/CjGYMsT2MVP4nd3IyW2L/gridgain-9/clients/jdbc-driver) |
| `gridgain-jdbc-cache-store` | An external JDBC cache store. | [Cache](caches-and-memory/caches.md) |
| `gridgain-map-structure` | Distributed map data structures (the `org.gridgain.structure` API), in addition to `ignite-client`. | [Distributed Map](data-structures/distributed-maps.md) |
| `gridgain-hibernate` | Hibernate ORM integration. | [Hibernate](../integrations/hibernate.md) |
| `spring-data-ignite` | Spring Data integration. | [Spring Data](../integrations/spring-data.md) |
| `spring-boot-starter-ignite-client` | Spring Boot autoconfiguration for the client. | [Spring Boot](../integrations/spring-boot.md) |

{% hint style="info" %}
The `gridgain-hibernate`, `spring-data-ignite`, and `spring-boot-starter-ignite-client` modules require JDK 17 or later.
{% endhint %}

## Next Steps

- [Use Java API](../gridgain9-get-started/java-api.md) — an end-to-end example using the modules above.
- [Java Client](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/CjGYMsT2MVP4nd3IyW2L/gridgain-9/clients/java) — full client configuration reference.
- [Table API](accessing-data/table-api.md) — work with data once the client is connected.

## See Also

- [How to Configure Logging for the Java Thin Client](../gridgain9-get-started/how-to-guides/configuring-java-client-logging.md)
- [Connect With the Java Thin Client](../gridgain9-get-started/learning-paths/distributed-sql-foundations/connect-java-thin-client.md)

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
