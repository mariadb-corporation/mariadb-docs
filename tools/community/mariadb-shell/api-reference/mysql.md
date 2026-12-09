---
description: >-
  Encloses the functions and classes available to interact with a MariaDB server.
---

# mysql

Use this module to open sessions to a MariaDB server and run SQL on them.

A session runs SQL statements and returns their results; there are no schema or table objects.

Its other functions parse, tokenize and split SQL text, and quote identifiers and string literals, without a session.

To use the properties and functions available on this module you first need to import it.

When running the shell in interactive mode, this module is automatically imported.

## Objects and Classes

| Name | Description |
| --- | --- |
| [`mysql.ClassicResult`](mysql/mysql-classic-result.md) | Allows browsing through the result information after performing an operation on the database. |
| [`mysql.ClassicSession`](mysql/mysql-classic-session.md) | Enables interaction with a MariaDB server. |
| [`mysql.Column`](mysql/mysql-column.md) | Represents the metadata for a column in a result. |
| [`mysql.ErrorCode`](mysql/mysql-error-code.md) | MariaDB server error codes. |
| [`mysql.Row`](mysql/mysql-row.md) | Represents a Row in a Result. |
| [`mysql.ShellResult`](mysql/mysql-shell-result.md) | Encapsulates custom query result and metadata. |

## Functions

