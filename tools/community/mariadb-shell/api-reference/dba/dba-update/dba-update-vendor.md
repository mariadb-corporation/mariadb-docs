---
description: >-
  Updates an object at a vendor.
---

# dba.update.vendor

## Functions

| Function | Description |
| --- | --- |
| [`object()`](#object) | Starts changing a vendor object, such as a VM, as a background task. |

## object()

Starts changing a vendor object, such as a VM, as a background task.

```python
dba.update.vendor.object(vendor_name, object_type, object_name, settings[, project])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor. |
| `object_type` | String - The standardized object type, e.g. vms. |
| `object_name` | String - The object's name or id. |
| `settings` | Dictionary - The settings to change. |
| `project` | String - The project it belongs to. |

Takes only the settings to change, with their new values. Which settings can change is what dba.get.vendor.objectSettingsInfo() marks is\_updatable. New labels replace the object's labels.

This returns the id of a task at once. Follow it with task.get(taskId). The task ends once the object is ready again, with the object as its result.

On the command line, mariadb-shell -- dba update vendor object ..., the call waits for the task instead and returns the object, or fails with the task's error. Ctrl+C cancels the task.

### Returns

The task\_id and status of the task; on the command line, the object.

The settings parameter accepts any key/value pair.
