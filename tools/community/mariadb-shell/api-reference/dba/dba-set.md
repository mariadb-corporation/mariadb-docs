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
dba.set.api_key(vendor_name, key[, project])
```

| Parameter | Description |
| --- | --- |
| `vendor_name` | String - The vendor, e.g. hetzner. |
| `key` | String - The API key. |
| `project` | String - The project the key is for. Defaults to default. |

The key is stored as GUI:DBA\_API\_KEY:&lt;vendor&gt;:&lt;project&gt;, replacing the one stored before. The keys an MCP server uses for agents are stored with mcp setup instead.

### Returns

The vendor, project and secret store key. Never the API key.
