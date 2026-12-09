---
description: >-
  Download, prerequisites, and first run for the MySQL to MariaDB Migrator: the
  single-file bundle or the release archive, and the interactive menu.
---

# Installation and First Run

{% hint style="info" %}
**MariaDB tool.** The MySQL to MariaDB Migrator is proprietary MariaDB software, provided free to MariaDB customers and partners under approved usage terms.
{% endhint %}

The MySQL to MariaDB Migrator is available in two forms:

* **The single-file bundle** (`mariadb-migrator-<version>.pyz`), recommended, from the [MariaDB Migration Tools downloads page](https://mariadb.com/downloads/community/migration-tools/). It carries the Python packages the tool depends on, so it needs no `pip`, no virtual environment, and no network access on the host, which makes it suitable for air-gapped environments. It is architecture-independent. It doesn't include Python itself: the host still needs Python, bash, and the `mariadb` client (see [Prerequisites](#prerequisites)), and on an air-gapped host they have to come from the OS image or an internal repository.
* **The release archive** (`MariaDB-migrator-<version>.tar.gz`), the full source tree, attached to the [GitHub release](https://github.com/mariadb-corporation/Mysql-to-MariaDB-Migration/releases). It bootstraps its own Python environment on the first run and installs its dependencies from PyPI, so it needs network access on the first run.

Both run the same tool, with the same menu and the same configuration. Download the latest version, for example `1.6.0`.

### Single-File Bundle

Create a working directory for the migration, place the bundle in it, rename it to `mariadb-migrator.pyz`, and run it from there:

```bash
mkdir -p ~/migration && cd ~/migration
# place mariadb-migrator-<version>.pyz here
mv mariadb-migrator-<version>.pyz mariadb-migrator.pyz
chmod +x mariadb-migrator.pyz
./mariadb-migrator.pyz
```

The first run unpacks the tool to `~/.local/share/mariadb-migrator/<version>/` and goes straight to the menu. Your files stay in the working directory: the configuration is read from `./config`, and all artifacts, logs, and reports are written to `./artifacts`.

Run the bundle from a directory set aside for the migration, not from your home directory. `config/` and `artifacts/` are created in the directory you run it from, and `artifacts/` grows with every run. One directory per migration keeps each migration's reports and logs together.

When you run a newer bundle, unpacked older versions are removed once they are more than 24 hours old. To reset completely, delete `~/.local/share/mariadb-migrator`; it is rebuilt on the next run.

The bundle includes the license notices for the Python packages it carries. `LICENSE.md` and `third-party-licenses.txt` are unpacked with the tool, and you can read them without running it:

```bash
unzip -p mariadb-migrator.pyz third-party-licenses.txt | less
```

### Release Archive

Extract the archive and run the launcher from the extracted directory:

```bash
tar -xzf MariaDB-migrator-<version>.tar.gz
cd MariaDB-migrator
./mariadb-migrator
```

The examples in this documentation run the single-file bundle, `./mariadb-migrator.pyz`. With the release archive, run `./mariadb-migrator` from the extracted directory instead, with the same options and environment variables.

### The mariadb-mtk Engine

The data-transfer engine `mariadb-mtk` used by [Parallel Restartable Streaming Copy](migrate-with-parallel-restartable-streaming-copy.md) is a separate download for both forms, available from the same [MariaDB Migration Tools downloads page](https://mariadb.com/downloads/community/migration-tools/). See [Prerequisites](#prerequisites) below.

## Prerequisites

### Required

* **MariaDB must be installed and running on the target host before you run the tool.** The migrator verifies the target version during preflight, but it does not install MariaDB.
* **bash 4.4 or later** on the host that runs the migrator, for the migration phase scripts. Linux distributions ship it. The system `/bin/bash` on macOS is version 3.2, which the migrator rejects: install a current bash with `brew install bash`. The single-file bundle uses the first `bash` on your `PATH`. With the release archive, invoke the launcher with the new bash, for example `"$(brew --prefix)/bin/bash" ./mariadb-migrator`.
* **Python 3.9 or later** on the host that runs the migrator. Neither form includes a Python interpreter. The single-file bundle carries its Python packages and uses the host's Python directly. The release archive creates a project-local virtual environment (`.venv`) on the first run and installs its Python dependencies into it automatically — no manual `pip install` is needed. For the release archive on Debian and Ubuntu, install the venv module first: `sudo apt-get install -y python3-venv`.
* **The `mariadb` client** on the host that runs the migrator, used for connectivity, version, and database checks. If it is missing, the launcher detects your platform and offers to install it on the first run. You can also install it manually, for example with `dnf install mariadb`, `apt-get install mariadb-client`, `zypper install mariadb-client`, or `brew install mariadb`.
* **Network connectivity** from the host that runs the migrator to both the source MySQL server and the target MariaDB server. The exception is Offline Copy (`staged`) in its `dump_only` or `load_only` phase, which only needs connectivity to one side.
* For **[Parallel Restartable Streaming Copy](migrate-with-parallel-restartable-streaming-copy.md)** (`two_step`), the `mariadb-mtk` engine must be installed by extracting its release archive:

  ```bash
  tar -xzf mariadb-mtk-<version>_<x86_64/arm_64>_linux.tar.gz
  ```

  It is available from the [MariaDB Migration Tools downloads page](https://mariadb.com/downloads/community/migration-tools/). Set the `SQLINESDATA_BIN` environment variable to the full path of the `mariadb-mtk` binary.

{% hint style="info" %}
`pv` is recommended for live progress visibility but is optional. When it is missing, [Offline Copy](migrate-with-offline-copy.md) (`staged`) falls back to a 60-second file-size probe and [Serial Streaming Copy](migrate-with-serial-streaming-copy.md) (`one_step`) falls back to a 60-second heartbeat.
{% endhint %}

### User Privileges

The tool expects valid privileges to already exist for the source and target admin users you provide (`SRC_ADMIN_USER` and `TGT_ADMIN_USER`). Each must be able to:

* Connect from the host that runs the migrator.
* Check, create, and drop target database objects as required by the workflow.
* Run dump and restore operations, and configure replication where applicable.

In practice this means admin-level privileges, including the ability to grant.

The source admin user also needs the `PROCESS` privilege, so that the assessment can read `information_schema.INNODB_TABLESPACES`. Without it, that view returns an empty result rather than an error, so the general-tablespace, `AUTOEXTEND_SIZE`, and inherited-encryption checks cannot tell "nothing found" from "could not look". The assessment warns when it detects this, but only if it can read `SHOW GRANTS`, so grant the privilege explicitly:

```sql
GRANT PROCESS ON *.* TO '<src_admin_user>'@'%';
```

## First Run

On the first run, the single-file bundle unpacks itself, as described in [Single-File Bundle](#single-file-bundle). Then the launcher:

1. For the release archive only: creates a project-local virtual environment at `./.venv` (unless one is already active) and installs the Python dependencies into it. Your system Python is never modified.
2. Detects the `mariadb` client and, if it is missing, shows the correct install command for your platform and offers to run it. The optional `pv` tool is offered the same way, without blocking the run.
3. Presents the interactive menu.

Later runs of the release archive reuse `./.venv` and go straight to the menu.

### Unattended and CI Hosts

The first-run prompts can be controlled with environment variables for unattended or CI hosts:

| Variable | Effect |
| --- | --- |
| `MIGRATOR_ASSUME_YES=1` | Accept install prompts automatically. |
| `MIGRATOR_NO_SYSTEM_INSTALL=1` | Never run system installs; print the commands only. |
| `MIGRATOR_NO_AUTO_VENV=1` | Do not auto-create `.venv`; print the manual venv steps and exit. |

## Next Steps

* [Migration Modes](migration-modes.md) — choose and run a migration mode.
* [Assessment Findings](assessment-findings.md) — what the assessment reports, and what to do about it.
* [Environment Variables](environment-variables.md) — the variables required to run each mode.

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
