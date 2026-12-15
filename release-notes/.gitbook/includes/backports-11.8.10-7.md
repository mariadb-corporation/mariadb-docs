---
title: backports-11.8.10-7
---

* The [HashiCorp Key Management plugin](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/security/encryption/data-at-rest-encryption/key-management-and-encryption-plugins/hashicorp-key-management-plugin#key-rotation-and-cache-flushing) can now pick up rotated keys without a server restart ([MENT-3133](https://jira.mariadb.org/browse/MENT-3133))
  * The new `FLUSH HASHICORP_KEY_MANAGEMENT_CACHE` statement clears the plugin's key cache, so the latest key versions are fetched from the Vault server on next access; it requires the `RELOAD` privilege
  * The new [INFORMATION\_SCHEMA.HASHICORP\_KEY\_MANAGEMENT\_CACHE](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/reference/system-tables/information-schema/information-schema-tables/information-schema-hashicorp_key_management_cache) table lists the `KEY_ID` and `KEY_VERSION` of each key currently in the cache; reading it requires the `PROCESS` privilege
* The [tls\_certificate](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/reference/plugins/authentication-plugins/authentication-plugin-tls-certificate) authentication plugin authenticates an account by its TLS client certificate alone, with no password, matching the certificate subject against the account's `REQUIRE SUBJECT` clause ([MENT-3056](https://jira.mariadb.org/browse/MENT-3056))
  * In MariaDB Enterprise Server 11.8 the plugin is built in but disabled by default; enable it by adding `tls_certificate=ON` to the `[mariadb]` option group and restarting the server (it can't be loaded with `INSTALL SONAME`)
  * `SET PASSWORD` is rejected for these accounts, since they have no password

Example:

```ini
[mariadb]
tls_certificate=ON
```

```sql
CREATE USER 'alice'@'%'
  IDENTIFIED VIA tls_certificate
  REQUIRE SUBJECT '/CN=alice/O=Example Ltd/C=FI';
```

The client connects with its certificate and no password:

```bash
mariadb --user=alice \
        --ssl-ca=/etc/ssl/ca.pem \
        --ssl-cert=/etc/ssl/alice-cert.pem \
        --ssl-key=/etc/ssl/alice-key.pem
```
