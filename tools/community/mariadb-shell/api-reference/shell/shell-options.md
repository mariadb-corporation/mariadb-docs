---
description: >-
  Gives access to options impacting shell behavior.
---

# shell.options

The options object acts as a dictionary, it may contain the following attributes:

* `autocomplete.nameCache`: true if auto-refresh of DB object name cache is enabled. The `\rehash` command can be used for manual refresh.
* `batchContinueOnError`: read-only, boolean value to indicate if the execution of an SQL script in batch mode shall continue if errors occur
* `connectTimeout`: float, default connection timeout used by Shell sessions, in seconds
* `credentialStore.excludeFilters`: array of URLs for which automatic password storage is disabled, supports glob characters '\*' and '?'
* `credentialStore.helper`: name of the credential helper to use to fetch/store passwords; a special value "default" is supported to use platform default helper; a special value "&lt;disabled&gt;" is supported to disable the credential store
* `credentialStore.savePasswords`: controls automatic password storage, allowed values: "always", "prompt" or "never"
* `defaultCompress`: Enable compression in client/server protocol by default in global shell sessions.
* `defaultMode`: shell mode to use when shell is started, allowed values: "py" or "sql"; without a value, the shell starts in SQL mode
* `history.autoSave`: true to save command history when exiting the shell
* `history.maxSize`: number of entries to keep in command history
* `history.sql.ignorePattern`: colon separated list of glob patterns to filter out of the command history in SQL mode
* `history.sql.syslog`: true to log filtered interactive commands to the system log, filtering of commands depends on the value of `history.sql.ignorePattern`
* `interactive`: read-only, boolean value that indicates if the shell is running in interactive mode
* `logFile`: read-only, path to the log file. Use `--log-file` to change the location.
* `logLevel`: current log level, allowed values are integers between 1 and 8, or one of: "none", "internal", "error", "warning", "info", "debug", "debug2", "debug3". If value is prefixed with '@', log messages are also written to the stderr.
* `logSql`: Log SQL statements: off - none of SQL statements will be logged; error (default) - SQL statement with error message will be logged only when error occurs; on - all SQL statements will be logged except these which match any of `logSql.ignorePattern` and `logSql.ignorePatternUnsafe` glob pattern; all - all SQL statements will be logged except these which match any of `logSql.ignorePatternUnsafe` glob pattern; unfiltered - all SQL statements will be logged
* `logSql.ignorePattern`: Colon separated list of glob patterns to filter out SQL queries to be logged when `logSql` is set to "on". Default: \*SELECT\*:\*SHOW\*
* `logSql.ignorePatternUnsafe`: Colon separated list of glob patterns to filter out SQL queries to be logged when `logSql` is set to "all". Default: \*IDENTIFIED\*:\*PASSWORD\*
* `mysqlPluginDir`: Directory for client-side authentication plugins
* `oci.configFile`: Path to OCI (Oracle Cloud Infrastructure) configuration file
* `oci.profile`: Specify which section in oci.configFile will be used as profile settings
* `pager`: string which specifies the external command which is going to be used to display the paged output
* `passwordsFromStdin`: boolean value that indicates if the shell should read passwords from stdin instead of the tty
* `resultFormat`: controls the type of output produced for SQL results
* `sandboxDir`: default path where the sandbox plugin deploys new sandbox instances
* `showColumnTypeInfo`: display column type information in SQL mode.
* `showWarnings`: boolean value to indicate whether warnings shall be included when printing a SQL result
* `slashCommands`: boolean value, default true, to indicate whether shell commands are also accepted with a / prefix, e.g. /quit or /status, as well as with the \\ prefix
* `ssh.bufferSize` integer, default 10240 bytes, used for tunnel data transfer
* `ssh.configFile` string, default empty, custom path for SSH configuration. If not defined, the standard SSH paths will be used (`~/.ssh/config`).
* `useWizards`: read-only, boolean value to indicate if interactive prompting and wizards are enabled by default in AdminAPI and others. Use `--no-wizard` to disable.
* `verbose`: 0..4, verbose output level. If &gt;0, additional output that may help diagnose issues is printed to the screen. Larger values mean more verbose. Default is 0.

The `resultFormat` option supports the following values to modify the format of printed query results:

* `table`: tabular format with a ascii character frame (default)
* `tabbed`: tabular format with no frame, columns separated by tabs
* `vertical`: displays the outputs vertically, one line per column value
* `json`: same as json/pretty
* `ndjson`: newline delimited JSON, same as json/raw
* `json/array`: one JSON document per line, inside an array
* `json/pretty`: pretty printed JSON
* `json/raw`: one JSON document per line

## Functions

| Function | Description |
| --- | --- |
| [`set()`](#set) | Sets value of an option. |
| [`set_persist()`](#set_persist) | Sets value of an option and stores it in the configuration file. |
| [`unset()`](#unset) | Resets value of an option to default. |
| [`unset_persist()`](#unset_persist) | Resets value of an option to default and removes it from the configuration file. |

## set()

Sets value of an option.

```python
shell.options.set(optionName, value)
```

| Parameter | Description |
| --- | --- |
| `optionName` | name of the option to set. |
| `value` | new value for the option. |

## set_persist()

Sets value of an option and stores it in the configuration file.

```python
shell.options.set_persist(optionName, value)
```

| Parameter | Description |
| --- | --- |
| `optionName` | name of the option to set. |
| `value` | new value for the option. |

## unset()

Resets value of an option to default.

```python
shell.options.unset(optionName)
```

| Parameter | Description |
| --- | --- |
| `optionName` | name of the option to reset. |

## unset_persist()

Resets value of an option to default and removes it from the configuration file.

```python
shell.options.unset_persist(optionName)
```

| Parameter | Description |
| --- | --- |
| `optionName` | name of the option to reset. |
