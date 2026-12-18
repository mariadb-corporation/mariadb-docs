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

Connection compression is governed by the "compression" and "compression-level" connection options. Compressed connections use zstd when the server supports it (MySQL 8.0.18 and later), and zlib otherwise (MariaDB servers).

"compression" accepts following values:

* REQUIRED: connection will only be made when the server supports compression.
* PREFERRED: shell will attempt to establish connection with compression enabled, but if the server does not support it, connection will be established without compression.
* DISABLED: (default) connection will be established without compression.

For convenience "compression" also accepts Boolean: 'True', 'False', '1', and '0' values which map to REQUIRED and DISABLED respectively.

"compression-level" expects an integer from 1 to 20 (default 3): the zstd level the server compresses its data with. It has no effect on zlib. If "compression" is not defined, a "compression-level" turns compression on.

<!-- /help -->

`--compress` accepts the same values as the `compression` option, in any letter case, and `-C` without a value means `REQUIRED`. Connector/C negotiates compression with the server during the handshake. Every MariaDB and MySQL server supports it, but a proxy in front of the server may not: with `REQUIRED` the connection then fails, with `PREFERRED` it goes on uncompressed.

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

MariaDB Connector/C chooses the algorithm itself: zstd when the server supports it (MySQL 8.0.18 and later), zlib otherwise. MariaDB servers support zlib only. MariaDB Shell therefore has no `compression-algorithms` option, which MySQL Shell uses to choose among them.

The `compression-level` option, or `--compression-level` (also spelled `--zstd-compression-level`) on the command line, sets the zstd level, from 1 to 20 (default 3), that the server compresses its data with. It has no effect on a zlib connection. When `compression` is not given, a level turns compression on as `PREFERRED`:

```sh
mariadb-shell --zstd-compression-level=10 mysql://dba@mysql1.example.com --sql
```

A MySQL server reports the algorithm and level in the `Compression_algorithm` and `Compression_level` session status variables.

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
