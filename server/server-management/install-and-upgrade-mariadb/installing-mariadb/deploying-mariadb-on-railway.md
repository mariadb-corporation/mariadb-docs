---
description: Deploy MariaDB Community Server on Railway, connect an application over the private network, and verify the connection with a SQL query.
icon: cloud
---

# Deploying MariaDB on Railway

The MariaDB Foundation maintains a Railway template that runs MariaDB Community Server 11.8 LTS using the official `mariadb:11.8` Docker image. The template creates a database and an application user, generates passwords, and attaches a persistent volume.

## Deploy the Database

Sign in to Railway and choose where to deploy MariaDB.

* **New project:** Open the [MariaDB Community Server template](https://railway.com/deploy/mariadb-community-server) and select **Deploy MariaDB Community Server**.
* **Existing project:** Open the environment where your application runs. On the project canvas, select **+ New** > **Template** and search for **MariaDB Community Server**. Select the template published by the MariaDB Foundation.

Review the service settings and select **Deploy**. The template supplies defaults for all required variables. Wait for the **MariaDB** service to start before connecting.

## Connect an Application

Deploy your application in the same Railway project and environment as MariaDB. Public database access is disabled by default. The private hostname is available to services in that environment at runtime.

1. Open the **Variables** tab of your application service.
2. Add the [reference variables](https://docs.railway.com/variables) your application expects. Choose one of the two formats below.
3. Deploy the staged changes to the application service.

The examples assume the database service is named `MariaDB`. If you renamed it, replace `MariaDB` in each reference with the new service name.

### Connection URL

If your application reads a MySQL-compatible connection URL from `DATABASE_URL`, set it to the following value.

```dotenv
DATABASE_URL=${{MariaDB.MARIADB_URL}}
```

The URL includes the application user's password. Keep it out of source control and logs.

### Separate Connection Settings

If your application expects individual settings, use the following references. Adapt the variable names in the first column to your application.

| Application variable | Railway reference | Purpose |
| --- | --- | --- |
| `DB_HOST` | `${{MariaDB.MARIADB_HOST}}` | Private hostname |
| `DB_PORT` | `${{MariaDB.MARIADB_PORT}}` | Server port, default `3306` |
| `DB_DATABASE` | `${{MariaDB.MARIADB_DATABASE}}` | Database name, default `railway` |
| `DB_USERNAME` | `${{MariaDB.MARIADB_USER}}` | Application user, default `railway` |
| `DB_PASSWORD` | `${{MariaDB.MARIADB_PASSWORD}}` | Generated application password |

Use the application account for these connections. The template restricts the `root` account to `localhost`.

## Verify the Connection

Run this query through your application's database connection.

```sql
SELECT VERSION() AS server_version, DATABASE() AS current_database, CURRENT_USER() AS account_name;
```

With the default settings, the version starts with `11.8.`, the current database is `railway`, and the account name starts with `railway@`.

If the hostname does not resolve, check that the application runs in the same project and environment as MariaDB. The private hostname does not resolve from your local computer.

## Check Storage and Backups

On the project canvas, verify that the MariaDB service has a volume mounted at `/var/lib/mysql`. The volume preserves database files across restarts and redeployments.

The template specifies daily and weekly volume backups. Open the **Backups** tab of the MariaDB service to verify the active schedules and check for completed backups. Review [Railway's backup retention periods](https://docs.railway.com/volumes/backups) and test restoration before relying on the backups for recovery.

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
