---
description: >-
  Write dumps to and load them from Azure Blob Storage with the azure options of the utilities.
---

# Azure Blob Storage

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-shell/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

<!-- help: Remote Storage > Azure Blob Storage Options .. Description -->

* `azureContainerName`: string (default: not set) - Name of the Azure container to use. The container must already exist.
* `azureConfigFile`: string (default: not set) - Use the specified Azure configuration file instead of the one at the default location.
* `azureStorageAccount`: string (default: not set) - The account to be used for the operation.
* `azureStorageSasToken`: string (default: not set) - Azure Shared Access Signature (SAS) token, to be used for the authentication of the operation, instead of a key.

If the `azureContainerName` option is used, the specified Azure container is used as the file storage. Connection is established using the configuration at the local Azure configuration file. The directory structure is simulated within the blob name.

The `azureConfigFile`, `azureStorageAccount` and `azureStorageSasToken` options cannot be used if the `azureContainerName` option is not set or set to an empty string.

<!-- /help -->

For example:

```python
util.dump_schemas(["shop"], "shop/2026-10-05", {
    "azureContainerName": "db-backups",
    "azureStorageAccount": "acmebackups",
})
```

## Where Azure Settings Come From

<!-- help: Remote Storage > Handling of the Azure settings -->

The following settings are read from the `storage` section in the `config` file:

* `connection_string`
* `account`
* `key`
* `sas_token`

Additionally, the connection options may be defined using the standard Azure environment variables:

* `AZURE_STORAGE_CONNECTION_STRING`
* `AZURE_STORAGE_ACCOUNT`
* `AZURE_STORAGE_KEY`
* `AZURE_STORAGE_SAS_TOKEN`

The Azure configuration values are evaluated in the following precedence:

* options parameter
* environment variables
* configuration file

If a connection string is defined either case in the environment variable or the configuration option, the individual configuration values for account and key will be ignored.

If a SAS Token is defined, it will be used for the authorization (ignoring any defined account key).

The default Azure Blob Endpoint to be used in the operations is defined by:

```text
  https://<account>.blob.core.windows.net
```

unless a different endpoint is defined in the connection string.

<!-- /help -->

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
