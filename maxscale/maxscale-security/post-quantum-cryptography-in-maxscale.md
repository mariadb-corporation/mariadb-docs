---
description: >-
  MaxScale uses post-quantum key exchange for TLS 1.3 database connections with
  OpenSSL 3.5 or later. Learn how to enable it for the REST API with
  admin_ssl_cipher.
---

# Post-Quantum Cryptography in MaxScale

Like MariaDB Server, MaxScale links against OpenSSL. On any OS with OpenSSL 3.5.0 or newer, post-quantum cryptography for TLS 1.3 is automatically enabled. For background, see [Post-Quantum Cryptography in MariaDB TLS](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/security/encryption/data-in-transit-encryption/post-quantum-cryptography-in-mariadb-tls).

## Post-Quantum Cryptography for the REST API

Post-quantum cryptography for the REST API is not enabled by default. To enable it, set [admin\_ssl\_cipher](../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/global-settings.md#admin_ssl_cipher) in the `[maxscale]` section of `maxscale.cnf`:

{% code title="maxscale.cnf" %}
```ini
[maxscale]
admin_ssl_cipher=NORMAL:-GROUP-ALL:+GROUP-MLKEM768:+GROUP-MLKEM1024:+GROUP-SECP256R1-MLKEM768:+GROUP-SECP384R1-MLKEM1024:+GROUP-X25519-MLKEM768:+GROUP-ALL
```
{% endcode %}

Post-quantum cryptography requires that the version of GnuTLS in the OS is GnuTLS 3.8.10 or newer and that it was built with support for post-quantum cryptography.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
