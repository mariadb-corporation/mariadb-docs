---
description: >-
  A file copied to or from a host over SFTP.
---

# mysqlsh.SshTransfer

Created by SshSession.start\_upload() and start\_download(). The data moves while a thread is in wait(); poll() and cancel() may be called from any other thread.

## Functions

| Function | Description |
| --- | --- |
| [`cancel()`](#cancel) | Stops the transfer and removes what it wrote. |
| [`poll()`](#poll) | Returns the transfer's status without waiting. |
| [`wait()`](#wait) | Moves the data until the transfer is done. |

## cancel()

Stops the transfer and removes what it wrote.

```python
<SshTransfer>.cancel()
```

## poll()

Returns the transfer's status without waiting.

```python
<SshTransfer>.poll()
```

**Returns:** A dictionary with `state` (`"running"`, `"done"`, `"failed"` or `"cancelled"`), `bytesDone`, `bytesTotal`, `elapsed`, `error` and `errorCode`.

## wait()

Moves the data until the transfer is done.

```python
<SshTransfer>.wait([timeout])
```

| Parameter | Description |
| --- | --- |
| `timeout` | Seconds to wait; default None, no limit. |

**Returns:** The poll() dictionary once it finished, None on timeout.

A failed transfer raises its error. A canceled one returns with `state` `"cancelled"`.
