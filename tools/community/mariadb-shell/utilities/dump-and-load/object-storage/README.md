---
description: >-
  Write dumps to and load them from local disk, Amazon S3 and S3-compatible
  storage, OCI Object Storage, and Azure Blob Storage, and where each provider's
  credentials and settings come from.
---

# Object Storage

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-shell/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

The dump, load, and table export and import utilities read and write files through a storage layer. By default that is the local file system, but a dump can also go to a cloud object store and be loaded directly from it. The object storage options are the same for every utility that writes or reads files: `util.dump_instance()`, `util.dump_schemas()`, `util.dump_tables()`, `util.load_dump()`, `util.export_table()`, and `util.import_table()`. The copy utilities need no storage, because they pass data in memory.

{% hint style="warning" %}
The object storage backends are shared with MySQL Shell and only transfer files, so they do not depend on the database server. They have not been validated against MariaDB, however, because their test suites require cloud accounts. Local and network file systems are fully tested. Test a backup and restore with your provider before you rely on it.
{% endhint %}

You choose a provider with one option, the bucket or container name. The first argument of the function, `outputUrl` for a dump or `url` for a load, is then a path inside that bucket or container. Object stores have no directories, so the path becomes a prefix of each object name. Only one provider can be used per call. In the shell, `\? remote storage` describes all storage options.

<!-- help-home: Remote Storage -->

| Storage | Selected by | Location argument |
| --- | --- | --- |
| Local or network file system | Default | `/backups/shop` or `file:///backups/shop` |
| [Amazon S3 or S3-compatible storage](amazon-s3.md) | `s3BucketName` | A prefix in the bucket, such as `backups/shop` |
| [OCI Object Storage](oci-object-storage.md) | `osBucketName` | A prefix in the bucket, such as `backups/shop` |
| [OCI Object Storage, through a pre-authenticated request](oci-object-storage.md#pre-authenticated-requests) | No option | The PAR URL |
| [Azure Blob Storage](azure-blob-storage.md) | `azureContainerName` | A prefix in the container, such as `backups/shop` |

The bucket or container must exist. A dump requires its target directory or prefix to be empty, or not to exist yet. Each object written to cloud storage can be at most 1.2 TiB. All providers support loading a dump while it is still being written, with `waitDumpTimeout`.

## Local and Network File Systems

A plain path, or a `file://` URL, writes to the file system of the machine where MariaDB Shell runs. Relative paths are relative to the current working directory of the shell. If the target directory does not exist but its parent does, the dump creates it. Directories are created with permissions `rwxr-x---` and files with `rw-r-----`, on systems that support permissions.

```python
util.dump_schemas(["shop"], "file:///mnt/nfs/backups/shop")
```

## Cloud Providers

{% columns %}
{% column %}
{% content-ref url="amazon-s3.md" %}
[amazon-s3.md](amazon-s3.md)
{% endcontent-ref %}
{% endcolumn %}

{% column %}
Amazon S3 and S3-compatible services such as MinIO: the s3 options, and where the settings and credentials come from.
{% endcolumn %}
{% endcolumns %}

{% columns %}
{% column %}
{% content-ref url="oci-object-storage.md" %}
[oci-object-storage.md](oci-object-storage.md)
{% endcontent-ref %}
{% endcolumn %}

{% column %}
OCI Object Storage: the os and oci options, where the settings come from, and pre-authenticated requests.
{% endcolumn %}
{% endcolumns %}

{% columns %}
{% column %}
{% content-ref url="azure-blob-storage.md" %}
[azure-blob-storage.md](azure-blob-storage.md)
{% endcontent-ref %}
{% endcolumn %}

{% column %}
Azure Blob Storage: the azure options, and where the settings come from.
{% endcolumn %}
{% endcolumns %}

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
