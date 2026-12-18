---
description: >-
  Encrypt connections with TLS, verify the server certificate, and present a
  client certificate. Includes how each ssl-mode value behaves with MariaDB
  Connector/C.
---

# Encrypted Connections

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-shell/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

MariaDB Shell encrypts connections with TLS through MariaDB Connector/C. How it does so by default depends on the connection's scheme: a `mariadb://` connection, or one without a scheme, behaves like the `mariadb` command-line client and requires TLS with a verified server certificate; a `mysql://` connection behaves like MySQL Shell and uses TLS when the server supports it, without checking the certificate.

You set the TLS options in a URI, in a connection dictionary, on the command line, or in an option file. In a URI, encode file paths or enclose them in parentheses.

{% tabs %}
{% tab title="URI" %}
```text
mariadb://dba@db1.example.com/shop?ssl-mode=VERIFY_IDENTITY&ssl-ca=(/etc/mysql/certs/ca.pem)
```
{% endtab %}

{% tab title="Command line" %}
```sh
mariadb-shell dba@db1.example.com/shop --ssl-mode=VERIFY_IDENTITY --ssl-ca=/etc/mysql/certs/ca.pem
```
{% endtab %}

{% tab title="Python" %}
```python
shell.connect({
    "uri": "dba@db1.example.com/shop",
    "ssl-mode": "VERIFY_IDENTITY",
    "ssl-ca": "/etc/mysql/certs/ca.pem",
})
```
{% endtab %}

{% tab title="Option file" %}
```ini
[mariadb-shell]
ssl-mode = VERIFY_IDENTITY
ssl-ca = /etc/mysql/certs/ca.pem
```
{% endtab %}
{% endtabs %}

To check whether a session is encrypted, run `\status`. The `SSL` line shows the cipher and the TLS version, or `Not in use.` The prompt also shows `ssl` for an encrypted session.

## SSL Modes

<!-- help: Connection > SSL Mode -->

The ssl-mode option accepts the following values:

* DISABLED
* PREFERRED
* REQUIRED
* VERIFY\_CA
* VERIFY\_IDENTITY

With a mariadb:// URI, or none, the default requires TLS and verifies the server certificate, as the mariadb client does. PREFERRED and REQUIRED are not modes of that client: they fall back, with a warning, to the default and to TLS without a certificate check. With a mysql:// URI, the default is PREFERRED, as in MySQL Shell.

<!-- /help -->

The command-line option is `--ssl-mode`. Connector/C has no direct equivalent of this option, so MariaDB Shell maps each value onto the connector's own settings, according to the scheme.

### `mariadb://` and Connections Without a Scheme

These connections follow the `mariadb` client. A connection without a scheme includes a host given on the command line, a Python dictionary without `scheme`, and the sessions that plugins open.

