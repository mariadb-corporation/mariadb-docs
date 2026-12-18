# HandlerSocket Installation

After MariaDB is installed, use the [INSTALL PLUGIN](../../../sql-statements/administrative-sql-statements/plugin-sql-statements/install-plugin.md) command (as the root user) to install
the HandlerSocket plugin. This command only needs to be run once, like so:

```sql
INSTALL PLUGIN handlersocket SONAME 'handlersocket.so';
```

After installing the plugin, you need to configure some settings before HandlerSocket listens for requests: its listeners don't start until the ports are set, and the ports can only be set at server startup. All [HandlerSocket configuration options](handlersocket-configuration-options.md) are placed in the `[mysqld]` section of your `my.cnf` file.

At least the [handlersocket\_port](handlersocket-configuration-options.md#handlersocket_port) and [handlersocket\_port\_wr](handlersocket-configuration-options.md#handlersocket_port_wr) options need to be set. [handlersocket\_address](handlersocket-configuration-options.md#handlersocket_address), the IP address to bind to, is optional:

```ini
handlersocket_address="127.0.0.1"
handlersocket_port="9998"
handlersocket_port_wr="9999"
```

After updating the configuration options, restart MariaDB.

Clients must authenticate with the secret set in [handlersocket\_plain\_secret](handlersocket-configuration-options.md#handlersocket_plain_secret) (and [handlersocket\_plain\_secret\_wr](handlersocket-configuration-options.md#handlersocket_plain_secret_wr) for writes). From MariaDB 10.11.19, 11.4.13, 11.8.9, 12.3.3, and 13.0.2, if you don't set it, the server generates a random secret at startup, so set it explicitly to know the value your clients need.

On the client side, to make use of the plugin you will need to install the appropriate client library (that is,  libhsclient for C++ applications and perl-Net-HandlerSocket for perl applications).

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
