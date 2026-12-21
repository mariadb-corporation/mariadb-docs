---
description: >-
  Deletes an object at a vendor.
---

# dba.delete.vendor

## Functions

| Function | Description |
| --- | --- |
| [`object()`](#object) | Starts deleting a vendor object, such as a VM, as a background task. |

## object()

Starts deleting a vendor object, such as a VM, as a background task.

```python
dba.delete.vendor.object(vendor_name, object_type, object_name[, project])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor. |
| `object_type` | String - The standardized object type, e.g. vms. |
| `object_name` | String - The object's name or id. |
| `project` | String - The project it belongs to. |

Returns the id of a task at once. Follow it with task.get(taskId). The task ends once the vendor no longer lists the object, with the object as it was and what the vendor reported as its result. Deleting a VM keeps the volumes attached to it. On the command line, the call waits for the task and returns its result.

### Returns

The task\_id and status of the task; on the command line, the object deleted and what the vendor reported.
