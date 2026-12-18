---
description: >-
  Validates the settings of an object at a vendor.
---

# dba.validate.vendor

## Functions

| Function | Description |
| --- | --- |
| [`object_settings()`](#object_settings) | Checks the settings to create an object with, before it is created. |

## object_settings()

Checks the settings to create an object with, before it is created.

```python
dba.validate.vendor.object_settings(vendor_name, object_type, settings[, project][, object_name])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor. |
| `object_type` | String - The standardized object type, e.g. vms. |
| `settings` | Dictionary - The settings, as dba.create.vendor.object takes them, or only those to change, as dba.update.vendor.object does. |
| `project` | String - The project to create it in, or that the object is in. |
| `object_name` | String - The name or id of the object to change. |

Checks what dba.create.vendor.object checks before it starts its task, which is the settings required and supported, the type, range and form of each value and the vendor's own rules. Then it checks them against the vendor, that the sizes, locations, images and versions named are offered, together, and that the objects named are deployed. Nothing is created.

With an object name, it checks the settings to change that object with instead, as dba.update.vendor.object does.

### Returns

A dict: valid, errors and warnings. Each problem has a message and the keys of the settings it is about.

The settings parameter accepts any key/value pair.
