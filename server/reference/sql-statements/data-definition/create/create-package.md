---
description: >-
  Define the interface for a stored package. This Oracle-compatible statement
  declares the public variables and subroutines of a package.
---

# CREATE PACKAGE

{% tabs %}
{% tab title="Current" %}
{% hint style="info" %}
From MariaDB 11.4:
{% endhint %}

The `CREATE PACKAGE` statement can be used in any mode.
{% endtab %}

{% tab title="< 11.4" %}
{% hint style="info" %}
Before MariaDB 11.4:
{% endhint %}

The `CREATE PACKAGE` statement can be used when [Oracle SQL\_MODE](../../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md) is set.
{% endtab %}
{% endtabs %}

In default mode, SQL/PSM is used. In [Oracle SQL mode](../../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md), the PL/SQL dialect is used.

## Syntax (default mode)

```sql
CREATE
    [ OR REPLACE]
    [DEFINER = { user | CURRENT_USER | role | CURRENT_ROLE }]
    PACKAGE [ IF NOT EXISTS ]
    [ db_name . ] package_name
    [ package_characteristic ... ]
    [ package_specification_element ... ]
END


package_characteristic:
    COMMENT 'string'
  | SQL SECURITY { DEFINER | INVOKER }


package_specification_element:
    FUNCTION package_specification_function ;
  | PROCEDURE package_specification_procedure ;


package_specification_function:
    func_name ( [ func_param [, func_param]... ] )
    RETURNS type
    [ package_routine_characteristic... ]

package_specification_procedure:
    proc_name ( [ proc_param [, proc_param]... ] )
    [ package_routine_characteristic... ]

func_param:
    [ IN | OUT | INOUT ] param_name type [ DEFAULT expr ]  -- DEFAULT from MariaDB 11.8

proc_param:
    [ IN | OUT | INOUT ] param_name type [ DEFAULT expr ]  -- DEFAULT from MariaDB 11.8

type:
    Any valid MariaDB explicit or anchored data type


package_routine_characteristic:
      COMMENT  'string'
    | LANGUAGE SQL
    | [ NOT ] DETERMINISTIC
    | { CONTAINS SQL | NO SQL | READS SQL DATA | MODIFIES SQL DATA }
    | SQL SECURITY { DEFINER | INVOKER }
```

## Syntax (Oracle mode)

```sql
CREATE
    [ OR REPLACE]
    [DEFINER = { user | CURRENT_USER | role | CURRENT_ROLE }]
    PACKAGE [ IF NOT EXISTS ]
    [ db_name . ] package_name
    [ package_characteristic ... ]
{ AS | IS }
    [ package_specification_element ... ]
END [ package_name ]


package_characteristic:
    COMMENT 'string'
  | SQL SECURITY { DEFINER | INVOKER }


package_specification_element:
    FUNCTION package_specification_function ;
  | PROCEDURE package_specification_procedure ;
  | type_declaration ;


package_specification_function:
    func_name [ ( func_param [, func_param]... ) ]
    RETURN type
    [ package_routine_characteristic... ]

package_specification_procedure:
    proc_name [ ( proc_param [, proc_param]... ) ]
    [ package_routine_characteristic... ]

func_param:
    param_name [ IN | OUT | INOUT | IN OUT ] type [ DEFAULT expr ]  -- DEFAULT from MariaDB 11.8

proc_param:
    param_name [ IN | OUT | INOUT | IN OUT ] type [ DEFAULT expr ]  -- DEFAULT from MariaDB 11.8

type:
    Any valid MariaDB explicit or anchored data type


package_routine_characteristic:
      COMMENT  'string'
    | LANGUAGE SQL
    | [ NOT ] DETERMINISTIC
    | { CONTAINS SQL | NO SQL | READS SQL DATA | MODIFIES SQL DATA }
    | SQL SECURITY { DEFINER | INVOKER }
```

## Description

`CREATE PACKAGE` creates the specification for a stored package (a collection of logically related stored objects). A stored package specification declares public routines (procedures and functions) of the package, but does not implement these routines.

