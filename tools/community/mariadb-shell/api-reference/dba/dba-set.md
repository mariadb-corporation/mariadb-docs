---
description: >-
  Sets the dba plugin's configuration.
---

# dba.set

## Functions

| Function | Description |
| --- | --- |
| [`api_key()`](#api_key) | Stores the REST API key of a vendor in the shell's secret store. |

## api_key()

Stores the REST API key of a vendor in the shell's secret store.

```python
dba.set.api_key(vendor_name, key[, project][, organization])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor, e.g. hetzner. |
| `key` | String - The API key. |
| `project` | String - The project the key is for. Defaults to default. |
| `organization` | String - The id of the vendor's organization the key works in, for a key that reaches several (MariaDB Cloud's X-MDB-Org). Omitted, the key works in its default organization and an organization stored before is deleted. |

The key is stored as GUI:DBA\_API\_KEY:&lt;vendor&gt;:&lt;project&gt;, replacing the one stored before, and the organization as GUI:DBA\_ORGANIZATION:&lt;vendor&gt;:&lt;project&gt;. The keys an MCP server uses for agents are stored with mcp setup instead.

### Returns

The vendor, project and secret store key, and the organization if one was stored. Never the API key.
