---
description: >-
  NCHAR VARCHAR is a synonym for the VARCHAR string data type using the utf8mb3
  character set.
---

# NCHAR VARCHAR

## Overview

See [NATIONAL VARCHAR](national-varchar.md).

## EXAMPLES

```sql
CREATE TABLE nchar_varchar_example (
  example NCHAR VARCHAR(32)
);
```

```sql
SHOW CREATE TABLE nchar_varchar_example\G
```

```sql
*************************** 1. row ***************************
       Table: nchar_varchar_example
Create Table: CREATE TABLE `nchar_varchar_example` (
  `example` varchar(32) CHARACTER SET utf8mb3 DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci
```

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
