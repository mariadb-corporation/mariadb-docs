---
description: >-
  The option files and groups that MariaDB Shell reads at startup, the options
  that control them, and the login paths it reads from the ~/.mylogin.cnf file.
---

# Option Files and Login Paths

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-shell/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

Like the other MariaDB clients, MariaDB Shell reads default options from `my.cnf`-style option files when it starts. You can keep the connection settings that you use every day, such as the user, the socket, or the TLS files, in an option file instead of typing them each time.

## Files

On Linux and macOS, MariaDB Shell reads the following files, in this order. Files that don't exist are skipped.

1. `/etc/my.cnf`
2. `/etc/mysql/my.cnf`
3. `my.cnf` in the directory named by the `MARIADB_HOME` environment variable or, if that is unset, by `MYSQL_HOME`
4. The file named by `--defaults-extra-file`
5. `~/.my.cnf`

On Windows, MariaDB Shell looks for `my.ini` and `my.cnf` in the Windows directory, in `C:\`, and in the installation directory.

To see the list for your build, run `mariadb-shell --help`. The end of the output names the files and the groups.

The usual option-file syntax applies, including the `!include` and `!includedir` directives.

## Groups

MariaDB Shell reads options from five groups:

| Group | Purpose |
| --- | --- |
| `[mariadb-shell]` | Options for MariaDB Shell only. |
| `[mysqlsh]` | Options written for MySQL Shell. MariaDB Shell reads this group so that existing files keep working. |
| `[client]` | Options shared by all MariaDB and MySQL clients. |
| `[client-server]` | Options shared by MariaDB clients and the MariaDB server, such as `socket` and `port`. The `/etc/my.cnf` of the MariaDB RPM packages uses this group. |
| `[client-mariadb]` | Options shared by MariaDB clients, which MySQL clients don't read. |

The last three are the client groups the `mariadb` client reads too. Groups for other programs, such as `[mysql]` and `[mariadb-client]`, are ignored.

The groups don't have a priority over each other, as for the `mariadb` client. MariaDB Shell applies the options in the order in which they appear, file by file, and a later setting overrides an earlier one. If `~/.my.cnf` sets `port` in `[client]` after `[mariadb-shell]`, the `[client]` value wins. To give a MariaDB Shell setting the last word, put the `[mariadb-shell]` group at the end of the file.

{% code title="~/.my.cnf" %}
```ini
[client]
user = dba
socket = /run/mysqld/mysqld.sock

