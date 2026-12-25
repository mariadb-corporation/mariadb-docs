---
description: >-
  Gives access to built-in and user-defined reports.
---

# shell.reports

The 'reports' object provides access to built-in reports.

All user-defined reports registered using the shell.register\_report() method are also available here.

The reports are provided as methods of this object, with names corresponding to the names of the available reports.

All methods have the same signature: `Dict report(Session session, List argv, Dict options)`, where:

* session - Session object used by the report to obtain the data.
* argv (optional) - Array of strings representing additional arguments.
* options (optional) - Dictionary with values for various report-specific options.

Each report returns a dictionary with the following keys:

* report (required) - List of JSON objects containing the report. The number and types of items in this list depend on type of the report.

For more information on a report use: `shell.reports.help('report_name')`.

## Functions

| Function | Description |
| --- | --- |
| [`query()`](#query) | Executes the SQL statement given as arguments. |
| [`thread()`](#thread) | Provides various information regarding the specified thread. |
| [`threads()`](#threads) | Lists threads that belong to the user who owns the current session. |

## query()

Executes the SQL statement given as arguments.

```python
shell.reports.query(session, argv)
```

| Parameter | Description |
| --- | --- |
| `session` | Object - A Session object to be used to execute the report. |
| `argv` | Array - Extra arguments. Report expects 1-\* arguments. |

This is a 'list' type report.

The session parameter must be any of ClassicSession, Session.

## thread()

Provides various information regarding the specified thread.

```python
shell.reports.thread(session[, argv][, options])
```

| Parameter | Description |
| --- | --- |
| `session` | Object - A Session object to be used to execute the report. |
| `argv` | Array - Extra arguments. Report expects 0 arguments. |
| `options` | Dictionary - Options expected by the report. |

This is a 'custom' type report.

By default lists information on the thread used by the current connection.

The options which list variables may receive an argument in the following form: `prefix[,prefix]*`. If it is provided, they will list variables which match the given prefixes. Otherwise, they will list all variables.

The session parameter must be any of ClassicSession, Session.

The options parameter accepts the following options:

* tid: Integer - Lists information for the specified thread ID.
* cid: Integer - Lists information for the specified connection ID.
* brief: Bool - Causes the report to list just a brief information on the given thread.
* client: Bool - Shows additional information about the client connection and the client session.
* general: Bool - Shows the basic information about the specified thread.
* innodb: Bool - Shows additional information about the current InnoDB transaction.
* locks: Bool - Shows additional information about locks blocking the thread and locks blocked by the thread. Use --raw-locks for a more comprehensive view.
* raw\_locks: Bool - Shows information about metadata locks, data locks, rwlocks and mutexes currently held or waited on by the thread. On MariaDB, the data locks are the InnoDB locks in contention. Use --locks to get a higher level view of metadata and data locks.
* prep\_stmts: Bool - Lists the prepared statements allocated for the thread.
* status: String - Lists the session status variables for the thread.
* vars: String - Lists the session system variables for the thread, which on MariaDB must be the thread of the current session.
* user\_vars: String - Lists the user-defined variables for the thread.
* all: Bool - Provides all available information for the thread.

If no other option is specified, report is executed as if the `general` option was given by the user.

**Examples:**

```python
thread(session, [], {"client": true, "general": true, "innodb": true, "locks": true})
```

Show general, locks, InnoDB and client information for the thread used by the current connection.

```python
thread(session, [], {"tid": 55})
```

Show general information for the thread with thread ID 55.

```python
thread(session, [], {"cid": 72, "status": "Bytes,Ssl"})
```

Show status variables which begin with 'Bytes' and 'Ssl' for the thread with connection ID 72.

## threads()

Lists threads that belong to the user who owns the current session.

```python
shell.reports.threads(session[, argv][, options])
```

| Parameter | Description |
| --- | --- |
| `session` | Object - A Session object to be used to execute the report. |
| `argv` | Array - Extra arguments. Report expects 0 arguments. |
| `options` | Dictionary - Options expected by the report. |

This is a 'list' type report.

This report may contain the following columns:

Thread identifiers

* `tid`: thread ID
* `cid`: connection ID in case of threads associated with a user connection, or NULL for a background thread

Information about a thread

* `command`: the type of command the thread is executing
* `db`: the default database, if one is selected; otherwise NULL
* `group`: the resource group label; this value is NULL if resource groups are not supported on the current platform or server configuration
* `history`: whether event history logging is enabled for the thread
* `host`: the host name of the client who issued the statement, or NULL for a background thread
* `instr`: whether events executed by the thread are instrumented
* `lastwait`: the name of the most recent wait event for the thread
* `lastwaitl`: the wait time of the most recent wait event for the thread
* `memory`: the number of bytes allocated by the thread
* `name`: the name associated with the current thread instrumentation in the server
* `osid`: the thread or task identifier as defined by the underlying operating system, if there is one
* `protocol`: the protocol used to establish the connection, or NULL for background threads
* `ptid`: If this thread is a subthread, this is the thread ID value of the spawning thread.
* `started`: time when thread started to be in its current state
* `state`: an action, event, or state that indicates what the thread is doing
* `tidle`: the time the thread has been idle
* `time`: the time that the thread has been in its current state,
* `type`: the thread type, either FOREGROUND or BACKGROUND
* `user`: the user who issued the statement, or NULL for a background thread

Information about statements

* `digest`: the hash value of the statement digest the thread is executing
* `digesttxt`: the normalized digest of the statement the thread is executing
* `fullscan`: whether a full table scan was performed by the current statement
* `info`: the statement the thread is executing, truncated to be shorter
* `infofull`: the statement the thread is executing, or NULL if it is not executing any statement
* `latency`: how long the statement has been executing
* `llatency`: the time spent waiting for locks by the current statement
* `nraffected`: the number of rows affected by the current statement
* `nrexamined`: the number of rows read from storage engines by the current statement
* `nrsent`: the number of rows returned by the current statement
* `ntmpdtbls`: the number of internal on-disk temporary tables created by the current statement
* `ntmptbls`: the number of internal in-memory temporary tables created by the current statement
* `pdigest`: the hash value of the last statement digest executed by the thread
* `pdigesttxt`: the normalized digest of the last statement executed by the thread
* `pinfo`: the last statement executed by the thread, if there is no currently executing statement or wait
* `platency`: how long the last statement was executed
* `progress`: the percentage of work completed for stages that support progress reporting
* `stmtid`: ID of the statement that is currently being executed by the thread

Counters

* `nblocked`: the number of other threads blocked by the thread
* `nblocking`: the number of other threads blocking the thread (deprecated, use nwaiting)
* `npstmts`: the number of prepared statements allocated by the thread
* `nvars`: the number of user variables defined for the thread
* `nwaiting`: number of locks this thread is waiting for

Information about transactions

* `ntxrlckd`: the approximate number or rows locked by the current InnoDB transaction
* `ntxrmod`: the number of modified and inserted rows in the current InnoDB transaction
* `ntxtlckd`: the number of InnoDB tables that the current transaction has row locks on
* `txaccess`: the access mode of the current InnoDB transaction
* `txid`: ID of the InnoDB transaction that is currently being executed by the thread
* `txisolvl`: the isolation level of the current InnoDB transaction
* `txstart`: time when thread started executing the current InnoDB transaction
* `txstate`: the current InnoDB transaction state
* `txtime`: the time that the thread is executing the current InnoDB transaction

Information about I/O events

* `ioavgltncy`: the average wait time per timed I/O event for the thread
* `ioltncy`: the total wait time of timed I/O events for the thread
* `iomaxltncy`: the maximum single wait time of timed I/O events for the thread
* `iominltncy`: the minimum single wait time of timed I/O events for the thread
* `nio`: the total number of I/O events for the thread

Information about client

* `pid`: the client process ID
* `progname`: the client program name
* `ssl`: SSL cipher in use by the client

Diagnostic information

* `diagerrno`: the statement error number
* `diagerror`: whether an error occurred for the statement
* `diagstate`: the statement SQLSTATE value
* `diagtext`: the statement error message
* `diagwarn`: the statement number of warnings

Statistics

* `nseljoin`: the number of joins that perform table scans because they do not use indexes
* `nselrjoin`: the number of joins that used a range search on a reference table
* `nselrange`: the number of joins that used ranges on the first table
* `nselrangec`: the number of joins without keys that check for key usage after each row
* `nselscan`: the number of joins that did a full scan of the first table
* `nsortmp`: the number of merge passes that the sort algorithm has had to do
* `nsortrange`: the number of sorts that were done using ranges
* `nsortrows`: the number of sorted rows
* `nsortscan`: the number of sorts that were done by scanning the table

Special columns

* `status`: used as `status.NAME`, provides value of session status variable 'NAME'
* `system`: used as `system.NAME`, provides value of session system variable 'NAME'; MySQL servers only, MariaDB keeps no system variables per thread

The session parameter must be any of ClassicSession, Session.

The options parameter accepts the following options:

* foreground: Bool - Causes the report to list all foreground threads.
* background: Bool - Causes the report to list all background threads.
* all: Bool - Causes the report to list all threads, both foreground and background.
* format: String - Allows to specify order and number of columns returned by the report, optionally defining new column names.
* where: String - Allows to filter the result.
* order\_by: String - A comma separated list which specifies the columns to be used to sort the output.
* desc: Bool - Causes the output to be sorted in descending order.
* limit: Integer - Limits the number of returned threads.

The `format` option expects a string in the following form: `column[=alias][,column[=alias]]*`. If column with the given name does not exist, all columns that match the given prefix are selected and alias is ignored. If the format starts with a +, the specified columns are added after the default format.

The `where` option expects a string in the following format: `column OP value [LOGIC column OP value]*`, where:

* column - name of the column,
* value - an SQL value,
* OP - relational operator: =, !=, &lt;&gt;, &gt;, &gt;=, &lt;, &lt;=, LIKE,
* LOGIC - logical operator: AND, OR, NOT (case insensitive),
* the logical expressions can be grouped using parenthesis characters: ( ).

By default, output is ordered by: `tid`.

If the `desc` option is not provided, output is sorted in ascending order.

**Examples:**

```python
threads(session, [], {"foreground": true, "format": "tid,cid,system.autocommit"})
```

Show foreground threads, display 'tid' and 'cid' columns and value of 'autocommit' system variable.

```python
threads(session, [], {"background": true, "where": "tid > 10 AND name LIKE '%innodb%'"})
```

Show background threads with 'tid' greater than 10 and name containing 'innodb' string.
