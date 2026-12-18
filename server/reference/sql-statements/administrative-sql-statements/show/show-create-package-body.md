---
description: >-
  Display the CREATE statement for a package body. This Oracle-compatible
  statement shows the implementation code of a stored package.
---

# SHOW CREATE PACKAGE BODY

## Syntax

```bnf
SHOW CREATE PACKAGE BODY  [ db_name . ] package_name
```

## Description

{% tabs %}
{% tab title="Current" %}
{% hint style="info" %}
From MariaDB 11.4:
{% endhint %}

The `SHOW CREATE PACKAGE BODY` statement shows the `CREATE PACKAGE BODY` statement that creates the given package body (that is, the implementation of the package).
{% endtab %}

{% tab title="< 11.4" %}
{% hint style="info" %}
Before MariaDB 11.4:
{% endhint %}

The `SHOW CREATE PACKAGE BODY` statement shows the `CREATE PACKAGE BODY` statement that creates the given package body (that is, the implementation of the package). `CREATE PACKAGE BODY` can be used when [Oracle SQL\_MODE](../../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md) is set.
{% endtab %}
{% endtabs %}

`SHOW CREATE PACKAGE BODY` quotes identifiers according to the value of the [sql\_quote\_show\_create](../../../../server-management/variables-and-modes/server-system-variables.md#sql_quote_show_create) system variable.

## Examples

### Default mode

```sql
SHOW CREATE PACKAGE BODY employee_tools\G
*************************** 1. row ***************************
        Package body: employee_tools
            sql_mode: STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION
 Create Package Body: CREATE DEFINER=`root`@`localhost` PACKAGE BODY `employee_tools` DECLARE stdRaiseAmount DECIMAL(10,2) DEFAULT 500;

  
  PROCEDURE log(eid INT, ecmnt TEXT)
    INSERT INTO employee_log (id, cmnt) VALUES (eid, ecmnt);

  
  PROCEDURE hire(ename TEXT, esalary DECIMAL(10,2))
  BEGIN
    DECLARE eid INT;
    INSERT INTO employee (name, salary) VALUES (ename, esalary);
    SET eid= last_insert_id();
    CALL log(eid, CONCAT('hire ', ename));
  END;

  FUNCTION getSalary(eid INT) RETURNS DECIMAL(10,2)
  BEGIN
    DECLARE nSalary DECIMAL(10,2);
    SELECT salary INTO nSalary FROM employee WHERE id=eid;
    CALL log(eid, CONCAT('getSalary id=', eid, ' salary=', nSalary));
    RETURN nSalary;
  END;

  PROCEDURE raiseSalary(eid INT, amount DECIMAL(10,2))
  BEGIN
    UPDATE employee SET salary=salary+amount WHERE id=eid;
    CALL log(eid, CONCAT('raiseSalary id=', eid, ' amount=', amount));
  END;

  PROCEDURE raiseSalaryStd(eid INT)
  BEGIN
    CALL raiseSalary(eid, stdRaiseAmount);
    CALL log(eid, CONCAT('raiseSalaryStd id=', eid));
  END;

  
  
  CALL log(0, CONCAT('Session ', connection_id(), ' ', current_user(), ' started'));
END
character_set_client: utf8mb4
collation_connection: utf8mb4_uca1400_ai_ci
  Database Collation: utf8mb4_uca1400_ai_ci
```

### Oracle mode

```sql
SHOW CREATE PACKAGE BODY employee_tools\G
*************************** 1. row ***************************
        Package body: employee_tools
            sql_mode: PIPES_AS_CONCAT,ANSI_QUOTES,IGNORE_SPACE,ORACLE,NO_KEY_OPTIONS,NO_TABLE_OPTIONS,NO_FIELD_OPTIONS,NO_AUTO_CREATE_USER
 Create Package Body: CREATE DEFINER="root"@"localhost" PACKAGE BODY "employee_tools" AS
  
  stdRaiseAmount DECIMAL(10,2):=500;
  
  PROCEDURE log (eid INT, ecmnt TEXT) AS
  BEGIN
    INSERT INTO employee_log (id, cmnt) VALUES (eid, ecmnt);
  END;
  
  PROCEDURE hire(ename TEXT, esalary DECIMAL(10,2)) AS
    eid INT;
  BEGIN
    INSERT INTO employee (name, salary) VALUES (ename, esalary);
    eid:= last_insert_id();
    log(eid, 'hire ' || ename);
  END;

  FUNCTION getSalary(eid INT) RETURN DECIMAL(10,2) AS
    nSalary DECIMAL(10,2);
  BEGIN
    SELECT salary INTO nSalary FROM employee WHERE id=eid;
    log(eid, 'getSalary id=' || eid || ' salary=' || nSalary);
    RETURN nSalary;
  END;

  PROCEDURE raiseSalary(eid INT, amount DECIMAL(10,2)) AS
  BEGIN
    UPDATE employee SET salary=salary+amount WHERE id=eid;
    log(eid, 'raiseSalary id=' || eid || ' amount=' || amount);
  END;

  PROCEDURE raiseSalaryStd(eid INT) AS
  BEGIN
    raiseSalary(eid, stdRaiseAmount);
    log(eid, 'raiseSalaryStd id=' || eid);
  END;

BEGIN  
  log(0, 'Session ' || connection_id() || ' ' || current_user || ' started');
END
character_set_client: utf8
collation_connection: utf8_general_ci
  Database Collation: latin1_swedish_ci
```

## See Also

* [CREATE PACKAGE](../../data-definition/create/create-package.md)
* [SHOW CREATE PACKAGE](show-create-package.md)
* [DROP PACKAGE](../../data-definition/drop/drop-package.md)
* [CREATE PACKAGE BODY](../../data-definition/create/create-package-body.md)
* [DROP PACKAGE BODY](../../data-definition/drop/drop-package-body.md)
* [Oracle SQL\_MODE](../../../../server-management/variables-and-modes/sql_mode.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
