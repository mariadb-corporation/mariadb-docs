---
description: >-
  Implement the logic for a stored package. This statement defines the private
  variables and code for the subroutines declared in the package specification.
---

# CREATE PACKAGE BODY

{% tabs %}
{% tab title="Current" %}
{% hint style="info" %}
From MariaDB 11.4:
{% endhint %}

The `CREATE PACKAGE BODY` statement can be used in any mode.
{% endtab %}

{% tab title="< 11.4" %}
{% hint style="info" %}
Before MariaDB 11.4:
{% endhint %}

The `CREATE PACKAGE BODY` statement can be used in [Oracle SQL\_MODE](../../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md).
{% endtab %}
{% endtabs %}

In default mode, SQL/PSM is used. In [Oracle SQL mode](../../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md), the PL/SQL dialect is used.

## Syntax (default mode)

```sql
CREATE [ OR REPLACE ]
    [DEFINER = { user | CURRENT_USER | role | CURRENT_ROLE }]
    PACKAGE BODY
    [ IF NOT EXISTS ]
    [ db_name . ] package_name
    [ package_characteristic... ]
    package_implementation_declare_section
    [ statement ; [ statement ; ]... ]
END


package_characteristic:
    COMMENT 'string'
  | SQL SECURITY { DEFINER | INVOKER }


package_implementation_declare_section:
    package_implementation_item_declaration
      [ package_implementation_item_declaration... ]
      [ package_implementation_routine_definition... ]
  | package_implementation_routine_definition
      [ package_implementation_routine_definition... ]

package_implementation_item_declaration:
    variable_declaration ;

variable_declaration:
    DECLARE variable_name[,...] type [ DEFAULT expr ]

package_implementation_routine_definition:
    FUNCTION func_name ( [ func_param [, func_param]... ] )
      RETURNS type
      [ package_routine_characteristic... ]
      [ statement ] ;
  | PROCEDURE proc_name ( [ proc_param [, proc_param]... ] )
      [ package_routine_characteristic... ]
      [ statement ] ;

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
CREATE [ OR REPLACE ]
    [DEFINER = { user | CURRENT_USER | role | CURRENT_ROLE }]
    PACKAGE BODY
    [ IF NOT EXISTS ]
    [ db_name . ] package_name
    [ package_characteristic... ]
{ AS | IS }
    package_implementation_declare_section
    package_implementation_executable_section
END [ package_name]


package_implementation_declare_section:
    package_implementation_item_declaration
      [ package_implementation_item_declaration... ]
      [ package_implementation_routine_definition... ]
  | package_implementation_routine_definition
      [ package_implementation_routine_definition...]

package_implementation_item_declaration:
    variable_declaration ;

variable_declaration:
    variable_name[,...] type [:= expr ]

package_implementation_routine_definition:
    FUNCTION package_specification_function
       [ package_implementation_function_body ] ;
  | PROCEDURE package_specification_procedure
       [ package_implementation_procedure_body ] ;


package_implementation_function_body:
    { AS | IS } package_routine_body [func_name]

package_implementation_procedure_body:
    { AS | IS } package_routine_body [proc_name]

package_routine_body:
    [ package_routine_declarations ]
    BEGIN
      statements [ EXCEPTION exception_handlers ]
    END


package_routine_declarations:
    package_routine_declaration ';' [package_routine_declaration ';']...


package_routine_declaration:
          variable_declaration
        | condition_name CONDITION FOR condition_value
        | user_exception_name EXCEPTION
        | CURSOR cursor_name
          [ ( cursor_formal_parameters ) ]
          IS select_statement
        ;


package_implementation_executable_section:
          END
        | BEGIN
            statement ; [statement ; ]...
          [EXCEPTION exception_handlers]
          END

exception_handlers:
           exception_handler [exception_handler...]

exception_handler:
          WHEN condition_value [, condition_value]...
            THEN statement ; [statement ;]...

condition_value:
          condition_name
        | user_exception_name
        | SQLWARNING
        | SQLEXCEPTION
        | NOT FOUND
        | OTHERS
        | SQLSTATE [VALUE] sqlstate_value
        | mariadb_error_code
```

## Description

The `CREATE PACKAGE BODY` statement creates the package body for a stored package. The package specification must be previously created using the [CREATE PACKAGE](create-package.md) statement.

`OR REPLACE` and `IF NOT EXISTS` cannot be used together.

In default mode, a package body must contain at least one variable declaration or routine definition. Variable declarations must come before routine definitions. The initialization statements that follow the routine definitions are optional.

A package body provides implementations of the package public routines and can optionally have:

* package-wide private variables
* package private routines
* forward declarations for private routines
* an executable initialization section

If the `OR REPLACE` clause is used and the package body exists, it is replaced. Existing privileges on the package body are kept, unlike with [DROP PACKAGE BODY](../drop/drop-package-body.md) followed by `CREATE PACKAGE BODY`. See [Stored Routine Privileges](../../../../server-usage/stored-routines/stored-functions/stored-routine-privileges.md#dropping-stored-routines).

> In Oracle mode, starting with MariaDB 13.0.1, package bodies can define `RECORD` and `REF CURSOR` types that can be used as:
>
> * Parameters (IN, OUT, INOUT) for procedures and functions defined in the package
> * RETURN clause data types for package functions
>
> For detailed syntax and examples, see [DECLARE TYPE](../../programmatic-compound-statements/declare-type.md).<br>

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
CREATE PACKAGE BODY employee_tools
  -- package body variables
  DECLARE stdRaiseAmount DECIMAL(10,2) DEFAULT 500;

  -- private routines
  PROCEDURE log(eid INT, ecmnt TEXT)
    INSERT INTO employee_log (id, cmnt) VALUES (eid, ecmnt);

  -- public routines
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

  -- initialization section: executed when the current session
  -- accesses any of the package routines for the first time
  CALL log(0, CONCAT('Session ', connection_id(), ' ', current_user(), ' started'));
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
CREATE PACKAGE BODY employee_tools AS
  -- package body variables
  stdRaiseAmount DECIMAL(10,2):=500;

  -- private routines
  PROCEDURE log (eid INT, ecmnt TEXT) AS
  BEGIN
    INSERT INTO employee_log (id, cmnt) VALUES (eid, ecmnt);
  END;

  -- public routines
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
  -- This code is executed when the current session
  -- accesses any of the package routines for the first time
  log(0, 'Session ' || connection_id() || ' ' || current_user || ' started');
END;
$$

DELIMITER ;
```

## See Also

* [CREATE PACKAGE](create-package.md)
* [SHOW CREATE PACKAGE BODY](../../administrative-sql-statements/show/show-create-package-body.md)
* [DROP PACKAGE BODY](../drop/drop-package-body.md)
* [Oracle SQL\_MODE](../../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
