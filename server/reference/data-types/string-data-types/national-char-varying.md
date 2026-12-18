---
description: >-
  NATIONAL CHAR VARYING is a synonym for VARCHAR that uses the predefined utf8mb3
  character set.
---

# NATIONAL CHAR VARYING

## Overview

See [NATIONAL VARCHAR](national-varchar.md).

## EXAMPLES

```sql
CREATE TABLE national_char_varying_example (
  example NATIONAL CHAR VARYING(32)
);
```

```sql
SHOW CREATE TABLE national_char_varying_example\G
```

```sql
*************************** 1. row ***************************
       Table: national_char_varying_example
Create Table: CREATE TABLE `national_char_varying_example` (
  `example` varchar(32) CHARACTER SET utf8mb3 DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci
```

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
