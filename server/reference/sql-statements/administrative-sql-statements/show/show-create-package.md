---
description: >-
  View the CREATE PACKAGE statement. This statement returns the interface
  definition of a stored package in MariaDB.
---

# SHOW CREATE PACKAGE

## Syntax

```bnf
SHOW CREATE PACKAGE  [ db_name . ] package_name
```

## Description

{% tabs %}
{% tab title="Current" %}
{% hint style="info" %}
From MariaDB 11.4:
{% endhint %}

The `SHOW CREATE PACKAGE` statement shows the `CREATE PACKAGE` statement that creates the given package specification.
{% endtab %}

{% tab title="< 11.4" %}
{% hint style="info" %}
Before MariaDB 11.4:
{% endhint %}

The `SHOW CREATE PACKAGE` statement shows the `CREATE PACKAGE` statement that creates the given package specification. `CREATE PACKAGE` can be used when [Oracle SQL\_MODE](../../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md) is set.
{% endtab %}
{% endtabs %}

`SHOW CREATE PACKAGE` quotes identifiers according to the value of the [sql\_quote\_show\_create](../../../../server-management/variables-and-modes/server-system-variables.md#sql_quote_show_create) system variable.

## Examples

### Default mode

```sql
SHOW CREATE PACKAGE employee_tools\G
*************************** 1. row ***************************
             Package: employee_tools
            sql_mode: STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION
      Create Package: CREATE DEFINER=`root`@`localhost` PACKAGE `employee_tools` FUNCTION getSalary(eid INT) RETURNS DECIMAL(10,2);
  PROCEDURE raiseSalary(eid INT, amount DECIMAL(10,2));
  PROCEDURE raiseSalaryStd(eid INT);
  PROCEDURE hire(ename TEXT, esalary DECIMAL(10,2));
END
character_set_client: utf8mb4
collation_connection: utf8mb4_uca1400_ai_ci
  Database Collation: utf8mb4_uca1400_ai_ci
```

### Oracle mode

```sql
SHOW CREATE PACKAGE employee_tools\G
*************************** 1. row ***************************
             Package: employee_tools
            sql_mode: PIPES_AS_CONCAT,ANSI_QUOTES,IGNORE_SPACE,ORACLE,NO_KEY_OPTIONS,NO_TABLE_OPTIONS,NO_FIELD_OPTIONS,NO_AUTO_CREATE_USER
      Create Package: CREATE DEFINER="root"@"localhost" PACKAGE "employee_tools" AS
  FUNCTION getSalary(eid INT) RETURN DECIMAL(10,2);
  PROCEDURE raiseSalary(eid INT, amount DECIMAL(10,2));
  PROCEDURE raiseSalaryStd(eid INT);
  PROCEDURE hire(ename TEXT, esalary DECIMAL(10,2));
END
character_set_client: utf8
collation_connection: utf8_general_ci
  Database Collation: latin1_swedish_ci
```

## See Also

* [CREATE PACKAGE](../../data-definition/create/create-package.md)
* [DROP PACKAGE](../../data-definition/drop/drop-package.md)
* [CREATE PACKAGE BODY](../../data-definition/create/create-package-body.md)
* [SHOW CREATE PACKAGE BODY](show-create-package-body.md)
* [DROP PACKAGE BODY](../../data-definition/drop/drop-package-body.md)
* [Oracle SQL\_MODE](../../../../server-management/variables-and-modes/sql_mode.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