A package whose specification was created by the `CREATE PACKAGE` statement, should later be implemented using the [CREATE PACKAGE BODY](create-package-body.md) statement.

`OR REPLACE` and `IF NOT EXISTS` cannot be used together.

If the `OR REPLACE` clause is used and the package exists, its specification is replaced and the existing package body is dropped, so you must create the body again with `CREATE PACKAGE BODY`. Existing privileges on the package and on its body are kept, unlike with [DROP PACKAGE](../drop/drop-package.md) followed by `CREATE PACKAGE`. See [Stored Routine Privileges](../../../../server-usage/stored-routines/stored-functions/stored-routine-privileges.md#dropping-stored-routines).

## Function parameter quantifiers IN | OUT | INOUT | IN OUT

**MariaDB starting with** [**10.8.0**](https://app.gitbook.com/s/aEnK0ZXmUbJzqQrTjFyb/community-server/old-releases/10.8/10.8.0)

{% tabs %}
{% tab title="Current" %}
{% hint style="info" %}
From MariaDB 10.8:
{% endhint %}

The function parameter quantifiers for `IN`, `OUT`, `INOUT`, and `IN OUT` are supported in both functions and procedures.
{% endtab %}

{% tab title="< 10.8" %}
{% hint style="info" %}
Before MariaDB 10.8:
{% endhint %}

The function parameter quantifiers for `IN`, `OUT`, `INOUT`, and `IN OUT` are supported only in procedures.
{% endtab %}
{% endtabs %}

{% hint style="info" %}
`IN OUT` (two words) is available only in [Oracle SQL mode](../../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md). In default mode, use `INOUT`.
{% endhint %}

`OUT`, `INOUT` and its equivalent `IN OUT`, are only valid if called from `SET` and not `SELECT`. These quantifiers are especially useful for creating functions and procedures with more than one return value. This allows functions and procedures to be more complex and nested.

## Package-Wide Type Declarations

{% hint style="info" %}
This feature is available from MariaDB 13.1, in `sql_mode=ORACLE` only.
{% endhint %}

A package specification can declare data types with `TYPE`, alongside its public routines. Such a type is public: routines outside the package can declare variables of it, using the qualified name `package_name.type_name` or `schema_name.package_name.type_name`.

```sql
SET sql_mode=ORACLE;
DELIMITER $$
CREATE OR REPLACE PACKAGE pkg AS
  TYPE varchar_array IS TABLE OF VARCHAR(2000) INDEX BY INTEGER;
END;
$$
DELIMITER ;
```

Using the type requires the `EXECUTE` privilege on the `PACKAGE`. No privileges on the `PACKAGE BODY` are required. For the contexts where a package type is accepted, name resolution, and the restrictions that apply, see [DECLARE TYPE](../../programmatic-compound-statements/declare-type.md).

## Examples

### Default mode

```sql
DELIMITER $$
CREATE OR REPLACE PACKAGE employee_tools
  FUNCTION getSalary(eid INT) RETURNS DECIMAL(10,2);
  PROCEDURE raiseSalary(eid INT, amount DECIMAL(10,2));
  PROCEDURE raiseSalaryStd(eid INT);
  PROCEDURE hire(ename TEXT, esalary DECIMAL(10,2));
END
$$
DELIMITER ;
```

### Oracle mode

```sql
SET sql_mode=ORACLE;
DELIMITER $$
CREATE OR REPLACE PACKAGE employee_tools AS
  FUNCTION getSalary(eid INT) RETURN DECIMAL(10,2);
  PROCEDURE raiseSalary(eid INT, amount DECIMAL(10,2));
  PROCEDURE raiseSalaryStd(eid INT);
  PROCEDURE hire(ename TEXT, esalary DECIMAL(10,2));
END;
$$
DELIMITER ;
```

## See Also

* [CREATE PACKAGE BODY](create-package-body.md)
* [DECLARE TYPE](../../programmatic-compound-statements/declare-type.md)
* [SHOW CREATE PACKAGE](../../administrative-sql-statements/show/show-create-package.md)
* [DROP PACKAGE](../drop/drop-package.md)
* [Oracle SQL\_MODE](../../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
