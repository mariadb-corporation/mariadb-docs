---
description: >-
  Variable-length character string type. VARCHAR2 columns store strings of
  variable length up to a specified maximum (up to 65,532).
---

# VARCHAR2

## Overview

In [Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md), this is a synonym for [VARCHAR](varchar.md). In the default SQL mode, `VARCHAR2` is not a data type.

## EXAMPLES

```sql
SET sql_mode='oracle';

CREATE TABLE varchar2_example (
  example VARCHAR2(32)
);
```

```sql
SHOW CREATE TABLE varchar2_example\G
```

```sql
*************************** 1. row ***************************
       Table: varchar2_example
Create Table: CREATE TABLE "varchar2_example" (
  "example" varchar(32) DEFAULT NULL
)
```

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
