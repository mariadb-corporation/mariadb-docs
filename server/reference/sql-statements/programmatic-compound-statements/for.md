---
description: >-
  Loop through a range or cursor result set. This control flow statement
  repeatedly executes a block of code for each item in a specified range or
  query.
---

# FOR

## Syntax

Integer range `FOR` loop:

```bnf
[begin_label:]
FOR var_name IN [ REVERSE ] lower_bound .. upper_bound
DO statement_list
END FOR [ end_label ]
```

Integer range `FOR` loop ([Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md)):

```sql
[begin_label:]
FOR var_name IN [ REVERSE ] lower_bound .. upper_bound
LOOP
  statement_list
END LOOP [ end_label ]
```

Explicit cursor `FOR` loop:

```sql
[begin_label:]
FOR record_name IN cursor_name [ ( cursor_actual_parameter_list)]
DO statement_list
END FOR [ end_label ]
```

Explicit cursor `FOR` loop ([Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md)):

```sql
[begin_label:]
FOR record_name IN cursor_name [ ( cursor_actual_parameter_list)]
LOOP
  statement_list
END LOOP [ end_label ]
```

Implicit cursor `FOR` loop:

```sql
[begin_label:]
FOR record_name IN ( select_statement )
DO statement_list
END FOR [ end_label ]
```

Implicit cursor `FOR` loop ([Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md)):

```sql
[begin_label:]
FOR record_name IN ( select_statement )
LOOP
  statement_list
END LOOP [ end_label ]
```

## Description

`FOR` loops allow code to be executed a fixed number of times.

In an integer range `FOR` loop, MariaDB will compare the lower bound and upper bound values, and assign the lower bound value to a counter. If `REVERSE` is not specified, and the upper bound value is greater than or equal to the counter, the counter will be incremented and the statement will continue, after which the loop is entered again. If the upper bound value is less than the counter, the loop will be exited.

{% hint style="info" %}
**Dynamic Cursors Limitation**

`FOR` loops cannot be used with dynamic cursors (cursors declared for prepared statement names). To handle dynamic cursors, employ explicit `OPEN`, `FETCH`, and `CLOSE` statements inside a `LOOP` or similar construct.
{% endhint %}

If REVERSE is specified, the counter is decremented, and the upper bound value needs to be less than or equal for the loop to continue.

The loop variable, or the record variable in a cursor `FOR` loop, is declared in an implicit block around the loop. It exists only inside the loop and cannot be used after `END FOR`.

In a cursor `FOR` loop, the statements run once for each row that the cursor returns. Each row is available in the record variable `record_name`, and you read its columns as `record_name.column_name`. The cursor is closed when the loop ends, so a `FETCH` on an explicit cursor after its loop fails with `ERROR 24000: Cursor is not open`.

* In an explicit cursor loop, the cursor is declared with `DECLARE ... CURSOR` before the loop, and the loop opens it. If the cursor has parameters, pass the arguments as `cursor_name(arguments)`.
* In an implicit cursor loop, the `SELECT` statement is written in parentheses after `IN`, and no cursor declaration is needed.

The loop body is introduced by `DO` and closed by `END FOR`, except in [Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md), where it is introduced by `LOOP` and closed by `END LOOP`.

## Examples

Integer range `FOR` loop:

```sql
CREATE TABLE t1 (a INT);

DELIMITER //

FOR i IN 1..3
DO
  INSERT INTO t1 VALUES (i);
END FOR;
//

DELIMITER ;

SELECT * FROM t1;
+------+
| a    |
+------+
|    1 |
|    2 |
|    3 |
+------+
```

`REVERSE` integer range `FOR` loop:

```sql
CREATE OR REPLACE TABLE t1 (a INT);

DELIMITER //
FOR i IN REVERSE 4..12
    DO
    INSERT INTO t1 VALUES (i);
END FOR;
//
Query OK, 9 rows affected (0.422 sec)


DELIMITER ;

SELECT * FROM t1;
+------+
| a    |
+------+
|   12 |
|   11 |
|   10 |
|    9 |
|    8 |
|    7 |
|    6 |
|    5 |
|    4 |
+------+
```

