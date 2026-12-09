---
description: >-
  Write dumps to and load them from OCI Object Storage with the os and oci options of the utilities, or through pre-authenticated requests.
---

# OCI Object Storage

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-shell/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

<!-- help: Remote Storage > Oracle Cloud Infrastructure (OCI) Object Storage Options .. Description -->

* `osBucketName`: string (default: not set) - Name of the OCI Object Storage bucket to use. The bucket must already exist.
* `osNamespace`: string (default: not set) - Specifies the namespace where the bucket is located, if not given it will be obtained using the tenancy ID on the OCI configuration.
* `ociConfigFile`: string (default: not set) - Use the specified OCI configuration file instead of the one at the default location.
* `ociProfile`: string (default: not set) - Use the specified OCI profile instead of the default one.
* `ociAuth`: string (default: not set) - Use the specified authentication method when connecting to the OCI. Allowed values: `api_key` (used when not explicitly set), `instance_obo_user`, `instance_principal`, `resource_principal`, `security_token`.

If the `osBucketName` option is used, the specified OCI bucket is used as the file storage. Connection is established using the local OCI configuration file. The directory structure is simulated within the object name.

The `osNamespace`, `ociConfigFile`, `ociProfile` and `ociAuth` options cannot be used if the `osBucketName` option is not set or set to an empty string.

The `osNamespace` option overrides the OCI namespace obtained based on the tenancy ID from the local OCI profile.

The `ociAuth` option allows to specify the authentication method used when connecting to the OCI:

* `api_key` - API Key-Based Authentication
* `instance_obo_user` - Instance Principal Authentication with delegation token
* `instance_principal` - Instance Principal Authentication
* `resource_principal` - Resource Principal Authentication
* `security_token` - Session Token-Based Authentication

For more information please see: https://docs.oracle.com/en-us/iaas/Content/API/Concepts/sdk\_authentication\_methods.htm

<!-- /help -->

For example:

```python
util.dump_schemas(["shop"], "shop/2026-10-05", {
    "osBucketName": "db-backups",
    "ociProfile": "BACKUP",
})
```

## Where OCI Settings Come From

<!-- help: Remote Storage > Handling of OCI options .. Other environment variables -->

The OCI options are evaluated in the order of precedence, the first available value is used.

1. Location of the configuration file:
* the `ociConfigFile` option
* the `OCI_CLI_CONFIG_FILE` environment variable
* the value of `oci.configFile` Shell option (defaults to `~/.oci/config`)
2. Name of the OCI profile:
* the `ociProfile` option
* the `OCI_CLI_PROFILE` environment variable
* the value of `oci.profile` Shell option (defaults to `DEFAULT`)
3. Authentication method:
* the `ociAuth` option
* the `OCI_CLI_AUTH` environment variable
* the default value of `api_key`

### Other environment variables

It is possible to override values specified in the OCI configuration file using environment variables. When an environment variable is set, it takes precedence over the corresponding configuration file entry. This only applies to the following authentication methods:

1. API Key-Based Authentication
* `OCI_CLI_USER` environment variable - `user` entry
* `OCI_CLI_REGION` environment variable - `region` entry
* `OCI_CLI_FINGERPRINT` environment variable - `fingerprint` entry
* `OCI_CLI_KEY_CONTENT` environment variable - `key_file` entry
* `OCI_CLI_KEY_FILE` environment variable - `key_file` entry
* `OCI_CLI_PASSPHRASE` environment variable - `pass_phrase` entry
* `OCI_CLI_TENANCY` environment variable - `tenancy` entry
2. Session Token-Based Authentication
* `OCI_CLI_REGION` environment variable - `region` entry
* `OCI_CLI_KEY_FILE` environment variable - `key_file` entry
* `OCI_CLI_PASSPHRASE` environment variable - `pass_phrase` entry
* `OCI_CLI_TENANCY` environment variable - `tenancy` entry
* `OCI_CLI_SECURITY_TOKEN_FILE` environment variable - `security_token_file` entry

NOTE: When the `OCI_CLI_KEY_CONTENT` environment variable is set, it takes precedence over the `OCI_CLI_KEY_FILE` environment variable.

For more information please see: https://docs.oracle.com/en-us/iaas/Content/API/SDKDocs/clienvironmentvariables.htm

<!-- /help -->

## Pre-Authenticated Requests

<!-- help: Remote Storage > OCI Object Storage Pre-Authenticated Requests (PARs) .. Writing to a bucket or a prefix PAR -->

When using a PAR to perform an operation, the OCI configuration is not needed to execute it (the `osBucketName` option should not be set).

When using PAR to a specific file, the generated PAR URL should be used as argument for an operation. The following is a file PAR to export a table to 'tab.tsv' file at the 'dump' directory of the 'test' bucket:

```text
  https://*.objectstorage.*.oci.customer-oci.com/p/*/n/*/b/test/o/dump/tab.tsv
```

When using a bucket PAR, the generated PAR URL should be used as argument for an operation. The following is a bucket PAR to create a dump at the root directory of the 'test' bucket:

```text
  https://*.objectstorage.*.oci.customer-oci.com/p/*/n/*/b/test/o/
```

When using a prefix PAR, argument should contain the PAR URL itself and the prefix used to generate it. The following is a prefix PAR to create a dump at the 'dump' directory of the 'test' bucket. The PAR was created using 'dump' as prefix:

```text
  https://*.objectstorage.*.oci.customer-oci.com/p/*/n/*/b/test/o/dump/
```

Note that the prefix PAR URL must end with a slash, because otherwise it will be treated as a PAR to specific file.

### Reading from a PAR to specific file

The following access type is required to read from such PAR:

* Permit object reads

### Reading from a bucket or a prefix PAR

The following access types are required to read from such PAR:

* Permit object reads
* Enable object listing

### Writing to a PAR to specific file

The following access type is required to write to such PAR:

* Permit object writes

### Writing to a bucket or a prefix PAR

The following access types are required to write to such PAR:

* Permit object reads and writes
* Enable object listing

Note that read access is required in this case, because otherwise it is not possible to list the objects.

<!-- /help -->

The PAR each utility needs:

| Operation | PAR type | Required access |
| --- | --- | --- |
| Dump | Bucket or prefix | Object reads and writes, and object listing |
| Load | Bucket or prefix | Object reads, and object listing |
| Export a table | Single object | Object writes |
| Import a table | Single object | Object reads |

When a load reads through a PAR, it cannot write its progress file next to the dump, so `progressFile` is required:

```python
util.load_dump(
    "https://abc123.objectstorage.eu-frankfurt-1.oci.customer-oci.com/p/TOKEN/n/acme/b/db-backups/o/shop/",
    {"progressFile": "/var/tmp/shop-load-progress.json"},
)
```

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
