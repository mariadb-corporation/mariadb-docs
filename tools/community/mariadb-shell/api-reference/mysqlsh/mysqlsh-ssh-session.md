---
description: >-
  An SSH connection for running commands and copying files.
---

# mysqlsh.SshSession

Created by open\_ssh\_session(). It stays connected until close() is called or the object is released.

Any thread may use it, and several commands and transfers may run on it at once.

Failures raise errors with these codes: 54600 unreachable, 54601 timeout, 54602 authentication failed, 54603 host key mismatch, 54604 connection lost, 54605 command timeout, 54606 session closed, 54607 file exists, 54608 file not found, 54609 permission denied, 54610 other SFTP error, 54611 canceled.

## Properties

| Property | Description |
| --- | --- |
| `host` | The host connected to. |
| `host_key` | The server's host key fingerprint, "SHA256:&lt;base64&gt;" as OpenSSH prints it. |
| `jump_host_key` | The bastion's host key fingerprint, or null without one. |
| `port` | The port connected to. |
| `user` | The user logged in as, or null for the local user name. |

## Functions

| Function | Description |
| --- | --- |
| [`chmod()`](#chmod) | Changes the permission bits of a path on the host. |
| [`chown()`](#chown) | Changes the owner of a path on the host, where the server allows it. |
| [`close()`](#close) | Closes the session and every command and transfer on it. |
| [`download_file()`](#download_file) | Copies a file from the host to a local file and waits for it. |
| [`exists()`](#exists) | Tells whether a path exists on the host. |
| [`is_open()`](#is_open) | Tells whether the session is connected. |
| [`link()`](#link) | Makes a hard link on the host over SFTP. |
| [`make_directory()`](#make_directory) | Creates a directory on the host. |
| [`read_file()`](#read_file) | Reads a whole file on the host over SFTP. |
| [`remove()`](#remove) | Removes a file on the host. |
| [`rename()`](#rename) | Renames a file on the host over SFTP. |
| [`run()`](#run) | Runs a command on the host to its end. |
| [`start()`](#start) | Starts a command on the host. |
| [`start_download()`](#start_download) | Starts copying a file from the host to a local file over SFTP. |
| [`start_upload()`](#start_upload) | Starts copying a local file to the host over SFTP. |
| [`stat()`](#stat) | Looks up a path on the host, following symbolic links. |
| [`upload_file()`](#upload_file) | Copies a local file to the host and waits for it. |
| [`write_file()`](#write_file) | Writes a whole file on the host over SFTP. |

## chmod()

Changes the permission bits of a path on the host.

```python
<SshSession>.chmod(path, mode)
```

| Parameter | Description |
| --- | --- |
| `path` | The remote path. |
| `mode` | The permission bits, such as 0o640. |

## chown()

Changes the owner of a path on the host, where the server allows it.

```python
<SshSession>.chown(path, uid, gid)
```

| Parameter | Description |
| --- | --- |
| `path` | The remote path. |
| `uid` | The numeric user id. |
| `gid` | The numeric group id. |

## close()

Closes the session and every command and transfer on it.

```python
<SshSession>.close()
```

Calls running in other threads fail with error 54606 or 54604. Closing a closed session does nothing.

## download_file()

Copies a file from the host to a local file and waits for it.

```python
<SshSession>.download_file(remotePath, localPath[, options])
```

| Parameter | Description |
| --- | --- |
| `remotePath` | The file on the host. |
| `localPath` | Where it goes locally. |
| `options` | Dictionary with the options of startDownload(). |

**Returns:** The transfer's final poll() dictionary.

## exists()

Tells whether a path exists on the host.

```python
<SshSession>.exists(path)
```

| Parameter | Description |
| --- | --- |
| `path` | The remote path. |

## is_open()

Tells whether the session is connected.

```python
<SshSession>.is_open()
```

## link()

Makes a hard link on the host over SFTP.

```python
<SshSession>.link(from, to)
```

| Parameter | Description |
| --- | --- |
| `from` | The existing remote path. |
| `to` | The new name; error 54607 if it exists. |

## make_directory()

Creates a directory on the host.

```python
<SshSession>.make_directory(path[, options])
```

| Parameter | Description |
| --- | --- |
| `path` | The remote path. |
| `options` | Dictionary with options for the directory. |

The options are:

* `mode`: integer - the permission bits, cut by the server's umask. Default: 0o755.
* `parents`: bool - create missing parents too, and do not fail if the directory exists, as mkdir -p. Default: false, an existing path fails with error 54607.

## read_file()

Reads a whole file on the host over SFTP.

```python
<SshSession>.read_file(path)
```

| Parameter | Description |
| --- | --- |
| `path` | The remote path. |

**Returns:** The file's content as bytes.

## remove()

Removes a file on the host.

```python
<SshSession>.remove(path)
```

| Parameter | Description |
| --- | --- |
| `path` | The remote path. |

## rename()

Renames a file on the host over SFTP.

```python
<SshSession>.rename(from, to[, options])
```

| Parameter | Description |
| --- | --- |
| `from` | The current remote path. |
| `to` | The new remote path. |
| `options` | Dictionary with options for the rename. |

The options are:

* `overwrite`: bool - replace an existing target, atomically where the server offers posix-rename (OpenSSH does). Default: true. With false, an existing target fails with error 54607; this is atomic where the server offers hard links (OpenSSH does).

## run()

Runs a command on the host to its end.

```python
<SshSession>.run(command[, options])
```

| Parameter | Description |
| --- | --- |
| `command` | A list of arguments, or a command line. |
| `options` | Dictionary with options for the command. |

**Returns:** A dictionary with exitCode, exitSignal, stdout and stderr (bytes).

Takes the options of start(), and:

* `stdin`: bytes or string - written to standard input, which is then closed.
* `timeout`: float - seconds the command may run; then it is killed and error 54605 is raised. Default: no limit. A command that is just quiet is never ended otherwise.

With onOutput, stdout and stderr in the result are empty. A non-zero exit is a result, not an error. Like start(), it needs a POSIX host.

## start()

Starts a command on the host.

```python
<SshSession>.start(command[, options])
```

| Parameter | Description |
| --- | --- |
| `command` | A list of arguments, or a command line. |
| `options` | Dictionary with options for the command. |

**Returns:** An SshCommand.

A list of arguments is quoted for the remote shell, so that each argument arrives unchanged, without shell expansion. A command line is run as the server runs any SSH command, through the user's login shell, and is written for that shell. The process-id report put in front of every command and the kill(1) of signal() and cancel() run through sh(1), so they work with any login shell, csh and fish included.

Commands need a POSIX host, such as Linux, macOS or BSD. On a Windows host they do not run: with its default shell, cmd.exe, they end with exit code 1 and an error from cmd.exe on stderr.

The options are:

* `env`: dictionary - environment variables, set with env(1) on the remote command line. Their values appear in the remote process list: never put secrets there; pass them on stdin or in a file with mode 0o600.
* `pty`: bool or dictionary - run on a terminal, for programs that only prompt on one. stdout and stderr are then merged into stdout. A dictionary gives term ("xterm"), cols (80), rows (24) and echo (false: what is written to stdin is not echoed back).
* `onOutput`: function(stream, data) - gets each chunk of output as it arrives, stream being "stdout" or "stderr" and data bytes. Chunks may split lines and UTF-8 characters. It is called by the thread in wait() or readNew(), never with a lock held, so it may call write() on the command. Without it, output is kept until readNew() takes it.

## start_download()

Starts copying a file from the host to a local file over SFTP.

```python
<SshSession>.start_download(remotePath, localPath[, options])
```

| Parameter | Description |
| --- | --- |
| `remotePath` | The file on the host. |
| `localPath` | Where it goes locally. |
| `options` | Dictionary with options for the copy. |

**Returns:** An SshTransfer; the data moves while a thread is in its wait().

Takes the options of startUpload(); mode is the local file's (not on Windows).

## start_upload()

Starts copying a local file to the host over SFTP.

```python
<SshSession>.start_upload(localPath, remotePath[, options])
```

| Parameter | Description |
| --- | --- |
| `localPath` | The local file. |
| `remotePath` | Where it goes on the host. |
| `options` | Dictionary with options for the copy. |

**Returns:** An SshTransfer; the data moves while a thread is in its wait().

The file is streamed with constant memory. The options are:

* `mode`: integer - the permission bits. Default: 0o600.
* `atomic`: bool - write to a temporary name in the same directory and rename it into place on success; on error or cancel the temporary file is removed. Default: true.
* `exclusive`: bool - fail with error 54607 if the target exists. With atomic, the target appears through a hard link, so only if absent.
* `onProgress`: function(done, total) - called by the waiting thread as the data moves. It may call cancel() on the transfer.

## stat()

Looks up a path on the host, following symbolic links.

```python
<SshSession>.stat(path)
```

| Parameter | Description |
| --- | --- |
| `path` | The remote path. |

**Returns:** A dictionary with type ("file", "directory", "symlink" or "other"), size, mode (the permission bits), uid, gid and mtime (seconds since the epoch); null if the path does not exist.

## upload_file()

Copies a local file to the host and waits for it.

```python
<SshSession>.upload_file(localPath, remotePath[, options])
```

| Parameter | Description |
| --- | --- |
| `localPath` | The local file. |
| `remotePath` | Where it goes on the host. |
| `options` | Dictionary with the options of startUpload(). |

**Returns:** The transfer's final poll() dictionary.

## write_file()

Writes a whole file on the host over SFTP.

```python
<SshSession>.write_file(path, data[, options])
```

| Parameter | Description |
| --- | --- |
| `path` | The remote path. |
| `data` | Bytes or string, the file's content. |
| `options` | Dictionary with options for the file. |

The options are:

* `mode`: integer - the permission bits, set before anything is written. Default: 0o600.
* `exclusive`: bool - create the file only if there is none (O\_CREAT\|O\_EXCL); otherwise error 54607 and the file is left alone.
* `atomic`: bool - write to a temporary name in the same directory and rename it into place, so the file is never seen partly written.
* `mustExist`: bool - write into the existing file, never creating it: error 54608 if it is gone. The mode is left alone.
* `truncate`: bool - with mustExist, cut the file to the new data. Default: true; false writes from offset 0 and leaves the rest.