| Function | Description |
| --- | --- |
| [`get_classic_session()`](#get_classic_session) | Opens a session to a MariaDB server. |
| [`get_session()`](#get_session) | Opens a session to a MariaDB server. |
| [`make_account()`](#make_account) | Joins user and host into an quoted account string. |
| [`parse_data_type()`](#parse_data_type) | Parse a MySQL data type definition. |
| [`parse_ddl_script()`](#parse_ddl_script) | Parse DDL statements and return the detected object changes. |
| [`parse_statement_ast()`](#parse_statement_ast) | Parse MySQL statements and return its AST representation. |
| [`quote_identifier()`](#quote_identifier) | Quote a string as an SQL identifier, escaping characters when needed. |
| [`quote_string()`](#quote_string) | Quote a string as an SQL string literal, escaping characters when needed. |
| [`split_account()`](#split_account) | Splits account string into user and host. |
| [`split_script()`](#split_script) | Split a SQL script into individual statements. |
| [`tokenize_statement()`](#tokenize_statement) | Lexes a MySQL statement into a list of tokens. |
| [`unquote_identifier()`](#unquote_identifier) | Unquote an SQL identifier. |
| [`unquote_string()`](#unquote_string) | Unquote an SQL string literal. |

## get_classic_session()

Opens a session to a MariaDB server.

```python
mysql.get_classic_session(connectionData[, password])
```

| Parameter | Description |
| --- | --- |
| `connectionData` | The connection data for the session |
| `password` | Password for the session |

**Returns:** A ClassicSession

A ClassicSession object runs operations on the connected MariaDB server.

### Connection Data

The connection data may be specified in the following formats:

* A URI string
* A dictionary with the connection options

A basic URI string has the following format:

\[scheme://\]\[user\[:password\]@\]&lt;host\[:port\]\|socket&gt;\[/schema\]\[?option=value&option=value...\]

For additional information on connection data use [`\? connection`](../connecting/connection-uris-and-options.md#uri-syntax).

## get_session()

Opens a session to a MariaDB server.

```python
mysql.get_session(connectionData[, password])
```

| Parameter | Description |
| --- | --- |
| `connectionData` | The connection data for the session |
| `password` | Password for the session |

**Returns:** A ClassicSession

A ClassicSession object runs operations on the connected MariaDB server.

### Connection Data

The connection data may be specified in the following formats:

* A URI string
* A dictionary with the connection options

A basic URI string has the following format:

\[scheme://\]\[user\[:password\]@\]&lt;host\[:port\]\|socket&gt;\[/schema\]\[?option=value&option=value...\]

For additional information on connection data use [`\? connection`](../connecting/connection-uris-and-options.md#uri-syntax).

## make_account()

Joins user and host into an quoted account string.

```python
mysql.make_account(user, host)
```

| Parameter | Description |
| --- | --- |
| `user` | User name to join |
| `host` | Host name to join |

**Returns:** Quoted account string.

## parse_data_type()

Parse a MySQL data type definition.

```python
mysql.parse_data_type(typeDefinition)
```

| Parameter | Description |
| --- | --- |
| `typeDefinition` | MySQL data type definition |

**Returns:** Dictionary with the parsed type, precision, scale, length, explicit parameters, and flags. Absent precision, scale, and length values are null.

## parse_ddl_script()

Parse DDL statements and return the detected object changes.

```python
mysql.parse_ddl_script(script[, options])
```

| Parameter | Description |
| --- | --- |
| `script` | SQL script with DDL statements |
| `options` | Dictionary of parser options |

**Returns:** Dictionary with parsed DDL changes

Supported options are:

* schema: default schema for unqualified object names
* ignoreErrors: if true, ignore statements that cannot be parsed
* version: MySQL server version to parse against; defaults to Shell version
* ansiQuotes: if true, treat \`"\` as an identifier quote. Default is false.
* noBackslashEscapes: if true, backslashes do not escape characters in strings.   Default is false.

## parse_statement_ast()

Parse MySQL statements and return its AST representation.

```python
mysql.parse_statement_ast(statements[, options])
```

| Parameter | Description |
| --- | --- |
| `statements` | SQL statements to be parsed |
| `options` | Dictionary of parser options |

**Returns:** AST encoded as a JSON structure

Supported options are:

* ansiQuotes: if true, treat \`"\` as an identifier quote
* noBackslashEscapes: if true, backslashes do not escape characters in strings

## quote_identifier()

Quote a string as an SQL identifier, escaping characters when needed.

```python
mysql.quote_identifier(s)
```

| Parameter | Description |
| --- | --- |
| `s` | the identifier name to be quoted |

**Returns:** Quoted identifier

## quote_string()

Quote a string as an SQL string literal, escaping characters when needed.

```python
mysql.quote_string(s)
```

| Parameter | Description |
| --- | --- |
| `s` | the string value to be quoted |

**Returns:** Quoted string

## split_account()

Splits account string into user and host.

```python
mysql.split_account(account)
```

| Parameter | Description |
| --- | --- |
| `account` | Account string |

**Returns:** Dictionary with user and host strings

## split_script()

Split a SQL script into individual statements.

```python
mysql.split_script(script[, options])
```

| Parameter | Description |
| --- | --- |
| `script` | A SQL script as a string containing multiple statements |
| `options` | Dictionary of parser options |

**Returns:** A list of statements

The default statement delimiter is \`;\` but it can be changed with the DELIMITER keyword, which must be followed by the delimiter character(s) and a newline.

Supported options are:

* ansiQuotes: if true, treat \`"\` as an identifier quote
* noBackslashEscapes: if true, backslashes do not escape characters in strings

## tokenize_statement()

Lexes a MySQL statement into a list of tokens.

```python
mysql.tokenize_statement(statement[, options])
```

| Parameter | Description |
| --- | --- |
| `statement` | SQL statement to be tokenized |
| `options` | Dictionary of tokenizer options |

**Returns:** A list of objects with type and token fields

Supported options are:

* ansiQuotes: if true, treat \`"\` as an identifier quote
* noBackslashEscapes: if true, backslashes do not escape characters in strings

## unquote_identifier()

Unquote an SQL identifier.

```python
mysql.unquote_identifier(s)
```

| Parameter | Description |
| --- | --- |
| `s` | String to unquote |

**Returns:** Unquoted string.

An exception is thrown if the input string is not quoted with backticks.

## unquote_string()

Unquote an SQL string literal.

```python
mysql.unquote_string(s)
```

| Parameter | Description |
| --- | --- |
| `s` | String to unquote |

**Returns:** Unquoted string
