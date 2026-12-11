---
description: >-
  Deploy and manage local MariaDB and MySQL server sandbox instances.
---

# sandbox

A sandbox is a self-contained server deployment created under &lt;sandboxDir&gt;/&lt;port&gt;, intended only for local testing and development.

Sandbox instances are only suitable for running on the local machine and are not meant to be accessible from external networks.

Both MariaDB and MySQL servers are supported. The server binary (mariadbd or mysqld) is located on the PATH by default, or under the installation directory provided through the 'mariadbdPath' option, and its vendor is detected automatically. MariaDB data directories are initialized with mariadb-install-db; MySQL 8.0+ has no such tool, so its data directory is initialized with 'mysqld --initialize-insecure'.

## Functions

| Function | Description |
| --- | --- |
| [`delete()`](#delete) | Deletes an existing MariaDB sandbox instance on localhost. |
| [`deploy()`](#deploy) | Deploys a new MariaDB or MySQL sandbox instance on localhost. |
| [`get_path()`](#get_path) | Reports the filesystem path to a sandbox instance or one of its files. |
| [`kill()`](#kill) | Kills the process of a running MariaDB sandbox instance on localhost. |
| [`start()`](#start) | Starts an existing MariaDB sandbox instance on localhost. |
| [`stop()`](#stop) | Gracefully stops a running MariaDB sandbox instance on localhost. |
| [`vendor()`](#vendor) | Reports the server vendor ('MariaDB' or 'MySQL') for sandbox operations. |
| [`version()`](#version) | Reports the server version to be used by sandbox operations. |

## delete()

Deletes an existing MariaDB sandbox instance on localhost.

```python
sandbox.delete(port[, options])
```

| Parameter | Description |
| --- | --- |
| `port` | Integer - The port of the instance to be deleted. |
| `options` | Dictionary - Optional dictionary with options affecting the result. |

The instance must be stopped before it can be deleted.

The sandboxDir must be the one where the instance was deployed. If not specified the default sandbox directory is used.

The options parameter accepts the following options:

* sandboxDir: String - Path where the instance is located.

## deploy()

Deploys a new MariaDB or MySQL sandbox instance on localhost.

```python
sandbox.deploy(port[, options])
```

| Parameter | Description |
| --- | --- |
| `port` | Integer - The port where the new instance will listen for connections. |
| `options` | Dictionary - Optional dictionary with deployment options. |

This deploys a plain (raw) standalone instance using the server found on the PATH (or pointed to by 'mariadbdPath'), be it MariaDB or MySQL: no replication or GTID configuration is applied. The server is started, the root password is set and, by default, a root account reachable from any host is created. The instance is left running.

SSL/TLS is always enabled where the server can serve it. By default the server and the bundled clients are configured with a private certificate authority plus server and client certificates. For MariaDB these are generated into the sandbox directory, which requires the openssl command-line tool; MySQL generates its own while initializing the data directory, so no external tool is needed there. Set the 'ssl' option to false to generate none: the server then uses a self-signed certificate of its own (MariaDB 11.4 or later, and MySQL), and needs no openssl tool.

A server that cannot serve TLS that way runs without it, with a note: with 'ssl' false, a MariaDB server older than 11.4, which has no certificate of its own; and a MariaDB Windows build with wolfSSL (stock MariaDB builds; the sandbox servers this project publishes link OpenSSL), whose server-side TLS cannot complete a handshake. Pass ssl:true to generate certificates for the former; the latter cannot serve TLS at all.

To avoid repeating the expensive data directory initialization, the first deployment for a given server version creates a boilerplate under the sandbox directory; later deployments of the same version are created by copying that initialized data directory, so only separate data directories are produced. Set the MARIADB\_SANDBOX\_BOILERPLATE\_DIR environment variable to keep the boilerplates in another directory instead, which lets deployments to different sandbox directories share them.

Set the MARIADB\_SANDBOX\_NO\_SYNC environment variable to a non-empty value to deploy MariaDB instances with 'debug-no-sync', which makes DDL much faster (on macOS especially) at the cost of crash safety for everything but InnoDB. It is meant for test runs; MySQL instances ignore it.

A start and a stop script are written into the sandbox directory. They capture the absolute path to the server binary used for the deployment and reference the instance option file, so the sandbox can be started and stopped from a terminal even when the server binary is not on the PATH.

The instance listens on 127.0.0.1 only. Pass bind\_address in 'mariadbdOptions' (for example "bind\_address=\*") to make it reachable from other hosts; every root account, the remote one included, has the given password.

Sandbox instances are only suitable for deploying and running on the local machine for testing purposes and are not accessible from external networks.

The options parameter accepts the following options:

* password: String - Password for the MariaDB root user on the new instance.
* sandboxDir: String - Path where the new instance will be deployed.
* allowRootFrom: String - Host pattern for a remote root account to create. Defaults to '%'. Set to an empty string to skip creating it.
* serverId: Integer - server\_id value for the instance. Omitted by default; a plain instance does not require one.
* ssl: Bool - Whether to generate SSL certificates for the instance; false serves TLS with the server's own self-signed certificate instead, where the server makes one. Defaults to true, except for a MariaDB Windows build with wolfSSL, which cannot serve TLS.
* opensslPath: String - Path to the openssl executable, or to a directory containing it, used to generate the SSL certificates. Located in the MariaDB installation and then on the PATH by default. Ignored for MySQL, which generates its own certificates.
* mariadbdPath: String - Path to the mariadbd/mysqld binary, or to the server installation directory. Located on the PATH by default.
* mariadbdOptions: Array - Additional server configuration options to write to the \[mysqld\] section, as 'option=value' strings. These are applied after the SSL options, so they can override them.
* timeout: Integer - Seconds to wait for the instance to start listening for connections. Defaults to 60.

## get_path()

Reports the filesystem path to a sandbox instance or one of its files.

```python
sandbox.get_path(port[, path_id][, options])
```

| Parameter | Description |
| --- | --- |
| `port` | Integer - The port of an existing sandbox instance. |
| `path_id` | String - Which path to report. If omitted or empty, the sandbox home directory is returned. If "config", the path to the instance's my.cnf option file is returned. If "error", the path to the instance's error log file is returned. |
| `options` | Dictionary - Optional dictionary with options affecting the result. |

### Returns

str: The requested filesystem path.

The sandboxDir must be the one where the instance was deployed. If not specified the default sandbox directory is used. An exception is raised if no sandbox exists at the given port, or if path\_id is not one of the recognized values.

The options parameter accepts the following options:

* sandboxDir: String - Path where the instance is located.

## kill()

Kills the process of a running MariaDB sandbox instance on localhost.

```python
sandbox.kill(port[, options])
```

| Parameter | Description |
| --- | --- |
| `port` | Integer - The port of the instance to be killed. |
| `options` | Dictionary - Optional dictionary with options affecting the result. |

This forcefully terminates the server process. Use stop() for a graceful shutdown.

The sandboxDir must be the one where the instance was deployed. If not specified the default sandbox directory is used.

The options parameter accepts the following options:

* sandboxDir: String - Path where the instance is located.

## start()

Starts an existing MariaDB sandbox instance on localhost.

```python
sandbox.start(port[, options])
```

| Parameter | Description |
| --- | --- |
| `port` | Integer - The port of the instance to be started. |
| `options` | Dictionary - Optional dictionary with options affecting the result. |

The sandboxDir must be the one where the instance was deployed. If not specified the default sandbox directory is used.

The options parameter accepts the following options:

* sandboxDir: String - Path where the instance is located.
* mariadbdPath: String - Path to the mariadbd/mysqld binary, or to the MariaDB installation directory. By default the binary captured in the sandbox start script at deployment time is used, so this is only needed to point the instance at a different server binary (which also regenerates the management scripts).
* timeout: Integer - Seconds to wait for the instance to start listening for connections. Defaults to 60.

## stop()

Gracefully stops a running MariaDB sandbox instance on localhost.

```python
sandbox.stop(port[, options])
```

| Parameter | Description |
| --- | --- |
| `port` | Integer - The port of the instance to be stopped. |
| `options` | Dictionary - Optional dictionary with options affecting the result. |

The sandboxDir must be the one where the instance was deployed. If not specified the default sandbox directory is used.

The options parameter accepts the following options:

* sandboxDir: String - Path where the instance is located.
* password: String - Root password, used on Windows to authenticate the shutdown request. Ignored on other platforms, where a clean shutdown signal is sent to the server process.
* timeout: Integer - Seconds to wait for the instance to stop. Defaults to 60.

## vendor()

Reports the server vendor ('MariaDB' or 'MySQL') for sandbox operations.

```python
sandbox.vendor([port][, options])
```

| Parameter | Description |
| --- | --- |
| `port` | Integer - The port of an existing sandbox to report the vendor of. If omitted, the vendor a new deployment would use is reported instead. |
| `options` | Dictionary - Optional dictionary with options affecting the result. |

Without a port, it returns the vendor a new deployment would use: the server found on the PATH, or the one at 'mariadbdPath' when provided. With a port, it returns the vendor recorded for the existing sandbox at that port, which is the vendor its operations report.

### Returns

str: The server vendor, either "MariaDB" or "MySQL", or null when no server binary can be found and the vendor cannot be determined.

The options parameter accepts the following options:

* sandboxDir: String - Path where the instance is located.
* mariadbdPath: String - Path to the mariadbd/mysqld binary, or to the server installation directory. Used to identify the vendor when no port is given (or when an existing sandbox predates vendor recording). Located on the PATH by default.

## version()

Reports the server version to be used by sandbox operations.

```python
sandbox.version([port][, options])
```

| Parameter | Description |
| --- | --- |
| `port` | Integer - The port of an existing sandbox to report the version of. If omitted, the version a new deployment would use is reported instead. |
| `options` | Dictionary - Optional dictionary with options affecting the result. |

Without a port, it returns the version a new deployment would use: the server found on the PATH, or the one at 'mariadbdPath' when provided. With a port, it returns the version recorded for the existing sandbox at that port.

### Returns

str: The server version as major.minor.patch (for example "9.7.1" or "11.4.2"); the vendor is available through sandbox.vendor(). Returns null when no server binary can be found and the version cannot be determined.

The options parameter accepts the following options:

* sandboxDir: String - Path where the instance is located.
* mariadbdPath: String - Path to the mariadbd/mysqld binary, or to the server installation directory. Used to identify the version when no port is given (or when an existing sandbox predates version recording). Located on the PATH by default.
