---
description: >-
  Enables interaction with a MariaDB server.
---

# mysql.ClassicSession

Provides facilities to execute queries.

## Properties

| Property | Description |
| --- | --- |
| `connection_id` | Retrieves the connection id for the current session. |
| `server_vendor` | Retrieves the server vendor for the current connection, either MySQL or MariaDB |
| `ssh_uri` | Retrieves the SSH URI for the current session. |
| `uri` | Retrieves the URI for the current session. |

## Functions

| Function | Description |
| --- | --- |
| [`clone()`](#clone) | Creates a new session connected to the same server as this one. |
| [`close()`](#close) | Closes the internal connection to the MariaDB server held on this session object. |
| [`commit()`](#commit) | Commits all the operations executed after a call to start\_transaction(). |
| [`get_client_data()`](#get_client_data) | Returns value associated with the session for the given key. |
| [`get_connection_id()`](#get_connection_id) | Retrieves the connection id for the current session. |
| [`get_server_vendor()`](#get_server_vendor) | Retrieves the server vendor for the current connection, either MySQL or MariaDB |
| [`get_sql_mode()`](#get_sql_mode) | Retrieves the SQL\_MODE for the current session. |
| [`get_ssh_uri()`](#get_ssh_uri) | Retrieves the SSH URI for the current session. |
| [`get_uri()`](#get_uri) | Retrieves the URI for the current session. |
| [`in_transaction()`](#in_transaction) | Returns true if the session has a transaction open. |
| [`is_open()`](#is_open) | Returns true if session is known to be open. |
| [`rollback()`](#rollback) | Discards all the operations executed after a call to start\_transaction(). |
| [`run_sql()`](#run_sql) | Executes a query and returns the corresponding ClassicResult object. |
| [`set_client_data()`](#set_client_data) | Associates a value with the session for the given key. |
| [`start_transaction()`](#start_transaction) | Starts a transaction context on the server. |
| [`track_system_variable()`](#track_system_variable) | Enables session tracking of the given system variable. |

## clone()

Creates a new session connected to the same server as this one.

```python
<ClassicSession>.clone()
```

**Returns:** A new ClassicSession object.

A brand new connection is established using the same connection options used by this session, so the returned session is fully independent: it has its own connection id, transaction context, current schema and session variables, and closing one session does not affect the other.

**Errors:**

* RuntimeError if there's no open session.

## close()

Closes the internal connection to the MariaDB server held on this session object.

```python
<ClassicSession>.close()
```

## commit()

Commits all the operations executed after a call to start\_transaction().

```python
<ClassicSession>.commit()
```

All the operations executed after calling start\_transaction() will take place when this function is called.

The server autocommit mode will return back to it's state before calling start\_transaction().

## get_client_data()

Returns value associated with the session for the given key.

```python
<ClassicSession>.get_client_data(key)
```

| Parameter | Description |
| --- | --- |
| `key` | (string) A string to identify the stored value. |

**Returns:** JSON-like value stored for the key.

Returns a value previously stored in the session data structure associated with set\_client\_data().

## get_connection_id()

Retrieves the connection id for the current session.

```python
<ClassicSession>.get_connection_id()
```

**Returns:** An integer value representing the connection id.

## get_server_vendor()

Retrieves the server vendor for the current connection, either MySQL or MariaDB

```python
<ClassicSession>.get_server_vendor()
```

## get_sql_mode()

Retrieves the SQL\_MODE for the current session.

```python
<ClassicSession>.get_sql_mode()
```

**Returns:** Value of the SQL\_MODE session variable.

Queries the value of the SQL\_MODE session variable. If session tracking of SQL\_MODE is enabled with track\_system\_variable(), it returns the cached value instead. On MariaDB Server, it always queries the server.

## get_ssh_uri()

Retrieves the SSH URI for the current session.

```python
<ClassicSession>.get_ssh_uri()
```

**Returns:** A string representing the SSH connection data.

## get_uri()

Retrieves the URI for the current session.

```python
<ClassicSession>.get_uri()
```

**Returns:** A string representing the connection data.

## in_transaction()

Returns true if the session has a transaction open.

```python
<ClassicSession>.in_transaction()
```

**Returns:** A boolean value indicating if a transaction is open.

Normally no query is sent, so the session's warnings, FOUND\_ROWS() and ROW\_COUNT() are kept. After a failed statement a statement is sent to get the current state from the server, which clears the session's warnings and errors.

**Errors:**

* RuntimeError if there's no open session.
* a database error if that statement fails, e.g. after a lost connection.

## is_open()

Returns true if session is known to be open.

```python
<ClassicSession>.is_open()
```

**Returns:** A boolean value indicating if the session is still open.

Returns true if the session is still open and false otherwise.

{% hint style="info" %}
This function may return true if connection is lost.
{% endhint %}

## rollback()

Discards all the operations executed after a call to start\_transaction().

```python
<ClassicSession>.rollback()
```

All the operations executed after calling start\_transaction() will be discarded when this function is called.

The server autocommit mode will return back to it's state before calling start\_transaction().

## run_sql()

Executes a query and returns the corresponding ClassicResult object.

```python
<ClassicSession>.run_sql(query[, args])
```

| Parameter | Description |
| --- | --- |
| `query` | the SQL query to execute against the database. |
| `args` | List of literals to use when replacing ? placeholders in the query string. |

**Returns:** A ClassicResult object.

**Errors:**

* RuntimeError if there's no open session.
* ValueError if the parameters are invalid.

## set_client_data()

Associates a value with the session for the given key.

```python
<ClassicSession>.set_client_data(key, value)
```

| Parameter | Description |
| --- | --- |
| `key` | (string) A string to identify the stored value. |
| `value` | JSON-like value to be stored. |

Saves a value in the session data structure associated to the given key. The value can be retrieved later using get\_client\_data().

## start_transaction()

Starts a transaction context on the server.

```python
<ClassicSession>.start_transaction()
```

Calling this function will turn off the autocommit mode on the server.

All the operations executed after calling this function will take place only when commit() is called.

All the operations executed after calling this function, will be discarded if rollback() is called.

When commit() or rollback() are called, the server autocommit mode will return back to it's state before calling start\_transaction().

## track_system_variable()

Enables session tracking of the given system variable.

```python
<ClassicSession>.track_system_variable(variable)
```

| Parameter | Description |
| --- | --- |
| `variable` | Name of the system variable to track. |

**Returns:** The new value of the session\_track\_system\_variables session variable.

Appends the given system variable name to the session\_track\_system\_variables session variable, enabling session tracking of changes to it.

The only variable accepted is sql\_mode, written in lower case. Any other name raises an error.

On MariaDB Server, sql\_mode is added to session\_track\_system\_variables too, but the server does not report a change made with SET @@sql\_mode, without SESSION or LOCAL (MDEV-43079), so the shell does not rely on tracking: get\_sql\_mode() always queries the server.
