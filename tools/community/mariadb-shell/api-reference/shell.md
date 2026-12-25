---
description: >-
  Gives access to general purpose functions and properties.
---

# shell

## Objects and Classes

| Name | Description |
| --- | --- |
| [`shell.options`](shell/shell-options.md) | Gives access to options impacting shell behavior. |
| [`shell.reports`](shell/shell-reports.md) | Gives access to built-in and user-defined reports. |
| [`shell.ShellContextWrapper`](shell/shell-shell-context-wrapper.md) | Holds shell context which is used by a thread, gives access to the shell context object through get\_shell(). |

## Functions

| Function | Description |
| --- | --- |
| [`add_extension_object_member()`](#add_extension_object_member) | Adds a member to an extension object. |
| [`auto_complete_sql()`](#auto_complete_sql) | Auto-completes the given SQL statement. |
| [`connect()`](#connect) | Establishes the shell global session. |
| [`create_context()`](#create_context) | Create a shell context wrapper used in multiuser environments. The returned object should be explicitly deleted when no longer needed. |
| [`create_extension_object()`](#create_extension_object) | Creates an extension object, it can be used to extend shell functionality. |
| [`create_result()`](#create_result) | Creates a ShellResult object from the given data. |
| [`delete_all_credentials()`](#delete_all_credentials) | Deletes all credentials managed by the configured helper. |
| [`delete_all_secrets()`](#delete_all_secrets) | Deletes all secrets of a group managed by the configured helper. |
| [`delete_credential()`](#delete_credential) | Deletes credential for the given URL using the configured helper. |
| [`delete_secret()`](#delete_secret) | Deletes secret for the given key using the configured helper. |
| [`disable_pager()`](#disable_pager) | Disables pager for the current scripting mode. |
| [`disconnect()`](#disconnect) | Disconnects the global session. |
| [`dump_rows()`](#dump_rows) | Formats and dumps the given resultset object to the console. |
| [`enable_pager()`](#enable_pager) | Enables pager specified in `shell.options.pager` for the current scripting mode. |
| [`get_session()`](#get_session) | Returns the global session. |
| [`list_credential_helpers()`](#list_credential_helpers) | Returns a list of strings, where each string is a name of a helper available on the current platform. |
| [`list_credentials()`](#list_credentials) | Retrieves a list of all URLs stored by the configured helper. |
| [`list_secrets()`](#list_secrets) | Retrieves a list of the keys of a group's secrets stored by the configured helper. |
| [`list_sql_handlers()`](#list_sql_handlers) | Lists the name and description of any registered SQL handlers. |
| [`list_ssh_connections()`](#list_ssh_connections) | Retrieves a list of all active SSH tunnels. |
| [`log()`](#log) | Logs an entry to the shell's log file. |
| [`open_session()`](#open_session) | Establishes and returns session. |
| [`parse_uri()`](#parse_uri) | Utility function to parse a URI string. |
| [`print()`](#print) | Prints text with a specific formatting. |
| [`prompt()`](#prompt) | Utility function to prompt data from the user. |
| [`read_secret()`](#read_secret) | Reads secret for the given key using the configured helper. |
| [`reconnect()`](#reconnect) | Reconnect the global session. |
| [`register_global()`](#register_global) | Registers an extension object as a shell global object. |
| [`register_report()`](#register_report) | Registers a new user-defined report. |
| [`register_sql_handler()`](#register_sql_handler) | Registers a custom SQL Handler to intercept and handle matching SQL statements. |
| [`set_current_schema()`](#set_current_schema) | Sets the active schema on the global session. |
| [`set_session()`](#set_session) | Sets the global session. |
| [`status()`](#status) | Shows connection status info for the shell. |
| [`store_credential()`](#store_credential) | Stores given credential using the configured helper. |
| [`store_secret()`](#store_secret) | Stores given secret using the configured helper. |
| [`unparse_uri()`](#unparse_uri) | Formats the given connection options to a URI string suitable for MariaDB Shell. |

## add_extension_object_member()

Adds a member to an extension object.

```python
shell.add_extension_object_member(object, name, member[, definition])
```

| Parameter | Description |
| --- | --- |
| `object` | The object to which the member will be added. |
| `name` | The name of the member being added. |
| `member` | The member being added. |
| `definition` | Dictionary with help information about the member. |

The name parameter must be a valid identifier, this is, it should follow the pattern \[\_\|a..z\|A..Z\](\[\_\|a..z\|A..Z\|0..9\])\*

The member parameter can be any of:

* An extension object
* A function
* Scalar values: boolean, integer, float, string
* Array
* Dictionary
* None/Null

When an extension object is added as a member, a read only property will be added into the target extension object.

When a function is added as member, it will be callable on the extension object but it will not be possible to overwrite it with a new value or function.

When any of the other types are added as a member, a read/write property will be added into the target extension object, it will be possible to update the value without any restriction.

IMPORTANT: every member added into an extensible object will be available only when the object is registered, this is, registered as a global shell object, or added as a member of another object that is already registered.

The definition parameter is an optional and can be used to define additional information for the member.

The member definition accepts the following attributes:

* brief: optional string containing a brief description of the member being added.
* details: optional array of strings containing detailed information about the member being added.

This information will be integrated into the shell help to be available through the built in help system (\\?).

When adding a function, the following attributes are also allowed on the member definition:

* parameters: a list of parameter definitions for each parameter that the function accepts.
* cli: a boolean value, false by default, indicating whether the function can also be called from the command line, as in mariadb-shell -- object function.

A parameter definition is a dictionary with the following attributes:

* name: required, the name of the parameter, must be a valid identifier.
* type: the data type of the parameter, allowed values include: string, integer, bool, float, array, dictionary, object. If not given, the parameter accepts a value of any type.
* required: a boolean value indicating whether the parameter is mandatory or optional.
* default: the value the parameter takes when it is not given.
* brief: a string with a short description of the parameter.
* details: a string array with additional details about the parameter.

The information defined on the brief and details attributes will also be added to the function help on the built in help system (\\?).

If a parameter's type is 'string' the following attribute is also allowed on the parameter definition dictionary:

* values: string array with the only values that are allowed for the parameter.

If a parameter's type is 'object' the following attributes are also allowed on the parameter definition dictionary:

* class: string defining the class of object allowed as parameter values.
* classes: string array defining multiple classes of objects allowed as parameter values.

The values for the class(es) properties must be a valid class exposed through the different APIs. For details use:

* [`\? mysql`](mysql.md)
* [`\? shellapi`](README.md)

To get the class name for a global object or a registered extension call the print function passing as parameter the object, i.e. "Shell" is the class name for the built in shell global object:

```text
mysql-js> print(shell)
<Shell>
mysql-js>
```

If a parameter's type is 'dictionary' the following attribute is also allowed on the parameter definition dictionary:

* options: list of option definition dictionaries defining the allowed options that can be passed on the dictionary parameter.

An option definition dictionary follows exactly the same rules as the parameter definition dictionary except for one: on a parameter definition dictionary, required parameters must be defined first, option definition dictionaries do not have this restriction.

## auto_complete_sql()

Auto-completes the given SQL statement.

```python
shell.auto_complete_sql(statement, options)
```

| Parameter | Description |
| --- | --- |
| `statement` | A SQL statement to be auto-completed. |
| `options` | A dictionary with the auto-completion options. |

**Returns:** A dictionary describing the auto-completion candidates.

### The following options are supported

* `serverVersion`: string (required) - Version of the server grammar, format "major.minor.patch".
* `sqlMode`: string (required) - SQL\_MODE to use.
* `statementOffset`: unsigned int (default: the last offset) - zero-based offset position of the caret in `statement`.
* `uppercaseKeywords`: bool (default: true) - Whether keywords returned in the result should be upper case.
* `filtered`: bool (default: true) - Whether explicit candidate names returned in the result should be filtered using the prefix which is being auto-completed.

### Return value

This function returns a dictionary describing candidates which can be used to auto-complete the given statement at the given caret position:

```text
{
  "context": {
    "prefix": string,
    "qualifier": list of strings,
    "references": list of dictionaries,
    "labels": list of strings,
  },
  "keywords": list of strings,
  "functions": list of strings,
  "candidates": list of strings,
}
```

where:

* `context` - context of the auto-completion operation
* `prefix` - prefix (possibly empty) that is being auto-completed
* `qualifier` - optional, one or two unquoted identifiers which were typed so far
* `references` - optional, references detected in the statement
* `labels` - optional, labels in labelled blocks
* `keywords` - optional, candidate keywords
* `functions` - optional, candidate MySQL library (runtime) functions whose names are also keywords
* `candidates` - optional, candidate DB object types

The `references` list contains dictionaries with the following keys:

* `schema` - optional, name of the schema
* `table` - name of the table referenced in the statement
* `alias` - optional, alias of the table

The `candidates` list contains one or more of the following values:

* `"schemas"` - schemas
* `"tables"` - tables
* `"views"` - views
* `"columns"` - columns
* `"internalColumns"` - columns which refer to just the given table
* `"procedures"` - stored procedures
* `"functions"` - stored functions
* `"triggers"` - triggers
* `"events"` - events
* `"engines"` - MySQL storage engines
* `"udfs"` - user defined functions
* `"runtimeFunctions"` - MySQL library (runtime) functions
* `"logfileGroups"` - logfile groups
* `"userVars"` - user variables
* `"systemVars"` - system variables
* `"tablespaces"` - tablespaces
* `"users"` - user accounts
* `"charsets"` - character sets
* `"collations"` - collations
* `"plugins"` - plugins
* `"labels"` - labels in labelled blocks

## connect()

Establishes the shell global session.

```python
shell.connect(connectionData[, password])
```

| Parameter | Description |
| --- | --- |
| `connectionData` | the connection data to be used to establish the session. |
| `password` | The password to be used when establishing the session. |

This function will establish the global session with the received connection data.

The password may be included on the `connectionData`, the optional parameter should be used only if the `connectionData` does not contain it already. If both are specified, the `password` parameter will override the password defined on the `connectionData`.

### Connection Data

The connection data may be specified in the following formats:

* A URI string
* A dictionary with the connection options

A basic URI string has the following format:

\[scheme://\]\[user\[:password\]@\]&lt;host\[:port\]\|socket&gt;\[/schema\]\[?option=value&option=value...\]

For additional information on connection data use [`\? connection`](../connecting/connection-uris-and-options.md#uri-syntax).

## create_context()

Create a shell context wrapper used in multiuser environments. The returned object should be explicitly deleted when no longer needed.

```python
shell.create_context(options)
```

| Parameter | Description |
| --- | --- |
| `options` | Dictionary that holds optional callbacks and additional options. |

**Returns:** ShellContextWrapper Wrapper around context isolating the shell scope.

This function is meant to be used only inside of the Python in new thread. It's creating a scope which will isolate logger, interrupt handlers and delegates. All the delegates can run into infinite loop if one would try to print to stdout directly from the callback functions.

* printDelegate: function (default not set) which will be called when shell function will need to print something to stdout, expected signature: None printDelegate(str, dict).
* errorDelegate: function (default not set) which will be called when shell function will need to print something to stderr, expected signature: None errorDelegate(str, dict).
* diagDelegate: function (default not set) which will be called when shell function will need to print something diagnostics, expected signature: None diagDelegate(str, dict).
* promptDelegate: function (default not set) which will be called when shell function will need to ask user for input, this should return a tuple where first arguments is boolean indicating if user did input something, and second is a user input string, expected signature: tuple&lt;bool,str&gt; promptDelegate(str, dict, dict).
* passwordDelegate: function (default not set) which will be called when shell function will need to ask user for input, this should return a tuple where first arguments is boolean indicating if user did input anything, and second is a user input string, expected signature: tuple&lt;bool,str&gt; passwordDelegate(str).
* logFile string which specifies the location for the log file for new context. If this is not specified, logs from all threads will be stored in the mariadb-shell.log file. If the file cannot be created, and exception will be thrown.

## create_extension_object()

Creates an extension object, it can be used to extend shell functionality.

```python
shell.create_extension_object()
```

An extension object is defined by adding members in it (properties and functions).

An extension object can be either added as a property of another extension object or registered as a shell global object.

An extension object is usable only when it has been registered as a global object or when it has been added into another extension object that is member in an other registered object.

## create_result()

Creates a ShellResult object from the given data.

```python
shell.create_result([data])
```

| Parameter | Description |
| --- | --- |
| `data` | Either a dictionary or a list of dictionaries with the data to be             used in the result. |

**Returns:** ShellResult object representing the given data.

A result can be created using a dictionary with the following elements (all of them optional):

* `"affectedItemsCount"` - The number of record affected by the SQL statement that produced the result.
* `"info"` - Additional information about the result.
* `"executionTime"` - The execution time of the SQL statement that produced this result.
* `"autoIncrementValue"` - the last integer auto generated id (for insert operations).
* `"warnings"` - a list of warnings associated to the Result.
* `"columns"` - a list with the columns of the Result, in order.
* `"data"` - a list of records in the Result. A record is either a dictionary, mapping column names to values, or, when "columns" is given, a list of values in the order of the columns. All the records must use the same form.

Creating a Result using an empty Dictionary is the same as creating an OK result with no data.

A column is defined either as a string with its name, or as a dictionary with the following elements:

* `"name"` - the name of the column, mandatory.
* `"type"` - one of: string, integer, float, double, decimal, json, date, time, datetime, bytes. A decimal value is a number, or a string with its exact digits, such as "1234.50".
* `"flags"` - a string with a list of flags, separated by commas or spaces: blob, timestamp, unsigned, zerofill, binary, enum, set.
* `"length"` - the length of the column.

The type, flags and length that are not given are deduced from the values of the first record.

A warning is defined as a dictionary with the following elements:

* `"level"` - holds the warning type: warning or note.
* `"code"` - integer number identifying the warning code, 0 if not given.
* `"message"` - describes the actual warning.

When defining warnings, both level and message are mandatory.

It is possible to create a multi-result Result object, to do so, instead of using a single data dictionary, provide a list of data dictionaries following the specification mentioned above.

An item of that list can also define an error instead of a result, using the following elements:

* `"error"` - the error message, mandatory.
* `"code"` - integer number identifying the error code.
* `"sqlstate"` - the SQL state of the error.

The error is raised when the multi-result Result reaches that item.

## delete_all_credentials()

Deletes all credentials managed by the configured helper.

```python
shell.delete_all_credentials()
```

**Errors:**

* Throws RuntimeError in the following scenarios:
* - if configured credential helper is invalid.
* - if deleting the credentials fails.

## delete_all_secrets()

Deletes all secrets of a group managed by the configured helper.

```python
shell.delete_all_secrets([options])
```

| Parameter | Description |
| --- | --- |
| `options` | Dictionary with options for the operation. |

The following options are supported:

* `group`: string (default: "generic") - The group whose secrets are deleted. Secrets of other groups are not affected.

### Secret groups

Every secret belongs to a group, and a key is unique only within its group. The group is selected with the `group` option: either a UUID, or "generic", the default group used when no group is given. A function only sees the secrets of the group it is given.

Groups keep the secrets of different applications or users apart, they do not protect them from each other: the group of a secret is not secret, and anyone who can read the secrets of one group can read the secrets of every group.

## delete_credential()

Deletes credential for the given URL using the configured helper.

```python
shell.delete_credential(url)
```

| Parameter | Description |
| --- | --- |
| `url` | URL of the server to delete. |

URL needs to be in the following form: `user@(host[:port]|socket)`.

**Errors:**

* Throws ValueError if URL has invalid form.
* Throws RuntimeError in the following scenarios:
* - if configured credential helper is invalid.
* - if deleting the credential fails.

## delete_secret()

Deletes secret for the given key using the configured helper.

```python
shell.delete_secret(key[, options])
```

| Parameter | Description |
| --- | --- |
| `key` | A key of the secret to delete. |
| `options` | Dictionary with options for the operation. |

The following options are supported:

* `group`: string (default: "generic") - The group of the secret.

### Secret groups

Every secret belongs to a group, and a key is unique only within its group. The group is selected with the `group` option: either a UUID, or "generic", the default group used when no group is given. A function only sees the secrets of the group it is given.

Groups keep the secrets of different applications or users apart, they do not protect them from each other: the group of a secret is not secret, and anyone who can read the secrets of one group can read the secrets of every group.

## disable_pager()

Disables pager for the current scripting mode.

```python
shell.disable_pager()
```

The current value of `shell.options.pager` option is not changed by calling this method.

This method has no effect in non-interactive mode.

## disconnect()

Disconnects the global session.

```python
shell.disconnect()
```

## dump_rows()

Formats and dumps the given resultset object to the console.

```python
shell.dump_rows(result, format)
```

| Parameter | Description |
| --- | --- |
| `result` | The resultset object to dump |
| `format` | One of table, tabbed, vertical, json, ndjson, json/raw, json/array, json/pretty. Default is table. |

**Returns:** The number of printed rows

This function shows a resultset object returned by a DB Session query in the same formats supported by the shell.

Note that the resultset will be consumed by the function.

## enable_pager()

Enables pager specified in `shell.options.pager` for the current scripting mode.

```python
shell.enable_pager()
```

All subsequent text output (except for prompts and user interaction) is going to be forwarded to the pager.

This behavior is in effect until disable\_pager() is called or current scripting mode is changed.

Changing the scripting mode has the same effect as calling disable\_pager().

If the value of `shell.options.pager` option is changed after this method has been called, the new pager will be automatically used.

If `shell.options.pager` option is set to an empty string when this method is called, pager will not be active until `shell.options.pager` is set to a non-empty string.

This method has no effect in non-interactive mode.

## get_session()

Returns the global session.

```python
shell.get_session()
```

The returned object will be either a `ClassicSession` or a **Session** object, depending on how the global session was created.

## list_credential_helpers()

Returns a list of strings, where each string is a name of a helper available on the current platform.

```python
shell.list_credential_helpers()
```

**Returns:** A list of string with names of available credential helpers.

The special values "default" and "&lt;disabled&gt;" are not on the list.

Only values on this list (plus "default" and "&lt;disabled&gt;") can be used to set the "credentialStore.helper" Shell option.

### Limitations

* The `login-path` helper cannot store the following characters: '\\0',     '0x03', '0x04', '\\n', '\\r', '0x0F', '0x11', '0x12', '0x13', '0x15',     '0x16', '0x17', '0x19', '0x1A', '0x1C', '0x7F'.
* The `keychain` helper cannot store the following characters: '\\0',     '\\n'.
* The `secret-service` helper can only store UTF-8 encoded strings.

## list_credentials()

Retrieves a list of all URLs stored by the configured helper.

```python
shell.list_credentials()
```

**Returns:** A list of URLs stored by the configured credential helper.

**Errors:**

* Throws RuntimeError in the following scenarios:
* - if configured credential helper is invalid.
* - if listing the URLs fails.

## list_secrets()

Retrieves a list of the keys of a group's secrets stored by the configured helper.

```python
shell.list_secrets([options])
```

| Parameter | Description |
| --- | --- |
| `options` | Dictionary with options for the operation. |

**Returns:** A list of keys, or a list of dictionaries if `allGroups` is set.

The following options are supported:

* `group`: string (default: "generic") - The group whose keys are listed.
* `allGroups`: bool (default: false) - List the secrets of every group. Each secret is then returned as a dictionary with the `key` and the `group` of the secret. Cannot be used together with `group`.

### Secret groups

Every secret belongs to a group, and a key is unique only within its group. The group is selected with the `group` option: either a UUID, or "generic", the default group used when no group is given. A function only sees the secrets of the group it is given.

Groups keep the secrets of different applications or users apart, they do not protect them from each other: the group of a secret is not secret, and anyone who can read the secrets of one group can read the secrets of every group.

## list_sql_handlers()

Lists the name and description of any registered SQL handlers.

```python
shell.list_sql_handlers()
```

**Returns:** A list with the information of the registered SQL Handlers.

Each element of the list is a dictionary with the following keys:

* name
* description

## list_ssh_connections()

Retrieves a list of all active SSH tunnels.

```python
shell.list_ssh_connections()
```

**Returns:** A list of active SSH tunnel connections.

## log()

Logs an entry to the shell's log file.

```python
shell.log(level, message)
```

| Parameter | Description |
| --- | --- |
| `level` | one of ERROR, WARNING, INFO, DEBUG, DEBUG2, DEBUG3 as a string |
| `message` | the text to be logged |

Only messages that have a level value equal to or lower than the active one (set via --log-level) are logged.

## open_session()

Establishes and returns session.

```python
shell.open_session([connectionData][, password])
```

| Parameter | Description |
| --- | --- |
| `connectionData` | The connection data to be used to establish   the session. If none given, duplicates the shell's active session. |
| `password` | The password to be used when establishing the session. |

**Returns:** The session object.

This function will establish the session with the received connection data.

The password may be included on the connectionData, the optional parameter should be used only if the connectionData does not contain it already. If both are specified the password parameter will override the password defined on the connectionData.

### Connection Data

The connection data may be specified in the following formats:

* A URI string
* A dictionary with the connection options

A basic URI string has the following format:

\[scheme://\]\[user\[:password\]@\]&lt;host\[:port\]\|socket&gt;\[/schema\]\[?option=value&option=value...\]

For additional information on connection data use [`\? connection`](../connecting/connection-uris-and-options.md#uri-syntax).

## parse_uri()

Utility function to parse a URI string.

```python
shell.parse_uri(uri)
```

| Parameter | Description |
| --- | --- |
| `uri` | a URI string. |

**Returns:** A dictionary containing all the elements contained on the given URI string.

Parses a URI string and returns a dictionary containing an item for each found element.

A basic URI string has the following format:

\[scheme://\]\[user\[:password\]@\]&lt;host\[:port\]\|socket&gt;\[/schema\]\[?option=value&option=value...\]

For more details about how a URI is created as well as the returned dictionary, use [`\? connection`](../connecting/connection-uris-and-options.md#uri-syntax)

## print()

Prints text with a specific formatting.

```python
shell.print(text[, type])
```

| Parameter | Description |
| --- | --- |
| `text` | The text to be printed. |
| `type` | Indicator of the formatting to be used in the printing. |

Allowed values for type include: error, warning, info, note and status.

If no type is provided, the text will be printed as info.

If an invalid type is provided, the text will be printed info and a warning will be logged.

## prompt()

Utility function to prompt data from the user.

```python
shell.prompt(message[, options])
```

| Parameter | Description |
| --- | --- |
| `message` | a string with the message to be shown to the user. |
| `options` | Dictionary with options that change the function behavior. |

**Returns:** A string value containing the result based on the user input.

This function allows creating scripts that require interaction with the user to gather data.

The options dictionary may contain the following options:

* title: a string to identify the prompt.
* description: a string list with a description of the prompt, each entry represents a paragraph.
* type: a string value to define the prompt type. Supported types include: text, password, confirm, select, fileOpen, fileSave, directory. Default value: text.
* defaultValue: defines the default value to be used in case the user accepts the prompt without providing custom information. The value of this option depends on the prompt type.
* yes: string value to overwrite the default '&Yes' option on 'confirm' prompts.
* no: string value to overwrite the default '&No' option on 'confirm' prompts.
* alt: string value to define an additional option for 'confirm' prompts.
* options: string list of options to be used in 'select' prompts.

### General Behavior

The 'title' option is not used in the Shell but it might be useful for better integration with external plugins handling prompts.

When the 'description' option is provided, each entry will be printed as a separate paragraph.

Once the description is printed, the content of the message parameter will be printed and input from the user will be required.

The value of the 'defaultValue' option and the returned value will depend on the 'type' option, as explained on the following sections.

### Open Prompts

These represent prompts without a pre-defined set of valid answers, the prompt types on this category include: text, password, fileOpen, fileSave and directory.

The 'defaultValue' on these prompts can be set to a string to be returned by the function if the user replies to the prompt with an empty string, if not defined then the prompt will accept and return the empty string.

The returned value on these prompts will be either the value set on 'defaultValue' option or the value entered by the user.

In the case of password type prompts, the data entered by the user will not be displayed on the screen.

### Confirm Prompts

The default behaviour of these prompts if to allow the user answering Yes/No questions, however, the default '&Yes' and '&No' options can be overridden through the 'yes' and 'no' options.

An additional option can be added to the prompt by defining the 'alt' option.

The 'yes', 'no' and 'alt' options are used to define the valid answers for the prompt. The ampersand (&) symbol can be used to define a single character which acts as a shortcut for the user to select the indicated answer.

i.e. using an option like: '&Yes' causes the following to be valid answers (case insensitive): 'Yes', '&Yes', 'Y'.

All the valid answers must be unique within the prompt call.

If the 'defaultValue' option is defined, it must be set equal to any of the valid prompt answers, i.e. if the 'yes', 'no' and 'alt' options are not defined, then 'defaultValue' can be set to one of '&Yes', 'Yes', 'Y', '&No', 'No' or 'N', case insensitive, otherwise, it must be set to one of the valid answers based on the values defined in the 'yes', 'no' or 'alt' options.

This prompt will be shown repeatedly until the user explicitly replies with one of the valid answers unless a 'defaultValue' is provided, which will be used in case the user replies with an empty answer.

The returned value will be the label associated to the user provided answer.

i.e. if the prompt is using the default options ('&Yes' and '&No') and the user response is 'n' the prompt function will return '&No'.

### Select Prompts

These prompts allow the user selecting an option from a pre-defined list of options.

To define the list of options to be used in the prompt the 'options' option should be used.

If the 'defaultValue' option is defined, it must be a number representing the 1 based index of the option to be selected by default.

This prompt will be shown repeatedly until the user explicitly replies with the 1 based index of the option to be selected unless a default option is pre-defined through the 'defaultValue' option.

The returned value will be the text of the selected option.

## read_secret()

Reads secret for the given key using the configured helper.

```python
shell.read_secret(key[, options])
```

| Parameter | Description |
| --- | --- |
| `key` | A key of the secret to read. |
| `options` | Dictionary with options for the operation. |

**Returns:** Secret associated with the given key.

The following options are supported:

* `group`: string (default: "generic") - The group of the secret.

### Secret groups

Every secret belongs to a group, and a key is unique only within its group. The group is selected with the `group` option: either a UUID, or "generic", the default group used when no group is given. A function only sees the secrets of the group it is given.

Groups keep the secrets of different applications or users apart, they do not protect them from each other: the group of a secret is not secret, and anyone who can read the secrets of one group can read the secrets of every group.

## reconnect()

Reconnect the global session.

```python
shell.reconnect()
```

## register_global()

Registers an extension object as a shell global object.

```python
shell.register_global(name, object[, definition])
```

| Parameter | Description |
| --- | --- |
| `name` | The name to be given to the registered global object. |
| `object` | The extension object to be registered as a global object. |
| `definition` | Dictionary containing help information about the object. |

An extension object is created with the shell.create\_extension\_object function. Once registered, the functionality it provides will be available for use.

The name parameter must comply with the following restrictions:

* It must be a valid scripting identifier.
* It can not be the name of a built in global object.
* It can not be the name of a previously registered object.

The object is available under exactly the name used to register it: no naming convention is applied to global objects.

The definition parameter is a dictionary with help information about the object being registered, it allows the following properties:

* brief: a string with a brief description of the object.
* details: a list of strings with additional information about the object.

When the object is registered, the help data on the definition parameter as well as the object members is made available through the shell built in help system. (\\?).

## register_report()

Registers a new user-defined report.

```python
shell.register_report(name, type, report[, description])
```

| Parameter | Description |
| --- | --- |
| `name` | Name of the registered report. |
| `type` | Type of the registered report, one of: 'list', 'report' or 'print'. |
| `report` | Function to be called when the report is requested. |
| `description` | Dictionary describing the report being registered. |

The `name` of the report must be unique and a valid scripting identifier. A case-insensitive comparison is used to validate the uniqueness.

The `type` of the report must be one of: 'list', 'report' or 'print'. This option specifies the expected result of calling this report as well as the output format if it is invoked using `\show` or `\watch` commands.

The `report` function is called as `Dict report(Session session, List argv, Dict options)`, without the arguments the report does not use, so give `argv` and `options` default values, such as None, for a function that works either way. The arguments are:

* session - Session object used by the report to obtain the data.
* argv - Array of strings representing additional arguments, passed only if the report accepts arguments or defines options (`argc` or `options` in the `description`).
* options - Dictionary with values for the report-specific options, passed only if the report defines options.

Each report returns a dictionary with the following keys:

* report (required) - List of JSON objects containing the report. The number and types of items in this list depend on type of the report.

The `description` dictionary may contain the following optional keys:

* brief - A string value providing a brief description of the report.
* details - A list of strings providing a detailed description of the report.
* options - A list of dictionaries describing the options accepted by the report. If this is not provided, the report does not accept any options.
* argc - A string representing the number of additional arguments accepted by the report. This string can be either: a number specifying exact number of arguments, `*` specifying zero or more arguments, two numbers separated by a '-' specifying a range of arguments or a number and `*` separated by a '-' specifying a range of arguments without an upper bound. If this is not provided, the report does not accept any additional arguments.
* examples - A list of dictionaries describing the example usage of the report.

The optional `options` list must hold dictionaries with the following keys:

* name (string, required) - Name of the option, must be a valid scripting identifier. This specifies an option name in the long form (--long) when invoking the report using `\show` or `\watch` commands or a key name of an option when calling this report as a function. Must be unique for a report.
* shortcut (string, optional) - alternate name of the option, must be an alphanumeric character. This specifies an option name in the short form (-s). The short form of an option can only be used when invoking the report using `\show` or `\watch` commands, it is not available when calling the report as a function. If this key is not specified, option will not have a short form. Must be unique for a report.
* brief (string, optional) - brief description of the option.
* details (array of strings, optional) - detailed description of the option.
* type (string, optional) - value type of the option. Allowed values are: 'string', 'bool', 'integer', 'float'. If this key is not specified it defaults to 'string'. If type is specified as 'bool', this option is a switch: if it is not specified when invoking the report it defaults to 'false'; if it's specified when invoking the report using `\show` or `\watch` commands it does not accept any value and defaults to 'true'; if it is specified when invoking the report using the function call it must have a valid value.
* required (Boolean, optional) - whether this option is required. If this key is not specified, defaults to false. If option is a 'bool' then 'required' cannot be 'true'.
* values (list of strings, optional) - list of allowed values. Only 'string' options may have this key. If this key is not specified, this option accepts any values.
* empty (Boolean, optional) - whether this option accepts empty strings. Only 'string' options may have this key. If this key is not specified, defaults to false.

The optional `examples` list must hold dictionaries with the following keys:

* description (string, required) - Description text of the example.
* args (list of strings, optional) - List of the arguments used in the example.
* options (dictionary of strings, optional) - Options used in the example.

The type of the report determines the expected result of a report invocation:

* The 'list' report returns a list of lists of values, with the first item containing the names of the columns and remaining ones containing the rows with values.
* The 'report' report returns a list with a single item.
* The 'print' report returns an empty list.

The type of the report also determines the output form when report is called using `\show` or `\watch` commands:

* The 'list' report will be displayed in tabular form (or vertical if --vertical option is used).
* The 'report' report will be displayed in YAML format.
* The 'print' report will not be formatted by Shell, the report itself will print out any output.

The registered report is can be called using `\show` or `\watch` commands in any of the scripting modes.

The registered report is also going to be available as a method of the `shell.reports` object.

Users may create custom report files in the `init.d` folder located in the Shell configuration path (by default it is `~/.mariadb-shell/init.d` in Unix and `%AppData%\MariaDB\mariadb-shell\init.d` in Windows).

Custom reports are written in Python, in files with the .py extension.

All reports registered in those files using the register\_report() method will be available when Shell starts.

**Errors:**

* Throws ValueError in the following scenarios:
* - if a report with the same name is already registered.
* - if 'name' of a report is not a valid scripting identifier.
* - if 'type' is not one of: 'list', 'report' or 'print'.
* - if 'name' of a report option is not a valid scripting identifier.
* - if 'name' of a report option is reused in multiple options.
* - if 'shortcut' of a report option is not an alphanumeric character.
* - if 'shortcut' of a report option is reused in multiple options.
* - if 'type' of a report option holds an invalid value.
* - if the 'argc' key of a 'description' dictionary holds an invalid value.

## register_sql_handler()

Registers a custom SQL Handler to intercept and handle matching SQL statements.

```python
shell.register_sql_handler(name, description, prefixes, callback)
```

| Parameter | Description |
| --- | --- |
| `name` | A name that uniquely identifies the SQL handler. |
| `description` | A brief description of the SQL extensions provided by the SQL handler. |
| `prefixes` | List of prefixes to identify the SQL statements to be processed by this handler. |
| `callback` | The function to be executed when a statement implemented on this SQL handler is identified. |

SQL statements are intercepted in user created sessions and when applicable, they are processed using the corresponding SQL Handler.

User created sessions include the MariaDB Shell Global Session and the sessions created with the different API functions available.

The function provided on the callback parameter is expected to have the following signature:

function(session, sql): \[Result\]

The Session used to execute the SQL statement will first identify if a specific SQL handler should be used to process it. If that is the case, the associated callback will be executed.

If the function returns a Result object the SQL processing will be considered complete; if no data is returned, the Session will proceed to execute the SQL statement.

The selection of a custom SQL handler for execution will be done by matching the SQL with the prefixes defined on the handler by ignoring leading white spaces and coalescing multiple white spaces between non space characters.

The callback function may return a Result object, which can be created by calling shell.create\_result.

## set_current_schema()

Sets the active schema on the global session.

```python
shell.set_current_schema(name)
```

| Parameter | Description |
| --- | --- |
| `name` | The name of the schema to be set as active. |

The active schema is the default schema of the statements run on the global session, as after `\use`.

## set_session()

Sets the global session.

```python
shell.set_session(session)
```

| Parameter | Description |
| --- | --- |
| `session` | The session object to be used as global session. |

Sets the global session using a session from a variable.

## status()

Shows connection status info for the shell.

```python
shell.status()
```

This shows the same information shown by the \\status command.

## store_credential()

Stores given credential using the configured helper.

```python
shell.store_credential(url[, password])
```

| Parameter | Description |
| --- | --- |
| `url` | URL of the server for the credential to be stored. |
| `password` | Password string or password dictionary. |

If a required password is not provided, displays a password prompt.

If a credential is already in storage, its value is overwritten.

The URL must have the form `user@(host[:port]|socket)`. A password dictionary may contain `password`.

**Errors:**

* Throws ValueError if URL has invalid form.
* Throws RuntimeError in the following scenarios:
* - if configured credential helper is invalid.
* - if storing the credential fails.

## store_secret()

Stores given secret using the configured helper.

```python
shell.store_secret(key[, value][, options])
```

| Parameter | Description |
| --- | --- |
| `key` | A key that uniquely identifies the secret. |
| `value` | Value for the given key. |
| `options` | Dictionary with options for the operation. |

If value is not provided, displays a prompt to enter the secret.

If secret with the given key is already in the storage, its value is overwritten.

The current helper is set by the `credentialStore.helper` Shell option.

The limitations of helpers on allowed characters do not apply to secrets stored by store\_secret().

The following options are supported:

* `group`: string (default: "generic") - The group to store the secret in.

### Secret groups

Every secret belongs to a group, and a key is unique only within its group. The group is selected with the `group` option: either a UUID, or "generic", the default group used when no group is given. A function only sees the secrets of the group it is given.

Groups keep the secrets of different applications or users apart, they do not protect them from each other: the group of a secret is not secret, and anyone who can read the secrets of one group can read the secrets of every group.

## unparse_uri()

Formats the given connection options to a URI string suitable for MariaDB Shell.

```python
shell.unparse_uri(options)
```

| Parameter | Description |
| --- | --- |
| `options` | a dictionary with the connection options. |

**Returns:** A URI string

This function assembles a connection string that can be used in the shell.
