---
description: >-
  Complete SQL comment syntax: single-line # and -- (space required), multi-line
  /* */ blocks, MySQL /*!##### */ and MariaDB /*M!##### */ executable comments.
---

# Comment Syntax

There are three supported comment styles in MariaDB:

1. From a hash sign (`#`) to the end of a line:

```sql
SELECT * FROM users; 

# This is a comment

```

1. From a double dash (`--`) to the end of a line. The two dashes must be followed by a space, or by another whitespace or control character, such as a tab or newline (as in MySQL).

```sql
SELECT * FROM users; -- This is a comment
```

1. C style comments from an opening '`/*`' to a closing '`*/`'. Comments of this form can span multiple lines:

```sql
SELECT * FROM users; /* This is a
multi-line
comment */
```

Nested comments are possible in some situations, but they are not supported or recommended.

## Executable Comments

As an aid to portability between different databases, MariaDB supports executable comments. These special comments allow you to embed SQL code which will not execute when run on other databases, but will execute when run on MariaDB.

MariaDB supports both MySQL's executable comment format, and a slightly modified version specific to MariaDB. This way, if you have SQL code that works on MySQL and MariaDB, but not other databases, you can wrap it in a MySQL executable comment, and if you have code that specifically takes advantage of features only available in MariaDB you can use the MariaDB specific format to
hide the code from MySQL.

### Executable Comment Syntax

MySQL and MariaDB executable comment syntax:

```sql
/*! MySQL or MariaDB-specific code */
```

Code that should be executed only starting from a specific MySQL or MariaDB version:

```sql
/*!##### MySQL or MariaDB-specific code */
```

The numbers, represented by '`######`' in the syntax examples above specify the minimum version of MySQL or MariaDB that should execute the comment. The version number has 5 or 6 digits. The last 2 digits are the patch level, the 2 digits before them are the minor version, and the first 1 or 2 digits are the major version. For example, `50100` is 5.1.0, and `101100` is 10.11.0.

For example, if you want to embed some code that should only execute on MySQL or MariaDB starting from 5.1.0, you would do the following:

```sql
/*!50100 MySQL and MariaDB 5.1.0 (and above) code goes here. */
```

MariaDB-only executable comment syntax:

```sql
/*M! MariaDB-specific code */
/*M!###### MariaDB-specific code */
```

MariaDB ignores MySQL-style executable comments that have a version number in the range `50700..99999`. This is needed to skip features introduced in MySQL-5.7 that are not ported to MariaDB 10.x yet.

```sql
/*!50701 MariaDB-10.x ignores MySQL-5.7 specific code */
```

**Note:** comments which have a version number in the range `50700..99999` that use MariaDB-style executable comment syntax are still executed.

```sql
/*M!50701 MariaDB-10.x does not ignore this */
```

Statement delimiters cannot be used within executable comments.

## Examples

In MySQL all the following will return 2:\
In MariaDB, the last 2 queries would return 3.

```sql
SELECT 2 /* +1 */;
SELECT 1 /*! +1 */;
SELECT 1 /*!50101 +1 */;
SELECT 2 /*M! +1 */;
SELECT 2 /*M!50301 +1 */;
```

The following executable statement will not work due to the delimiter inside the executable portion:

```sql
/*M!100100 select 1 ; */
ERROR 1064 (42000): You have an error in your SQL syntax; check the manual that corresponds to your MariaDB server version for the right syntax to use near '' at line 1
```

Instead, the delimiter should be placed outside the executable portion:

```sql
/*M!100100 select 1 */;
+---+
| 1 |
+---+
| 1 |
+---+
```

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
