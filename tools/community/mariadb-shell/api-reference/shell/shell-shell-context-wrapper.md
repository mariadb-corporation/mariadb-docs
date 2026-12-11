---
description: >-
  Holds shell context which is used by a thread, gives access to the shell context object through get_shell().
---

# shell.ShellContextWrapper

## Properties

| Property | Description |
| --- | --- |
| `globals` | Gives access to the global objects registered on the context. |

## Functions

| Function | Description |
| --- | --- |
| [`finalize()`](#finalize) |   Explicitly finalizes the Shell Context object releasing the log file handle. |
| [`get_shell()`](#get_shell) |   Shell object in its own context |

## finalize()

  Explicitly finalizes the Shell Context object releasing the log file handle.

```python
<ShellContextWrapper>.finalize()
```

## get_shell()

  Shell object in its own context

```python
<ShellContextWrapper>.get_shell()
```

**Returns:** Shell

This function returns shell object that has its own scope.
