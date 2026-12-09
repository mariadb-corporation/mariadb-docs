---
description: >-
  Gets what a vendor offers and the status of its objects.
---

# dba.get.vendor

## Functions

| Function | Description |
| --- | --- |
| [`object_info()`](#object_info) | Returns what of an object type a vendor offers to create. |
| [`object_settings_info()`](#object_settings_info) | Returns the settings to create an object type with, described for a dialog. |
| [`object_status()`](#object_status) | Returns the current status of one deployed vendor object. |

## object_info()

Returns what of an object type a vendor offers to create.

```python
dba.get.vendor.object_info(vendor_name, object_type[, project])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor. |
| `object_type` | String - The standardized object type, e.g. vms. |
| `project` | String - The project whose API key to use. |

For VMs the sizes (architecture, cores, RAM, disk, included traffic and prices where the vendor reports them), locations and images; for a managed MariaDB service its sizes, versions and regions; for the other types what applies to them.

### Returns

A dict of lists.

## object_settings_info()

Returns the settings to create an object type with, described for a dialog.

```python
dba.get.vendor.object_settings_info(vendor_name, object_type[, project])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor. |
| `object_type` | String - The standardized object type, e.g. vms. |
| `project` | String - The project whose API key to use. |

Every setting the vendor takes for the type, the standardized ones it supports and its own, with what a dialog needs to show and check it. That is its position, section, caption, description, type, whether it is required, its default, range and form, and whether it can be changed once the object is deployed. Where there is a choice, the values to choose from come with it, with how to show them and which apply with the other settings chosen. These are what the vendor offers, such as sizes with their resources and prices, locations and images, and what is deployed, such as networks, SSH keys and VMs.

### Returns

A dict: vendor, display\_name, object\_type, groups (the sections, in order) and settings (each setting by its key, in order). See the dba plugin's README for every attribute of a setting.

## object_status()

Returns the current status of one deployed vendor object.

```python
dba.get.vendor.object_status(vendor_name, object_type, object_name[, project])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor. |
| `object_type` | String - The standardized object type, e.g. vms. |
| `object_name` | String - The object's name or id. |
| `project` | String - The project it belongs to. |

### Returns

The object, with its current status.
