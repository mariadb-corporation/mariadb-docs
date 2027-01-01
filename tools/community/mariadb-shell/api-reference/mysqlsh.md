---
description: >-
  Functions for scripts and plugins: SSH sessions to other hosts, and setup for threads.
---

# mysqlsh

This module is not a global object: import it first, with import mysqlsh in Python.

open\_ssh\_session() opens an SSH session that runs commands on a host and copies files to and from it over SFTP.

thread\_init() and thread\_end() go around the work of a thread that a script starts, if that thread opens database sessions.

## Objects and Classes

| Name | Description |
| --- | --- |
| [`mysqlsh.SshCommand`](mysqlsh/mysqlsh-ssh-command.md) | A command running on a host over SSH. |
| [`mysqlsh.SshSession`](mysqlsh/mysqlsh-ssh-session.md) | An SSH connection for running commands and copying files. |
| [`mysqlsh.SshTransfer`](mysqlsh/mysqlsh-ssh-transfer.md) | A file copied to or from a host over SFTP. |

## Functions

| Function | Description |
| --- | --- |
| [`open_ssh_session()`](#open_ssh_session) | Opens an SSH session for running commands and copying files on a host. |
| [`thread_end()`](#thread_end) | Cleans up what thread\_init() set up for the current thread. |
| [`thread_init()`](#thread_init) | Prepares the current thread for opening database sessions. |

## open_ssh_session()

Opens an SSH session for running commands and copying files on a host.

```python
mysqlsh.open_ssh_session(options)
```

| Parameter | Description |
| --- | --- |
| `options` | Dictionary with the host and how to log in. |

**Returns:** An SshSession.

Nothing is read from ~/.ssh/config or ~/.ssh/known\_hosts, and nothing is ever prompted for on the terminal: secrets come from the options, from functions given in them, or from the secret store. Secrets are never logged.

The session's commands, run() and start(), need a POSIX host, such as Linux, macOS or BSD: on a Windows host they do not run.

The options are:

* `host`: string (required) - "host", "host:port" or "\[v6\]:port".
* `port`: integer - default 22.
* `user`: string - default: the local user name.
* `keyFile`: string - the private key. Without it, the keys of the ssh-agent are used (if SSH\_AUTH\_SOCK is set). On Windows that needs an agent listening on the Unix socket SSH\_AUTH\_SOCK names: the OpenSSH agent that comes with Windows is not reached.
* `passphrase`: string or function() returning a string or None - the key's passphrase, asked for only if the key needs one.
* `passphraseSecretUrl`: string - where the secret store keeps the passphrase. Default: "file:/&lt;keyFile&gt;", where the shell's SSH tunnels keep it.
* `password`: string or function() returning a string or None - for password and keyboard-interactive logins, tried after the key or agent.
* `passwordSecretUrl`: string - where the secret store keeps the password.
* `hostKey`: string - the expected host key, "SHA256:&lt;base64&gt;" as OpenSSH prints it; any other key fails with error 54603.
* `acceptNewHostKey`: bool - with no hostKey, accept the server's key; read it from the session's hostKey to store it. One of hostKey and acceptNewHostKey is required.
* `jump`: dictionary - one bastion to connect through, with the options host, port, user, keyFile, passphrase, passphraseSecretUrl, password, passwordSecretUrl, hostKey and acceptNewHostKey. Its errors carry the same codes, with messages naming the bastion.
* `connectTimeout`: float - seconds for connecting and the handshake. Default: 10. A host with several addresses (IPv6 and IPv4) has them tried in turn, each with an equal share of the time left.
* `ioTimeout`: float - seconds for any single protocol round trip (opening a channel, logging in, an SFTP request); a transfer that makes no progress for this long fails with error 54601. It never ends a command that is just quiet. Default: 60.
* `connectAttempts`: integer - attempts when the host is unreachable or times out. Default: 1.
* `retryDelay`: float - seconds between attempts. Default: 2.
* `keepaliveInterval`: float - seconds of quiet before a keepalive is sent; with TCP keepalive, a dead peer then shows as error 54604. 0 turns it off. Default: 30.
* `onStatus`: function(state, detail) - told what the connect is doing: "connecting", "retrying", "verifying\_host\_key", "authenticating", "connected"; for the bastion the same, prefixed "bastion\_".

Errors carry these codes: 54600 unreachable, 54601 timeout, 54602 authentication failed, 54603 host key mismatch, 54604 connection lost, 54605 command timeout, 54606 session closed, 54607 file exists, 54608 file not found, 54609 permission denied, 54610 other SFTP error, 54611 canceled.

## thread_end()

Cleans up what thread\_init() set up for the current thread.

```python
mysqlsh.thread_end()
```

A thread that a script starts calls thread\_init() before it opens a database session, and thread\_end() when it is done with them.

## thread_init()

Prepares the current thread for opening database sessions.

```python
mysqlsh.thread_init()
```

A thread that a script starts calls thread\_init() before it opens a database session, and thread\_end() when it is done with them.
