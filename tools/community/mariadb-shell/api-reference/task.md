---
description: >-
  Follow and cancel background tasks.
---

# task

Long-running plugin functions start a background task and return its id at once instead of blocking until the work is done. This global object follows those tasks. It lists them, reads the state, progress and messages of one, and cancels one.

Each task has a type naming the plugin work it does, such as util, so the list can be narrowed to one type. Tasks live in the shell process that started them and are forgotten when it ends; a finished task is kept for an hour.

## Functions

| Function | Description |
| --- | --- |
| [`cancel()`](#cancel) | Asks a background task to stop. |
| [`get()`](#get) | Returns the state of a background task. |
| [`list()`](#list) | Lists the background tasks, oldest first. |

## cancel()

Asks a background task to stop.

```python
task.cancel(task_id)
```

| Parameter | Description |
| --- | --- |
| `task_id` | String - The id the function that started the task returned. |

The task stops as soon as its work can: what it already started outside the shell goes on there. Cancelling a task that already ended does nothing.

### Returns

The state of the task.

## get()

Returns the state of a background task.

```python
task.get(task_id[, since][, wait_ms])
```

| Parameter | Description |
| --- | --- |
| `task_id` | String - The id the function that started the task returned. |
| `since` | Integer - The next\_since of the previous call, to get only the messages reported after it. By default 0, every message. |
| `wait_ms` | Integer - Wait up to this many milliseconds, at most 30000, for news - a message or the end of the task - before returning. By default 0, return at once. |

Returns the task's status, its stages and their progress, the messages it reported after since, next\_since to pass as since on the next call, and, once it ended, its result or error.

### Returns

The state of the task.

## list()

Lists the background tasks, oldest first.

```python
task.list([task_type])
```

| Parameter | Description |
| --- | --- |
| `task_type` | String - Only the tasks of this type, such as util. By default, every type. |

Each task is listed with its id, type, kind, title, status, current stage and progress, and, once it ended, its result or error.

### Returns

A list of tasks.
