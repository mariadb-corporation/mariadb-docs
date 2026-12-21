---
description: >-
  Oracle-compatible numeric type. NUMBER(M[,D]) is a synonym for DECIMAL;
  NUMBER without a length is a DOUBLE.
---

# NUMBER

```sql
NUMBER[(M[,D])] [SIGNED | UNSIGNED | ZEROFILL]
```

In [Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md), `NUMBER(M[,D])` is a synonym for [DECIMAL](decimal.md). `NUMBER` without a length is a [DOUBLE](double.md).

## EXAMPLES

Number\_Example

```sql
SET sql_mode='oracle';
```

```
CREATE TABLE number_example (
  example NUMBER
);
```

```sql
SHOW CREATE TABLE number_example\G
```

```sql
*************************** 1. row ***************************
       Table: number_example
Create Table: CREATE TABLE "number_example" (
  "example" double DEFAULT NULL
)
```

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