Explicit cursor `FOR` loop with a parameter:

```sql
CREATE TABLE t1 (a INT, b VARCHAR(10));
INSERT INTO t1 VALUES (1,'b1'), (2,'b2'), (3,'b3');

DELIMITER //

BEGIN NOT ATOMIC
  DECLARE cur CURSOR(pa INT) FOR SELECT * FROM t1 WHERE a>=pa;
  FOR rec IN cur(2)
  DO
    SELECT rec.a AS a, rec.b AS b;
  END FOR;
END;
//
+------+------+
| a    | b    |
+------+------+
|    2 | b2   |
+------+------+
+------+------+
| a    | b    |
+------+------+
|    3 | b3   |
+------+------+

DELIMITER ;
```

Implicit cursor `FOR` loop:

```sql
CREATE OR REPLACE TABLE t1 (a INT, b VARCHAR(10));
INSERT INTO t1 VALUES (1,'b1'), (2,'b2');

DELIMITER //

BEGIN NOT ATOMIC
  FOR rec IN (SELECT * FROM t1)
  DO
    SELECT rec.a AS a, rec.b AS b;
  END FOR;
END;
//
+------+------+
| a    | b    |
+------+------+
|    1 | b1   |
+------+------+
+------+------+
| a    | b    |
+------+------+
|    2 | b2   |
+------+------+

DELIMITER ;
```

Leaving an implicit cursor `FOR` loop early with a label and `LEAVE`:

```sql
DELIMITER //

BEGIN NOT ATOMIC
  forrec:
  FOR rec IN (SELECT * FROM t1)
  DO
    SELECT rec.a AS a, rec.b AS b;
    IF rec.a = 1 THEN
      LEAVE forrec;
    END IF;
  END FOR;
END;
//
+------+------+
| a    | b    |
+------+------+
|    1 | b1   |
+------+------+

DELIMITER ;
```

Integer range `FOR` loop in [Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md):

```sql
SET sql_mode=ORACLE;

CREATE OR REPLACE TABLE t1 (a INT);

DELIMITER //

CREATE OR REPLACE PROCEDURE p1 AS
BEGIN
  FOR i IN 1..3
  LOOP
    INSERT INTO t1 VALUES (i);
  END LOOP;
END;
//

DELIMITER ;

CALL p1;
```

Implicit cursor in [Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md):

```sql
SET sql_mode=ORACLE;

CREATE OR REPLACE TABLE t1 (a INT, b VARCHAR(32));
INSERT INTO t1 VALUES (10,'b0'), (11,'b1');

DELIMITER //

CREATE OR REPLACE PROCEDURE p1 AS
BEGIN
  FOR rec IN (SELECT a, b FROM t1)
  LOOP
    SELECT rec.a, rec.b;
  END LOOP;
END;
//

DELIMITER ;

CALL p1;
```

Explicit cursor in [Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md):

```sql
SET sql_mode=ORACLE;

CREATE OR REPLACE TABLE t1 (a INT, b VARCHAR(32));

INSERT INTO t1 VALUES (10,'b0');
INSERT INTO t1 VALUES (11,'b1');
INSERT INTO t1 VALUES (12,'b2');

DELIMITER //

CREATE OR REPLACE PROCEDURE p1(pa INT) AS 
  CURSOR cur(va INT) IS
    SELECT a, b FROM t1 WHERE a=va;
BEGIN
  FOR rec IN cur(pa)
  LOOP
    SELECT rec.a, rec.b;
  END LOOP;
END;
//

DELIMITER ;

CALL p1(10);
+-------+-------+
| rec.a | rec.b |
+-------+-------+
|    10 | b0    |
+-------+-------+

CALL p1(11);
+-------+-------+
| rec.a | rec.b |
+-------+-------+
|    11 | b1    |
+-------+-------+

CALL p1(12);
+-------+-------+
| rec.a | rec.b |
+-------+-------+
|    12 | b2    |
+-------+-------+

CALL p1(13);
Query OK, 0 rows affected (0.000 sec)
```

## See Also

* [LOOP](loop.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