[mariadb-shell]
ssl-mode = VERIFY_IDENTITY
ssl-ca = /etc/mysql/certs/ca.pem
connect-timeout = 5000
```
{% endcode %}

With this file, `mariadb-shell --sql` connects to the local server through the socket as `dba`, and `mariadb-shell -h db1.example.com --sql` connects to `db1.example.com` over TCP with the same account and TLS settings.

## What an Option File Can Contain

MariaDB Shell treats each option from a file like a command-line option of the same name, so you can use any option that `mariadb-shell --help` lists, not only the connection options. For example, `sql` or `py` selects the startup mode. Underscores in option names are converted to dashes, so `ssl_ca` and `ssl-ca` are equivalent.

Some `mariadb` client options have other names in MariaDB Shell. The shell accepts the client's names too, in option files and on the command line, so a `[client]` group written for the `mariadb` client keeps working:

| `mariadb` client option | MariaDB Shell equivalent |
| --- | --- |
| `default-auth` | `auth-method` |
| `plugin-dir` | `mysql-plugin-dir` |
| `skip-ssl`, `ssl=0`, `disable-ssl` | `ssl-mode=DISABLED` |
| `ssl` | Nothing to change: TLS is on by default, as in the `mariadb` client. After a `skip-ssl`, it restores the SSL mode that `skip-ssl` replaced. |
| `ssl-verify-server-cert` | `ssl-mode=VERIFY_IDENTITY` |

`mariadb-shell --help` lists only the shell's own names.

`connect-timeout` keeps the unit of the group it's in. In the client groups it's in seconds, as for the `mariadb` client, so `connect_timeout = 30` in `[client]` waits 30 seconds. In `[mariadb-shell]` and `[mysqlsh]`, as on the command line and in URIs, it's in milliseconds. When a client group and a MariaDB Shell group set the same number, the shell reads it in milliseconds.

{% hint style="warning" %}
An option that MariaDB Shell doesn't know stops the startup when it's in the `[mariadb-shell]` or `[mysqlsh]` group:

```text
While processing defaults options:
mariadb-shell: unknown option --default-character-set
```

The client groups are shared with other programs, `[client-server]` even with the server, so there the shell ignores such options and starts with a warning:

```text
WARNING: Some options from the [client], [client-server] or [client-mariadb] groups of the option files are not supported by MariaDB Shell and were ignored. See the log file for details: /home/dba/.mariadb-shell/mariadb-shell.log
```

The log entry lists the ignored options. If logging is off, the warning lists them itself. To keep an option in a client group for other programs without the warning, prefix it with `loose-`, as in `loose-default-character-set = utf8mb4`. MariaDB Shell then ignores it silently.
{% endhint %}

When an option file supplies connection settings, and nothing else picks the session type, MariaDB Shell opens a classic session with them at startup.

## Precedence

Options from files have the lowest priority. Any option on the command line, including the parts of a URI, overrides the value from a file. A password from an option file is used only if the command line supplies no password and doesn't request a prompt with `-p`.

For the precedence of the command-line options among themselves, see [Connection URIs and Options](connection-uris-and-options.md#precedence).

## Controlling Which Files Are Read

The following options change which files MariaDB Shell reads. They must come before any other option on the command line.

| Option | Description |
| --- | --- |
| `--no-defaults` | Don't read any option file, except the login file `~/.mylogin.cnf`. |
| `--defaults-file=<file>` | Read only the given file. |
| `--defaults-extra-file=<file>` | Read the given file after the system-wide files and before `~/.my.cnf`. |
| `--defaults-group-suffix=<suffix>` | Also read the groups whose names end with the suffix, such as `[client_prod]` and `[mariadb-shell_prod]` for `--defaults-group-suffix=_prod`. |
| `--login-path=<name>` | Also read the group `[<name>]` from the login file. See [Login Paths](#login-paths). |
| `--no-login-paths` | Don't read the login file. |
| `--print-defaults` | Print the options that MariaDB Shell would take from the option files and the login file, and exit. It must come after the other options in this table. |

Group suffixes let you keep the settings for several environments in one file:

{% code title="~/.my.cnf" %}
```ini
[client]
user = dba

[client_prod]
host = db1.example.com
ssl-mode = VERIFY_IDENTITY

[client_test]
host = test-db.example.com
```
{% endcode %}

```sh
mariadb-shell --defaults-group-suffix=_prod --sql
```

To check what the files contribute, use `--print-defaults`. MariaDB Shell masks any password in the output as `--password=*****`.

```sh
$ mariadb-shell --defaults-group-suffix=_prod --print-defaults
mariadb-shell would have been started with the following arguments:
--user=dba --host=db1.example.com --ssl-mode=VERIFY_IDENTITY
```

## Login Paths

The login file `~/.mylogin.cnf` (on Windows, `%AppData%\MySQL\.mylogin.cnf`) holds connection settings in named groups, called login paths, with the passwords obfuscated. MariaDB Shell reads it after the option files, so its settings override theirs, and the command line still overrides both. It reads the same groups there as in the option files, `[client]` among them, and with `--login-path=<name>`, the group `[<name>]` too. With `--defaults-group-suffix`, it also reads the suffixed groups, such as `[<name>_prod]`.

```sh
mariadb-shell --login-path=prod --sql
```

The login file is read even with `--no-defaults`. To leave it out, use `--no-login-paths`. If anyone other than its owner can read or write the file, MariaDB Shell ignores it and prints a warning.

The format is the one that MySQL's `mysql_config_editor` uses, so login paths created with that tool work in MariaDB Shell. MariaDB doesn't ship `mysql_config_editor`. MariaDB Shell writes the file itself only through its credential store: on Linux, the default credential store keeps the passwords that you save in `~/.mylogin.cnf`, each in a login path named after the connection, such as `[dba@db1.example.com:3306]`. See [Credential Store](credential-store.md) and [Credential Helpers](../appendix/credential-helpers.md#the-login-path-file).

{% hint style="warning" %}
The passwords in `~/.mylogin.cnf` are obfuscated, not encrypted: anyone who can read the file can recover them. Keep the file readable only by you.
{% endhint %}

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
