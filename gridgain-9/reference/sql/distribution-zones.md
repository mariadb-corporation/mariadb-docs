---
description: >-
  Distribution zones in GridGain 9 and the SQL commands that manage them: CREATE
  ZONE, ALTER ZONE, and DROP ZONE, with keywords, parameters, and examples.
---

# Distribution Zones

This section describes GridGain 9 distribution zones. In GridGain 9, you can fine-tune distribution of your partitions on nodes for better performance and stability.

{% hint style="info" %}
In GridGain 9.1 the following differs from 9.2:

* `CREATE ZONE`, `ALTER ZONE`, and `DROP ZONE` accept a schema-qualified zone name, such as `PUBLIC.myZone`. Zones are not schema-scoped, so the qualifier is ignored and only the last part is used as the zone name. For example, `a.b.c` creates a zone named `c`. In 9.2, a schema-qualified name is rejected with a parse error.
* The legacy `CREATE ZONE name WITH option=value, ...` syntax is still accepted. In 9.2 it is removed: use `CREATE ZONE name (option value, ...) STORAGE PROFILES ['profile']`.

To write statements that work in both versions, always use a simple zone name (`myZone` is case-insensitive, `"myZone"` is case-sensitive) and the `(option value, ...)` syntax. In 9.1, the new name in `ALTER ZONE ... RENAME TO` must already be a simple name.
{% endhint %}

## CREATE ZONE

Creates a new distribution zone.

{% hint style="info" %}
This can also be done via the [Java API](../../gridgain9-development/tables-from-java-classes.md).
{% endhint %}

```bnf
CREATE ZONE [ IF NOT EXISTS ] zone_name
  [ ( zone_parameter [, zone_parameter]... ) ]
  STORAGE PROFILES [storage_profile [, storage_profile]...] ;
```

<!-- Diagram(
Terminal("CREATE ZONE"),
Optional(Terminal("IF NOT EXISTS")),
NonTerminal("zone_name"),
Optional(
Sequence(
Terminal("("),
OneOrMore(
NonTerminal("zone_parameter", { href: "./grammar-reference/#zone_parameter" }),
Terminal(",")
),
Terminal(")")
)
),
End({ type: "complex" })
)

Diagram(
Start({ type: "complex" }),
Terminal("STORAGE PROFILES"),
Terminal("["),
OneOrMore(
NonTerminal("storage_profile", { href: "./grammar-reference/#storage_profile" }),
Terminal(",")
),
Terminal("]"),
Terminal(";")
) -->

**Keywords and parameters**

