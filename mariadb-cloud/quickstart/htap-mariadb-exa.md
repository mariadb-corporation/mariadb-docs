---
icon: chart-mixed
---

# HTAP using MariaDB Exa

MariaDB Exa adds **hybrid transactional/analytical processing (HTAP)** to MariaDB Cloud. You get MariaDB for **OLTP** and the in-memory **columnar** MariaDB Exa engine (powered by Exasol) behind one intelligent entry point—without standing up a separate analytics database, ETL pipelines, or custom CDC wiring.

{% hint style="warning" %}
**Public Preview**

HTAP using MariaDB Exa is in Public Preview and is not intended for production use. Features and behavior can change before general availability. This feature is available on Power and PowerPlus tiers only. See [Availability and access](htap-mariadb-exa.md#availability-and-access).
{% endhint %}

## Architecture overview

The MariaDB Exa layout separates transactional and analytical workloads so heavy reporting does not contend with production OLTP traffic.

### Simplified technical view

```mermaid
---
title: Simplified MariaDB Exa HTAP Architecture (Technical View)
---
%%{init: {"themeVariables": {"edgeLabelBackground": "#eef2ff"}}}%%
graph TD
    accTitle: Simplified MariaDB Exa HTAP Architecture (Technical View)
    accDescr {
        Two groups are drawn. Access & Routing holds Application Clients, Port
        3310 and Maxscale. Storage & Analytics holds MariaDB Primary + replicas
        (Binlog Source), MaxScale CDC (Async) and MariaDB Exa (in memory
        columnar). Application Clients and Port 3310 are joined by a line with no
        direction. An arrow leads from Port 3310 to Maxscale, whose text reads:
        All writes to Primary; OLTP reads load balance to MariaDB cluster; All
        Analytical queries goto MariaDB Exa. Two arrows lead from Maxscale: Writes
        & OLTP Reads to MariaDB Primary + replicas, and Analytical Queries to
        MariaDB Exa. In the second group, an arrow leads from MariaDB Primary +
        replicas to MaxScale CDC, and an arrow labelled CDC Feed (Async)
        leads from MaxScale CDC to MariaDB Exa.
    }
    %% Row 1: Access & Routing
    subgraph Routing_Layer [Access & Routing]
        App[Application Clients] --- Port["Port 3310"]
        Port --> MS(Maxscale<br/>All writes to Primary;<br/>OLTP reads load balance<br/>to MariaDB cluster;<br/>All Analytical queries<br/>goto MariaDB Exa)
    end

    %% Row 2: Storage & Sync
    subgraph Engine_Layer [Storage & Analytics]
        direction LR
        DB_Primary["<b>MariaDB Primary + replicas</b><br/>(Binlog Source)"]
        
        %% CDC Flow (Middle of Row 2)
        DB_Primary ==> CDC("<b>MaxScale CDC</b><br/>(Async)")
        
        CDC == "CDC Feed (Async)" ==> EXA["<b>MariaDB Exa</b><br/>in memory columnar"]
    end

    %% Connections between Rows
    MS -.->|"Writes & OLTP Reads"| DB_Primary
    MS -.->|"Analytical Queries"| EXA

    %% Styling
    classDef redNode fill:#fff,stroke:#cc0000,stroke-width:2px,color:#cc0000;
    class CDC redNode;
    
    %% Red lines for CDC flow
    linkStyle 3 stroke:#cc0000,stroke-width:2px;
    linkStyle 4 stroke:#cc0000,stroke-width:2px;
    
    %% Style subgraphs to be subtle
    style Routing_Layer fill:#f9f9f9,stroke:#ddd,stroke-dasharray: 5 5
    style Engine_Layer fill:#fff,stroke:#ddd
    linkStyle default color:#111111
```

### Core components

#### **MaxScale smart router**

The entry point on **port 3310**. It acts as the routing layer: sends writes to the primary and splits reads between MariaDB Server (InnoDB) and the MariaDB Exa engine based on workload and performance characteristics.

#### **MariaDB Server**

The **OLTP** (online transactional processing) engine. All write operations and point lookups run here.

#### **MariaDB Exa (analytical engine)**

A high-performance, in-memory **columnar** database for **OLAP** (online analytical processing) workloads.

#### **MaxScale CDC**

An out-of-band, asynchronous pipeline that reads MariaDB binary logs through MaxScale and streams changes into the MariaDB Exa side of the topology. It runs in its own pod next to the Exasol node.

### Data propagation and consistency

#### **Write path**

All writes (`INSERT`, `UPDATE`, `DELETE`) go to the MariaDB **primary** on **port 3306**.

#### **Asynchronous replication**

Data reaches Exa through the binary log and MaxScale CDC. That path is **out of band** and **asynchronous** relative to the transactional database.

#### **Initial copy**

When you add Exa to a service, or launch a service with Exa, MariaDB first copies the existing data to Exa, and then replication starts. The copy includes the MariaDB users with their permissions. When the copy ends, the row counts and the grants in Exa match the source. The **CDC** tab in **Service overview** shows the progress of the copy.

If a change can't be applied to Exa, replication skips it, logs a warning, and continues. The data in Exa can then differ from the data in MariaDB.

#### **Replication lag**

Under heavy write load, the CDC pipeline can build a backlog. Lag is typically on the order of **seconds** but can reach **several minutes** during spikes.

#### **No causal reads across engines**

The intelligent router is **not lag-aware** and does **not** guarantee read-your-own-writes between MariaDB and Exa. For immediate consistency on data you just wrote, use the **MariaDB transactional ports** (see [Connectivity and smart routing](htap-mariadb-exa.md#connectivity-and-smart-routing)).

## Availability and access

MariaDB Exa is in Public Preview. To use it, you need:

* A MariaDB Provisioned service on the **Power** or **PowerPlus** tier with the replicated (`es-replica`) topology and **Semi-sync** HA.
* `amd64` nodes. Exa doesn't run on `arm64` nodes. The **Analytics (HTAP)** card on the **Provision Cloud Database** page is available to every organization on the Power and PowerPlus tiers. There is no request form. The card is greyed out until you select **Semi-sync** HA. On the Foundation tier, the card opens the tier upgrade dialog. Upgrade to Power or PowerPlus first.

MariaDB Exa is also available on request for [Bring Your Own Cloud (BYOC)](bring-your-own-cloud-byoc.md) services.

## Launching a MariaDB Exa HTAP cluster

### Via MariaDB Cloud portal (UI)

Exa must already be available to your organization. See [Availability and access](htap-mariadb-exa.md#availability-and-access).

1. [Log in to the MariaDB Cloud portal](https://cloud.mariadb.com/).
2. Click **Create New Service** to open the **Provision Cloud Database** page.
3. Select **MariaDB Provisioned**.
4. Under **High Availability**, select **Semi-sync**. The **Analytics (HTAP)** add-on requires Semi-sync HA.
5. Under **Add-ons**, select **Analytics (HTAP)**. The card is labeled **Public Preview**.

<figure><img src="../.gitbook/assets/provision-addons.png" alt="Add-on cards for Analytics (HTAP) and Query Result Cache, both marked Tech Preview with starting prices."><figcaption><p>Add-ons</p></figcaption></figure>

6. Select your cloud provider and region.
7. Under **Instance Resources**, pick the instance size for the MariaDB nodes. In the **Exa** group, pick the Exa node size and storage capacity separately. The minimum size for the Exa node is **4 vCPU / 32 GB RAM**. Size the Exa node RAM for your analytical working set, and the MariaDB nodes for your transactional load.
8. Under **Advanced Options**, set the **MariaDB Exa Storage Type** and, where the provider supports it, the Exa IOPS and throughput. If you don't set them, Exa uses the MariaDB volume settings. You can't change the Exa storage type after the service is created.
9. Review the cost estimate in the footer: it includes the Exa node. **CDC is included** in the service; there is **no** separate charge for CDC processing. Exa compute, storage, IOPS, and throughput are metered separately from MariaDB. On BYOC services, MariaDB Cloud bills only the Exa compute, and your cloud provider bills the Exa storage. See [Billing](../cloud-usage/billing.md).
10. Deploy the service. Naming and remaining steps follow the standard flow. Provisioning usually takes about **5–10 minutes**.

For all options on this page, see [Launch Page](../cloud-usage/launch-page.md).

### Via MariaDB Cloud REST API

For **API keys**, client IP **allow list**, checking service **`ready`** status, and fetching **credentials**, follow [Launch DB using the REST API](launch-db-using-the-rest-api.md). The [MariaDB Cloud REST API reference](../reference/rest-api-reference.md) and [API docs](https://apidocs.skysql.com/) cover the full request model.

**HTAP / Exa flag** — On `POST /provisioning/v1/services`, set **`"analytics": true`**. That provisions the Exa analytics node (the **Analytics (HTAP)** add-on in the portal) on top of the replicated **es-replica** topology. Other fields match your **Power** or **PowerPlus** tier, provider, region, and sizing.

* **Access:** `"analytics": true` takes effect only when Exa is enabled for your organization. Otherwise the API rejects the request with a validation error (HTTP 400): "analytics(HTAP) is not available for provisioned services in this environment". See [Availability and access](htap-mariadb-exa.md#availability-and-access).
* **Architecture:** `architecture` must be `amd64`. The API rejects any other value with a validation error (HTTP 400).
* **Tier:** the API rejects the request with a validation error (HTTP 400) for any tier other than `power` or `powerplus`.
* **Topology:** Exa is available only on `es-replica`. The API rejects `"analytics": true` on other topologies, such as Galera, with a validation error (HTTP 400).
* **Exa node size:** set `analytics_node_pool` with a `size` (for example `sky-4x32`) and `nodes` set to `1`. The minimum Exa size is 4 vCPU / 32 GB RAM. Each service has one Exasol node.
* **Exa storage:** set `analytics_storage_volume` with `size` (GB) and, where the provider supports it, `volume_type`, `iops`, and `throughput`. If you omit it, Exa uses the MariaDB volume configuration.

Example (adjust `tier`, `region`, `availability_zone`, `size`, `version` and add **`allow_list`** or other required keys per the launch guide):

```bash
curl --location 'https://api.skysql.com/provisioning/v1/services' \
  --header 'Content-Type: application/json' \
  --header "X-API-Key: ${API_KEY}" \
  --data '{
  "tier": "power",
  "service_type": "transactional",
  "topology": "es-replica",
  "provider": "aws",
  "region": "us-east-2",
  "availability_zone": "us-east-2b",
  "name": "htap-test",
  "nodes": 1,
  "size": "sky-4x32",
  "architecture": "amd64",
  "storage": 100,
  "version": "11.4.10-7.1-standard",
  "ssl_enabled": true,
  "analytics": true
}'
```

{% hint style="warning" %}
On Azure, set `volume_type` in `analytics_storage_volume` explicitly, for example `StandardSSD_LRS`. If you omit it, the Exa disk takes the MariaDB disk type, which the Exa node can't use, and the Exasol pod fails to start.
{% endhint %}

After the service is **ready**, use the service response (or the same steps as the quickstart) for hostnames and ports, and map them to [Connectivity and smart routing](htap-mariadb-exa.md#connectivity-and-smart-routing) (**3306** / **3307** / **3310** / **3311**).

## Adding, stopping, and removing MariaDB Exa

You can add Exa to a service that already runs. You can also stop, start, or remove Exa without stopping the MariaDB service.

### Add Exa to an existing service

Your service must be running, on the Power or PowerPlus tier, use the replicated topology, and run on `amd64` nodes. On AWS, the portal creates services on `arm64` nodes by default, and you can't add Exa to an `arm64` service later. If you might add Exa, select `amd64` when you create the service. The release of your service must also support Exa. If it doesn't, the request fails with an error that names the required release.

* **Portal:** open the service, then click **Manage** → **Exa** → **Add**. Choose the Exa node size, storage, and advanced options, then confirm. The dialog shows the added cost. **Add** is unavailable on a service with no replica, on a stopped service, and on an `arm64` service. To add a replica, use **Scale nodes horizontally**.
* **REST API:** send `POST /provisioning/v1/services/{service_id}/analytics`. The optional `analytics_node_pool` and `analytics_storage_volume` members work as they do when you launch a service. If you omit them, Exa uses the default size for your service size with one node, and the MariaDB volume configuration. The request returns HTTP 202.

{% hint style="warning" %}
The first copy reads from one replica. That replica stops receiving changes until the copy ends, which can affect your workload.
{% endhint %}

### Stop and start Exa

* **Portal:** click **Manage** → **Exa** → **Stop**. While Exa is stopped, the item reads **Start**.
* **REST API:** send `POST /provisioning/v1/services/{service_id}/analytics/stop` or `POST /provisioning/v1/services/{service_id}/analytics/start`. Both return HTTP 202.

While Exa is stopped:

* The MariaDB service keeps running.
* You aren't billed for Exa compute, only for Exa storage.
* The Exa ports are removed from the service endpoints, and they return when you start Exa.
* You can't change the Exa node size or storage.

Starting Exa can take several minutes. Billing for Exa compute resumes, and replication catches up with the changes made while Exa was stopped.

### Remove Exa

* **Portal:** click **Manage** → **Exa** → **Remove**, then type `remove` to confirm.
* **REST API:** send `DELETE /provisioning/v1/services/{service_id}/analytics`. The service must be running. The request returns HTTP 202.

Removing Exa deletes the Exa node, its storage volume, and all Exasol data. You can't undo it. MariaDB keeps running and keeps its data. If you add Exa again, MariaDB copies the tables again.

If a remove fails, the service can show Exa as running even though some of its data is already deleted. Send the remove request again.

## Scaling MariaDB Exa

You scale the Exa node and its storage separately from the MariaDB nodes. You can't scale either while Exa is stopped.

{% hint style="warning" %}
When you scale the Exa node or Exa storage, stop the service or pause writes to MariaDB first. Writes made while the scaling runs can fail to replicate to Exa.
{% endhint %}

* **Exa node size:** in the portal, open the service, then click **Manage** → **Exa** → **Scale nodes vertically** and select another size. Through the REST API, send `POST /provisioning/v1/services/{service_id}/analytics-node-pool` with the new `size`.
* **Exa storage:** in the portal, click **Manage** → **Exa** → **Scale storage** and change the size, IOPS, or throughput. Through the REST API, send `PATCH /provisioning/v1/services/{service_id}/analytics-storage` with `size`, `iops`, or `throughput`. The request returns an error if the service has no Exa volume, and it returns HTTP 425 while the storage is in a cooldown period after a recent change.

## Monitoring, alerts, and logs

* **Monitoring:** the service's monitoring includes an **Exasol** dashboard for the Exa node. See [Service Monitoring Panels](../cloud-usage/service-monitoring-panels.md#mariadb-exa-exasol).
* **Replication to Exa:** on a service with an Exa node, **Service overview** has a **CDC** tab, and its **Lags** panel has a **Replication lag to Exasol** chart. See [Service Monitoring Panels](../cloud-usage/service-monitoring-panels.md#replication-to-exa-cdc).
* **Alerts:** MariaDB Cloud raises service-level alerts for Exasol memory pressure. See [Service Monitoring Panels](../cloud-usage/service-monitoring-panels.md#mariadb-exa-alerts).
* **Logs:** the portal log viewer offers an **Exasol Log** type.

## Connectivity and smart routing

MariaDB Cloud exposes dedicated ports so you can choose **how** each client connects: strict transactional access, read-only replicas, intelligent routing, or direct analytical access.

| Port     | Service type               | Target engine and use case                                                                                                                                            |
| -------- | -------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **3306** | Transactional (read-write) | Standard read/write to MariaDB. Use for OLTP and when you need **read-your-own-writes** on the transactional engine. Reads are load balanced across all OLTP servers. |
| **3307** | Transactional (read-only)  | Read-only traffic across MariaDB **replicas** (load balanced).                                                                                                        |
| **3310** | Intelligent router         | **Smart router** entry point. Sends work to the engine (MariaDB or Exa) the router selects for efficiency.                                                            |
| **3311** | Direct Exa                 | Connect directly to the **analytical engine**, bypassing router logic, using the MariaDB protocol.                                                                    |

## How smart routing (port 3310) works

On **port 3310**, MaxScale chooses an engine using **racing**: it learns which backend answers each _query pattern_ fastest and routes repeat traffic accordingly.

### Canonicalization

MaxScale **strips constants** from the query so it can recognize a **pattern**—for example, `WHERE id = 5` collapses to the same pattern as `WHERE id = ?` for routing purposes.

### Racing

The **first** time a pattern appears, MaxScale **executes** the query on **both** MariaDB Enterprise Server and MariaDB Exa **simultaneously**.

The Racing Logic:

1. Discovery: For a new query pattern, MaxScale fires the query at both engines.
2. Evaluation: MaxScale tracks the execution time for both.
3. Optimization: The "loser" query is killed to save resources, and the "winner" is cached as the preferred route for that pattern.

### First responder wins

Whichever engine **returns first** for that pattern is recorded; later queries with the **same** pattern are sent to that **cached** winner until routing state is refreshed or invalidated. The running query on the losing engine is immediately cancelled.

### Automatic translation

The router applies **syntax translation** and **type coercion** from the MariaDB dialect toward what the analytical engine expects, so clients can keep using familiar MariaDB SQL on port 3310.

## Developer guidelines

**Supported connectors**\
Use **standard MariaDB or MySQL-compatible** client libraries and connectors only.

**SQL dialect**\
Author application SQL in the [**MariaDB dialect**](https://app.gitbook.com/s/COKIFe0hm2r19L2bFQTW/limitations#iv.-sql-syntax-differences). The intelligent router performs translation for the analytical path where needed.

**Handling lag**\
If the application must **immediately** see data just written (for example, right after a profile update), connect on **port 3306**. Use **port 3310** for dashboards, exploration, and **heavy analytics** where small CDC lag is acceptable.

## Known issues and limitations

{% hint style="info" %}
Deep Dive: For a full list of supported SQL functions, detailed data type mappings, and logic differences, see our [Limitations & Compatibility Reference](https://app.gitbook.com/s/COKIFe0hm2r19L2bFQTW/limitations) page.
{% endhint %}

**Service limits**

* A single transaction larger than about 3.1 GB can exhaust the memory of the CDC (change data capture) process that copies data to Exa, and stop replication to Exa until it is recovered.
* When you scale the Exa node or Exa storage, stop the service or pause writes to MariaDB first. Writes made while the scaling runs can fail to replicate to Exa.
* Restoring MariaDB from a backup breaks CDC replication and leaves Exa in an inconsistent state relative to the restored MariaDB data.
* Rows written to MariaDB while the Exasol node restarts can be lost: they never reach Exa, so they are not returned on port 3311.
* Each service has one Exasol node. Multi-node Exasol and node-count selection are not available.
* Port **3311** is not read-only. It accepts write statements, but they are not supported and can break replication. Do not send writes to port 3311.
* The `pymysql` client can't run queries on port 3311. Use MariaDB Connector/Python or another MariaDB connector.
* On port 3311, `DATETIME` (without fractional seconds) and `TIMESTAMP` values come back padded with NUL bytes. `DATETIME(6)` and `DATE` values are not affected, and neither are queries on port 3306. To get clean text, use `TO_CHAR()` or `CAST(<column> AS VARCHAR(40))`.
* On port 3311, queries that return rows with non-ASCII (UTF-8) characters, such as emoji, Cyrillic, or symbols like `©`, return no rows. The data is replicated to Exa. To read it, query on port 3306 or 3310.
* The portal does not show replication failures between MariaDB and Exa.
* The only way to rebuild tables in Exa, or to recover from a replication error, is to remove Exa and add it again.
* Errors in syntax or replication on ports 3310 and 3311 can expose usernames and passwords in plaintext in the proxy logs.

**SQL dialect** The translation layer does not provide 100% support of the MariaDB SQL dialect. Some MariaDB data types, functions, and syntax structures are not supported on ports 3310 & 3311.

**Deterministic aggregates**\
For functions such as `GROUP_CONCAT`, add an explicit **`ORDER BY`** inside the aggregate (where supported) so ordering is stable if different engines evaluate the plan differently.

**Empty Strings**\
MariaDB Exa interprets an empty string (`''`) as a `NULL` value.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
