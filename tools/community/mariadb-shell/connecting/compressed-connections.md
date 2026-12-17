---
description: >-
  Turn on protocol compression to reduce the data sent between MariaDB Shell
  and the server over slow or metered links.
---

# Compressed Connections

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-shell/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

Protocol compression reduces the amount of data that travels between MariaDB Shell and the server, at the cost of CPU time on both ends. It pays off on slow or metered network links, and for large result sets or bulk transfers. On a fast local network, it usually slows things down.

Compression is off by default.

## Turning Compression On

Use `-C` or `--compress` on the command line, or the `compression` connection option in a URI or a dictionary:

{% tabs %}
{% tab title="Command line" %}
```sh
mariadb-shell -C dba@db1.example.com/shop --sql
```
{% endtab %}

{% tab title="URI" %}
```text
mariadb://dba@db1.example.com/shop?compression=REQUIRED
```
{% endtab %}

{% tab title="Python" %}
```python
shell.connect({"uri": "dba@db1.example.com/shop", "compression": "REQUIRED"})
```
{% endtab %}

{% tab title="Option file" %}
```ini
[mariadb-shell]
compress
```
{% endtab %}
{% endtabs %}

<!-- help: Connection Compression -->

Connection compression is governed by the "compression" connection option. Compressed connections use zlib.

"compression" accepts following values:

* REQUIRED: connection will be established with compression enabled.
* PREFERRED: same as REQUIRED.
* DISABLED: (default) connection will be established without compression.

For convenience "compression" also accepts Boolean: 'True', 'False', '1', and '0' values which map to REQUIRED and DISABLED respectively.

<!-- /help -->

`--compress` accepts the same values as the `compression` option, in any letter case, and `-C` without a value means `REQUIRED`. Connector/C negotiates compression with the server during the handshake.

To confirm that a session is compressed, check the `Compression` session status variable:

```text
MariaDB db1.example.com:3306 ssl  SQL > SHOW SESSION STATUS LIKE 'Compression';
+---------------+-------+
| Variable_name | Value |
+---------------+-------+
| Compression   | ON    |
+---------------+-------+
```

## Algorithm and Level

MariaDB Connector/C compresses with zlib at its default level, and has no setting to choose another algorithm or level. MariaDB Shell therefore has no `compression-algorithms` or `compression-level` connection option, which MySQL Shell uses to select zstd and its level against MySQL 8.0 and later servers.

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