* `IF NOT EXISTS` - create a zone only if a different zone with the same name does not exist.
* `zone_name` - the name of the distribution zone. An unquoted name is case-insensitive and is stored in upper case, and a name in double quotes is case-sensitive. See [zone_parameter](grammar-reference.md#zone_parameter) for details. Zones are not schema-scoped, so the name must be a simple identifier: a schema-qualified name such as `a.b.c` is rejected with a parse error. In GridGain 9.1, a schema-qualified name is accepted and only its last part is used. The zone must exist before you create a table in it.
* `STORAGE PROFILES` - Required. Comma-separated list of the profiles of the storage engines to use.
* `PARTITIONS` - the number of partitions the data is divided into. Partitions are then split between nodes for storage. For tables that use the `MODULO` partition function, choose a number that fits the colocation key values. See [Placement of Dense Key Values](../../architecture/storage/data-partitioning.md#placement-of-dense-key-values).
* `REPLICAS` - the number of copies of each partition. Specify `ALL` to keep a replica of every partition on each data node of the zone.
* `NODES FILTER` - specifies the nodes that can be used to store data in the distribution zone based on node attributes. You can configure node attributes by using the CLI. Filter uses JSONPath rules. Missing attributes are treated as `null`: for example, `$[?(@.storage != 'SSD']` will also include nodes without the `storage` attribute specified.
It's also possible to combine multiple attribute-related expressions in one filter using:

  - `OR (||)`, for example `$[?(@.region == "US" || @.region == "EU")]` or `$[?(@.region == "US" || @.storage == "SSD")]`
  - `AND (&&)`, for example `$[?(@.region == "US" && @.storage == "SSD")]`
  - `NOT (!)`, for example `$[?(@.region != "US"]`

  Please see JSONPath [documentation](https://docs.oracle.com/cd/E60058_01/PDF/8.0.8.x/8.0.8.0.0/PMF_HTML/JsonPath_Expressions.htm) for more details.

* `REPLICA FILTER ATTRIBUTE` - the name of the node attribute that defines [fault domains](../../architecture/storage/distribution-zones.md#fault-domains). Nodes with the same value of the attribute form a fault domain, and the replicas of each partition are spread across the fault domains. Nodes that do not have the attribute are not used to store data in the distribution zone. At least one node in the cluster must have the attribute, match the node filter, and have all storage profiles of the distribution zone. Only one attribute can be specified. By default, fault domains are not used. Available starting with GridGain 9.2.
* `AUTO SCALE UP` - Configures automatic scaling up of the distribution zone. Possible values:
  - `OFF` - disables the automatic distribution zone adjustment.
  - `integer` - the delay in seconds between the new node joining and the start of distribution zone adjustment. Possible values are between 0 and 2147483647. Default value: 0 (the zone is adjusted immediately).
* `AUTO SCALE DOWN` - Configures automatic scaling down of the distribution zone. Possible values:
  - `OFF` - disables the automatic distribution zone adjustment. Default value.
  - `integer` - the delay in seconds between a node leaving the cluster and the start of distribution zone adjustment. Possible values are between 0 and 2147483647.
* `CONSISTENCY MODE` - how the zone handles partition majority losses. If set to `STRONG_CONSISTENCY`, the data will become unavailable until majority is restored (typically, this means nodes leaving and returning to the cluster). `HIGH_AVAILABILITY` means that the data will be written and read from remaining nodes, accepting possible data loss. Default value: `STRONG_CONSISTENCY`.
* `QUORUM SIZE` - the size of the majority of nodes in the consensus of a replication group. Quorum size is determined by the replica count.

  *Minimal* value: `1` if there is only one replica and `2` if there is more than one.
  *Maximum* value: half the total number of replicas rounded up, but not less than the minimal value.

  *Default values*: `3` if there are 5 and more replicas. Otherwise, the smallest of 2 and the total replica count.

**Examples**

- Creates an `exampleZone` distribution zone that is specified as a *case-insensitive* identifier:

  ```sql
  CREATE ZONE IF NOT EXISTS exampleZone STORAGE PROFILES['default'];
  ```

- Creates a `"myExampleZone"` distribution zone that is specified as a *case-sensitive* string:

  ```sql
  CREATE ZONE IF NOT EXISTS "myExampleZone" STORAGE PROFILES['default'];
  ```

- Creates an `exampleZone` distribution zone that will adjust 300 seconds after cluster topology changes before adding nodes:

  ```sql
  CREATE ZONE IF NOT EXISTS exampleZone (AUTO SCALE UP 300) STORAGE PROFILES['default'];
  ```

- Creates an `exampleZone` distribution zone that will wait 600 seconds before scaling down any idle nodes once the cluster topology changes:

  ```sql
  CREATE ZONE IF NOT EXISTS exampleZone (AUTO SCALE DOWN 600) STORAGE PROFILES['default'];
  ```

- Creates an `exampleZone` distribution zone where data will only be stored on nodes that have SSD attribute:

  ```sql
  CREATE ZONE IF NOT EXISTS exampleZone (NODES FILTER '$[?(@.storage == "SSD")]') STORAGE PROFILES['default'];
  ```

  {% hint style="info" %}
  The example above assumes that there are nodes that have the attribute set in [node filtering](../../architecture/storage/distribution-zones.md#node-filtering) example.
  {% endhint %}

- Creates an `exampleZone` distribution zone that spreads 3 replicas of each partition across the fault domains defined by the `rack` node attribute:

  ```sql
  CREATE ZONE IF NOT EXISTS exampleZone (REPLICAS 3, REPLICA FILTER ATTRIBUTE 'rack') STORAGE PROFILES['default'];
  ```

  {% hint style="info" %}
  The example above assumes that there are nodes that have the attribute set in [fault domains](../../architecture/storage/distribution-zones.md#fault-domains) example.
  {% endhint %}

- Creates an `exampleZone` distribution zone with consistency mode set to `HIGH_AVAILABILITY`:

  ```sql
  CREATE ZONE IF NOT EXISTS exampleZone (REPLICAS 5, CONSISTENCY MODE 'HIGH_AVAILABILITY') STORAGE PROFILES['default'];
  ```

## ALTER ZONE

Modifies a distribution zone.

### ALTER ZONE RENAME TO new_zone_name

```bnf
ALTER ZONE [ IF EXISTS ] zone_name RENAME TO new_zone_name
```

<!-- Diagram(
Terminal('ALTER ZONE'),
Optional(Terminal('IF EXISTS')),
NonTerminal('zone_name'),
Terminal('RENAME TO'),
NonTerminal('new_zone_name'),
) -->

**Keywords and parameters**

* `IF EXISTS` - do not throw an error if a zone with the specified name does not exist.
* `zone_name` - the current name of the distribution zone. Must be a simple identifier. In GridGain 9.1, a schema-qualified name is accepted and only its last part is used.
* `RENAME TO` - renames the selected zone to the new name.
* `new_zone_name` - the new name of the distribution zone (assigned by `RENAME`). Must be a simple identifier.

**Examples**

Renames the `exampleZone` to `renamedZone`:

```sql
ALTER ZONE IF EXISTS exampleZone RENAME TO renamedZone;
```

### ALTER ZONE SET

```bnf
ALTER ZONE [ IF EXISTS ] zone_name
  SET { ( zone_parameter [, zone_parameter]... ) | zone_parameter }
```

<!-- Diagram(
Terminal('ALTER ZONE'),
Optional(Terminal('IF EXISTS')),
NonTerminal('zone_name'),
Terminal('SET'),
Choice(0,
Sequence(
Terminal('('),
OneOrMore(
NonTerminal('zone_parameter', {href:'./grammar-reference/#zone_parameter'}),
','),
Terminal(')')
),
NonTerminal('zone_parameter', {href:'./grammar-reference/#zone_parameter'})
)) -->

**Keywords and parameters**

* `IF EXISTS` - do not throw an error if a zone with the specified name does not exist.
* `zone_name` - a name of the distribution zone. Must be a simple identifier. In GridGain 9.1, a schema-qualified name is accepted and only its last part is used.
* `SET` - assigns values to any or all of the following parameters:
  - `PARTITIONS` - the number of partitions.
  - `REPLICAS` - the number of copies of each partition, or `ALL`.
  - `NODES FILTER` - specifies the nodes that can be used to store data in the distribution zone based on node attributes.
  - `REPLICA FILTER ATTRIBUTE` - the name of the node attribute that defines [fault domains](../../architecture/storage/distribution-zones.md#fault-domains). At least one node in the cluster must have the attribute, match the node filter, and have all storage profiles of the distribution zone. Available starting with GridGain 9.2.
  - `AUTO SCALE OFF` - disables the automatic distribution zone adjustment for both `AUTO SCALE UP` and `AUTO SCALE DOWN`.
  - `AUTO SCALE UP` - Configures automatic scaling up of the distribution zone. The default value for a new zone is `0` (the zone is adjusted immediately). Possible values:
    - `OFF` - disables the automatic distribution zone adjustment.
    - `integer` - the delay in seconds between the new node joining and the start of distribution zone adjustment. Possible values are between 0 and 2147483647.
  - `AUTO SCALE DOWN` - Configures automatic scaling down of the distribution zone. The default value for a new zone is `OFF`. Possible values:
    - `OFF` - disables the automatic distribution zone adjustment.
    - `integer` - the delay in seconds between a node leaving the cluster and the start of distribution zone adjustment. Possible values are between 0 and 2147483647.
  - `QUORUM SIZE` - the size of the majority of nodes in the consensus of a replication group. Quorum size is determined by the replica count.

    *Minimal* value: `1` if there is only one replica and `2` if there is more than one.
    *Maximum* value: half the total number of replicas rounded up, but not less than the minimal value.

    *Default values*: `3` if there are 5 and more replicas. Otherwise, the smallest of 2 and the total replica count.

**Examples**

- Sets the number of data replicas to 10:

  ```sql
  ALTER ZONE IF EXISTS exampleZone SET REPLICAS 10;
  ```

- Sets data nodes filter to match the specific region, set the number of data replicas to 5 and quorum size to 3:

  ```sql
  ALTER ZONE IF EXISTS exampleZone SET (REPLICAS 5, QUORUM SIZE 3, NODES FILTER '$[?(@.region == "US")]');
  ```

- Spreads the replicas of each partition across the fault domains defined by the `rack` node attribute:

  ```sql
  ALTER ZONE IF EXISTS exampleZone SET (REPLICA FILTER ATTRIBUTE 'rack');
  ```

### ALTER ZONE SET DEFAULT

Sets the zone as the default zone to use if no other zone is specified.

```bnf
ALTER ZONE [ IF EXISTS ] zone_name SET DEFAULT
```

<!-- Diagram(
Terminal('ALTER ZONE'),
Optional(Terminal('IF EXISTS')),
NonTerminal('zone_name'),
Sequence(
Terminal('SET'),
Terminal('DEFAULT')
)
) -->

**Examples**

- Sets the distribution zone as default zone:

  ```sql
  ALTER ZONE IF EXISTS exampleZone SET DEFAULT;
  ```

### ALTER ZONE DROP REPLICA FILTER ATTRIBUTE

Removes the replica filter attribute from the distribution zone. Available starting with GridGain 9.2.

```bnf
ALTER ZONE [ IF EXISTS ] zone_name
  DROP { REPLICA FILTER ATTRIBUTE | ( REPLICA FILTER ATTRIBUTE ) }
```

<!-- Diagram(
Terminal('ALTER ZONE'),
Optional(Terminal('IF EXISTS')),
NonTerminal('zone_name'),
Terminal('DROP'),
Choice(0,
Terminal('REPLICA FILTER ATTRIBUTE'),
Sequence(
Terminal('('),
Terminal('REPLICA FILTER ATTRIBUTE'),
Terminal(')')
)
)
) -->

**Keywords and parameters**

* `IF EXISTS` - do not throw an error if a zone with the specified name does not exist.
* `zone_name` - a name of the distribution zone. Must be a simple identifier.
* `DROP REPLICA FILTER ATTRIBUTE` - removes the [fault domain](../../architecture/storage/distribution-zones.md#fault-domains) configuration of the distribution zone. The replicas are no longer spread across the fault domains, and the nodes that do not have the attribute can store data of the distribution zone again if they match its node filter and have all its storage profiles.

**Examples**

- Removes the replica filter attribute from the distribution zone:

  ```sql
  ALTER ZONE IF EXISTS exampleZone DROP REPLICA FILTER ATTRIBUTE;
  ```

## DROP ZONE

Drops an existing distribution zone.

{% hint style="info" %}
This can also be done via the [Java API](../../gridgain9-development/tables-from-java-classes.md).
{% endhint %}

```bnf
DROP ZONE IF EXISTS zone_name
```

<!-- Diagram(
Terminal('DROP ZONE'),
Terminal('IF EXISTS'),
NonTerminal('zone_name')
) -->

**Keywords and parameters**

* `IF EXISTS` - do not throw an error if a zone with the specified name does not exist.
* `zone_name` - the name of the distribution zone. Must be a simple identifier. In GridGain 9.1, a schema-qualified name is accepted and only its last part is used.

**Examples**

Drop Person table if the one exists:

```sql
DROP ZONE IF EXISTS exampleZone;
```

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
