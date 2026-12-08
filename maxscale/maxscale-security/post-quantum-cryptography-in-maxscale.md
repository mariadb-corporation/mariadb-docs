---
description: >-
  Post-Quantum Cryptography in MaxScale
---

# Post-Quantum Cryptography in MaxScale for Database Connections

Similar to the MariaDB server, MaxScale also links against OpenSSL. On any OS with OpenSSL 3.5.0 or newer, post-quantum cryptography for TLS 1.3 is automatically enabled. For background, see [Post-Quantum Cryptography in MariaDB TLS](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/security/encryption/data-in-transit-encryption/post-quantum-cryptography-in-mariadb-tls).

## Post-Quantum Cryptography for the REST-API

Post-quantum cryptography for the REST-API is not enabled by default in all versions. To enable post-quantum cryptography for the REST-API, set [admin\_ssl\_cipher](../maxscale-management/deployment/installation-and-configuration/maxscale-configuration-guide/global-settings.md#admin_ssl_cipher)
in the `[maxscale]` section of `maxscale.cnf`:

```
[maxscale]
admin_ssl_cipher=NORMAL:-GROUP-ALL:+GROUP-MLKEM768:+GROUP-MLKEM1024:+GROUP-MLKEM2048:+GROUP-SECP256R1-MLKEM768:+GROUP-SECP384R1-MLKEM1024:+GROUP-X25519-MLKEM768:+GROUP-ALL
```

Post-quantum cryptography requires that the version of GnuTLS in the OS is GnuTLS 3.8.10 or newer.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