| `ssl-mode` | Encryption | Server certificate | Server without TLS |
| --- | --- | --- | --- |
| Not set | Required | Verified (see [Certificate Verification](#certificate-verification)) | Fails with error 2026. |
| `DISABLED` | Off, like `mariadb --skip-ssl` | Not checked | Connects without TLS. |
| `PREFERRED` | Not a mode of the `mariadb` client: the shell warns and uses the default instead. | | |
| `REQUIRED` | Not a mode of the `mariadb` client: the shell warns and uses TLS without a certificate check instead, like `mariadb --disable-ssl-verify-server-cert`. | Not checked | Fails with error 2026. |
| `VERIFY_CA`, `VERIFY_IDENTITY` | Required | Verified | Fails with error 2026. |

A login without a password, over TCP and without `ssl-ca` or `ssl-fp`, can't prove a self-signed certificate. As the `mariadb` client does, the shell then doesn't verify the certificate and prints a warning.

### `mysql://`

These connections follow MySQL Shell.

| `ssl-mode` | Encryption | Server certificate | Server without TLS |
| --- | --- | --- | --- |
| `DISABLED` | Off | Not checked | Connects without TLS. |
| `PREFERRED` (the default) | On if the server supports it | Not checked | Connects without TLS. |
| `REQUIRED` | Required | Not checked | Fails with error 2026. |
| `VERIFY_CA`, `VERIFY_IDENTITY` | Required | Verified | Fails with error 2026. |

`mysql.get_classic_session()` uses `REQUIRED` by default for `mysql://` connections, as in MySQL Shell.

### Both Schemes

If you set `ssl-ca` or `ssl-capath` without `ssl-mode`, the connection requires TLS and verifies the server certificate against that CA: on `mysql://` as `VERIFY_CA`, as in MySQL Shell, and on `mariadb://` as the `mariadb` client does, with the host name check of `VERIFY_IDENTITY`. A connection that requires TLS fails against a server without TLS before any credentials are sent:

```text
MySQL Error 2026 (HY000): TLS/SSL error: SSL is required, but the server does not support it
```

Without TLS, passwords never travel in clear text through `caching_sha2_password` or `sha256_password`: the shell encrypts them with the server's RSA public key. It asks the server for that key, unless `server-public-key-path` (`--server-public-key-path`) names a file with a copy of it. A key received over a connection without TLS can be replaced by anyone in between, who can then read the password, so when you can't use TLS, give the key in a file:

```sh
mariadb-shell "mysql://app@db1.example.com?ssl-mode=DISABLED&server-public-key-path=(/etc/mysql/db1-public-key.pem)"
```

The server shows its key in the `Caching_sha2_password_rsa_public_key` and `Rsa_public_key` status variables. If the file can't be read, the connection fails rather than ask the server for the key. `get-server-public-key` is accepted for compatibility with MySQL Shell, but MariaDB Connector/C always asks for the key when no file is given, so `get-server-public-key=false` only gives a warning.

{% hint style="warning" %}
A mode that doesn't check the server certificate encrypts the connection but doesn't prove who is at the other end. To protect against a server impersonator, keep the `mariadb://` default or use `VERIFY_CA` or `VERIFY_IDENTITY`.
{% endhint %}

### Certificate Verification

With `VERIFY_CA`, Connector/C checks the server certificate against your certificate authority (CA), given with `ssl-ca` or `ssl-capath`: the chain, the validity period and, with `ssl-crl`, revocation. `VERIFY_IDENTITY` also checks that the host name or IP address you connect to matches the certificate, so connect with a name that appears in the server certificate's subject alternative names or common name, such as `db1.example.com`, not with an alias or an address that the certificate doesn't list. Connector/C checks no host name for `127.0.0.1`, `::1` or a socket (on Windows also for `localhost`), so there the two modes behave the same. Without `ssl-ca` or `ssl-capath`, `VERIFY_CA` checks the host name too: the certificate is then checked against the certificate authorities your system trusts, which issue certificates for any host.

You normally give the CA with `ssl-ca`. If you leave it out, which is the default for `mariadb://` connections, on either scheme Connector/C can still verify the self-signed certificate that MariaDB Server 11.4 and later generates automatically, provided that the login proves it: the server sends a value derived from the password and the certificate, and the client checks it. Only authentication plugins that work with a password hash can do that: `mysql_native_password`, `client_ed25519` and `parsec`. Logins through `caching_sha2_password`, `mysql_clear_password`, `dialog` (PAM) or `auth_gssapi_client`, logins without a password, and connections to MySQL servers, which don't send the value, need `ssl-ca` instead, or a `mysql://` URI. If verification isn't possible, the connection fails, for example:

```text
MySQL Error 2026 (HY000): TLS/SSL error: Failed to verify the server certificate
MySQL Error 2026 (HY000): TLS/SSL error: Certificate verification failure: The certificate is NOT trusted.
```

Against a MySQL server, the shell recognizes the server from its greeting and says so:

```text
MySQL Error 2026 (HY000): TLS/SSL error: self-signed certificate in certificate chain. The server is MySQL: a mariadb:// connection, the default, verifies the server certificate, which a MySQL server's self-signed certificate cannot pass. Connect with a mysql:// URI, as MySQL Shell does, or, for a certificate signed by a CA that names the server's host, give ssl-ca.
```

A MySQL server without TLS gets the same advice, with `ssl-mode=DISABLED` in place of `ssl-ca`.

To trust a self-signed certificate without a CA, including a MySQL server's, pin it; see [Certificate Pinning](#certificate-pinning).

Connector/C doesn't verify connections to `127.0.0.1` or `::1`, which it considers local, unless you give `ssl-ca` or `ssl-capath`: it then checks the certificate against that CA, but not the host name. On Linux and macOS it does verify TCP connections to the name `localhost`; on Windows it considers `localhost` local too.

### Rules for Combining Options

The certificate authority and revocation options only make sense when the server certificate is verified. If you combine `ssl-ca`, `ssl-capath`, `ssl-crl`, or `ssl-crlpath` with `ssl-mode` set to `DISABLED`, `PREFERRED`, or `REQUIRED`, MariaDB Shell refuses the connection:

```text
Invalid ssl-mode, value should be either 'verify_ca' or 'verify_identity' when any of 'ssl-ca', 'ssl-capath', 'ssl-crl' or 'ssl-crlpath' are provided.
```

## Certificate Pinning

As with the `mariadb` client, `ssl-fp` and `ssl-fplist` pin the server certificate by its fingerprint:

| Option | Description |
| --- | --- |
| `ssl-fp` | The fingerprint of the server certificate, in hexadecimal, with or without colons. Its length gives the hash: SHA-1, SHA-224, SHA-256, SHA-384 or SHA-512. |
| `ssl-fplist` | A file of accepted fingerprints, one per line. |

With either one, on both schemes:

* TLS is required. A server without TLS is refused, and a `mysql://` connection with `PREFERRED` doesn't fall back to an unencrypted one.
* Connector/C checks the fingerprint instead of the certificate authority and the host name, so a self-signed certificate, or one that doesn't name the host you connect to, is accepted when its fingerprint matches. That's also true with `VERIFY_CA` or `VERIFY_IDENTITY`: the fingerprint replaces those checks.
* A login without a password is verified too, without the warning described in [SSL Modes](#ssl-modes).
* `ssl-mode=DISABLED` together with a fingerprint is refused.

This is the practical way to trust a server's own self-signed certificate on a `mariadb://` connection: one that MariaDB Server generates for a login that can't prove it, or a MySQL server's. To get the SHA-256 fingerprint of a certificate file:

```sh
openssl x509 -in server-cert.pem -noout -fingerprint -sha256
```

```sh
mariadb-shell 'mariadb://dba@db1.example.com/shop' \
  --ssl-fp=3D:A1:7C:...:9F
```

When the fingerprint doesn't match, the connection fails:

```text
MySQL Error 2026 (HY000): TLS/SSL error: Fingerprint validation of peer certificate failed
```

## Certificate and Key Options

| Option | Description |
| --- | --- |
| `ssl-ca` | The file that contains the trusted CA certificates, in PEM format. |
| `ssl-capath` | A directory of trusted CA certificate files, in PEM format. |
| `ssl-cert` | The client certificate, in PEM format, for accounts that require one (`REQUIRE X509`, `REQUIRE SUBJECT`, or `REQUIRE ISSUER`). |
| `ssl-key` | The private key of the client certificate, in PEM format. |
| `ssl-crl` | A file of certificate revocation lists, in PEM format. |
| `ssl-crlpath` | A directory of certificate revocation list files. |
| `ssl-fp`, `ssl-fplist` | The pinned fingerprint of the server certificate, or a file of them. See [Certificate Pinning](#certificate-pinning). |

Each option exists with the same name on the command line, with two leading dashes, and in option files. In option files, you can also write the names with underscores, such as `ssl_ca`.

A connection with a client certificate:

```sh
mariadb-shell 'mariadb://app@db1.example.com/shop?ssl-mode=VERIFY_IDENTITY' \
  --ssl-ca=/etc/mysql/certs/ca.pem \
  --ssl-cert=/home/app/.certs/app-cert.pem \
  --ssl-key=/home/app/.certs/app-key.pem
```

## Protocol Versions and Ciphers

<!-- help: Connection > TLS Version -->

The tls-version option accepts TLSv1.2, TLSv1.3, or both, separated by a comma, in any letter case. TLSv1.0 and TLSv1.1 in a list are ignored with a warning; any other value makes the connection fail.

<!-- /help -->

`TLSv1.0` and `TLSv1.1` turn up in a list copied from an older server's `tls_version`. The `ssl-cipher` option takes a colon-separated list of the ciphers to allow, in OpenSSL syntax. With OpenSSL, the list also selects the TLS 1.3 cipher suites.

For example, to restrict a connection to TLS 1.2 with one cipher:

```sh
mariadb-shell dba@db1.example.com --tls-version=TLSv1.2 --ssl-cipher=ECDHE-RSA-AES128-GCM-SHA256
```

The `tls-ciphersuites` option takes a colon-separated list of TLS 1.3 cipher suites, such as `TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256`, and leaves the TLS 1.2 ciphers as they are, as in MySQL Shell. MariaDB Connector/C has a single cipher setting for both, so:

* `tls-ciphersuites` can't be combined with `ssl-cipher`;
* each name must be a TLS 1.3 cipher suite, starting with `TLS_`, and the list can't be empty. Names that OpenSSL doesn't know are skipped, as long as one is known;
* it requires a MariaDB Connector/C built with OpenSSL, as in MariaDB Shell's packages.

```sh
mariadb-shell dba@db1.example.com --tls-ciphersuites=TLS_CHACHA20_POLY1305_SHA256
```

If client and server have no protocol version or cipher in common, the connection fails with error 2026.

## Related Topics

* A sandbox instance has TLS turned on and comes with its own CA, server, and client certificates. See [Sandbox Instances](../sandbox-instances.md).

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
