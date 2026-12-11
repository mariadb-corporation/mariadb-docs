---
description: >-
  Lists vendors and their objects.
---

# dba.list

## Objects and Classes

| Name | Description |
| --- | --- |
| [`dba.list.vendor`](dba-list/dba-list-vendor.md) | Lists what a vendor supports and has deployed. |

## Functions

| Function | Description |
| --- | --- |
| [`vendors()`](#vendors) | Lists the cloud vendors, optionally only those with a feature set. |

## vendors()

Lists the cloud vendors, optionally only those with a feature set.

```python
dba.list.vendors([feature_set])
```

| Parameter | Description |
| --- | --- |
| `feature_set` | String - Only the vendors implementing this feature set, ManagedService or CoreCompute. |

### Returns

One dict per vendor with its name, display\_name, feature\_sets, object\_types and api\_key\_projects (the projects an API key is stored for).
