---
description: >-
  A command running on a host over SSH.
---

# mysqlsh.SshCommand

Created by SshSession.start(). Every method may be called from any thread. Output moves only while some thread reads, waits or polls: until then the SSH window holds the remote side back.

## Functions

| Function | Description |
| --- | --- |
| [`cancel()`](#cancel) | Kills the command's process group and closes its channel. |
| [`close_stdin()`](#close_stdin) | Sends EOF on standard input once the queued data has been sent. |
| [`poll()`](#poll) | Returns the command's status without waiting. |
| [`read_new()`](#read_new) | Returns the output that arrived since the last call. |
| [`signal()`](#signal) | Sends a signal to the command's process group. |
| [`wait()`](#wait) | Waits for the command to end, delivering output to onOutput meanwhile. |
| [`write()`](#write) | Queues data for the command's standard input. |

## cancel()

Kills the command's process group and closes its channel.

```python
<SshCommand>.cancel()
```

A thread waiting on the command returns within a fraction of a second, with `cancelled` true. Releasing a command object that is still running kills it the same way, and so does closing its session.

## close_stdin()

Sends EOF on standard input once the queued data has been sent.

```python
<SshCommand>.close_stdin()
```

## poll()

Returns the command's status without waiting.

```python
<SshCommand>.poll()
```

**Returns:** A dictionary with `running`, `exitCode`, `exitSignal`, `cancelled`, `stdoutBytes`, `stderrBytes`, `stdoutLines`, `stderrLines`, `elapsed` (seconds since the start), `lastOutputAt` (seconds since the last byte of output) and `pid` (the remote process id, also its process group).

## read_new()

Returns the output that arrived since the last call.

```python
<SshCommand>.read_new([timeout])
```

| Parameter | Description |
| --- | --- |
| `timeout` | Seconds to wait for something to arrive; default 0, None waits until something arrives or the output ends. |

**Returns:** A dictionary with stdout and stderr (bytes) and eof (true once the command ended and everything was returned).

Chunks may split lines and UTF-8 characters. With the onOutput option of start(), the output goes to the callback instead and this returns nothing.

## signal()

Sends a signal to the command's process group.

```python
<SshCommand>.signal(name)
```

| Parameter | Description |
| --- | --- |
| `name` | The signal's name, such as "TERM", "INT", "HUP" or "KILL". |

The signal is sent once, with kill(1) on the command's process group, which holds whatever the command started and works where the server refuses SSH signal requests. Only when the command's process id is not known does it go as an SSH signal request.

## wait()

Waits for the command to end, delivering output to onOutput meanwhile.

```python
<SshCommand>.wait([timeout])
```

| Parameter | Description |
| --- | --- |
| `timeout` | Seconds to wait; default None, no limit. |

**Returns:** The poll() dictionary once the command ended, None on timeout.

A non-zero exit is a result, not an error. A dropped connection raises error 54604. After cancel(), it returns with `cancelled` true.

## write()

Queues data for the command's standard input.

```python
<SshCommand>.write(data)
```

| Parameter | Description |
| --- | --- |
| `data` | Bytes or string. |

The data is sent as the command reads it, while some thread reads, waits or polls. It is never logged. Writing after the command ended does nothing.
