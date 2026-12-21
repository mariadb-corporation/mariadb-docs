---
description: >-
  Very large binary object. A LONGBLOB column can store up to 4GB of binary
  data.
---

# LONGBLOB

## Syntax

```bnf
LONGBLOB
```

## Description

A [BLOB](blob.md) column with a maximum length of 4,294,967,295 bytes (2³² - 1), or 4GB. The effective maximum length of `LONGBLOB` columns depends on the configured maximum packet size in the client/server protocol and available memory. Each `LONGBLOB` value is stored using a four-byte length prefix that indicates the number of bytes in the value.

### Oracle Mode

In [Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md), `BLOB` without a length is a synonym for `LONGBLOB`. `BLOB(M)` is still a `BLOB`.

## Examples

```sql
CREATE TABLE longblob_example (
   description VARCHAR(20),
   example LONGBLOB
) DEFAULT CHARSET=latin1; -- One byte per char makes the examples clearer
```

Note that the maximum size of a `LONGBLOB` is so large that it cannot be sent to the server without breaking the value up into chunks (something that the command-line client cannot do). For values larger than 16M you can increase the max\_allowed\_packet size up to a maximum of 1024M to increase the allowed size of non-chunked values.

```sql
INSERT INTO longblob_example VALUES
   ('Normal foo', 'foo'),
   ('Trailing spaces foo', 'foo      '),
   ('NULLed', NULL),
   ('Empty', ''),
   ('Maximum', RPAD('', 4294967295, CHAR(7)));
```

```sql
ERROR 1301 (HY000): Result of rpad() was larger than max_allowed_packet (16777216) - truncated
```

### Data Too Long

When `SQL_MODE` is strict (the default) a value is considered "too long" when its length exceeds the size of the data type, and an error is generated.

For `LONGBLOB`, this error can't occur in practice: the column holds up to 4 GB, but no single value can be larger than [max\_allowed\_packet](../../../server-management/variables-and-modes/server-system-variables.md#max_allowed_packet), which is at most 1 GB. Building a larger value fails with a different error first:

```sql
TRUNCATE longblob_example;

INSERT INTO longblob_example VALUES
   ('Overflow', RPAD('', 4294967296, CHAR(7)));
```

```sql
ERROR 1301 (HY000): Result of rpad() was larger than max_allowed_packet (16777216) - truncated
```

## See Also

* [BLOB](blob.md)
* [BLOB and TEXT Data Types](blob-and-text-data-types.md)
* [Data Type Storage Requirements](../data-type-storage-requirements.md)
* [Oracle mode](../../../editions-and-compatibility/comparisons-with-other-databases/sql_modeoracle.md)

<sub>_This page is licensed: GPLv2, originally from_</sub> [<sub>_fill\_help\_tables.sql_</sub>](https://github.com/MariaDB/server/blob/main/scripts/fill_help_tables.sql)

{% @marketo/form formId="4316" %}
