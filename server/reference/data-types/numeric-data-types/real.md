---
description: >-
  Synonym for DOUBLE. With the REAL_AS_FLOAT SQL mode (part of ANSI mode),
  REAL is a synonym for FLOAT instead.
---

# REAL

## Overview

See [DOUBLE](double.md). If the [REAL\_AS\_FLOAT](../../../server-management/variables-and-modes/sql_mode.md#real_as_float) SQL mode is set, which the `ANSI` mode includes, `REAL` is a synonym for [FLOAT](float.md) instead.

## EXAMPLES

```sql
CREATE TABLE real_example (
  example REAL
);
```

```sql
SHOW CREATE TABLE real_example\G
```

```sql
*************************** 1. row ***************************
       Table: real_example
Create Table: CREATE TABLE `real_example` (
  `example` double DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci
```

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
