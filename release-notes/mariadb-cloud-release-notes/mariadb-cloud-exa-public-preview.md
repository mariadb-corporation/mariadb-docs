---
description: >-
  MariaDB Cloud December 2026 is a Public Preview release. It moves MariaDB
  Exa to Public Preview and lets you add, stop, start, and remove Exa on an
  existing MariaDB Provisioned service.
icon: rocket-launch
hidden: true
---

<!-- HIDDEN DRAFT for DOCS-7214. No date until the production flip of the enable-dps-exasol-support flag. At the flip: set the date, rename to mariadb-cloud-2026.12.DD.md, retitle to "MariaDB Cloud 2026.12.DD Release Notes: MariaDB Exa Public Preview", update the SUMMARY.md entry, link the December row in all-releases.md, and remove hidden: true here and on quickstart/htap-mariadb-exa.md. Not yet verified against source (skysql-releases access pending): the Initial copy and users copy bullet, the Replication errors bullet, the MaxScale 26.10 bullet, the Exasol version bullet, and the rebuild limitation. Strike any that do not verify. -->

# MariaDB Cloud Release Notes: MariaDB Exa Public Preview

**Release Date:** December 2026

This release is a Public Preview release.

## New Features

### MariaDB Exa (Public Preview)

{% hint style="info" %}
MariaDB Exa is in **Public Preview**. Features and behavior may change before general availability.
{% endhint %}

This release moves MariaDB Exa from Private Preview to Public Preview and adds control over Exa on services that already run.

* **Public Preview:** the **Analytics (HTAP)** add-on is labeled **Public Preview**, and the portal no longer has a request form for it. The card is available to every organization on the Power and PowerPlus tiers.
* **Add Exa to an existing service:** click **Manage** → **Exa** → **Add**, or send `POST /provisioning/v1/services/{service_id}/analytics`. The first copy reads from one replica, which stops receiving changes until the copy ends.
* **Stop and start Exa:** click **Manage** → **Exa** → **Stop** or **Start**, or use the `analytics/stop` and `analytics/start` REST API endpoints. The MariaDB service keeps running. A stopped Exa is billed for storage only. When you start Exa, replication catches up with the changes made while it was stopped.
* **Remove Exa:** click **Manage** → **Exa** → **Remove**, or send `DELETE /provisioning/v1/services/{service_id}/analytics`. This deletes the Exa node, its storage, and all Exasol data. MariaDB keeps running and keeps its data.
* **Replication monitoring:** **Service overview** has a **CDC** tab with replication lag, state, initial copy progress, users copy, and throughput panels. The **Lags** panel has a **Replication lag to Exasol** chart.
* **Scaling menu:** **Scale nodes vertically** and **Scale storage** moved under **Manage** → **Exa**. You can't scale Exa while it is stopped.
* **Initial copy and users copy:** the initial copy includes the MariaDB users with their permissions, and the row counts and grants in Exa match the source when it ends.
* **Replication errors:** replication stops and reports an error instead of skipping the failed change.
* **MaxScale 26.10:** Exa services run MaxScale 26.10 with no MaxScale license needed.
* **Exasol version:** Exa runs Exasol 2025.1.16 (LTS).

For details, see [HTAP using MariaDB Exa](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/vPz15Lz0Iw3P3yKR3Prd/quickstart/htap-mariadb-exa).

## Availability

* Requires a MariaDB Provisioned service with **Semi-Sync HA** and the replicated topology.
* Requires the **Power** or **PowerPlus** service tier.
* Available on `amd64` (Intel/AMD) only.
* To add Exa to an existing service later, the service must run on `amd64` nodes. On AWS, the portal creates services on `arm64` nodes by default, so select `amd64` when you create a service you might add Exa to.
* The release of an existing service must support Exa. If it doesn't, the add request fails with an error that names the required release.
* Exa is also available on request for Bring Your Own Cloud (BYOC) services.

## Limitations

* The first copy reads from one replica. That replica stops receiving changes until the copy ends.
* The only way to rebuild tables in Exa, or to recover from a replication error, is to remove Exa and add it again.
* A single transaction larger than about 50 MB can exhaust the memory of the CDC (change data capture) process that copies data to Exa, and stop replication to Exa until it is recovered.
* When you scale the Exa node or Exa storage, stop the service or pause writes to MariaDB first. Writes made while the scaling runs can fail to replicate to Exa.
* Restoring MariaDB from a backup breaks CDC replication and leaves Exa in an inconsistent state relative to the restored MariaDB data.
* Rows written to MariaDB while the Exasol node restarts can be lost: they never reach Exa, so they are not returned on port 3311.
* Each service has one Exasol node. Multi-node Exasol and node-count selection are not available.
* The Exa port (3311) is not read-only. It accepts write statements, but they are not supported and can break replication. Do not send writes to port 3311.
* The `pymysql` client cannot run queries on port 3311. Use the MariaDB Connector/Python or another MariaDB connector.
* On port 3311, `DATETIME` (without fractional seconds) and `TIMESTAMP` values come back padded with NUL bytes. `DATETIME(6)` and `DATE` values are not affected, and neither are queries on port 3306. To get clean text, use `TO_CHAR()` or `CAST(<column> AS VARCHAR(40))`.
* On Azure, when you create a service through the REST API, set the Exa storage `volume_type` explicitly, for example `StandardSSD_LRS`. If you omit it, the Exa disk takes the MariaDB disk type, which the Exa node can't use, and the Exasol pod fails to start. The Cloud Portal sets a supported type for you.
* On port 3311, queries that return rows with non-ASCII (UTF-8) characters, such as emoji, Cyrillic, or symbols like `©`, return no rows. The data is replicated to Exa. To read it, query on port 3306 or 3310.
* The portal does not show replication failures between MariaDB and Exa.
* Errors in syntax or replication on ports 3310 and 3311 can expose usernames and passwords in plaintext in the proxy logs.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
