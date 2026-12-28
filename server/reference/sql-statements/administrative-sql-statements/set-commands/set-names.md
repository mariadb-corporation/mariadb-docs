---
description: >-
  Configure the character set and collation for the current connection. This
  ensures the server correctly interprets data sent by the client application.
---

# SET NAMES

## Syntax

```bnf
SET NAMES {'charset_name' | DEFAULT}
    [COLLATE {'collation_name' | DEFAULT}]
```

## Description

Sets the [character\_set\_client](../../../../server-management/variables-and-modes/server-system-variables.md#character_set_client), [character\_set\_connection](../../../../server-management/variables-and-modes/server-system-variables.md#character_set_connection), [character\_set\_results](../../../../server-management/variables-and-modes/server-system-variables.md#character_set_results) and, implicitly, the [collation\_connection](../../../../server-management/variables-and-modes/server-system-variables.md#collation_connection) session system variables to the specified character set and collation.

This determines which [character set](../../../data-types/string-data-types/character-sets/) the client will use to send statements to the server, and the server will use for sending results back to the client.

`ucs2`, `utf16`, `utf16le` and `utf32` are not valid character sets for `SET NAMES`, as they cannot be used as client character sets.

`SET NAMES DEFAULT` uses the global value of [character\_set\_client](../../../../server-management/variables-and-modes/server-system-variables.md#character_set_client) as the character set.

The collation clause is optional. If it is not specified (or if `COLLATE DEFAULT` is specified), the [default collation for the character set](../../../data-types/string-data-types/character-sets/supported-character-sets-and-collations.md) will be used.

Quotes are optional for the character set or collation clauses.

## Examples

{% tabs %}
{% tab title="Current" %}
{% hint style="info" %}
From MariaDB 11.8:
{% endhint %}

`utf8mb4` is the default for the affected variables:

```sql
SET NAMES DEFAULT;                

SELECT VARIABLE_NAME, SESSION_VALUE 
    FROM INFORMATION_SCHEMA.SYSTEM_VARIABLES WHERE 
    VARIABLE_NAME LIKE 'character_set_con%' OR 
    VARIABLE_NAME LIKE 'character_set_cl%' OR 
    VARIABLE_NAME LIKE 'character_set_re%' OR 
    VARIABLE_NAME LIKE 'collation_c%';
+--------------------------+-----------------------+
| VARIABLE_NAME            | SESSION_VALUE         |
+--------------------------+-----------------------+
| CHARACTER_SET_RESULTS    | utf8mb4               |
| CHARACTER_SET_CONNECTION | utf8mb4               |
| CHARACTER_SET_CLIENT     | utf8mb4               |
| COLLATION_CONNECTION     | utf8mb4_uca1400_ai_ci |
+--------------------------+-----------------------+
```
{% endtab %}

{% tab title="< 11.8" %}
{% hint style="info" %}
Before MariaDB 11.8:
{% endhint %}

The `utf8` [character set](../../../data-types/string-data-types/character-sets/) (and related collations) is an alias for `utf8mb3`, rather than the other way around. MariaDB 11.2 added the [character\_set\_collations](../../../../server-management/variables-and-modes/server-system-variables.md#character_set_collations) variable, so the `SELECT` query is more specific in this example:

```sql
SELECT VARIABLE_NAME, SESSION_VALUE 
    FROM INFORMATION_SCHEMA.SYSTEM_VARIABLES WHERE 
    VARIABLE_NAME LIKE 'character_set_con%' OR 
    VARIABLE_NAME LIKE 'character_set_cl%' OR 
    VARIABLE_NAME LIKE 'character_set_re%' OR 
    VARIABLE_NAME LIKE 'collation_c%';
+--------------------------+--------------------+
| VARIABLE_NAME            | SESSION_VALUE      |
+--------------------------+--------------------+
| CHARACTER_SET_RESULTS    | utf8mb3            |
| CHARACTER_SET_CONNECTION | utf8mb3            |
| CHARACTER_SET_CLIENT     | utf8mb3            |
| COLLATION_CONNECTION     | utf8mb3_general_ci |
+--------------------------+--------------------+

SET NAMES utf8mb4;

SELECT VARIABLE_NAME, SESSION_VALUE 
    FROM INFORMATION_SCHEMA.SYSTEM_VARIABLES WHERE 
    VARIABLE_NAME LIKE 'character_set_con%' OR 
    VARIABLE_NAME LIKE 'character_set_cl%' OR 
    VARIABLE_NAME LIKE 'character_set_re%' OR 
    VARIABLE_NAME LIKE 'collation_c%';
+--------------------------+--------------------+
| VARIABLE_NAME            | SESSION_VALUE      |
+--------------------------+--------------------+
| CHARACTER_SET_RESULTS    | utf8mb4            |
| CHARACTER_SET_CONNECTION | utf8mb4            |
| CHARACTER_SET_CLIENT     | utf8mb4            |
| COLLATION_CONNECTION     | utf8mb4_general_ci |
+--------------------------+--------------------+
```
{% endtab %}
{% endtabs %}

## See Also

* [SET CHARACTER SET](set-character-set.md)
* [Setting Character Sets and Collations](../../../data-types/string-data-types/character-sets/setting-character-sets-and-collations.md)
* [Character Sets and Collations](../../../data-types/string-data-types/character-sets/)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
