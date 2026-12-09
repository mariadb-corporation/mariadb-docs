---
description: >-
  Lists what a vendor supports and has deployed.
---

# dba.list.vendor

## Functions

| Function | Description |
| --- | --- |
| [`objects()`](#objects) | Lists the deployed objects of a type at a vendor. |
| [`object_support()`](#object_support) | Lists the standardized object types the dba plugin supports. |

## objects()

Lists the deployed objects of a type at a vendor.

```python
dba.list.vendor.objects(vendor_name, object_type[, tags][, project])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor. |
| `object_type` | String - The standardized object type, e.g. vms. |
| `tags` | Only objects with these tags: a dict, a list of key=value strings or a comma-separated string of them. A key without a value matches any value. |
| `project` | String - The project to list. |

### Returns

One dict per object: object\_type, id, name, status, location, labels, created, vendor\_type and properties.

## object_support()

Lists the standardized object types the dba plugin supports.

```python
dba.list.vendor.object_support([vendor_name])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor. |

Without a vendor, every object type with its description, feature set, settings to create objects with and the vendors supporting it. With one, the types that vendor supports and the operations it supports on each.

### Returns

One dict per object type.
