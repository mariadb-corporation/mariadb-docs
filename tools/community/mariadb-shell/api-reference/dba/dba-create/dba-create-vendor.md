---
description: >-
  Creates an object at a vendor.
---

# dba.create.vendor

## Functions

| Function | Description |
| --- | --- |
| [`object()`](#object) | Starts creating a vendor object, such as a VM, as a background task. |

## object()

Starts creating a vendor object, such as a VM, as a background task.

```python
dba.create.vendor.object(vendor_name, object_type, settings[, project])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor. |
| `object_type` | String - The standardized object type, e.g. vms. |
| `settings` | Dictionary - The object's settings. |
| `project` | String - The project to create it in. |

The settings of each object type are listed by dba.list.vendor.objectSupport(). Every type takes name, labels and vendor\_settings, a dict merged into the vendor's own request as is.

Creating takes minutes, a managed service far longer, so this returns the id of a task at once. Follow it with task.get(taskId), which reports the vendor's status of the object as it changes. The task ends once the object is ready to use, with the object as its result. Cancelling it with task.cancel(taskId) stops the waiting, not the vendor; delete what was created on its own.

On the command line, mariadb-shell -- dba create vendor object ..., the call waits for the task instead. It writes the vendor's statuses to stderr as they come and returns the object once it is ready, or fails with the task's error. Ctrl+C cancels the task.

### Returns

The task\_id and status of the task; on the command line, the object.

The settings parameter accepts any key/value pair.
