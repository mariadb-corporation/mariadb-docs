---
description: >-
  Describe a connection with a mariadb:// URI, a Python dictionary, or
  command-line options, and learn which setting wins when they overlap.
---

# Connection URIs and Options

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-shell/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

Every connection that MariaDB Shell opens is described by the same set of connection options: who connects, to which server, how the transport is secured, and so on. You can supply these options in three forms, and mix them:

* A connection URI, such as `mariadb://dba@db1.example.com:3306/shop`. You can pass it on the command line, to `\connect`, or to Python functions such as `shell.connect()`.
* A Python dictionary, such as `{"host": "db1.example.com", "user": "dba"}`.
* Command-line options, such as `-h db1.example.com -u dba`.

## URI Syntax

<!-- help: Connection > Connection Data -->

The connection data may be specified in the following formats:

* A URI string
* A dictionary with the connection options

A basic URI string has the following format:

\[scheme://\]\[user\[:password\]@\]&lt;host\[:port\]\|socket&gt;\[/schema\]\[?option=value&option=value...\]

<!-- /help -->

Only the host, or a socket path, is required. The parts of a URI, and what MariaDB Shell uses when one is left out:

| Part | Description | Default |
| --- | --- | --- |
| `scheme` | The protocol: `mariadb` or its synonym `mysql`. Add `+ssh` to connect through an SSH tunnel. | Classic protocol |
| `user` | The database account. | Your operating system user name |
| `password` | The account password. See [Passwords](#passwords). | Prompted |
| `host` | A host name, an IPv4 address, or an IPv6 address in square brackets. In place of a host and port, you can give the path of a Unix socket file or a Windows named pipe. | `localhost` |
| `port` | The TCP port. | `3306` |
| `schema` | The default schema to select after connecting. | None |
| `option=value` | Additional connection options. See [Connection Options](#connection-options). | |

Some examples:

```text
mariadb://dba@db1.example.com:3306/shop
mariadb://dba@10.0.4.17/sakila?ssl-mode=VERIFY_IDENTITY
dba@db1.example.com
mariadb://dba@[2001:db8::17]:3307
mariadb://app@(/run/mysqld/mysqld.sock)/shop
mariadb+ssh://dba@db1.example.com
```

### Schemes

<!-- help: Connection Types > (introduction) -->

The options specified in the connection data determine the type of connection to be used.

The scheme option defines the protocol to be used on the connection, the following are the accepted values:

* mariadb: for connections using the MariaDB client-server protocol, the default.
* mysql: the same as mariadb, so that URIs written for MySQL Shell keep working.

Either scheme takes the +ssh extension, as in mariadb+ssh://user@host, to connect through an SSH tunnel to that host. The ssh-\* options of the URI then configure the tunnel.

In general, the Shell connects to the server using TCP connections, unless the connection data contains the options required to create a Unix-domain socket or Windows named pipe connection.

<!-- /help -->

Both schemes select the classic client/server protocol, which MariaDB Shell uses for every connection. You can leave the scheme out. A URI without a scheme also opens a classic session. The only difference is the local transport: a `mariadb://` or `mysql://` URI for `localhost` without a port uses the default Unix socket, while a URI without a scheme uses TCP. See [Sockets and Named Pipes](sockets-and-named-pipes.md).

For tunnels, see [SSH Tunnels](ssh-tunnels.md).

Any other scheme is rejected:

```text
Invalid URI: Invalid scheme [postgres], supported schemes include: mariadb, mysql
```

That includes `mysqlx://`: MariaDB Shell has no X Protocol support, so a `mysqlx://` URI is rejected as soon as it is read, before any password prompt.

### Passwords

You can include the password in the URI, as in `dba:S3cret@db1`, but you should avoid it. A password on the command line is visible to other users in the process list and ends up in your shell history. Instead, let MariaDB Shell prompt for it, read it from standard input with `--passwords-from-stdin`, or store it in the [credential store](credential-store.md). MariaDB Shell removes the password whenever it displays a URI.

To connect to an account that has no password without being prompted, use `--no-password` on the command line, or write an empty password, as in `dba:@db1`.

### URL Encoding

<!-- help: Connection > URL Encoding -->

URL encoded values only accept alphanumeric characters and the next symbols: -.\_~!$'()\*+;

Any other character must be URL encoded.

URL encoding is done by replacing the character being encoded by the sequence: %XX

Where XX is the hexadecimal ASCII value of the character being encoded.

If host is a literal IPv6 address it should be enclosed in "\[" and "\]" characters.

If host is a literal IPv6 address with zone ID, the '%' character separating address from the zone ID needs to be URL encoded.

<!-- /help -->

Common cases:

| Character | Encoded |
| --- | --- |
| `@` | `%40` |
| `:` | `%3A` |
| `/` | `%2F` |
| `%` | `%25` |
| `#` | `%23` |
| `,` | `%2C` |
| Space | `%20` |

For example, the account `report` with the password `p@ss:word` is written `report:p%40ss%3Aword@db1`.

File paths are the most common values that need encoding. Instead of encoding each slash, you can enclose a socket path or an option value in parentheses:

```text
mariadb://app@(/run/mysqld/mysqld.sock)/shop
mariadb://dba@db1?ssl-mode=VERIFY_CA&ssl-ca=(/etc/mysql/certs/ca.pem)
mariadb://dba@db1?ssl-mode=VERIFY_CA&ssl-ca=%2Fetc%2Fmysql%2Fcerts%2Fca.pem
```

### IPv6 Addresses

For example, with `%25` for the `%` before a zone ID:

```text
mariadb://dba@[::1]:3306
mariadb://dba@[fe80::1%25en0]:3306/shop
```

## Connection Options

Add options to the query string of a URI, separated by `&`, or use them as keys of a connection dictionary.

<!-- help: Connection Options -->

The following options are valid for use either in a URI or in a dictionary:

* ssl-mode: The SSL mode to be used in the connection.
* ssl-ca: The path to the X509 certificate authority file in PEM format.
* ssl-capath: The path to the directory that contains the X509 certificate authority files in PEM format.
* ssl-cert: The path to the SSL public key certificate file in PEM format.
* ssl-key: The path to the SSL private key file in PEM format.
* ssl-crl: The path to file that contains certificate revocation lists.
* ssl-crlpath: The path of directory that contains certificate revocation list files.
* ssl-fp: The server certificate's fingerprint, in hexadecimal (SHA-1 to SHA-512). Requires TLS, and is checked instead of the certificate authority and the host name.
* ssl-fplist: The path to a file with the accepted server certificate fingerprints, one per line. Requires TLS, and is checked instead of the certificate authority and the host name.
* ssl-cipher: The list of permissible encryption ciphers. With OpenSSL, the list also selects the TLS v1.3 cipher suites. Cannot be combined with tls-ciphersuites.
* tls-version: List of protocols permitted for secure connections.
* tls-ciphersuites: List of TLS v1.3 ciphers to use. Requires OpenSSL.
* auth-method: Authentication method.
* enable-cleartext-plugin: Allow mysql\_clear\_password, which sends the password unencrypted, on a mysql:// connection. Boolean option, default value "false".
* get-server-public-key: Accepted for compatibility. The public key the server requires for RSA key pair-based password exchange is always requested from the server, unless server-public-key-path gives a copy of it.
* server-public-key-path: The path name to a file containing a client-side copy of the public key required by the server for RSA key pair-based password exchange. Used by the sha256\_password and caching\_sha2\_password authentication plugins on a connection without TLS.
* connect-timeout: The connection timeout in milliseconds. If not provided a default timeout of 10 seconds will be used. Specifying a value of 0 disables the connection timeout.
* compression: Enable compression in client/server protocol.
* compression-level: Use this zstd compression level in the client/server protocol.
* connection-attributes: List of connection attributes to be registered at the PERFORMANCE\_SCHEMA connection attributes tables.
* local-infile: Enable/disable LOAD DATA LOCAL INFILE.
* init-command: An SQL statement to execute after connecting to the server, and again after a reconnection. If it fails, so does the connection.
* net-buffer-length: The buffer size for TCP/IP and socket communication.
* client-interactive: Enable/disable interactive mode for the session.
* can-handle-expired-passwords: Enable handling of expired account passwords.

When these options are defined in a URI, their values must be URL encoded.

The following options are also valid when a dictionary is used:

### Base Connection Options

* uri: a URI string.
* scheme: the protocol to be used on the connection.
* user: the user name to be used on the connection.
* password: the password. If omitted or set to `null`, a stored password is used if available; otherwise, it is prompted for.
* no-password: if `true`, sets an empty password and prevents prompting for it.
* host: the hostname or IP address to be used on the connection.
* port: the port to be used in a TCP connection.
* socket: the socket file name to be used on a connection through unix sockets.
* schema: the schema to be selected once the connection is done.

### SSH Tunnel Connection Options

* ssh: a SSHURI string used when SSH tunnel is required.
* ssh-password: the password the be used on the SSH connection.
* ssh-identity-file: the key file to be used on the SSH connection.
* ssh-identity-file-password: the SSH key file password.
* ssh-config-file: the SSH configuration file, default is the value of shell.options\['ssh.configFile'\]

{% hint style="warning" %}
The connection options have precedence over options specified in the connection options uri
{% endhint %}

The connection options are case insensitive and can only be defined once.

If an option is defined more than once, an error will be generated.

<!-- /help -->

Where the options are explained in more detail:

* `ssl-*` and `tls-version`: [Encrypted Connections](encrypted-connections.md).
* `connect-timeout`: its default is the `connectTimeout` shell option, 10 seconds unless you change it.
* `compression`: [Compressed Connections](compressed-connections.md).
* `connection-attributes`, `local-infile`, `auth-method` and `enable-cleartext-plugin`: the sections below.
* The `ssh` options, which are valid only with a `+ssh` scheme: [SSH Tunnels](ssh-tunnels.md).

### Connection Attributes

<!-- help: Connection Attributes -->

Connection attributes are key-value pairs to be sent to the server at connect time. They are stored at the following PERFORMANCE\_SCHEMA tables:

* session\_account\_connect\_attrs: attributes for the current session, and other sessions associated with the session account.
* session\_connect\_attrs: attributes for all sessions.

These attributes should be defined when creating a session and are immutable during the life-time of the session.

To define connection attributes on a URI, the connection-attributes should be defined as part of the URI as follows:

root@localhost:port/schema?connection-attributes=\[att1=value1,att2=val2,...\]

Note that the characters used for the attribute name and value must follow the URI standard, this is, if the character is not allowed it must be percent encoded.

To define connection attributes when creating a session using a dictionary the connection-attributes option should be defined, its value can be set in the following formats:

* Array of "key=value" pairs.
* Dictionary containing the key-value pairs.

Note that the connection-attribute values are expected to be strings, if other data type is used in the dictionary, the string representation of the used data will be stored on the database.

<!-- /help -->

MariaDB Shell also sends attributes that identify the client, such as `program_name` with the value `mariadb-shell`. MariaDB Server stores attributes only if the Performance Schema is enabled. Add your own to tag the sessions of a job or an application, for example in a URI:

```text
mariadb://etl@db1/shop?connection-attributes=[job=nightly-load,team=data]
```

Or in a dictionary:

```python
session = shell.open_session({
    "uri": "etl@db1/shop",
    "connection-attributes": {"job": "nightly-load", "batch": 42},
})
```

To check the attributes of your own session:

```sql
SELECT ATTR_NAME, ATTR_VALUE
FROM performance_schema.session_connect_attrs
WHERE PROCESSLIST_ID = CONNECTION_ID();
```

To stop MariaDB Shell from sending its own attributes, set `connection-attributes=false`. Connector/C still sends its built-in attributes, such as `_client_name` and `_os`.

### Local Data Loading

The `local-infile` option controls whether the client lets the server read files from your machine for `LOAD DATA LOCAL INFILE`. Without it, MariaDB Shell does what the `mariadb` client does: MariaDB Connector/C allows the statement, as long as the server's `local_infile` system variable is `ON`, but sends a file only when the server asks for it right after a statement that starts with `LOAD`. A server that asks for a file at any other time is refused, which protects you from a server that tries to read your files. A statement that starts with a comment isn't recognized as a `LOAD` statement, and fails with error 2000, `Load data local infile forbidden`.

Setting the option to `true` or `1` allows every file request, as `--local-infile` does for the `mariadb` client, so use it only with servers you trust. To refuse all such requests, set it to `false` or `0`:

```sh
mariadb-shell 'mariadb://dba@db1/shop?local-infile=0'
mariadb-shell --local-infile=0 dba@db1/shop
```

With local loading turned off, the statement fails with error 4166, `The used command is not allowed because the MariaDB server or client has disabled the local infile capability`.

### Authentication Plugins

<!-- help: Connection > Authentication method -->

The name of the authentication plugin the login starts with, for example client\_ed25519. The server can switch the login to another plugin.

<!-- /help -->

MariaDB Shell logs in with whichever authentication plugin the account uses; you only give the password. `mysql_native_password` is built in. The other client plugins are loaded from `lib/mariadb/plugins` in the installation directory, or from the directory set by `--mysql-plugin-dir` or the `mysqlPluginDir` shell option.

| Account plugin (`IDENTIFIED VIA`) | Client plugin |
| --- | --- |
| `mysql_native_password` | Built in |
| `ed25519` | `client_ed25519` |
| `parsec` | `parsec` |
| `pam` | `dialog` (built in), or `mysql_clear_password` when the server sets `pam_use_cleartext_plugin` |
| `gssapi` | `auth_gssapi_client`. On Linux it uses the system Kerberos libraries (`libgssapi_krb5.so.2`, from the `krb5-libs` or `libgssapi-krb5-2` package). It logs in with your Kerberos ticket, so with `auth-method=auth_gssapi_client` MariaDB Shell doesn't ask for a password. |
| `caching_sha2_password`, `sha256_password` | `caching_sha2_password`, `sha256_password` |

With `dialog`, the server can ask more than the password, for example a one-time code, or the password again after a wrong one. MariaDB Shell answers the first password question with the password you gave and asks you the other questions the way it asks for a password: at its prompt, or as prompt objects in JSON output (`--json`).

If a client plugin is missing, the login fails with `Plugin <name> could not be loaded`. MySQL Shell's own client plugins, `authentication_kerberos_client`, `authentication_ldap_sasl_client`, `authentication_oci_client` and `authentication_openid_connect_client`, are not included: naming one in `auth-method` is an error. For Kerberos with MariaDB Server, use `auth_gssapi_client`.

#### Plugins That Send the Password Unencrypted

`mysql_clear_password` and `dialog` (used for PAM) send the password as plain text, which someone between the client and the server could read. The server decides which plugin a login uses; `auth-method` only picks the one the client starts with. So MariaDB Shell refuses them where the password could be exposed, also when the server asks for them:

* A `mariadb://` connection, or one without a scheme, behaves like the `mariadb` client. It allows them when the server certificate is verified (with `ssl-ca`), over a socket or named pipe, to `127.0.0.1` or `::1`, and with `ssl-mode` `REQUIRED` or `DISABLED`, which you choose deliberately. Against a self-signed certificate that the login can't prove through the password, the connection fails:

  ```text
  DBError 2026 (HY000): TLS/SSL error: Failed to verify the server certificate. The login uses an authentication plugin that cannot prove the server's self-signed certificate through the password, such as dialog (PAM), mysql_clear_password, caching_sha2_password or auth_gssapi_client. Give ssl-ca to verify the certificate, connect through a socket, or use ssl-mode=REQUIRED to skip the check.
  ```

* A `mysql://` connection behaves like MySQL Shell. It allows them only when you ask for them: with `auth-method` naming the plugin and `ssl-mode` `REQUIRED` or stricter, or a socket, or for `mysql_clear_password`, with `enable-cleartext-plugin`:

  ```sh
  mariadb-shell 'mysql://pam_user@db1:3306?auth-method=dialog&ssl-mode=REQUIRED'
  mariadb-shell --enable-cleartext-plugin 'mysql://ldap_user@db1:3306'
  ```

## Connection Dictionaries

In Python, any function that takes connection data also accepts a dictionary. Besides the [connection options](#connection-options), a dictionary accepts the following keys:

| Key | Description |
| --- | --- |
| `uri` | A URI to start from. The other keys add to it or override its parts. |
| `scheme` | `mariadb`, `mysql`, `mariadb+ssh`, or `mysql+ssh`. |
| `user` | The database account. |
| `password` | The account password. |
| `host` | The host name or IP address. |
| `port` | The TCP port, as an integer. |
| `socket` | The path of a Unix socket file, or the name of a Windows named pipe. |
| `schema` | The default schema. |

A dictionary also accepts the older SSH keys `ssh`, `ssh-password`, `ssh-identity-file`, `ssh-identity-file-password`, and `ssh-config-file`. See [SSH Tunnels](ssh-tunnels.md#the-older-ssh-options).

```python
shell.connect({
    "host": "db1.example.com",
    "port": 3306,
    "user": "dba",
    "schema": "shop",
    "ssl-mode": "VERIFY_IDENTITY",
    "ssl-ca": "/etc/mysql/certs/ca.pem",
})
```

When a dictionary contains both `uri` and a key for the same setting, the key wins. The following call connects to port 3307:

```python
shell.connect({"uri": "dba@db1.example.com:3306", "port": 3307})
```

## Parsing and Building URIs

`shell.parse_uri()` splits a URI into a dictionary, and `shell.unparse_uri()` assembles a URI from a dictionary. Both are useful in scripts that store or rewrite connection data.

```text
MariaDB localhost:3306 ssl  Py > shell.parse_uri("mariadb://dba:p%40ss@db1.example.com/shop?ssl-mode=VERIFY_IDENTITY&connect-timeout=3000")
{"connect-timeout": 3000, "host": "db1.example.com", "password": "p@ss", "schema": "shop", "scheme": "mariadb", "ssl-mode": "VERIFY_IDENTITY", "user": "dba"}

MariaDB localhost:3306 ssl  Py > shell.unparse_uri({"scheme": "mariadb", "user": "app user", "host": "::1", "port": 3306, "ssl-mode": "REQUIRED"})
mariadb://app%20user@[::1]:3306?ssl-mode=REQUIRED
```

`shell.unparse_uri()` encodes the values for you. A tunnel URI survives the round trip: `shell.unparse_uri(shell.parse_uri(uri))` returns the same `mariadb+ssh://` URI.

## Command-Line Options

You can pass a URI as the first argument of `mariadb-shell`, or with `--uri`, and you can describe or adjust the connection with individual options.

| Option | Description |
| --- | --- |
| `URI`, `--uri=<uri>` | The connection URI. |
| `-h`, `--host=<name>` | The host. |
| `-P`, `--port=<port>` | The TCP port. |
| `-S`, `--socket[=<path>]` | Connect through a Unix socket file, or a named pipe on Windows. Without a value, the default socket is used. |
| `-u`, `--user=<name>` | The database account. |
| `-p` | Prompt for the password. |
| `--password[=<password>]` | The password. With an empty value, MariaDB Shell connects without a password. |
| `--no-password` | Connect without a password and don't prompt for one. |
| `--passwords-from-stdin` | Read passwords from standard input instead of the terminal. |
| `-D`, `--schema=<name>`, `--database=<name>` | The default schema. |
| `--connect-timeout=<ms>` | The connection timeout, in milliseconds. In a client group of an option file, such as `[client]`, it's in seconds, as for the `mariadb` client. See [Option Files and Login Paths](option-files-and-login-paths.md). |
| `-C`, `--compress[=<value>]` | Protocol compression. See [Compressed Connections](compressed-connections.md). |
| `--local-infile[=<bool>]` | Allow or refuse `LOAD DATA LOCAL INFILE`. |
| `--ssl-mode`, `--ssl-ca`, `--ssl-capath`, `--ssl-cert`, `--ssl-key`, `--ssl-crl`, `--ssl-crlpath`, `--ssl-fp`, `--ssl-fplist`, `--ssl-cipher`, `--tls-version`, `--tls-ciphersuites` | TLS settings. See [Encrypted Connections](encrypted-connections.md). |
| `--ssh`, `--ssh-identity-file`, `--ssh-config-file` | An SSH tunnel. See [SSH Tunnels](ssh-tunnels.md). |
| `--credential-store-helper`, `--save-passwords` | The credential store. See [Credential Store](credential-store.md). |

Examples:

{% tabs %}
{% tab title="URI" %}
```sh
mariadb-shell mariadb://dba@db1.example.com:3306/shop --sql
```
{% endtab %}

{% tab title="Individual options" %}
```sh
mariadb-shell -h db1.example.com -P 3306 -u dba -D shop --sql
```
{% endtab %}

{% tab title="Script without a prompt" %}
```sh
printf '%s\n' "$DB_PASSWORD" | mariadb-shell --passwords-from-stdin \
  mariadb://report@db1.example.com/shop --sql -e "SELECT COUNT(*) FROM orders"
```
{% endtab %}
{% endtabs %}

## Precedence

When several sources describe the same setting, MariaDB Shell applies the following rules:

1. Option files are read first and have the lowest priority. See [Option Files and Login Paths](option-files-and-login-paths.md).
2. Command-line options are processed from left to right, and a later option overrides an earlier one. A URI is treated like one option that sets all of its parts. It also resets the port, socket, and schema, even if the URI leaves them out.

   As a result, an option after the URI overrides the URI, and an option before it does not. In the first command, MariaDB Shell connects to port 3307. In the second, it connects to port 3306, the default, because the URI resets the port:

   ```sh
   mariadb-shell dba@db1.example.com -P 3307
   mariadb-shell -P 3307 dba@db1.example.com
   ```
3. In a connection dictionary, an explicit key overrides the same part of the `uri` key.
4. The `password` argument of `shell.connect()` and `shell.open_session()` overrides a password in the connection data.

## Related Shell Options

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `connectTimeout` | float | `10` | The default connection timeout for shell sessions, in seconds. The `connect-timeout` connection option overrides it for one connection. |
| `ssh.configFile` | string | empty | The default OpenSSH configuration file for tunnels. |
| `credentialStore.helper` | string | `default` | The helper that stores passwords. |

For all shell options, see [Configuration Options](../customizing/configuration-options.md).

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
