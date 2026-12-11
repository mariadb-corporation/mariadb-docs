---
description: >-
  Where to get a MariaDB license and how to install it, for every MariaDB product that requires
  one. Start here, then follow the link for your product.
hidden: true
---

# Install a MariaDB Enterprise License

Several MariaDB products check for a valid license before they start. This page is the starting
point for all of them: it explains the two licensing mechanisms in use, and links to the
product-specific instructions.

{% hint style="info" %}
**Downloading and licensing are separate steps.** Get the software from
[Download MariaDB](https://mariadb.com/downloads/) — enterprise builds under **MariaDB Enterprise
Platform**, evaluation builds under **Trials** — then license it as described below.
{% endhint %}

## Which products need a license

| Product | What the license is | Where you install it |
| ------- | ------------------- | -------------------- |
| [MariaDB MaxScale](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/0pSbu5DcMSW4KwAkUcmX/maxscale-management/deployment/installation-and-configuration/maxscale-license-key) | License key | `license_key` in `maxscale.cnf` |
| [MariaDB AI RAG](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/kuTXWg0NDbRx6XUeYpGD/enterprise/mariadb-ai-rag/deployment/overview) | License key | `MARIADB_LICENSE_KEY` in `config.env.secure` |
| [GridGain Control Center](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/kuTXWg0NDbRx6XUeYpGD/enterprise/control-center/getting-started/adding-license) | GridGain license file | Uploaded in the Control Center UI, or read from disk |

Products not listed here do not require a license to run. MariaDB Enterprise Server, for example,
is authenticated at download time with a Customer Download Token rather than a license at runtime —
see [MariaDB Package Repository Setup](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/server-management/install-and-upgrade-mariadb/mariadb-package-repository-setup-and-usage).

<!-- TODO (DOCS-6634, DOCS-7180): confirm the full product list with Allen Herrera. The Enterprise
     Platform Plus key lists enterprise_kubernetes_operator and enterprise_mcp_server among its
     products (#proj-gridgain-license-support, 2026-10-29).
     Operator, checked in its source on origin/release-26.10.0 (not yet on origin/main): it embeds
     the key in the MaxScale config (spec.licenseSecretKeyRef, or the operator-level default) and
     also decodes the key, without verifying its signature, only to emit a MaxScaleLicenseExpired
     warning Event. It never blocks reconciliation, so it does not enforce a license and is
     correctly not in the table.
     Enterprise Server (10.6-enterprise, 12.3-enterprise): no license key check in the source.
     MCP Server (Vijay Mullangi, 2026-12-09, group DM; he writes "I think"): only the AI RAG
     container checks the key, and MCP Server does not work if AI RAG is not reachable. So MCP
     Server has no check of its own, but it depends on a licensed AI RAG.
     Enterprise Manager (Egor Ustinov): in #enterprise-manager on 2025-10-27 he wrote "There is no
     actual license enforcement in the product. But it's available as part of Platform license."
     (thread with Anders Karlsson, ts 1761563872.425309). Asked on 2026-12-10 in a DM whether that
     is still true, he answered "Yes". So Enterprise Manager checks no key and is correctly not in
     the table. No source check: the backend repo is not readable with the available GitHub login,
     and mema-agent has no license code. Whether a check is planned was not asked. -->

<!-- Item 1 of DOCS-7180 is now answered for both products. Item 3 (the GridGain 9 link) is settled
     for now: Igor chose "Start a GridGain 9 Cluster" until his own license page exists.

     Item 4 (GridGain license formats), settled 2026-12-10 from three sources:
     * GridGain 9 source, ggprivate/gridgain-9 main @ fc4c2f4 (2026-12-10): the license is a JSON file
       (modules/core/src/testFixtures/resources/gridgain-license.json: edition, features, id, infos,
       limits, releaseType, signatures). The GridGain 9 quick start mounts it as license.json. The
       same source has LicenseFormat.isJwt (modules/core/.../license/LicenseFormat.java), which
       recognizes a compact JWT ("eyJ" prefix, three dot-separated segments): the MaxScale-style key.
     * GridGain Jira GG-53981 ("GG8 Add the MariaDB license to the public key", resolved 2026-12-09):
       fix version 8.10.3 (release date 2027-01-13, not released), target versions 9.2.0 (2027-01-15, not
       released) and 8.10.2 (released 2026-12-02, but the fix missed it). The old 8.10/9.2 wording on this
       page was imprecise; the hint now says 8.10.3 and 9.2.0.
     * #proj-gridgain-license-support, Igor Akkuratov 2026-11-26: customers who do not upgrade need
       "old-formatted xml and json licenses" signed with the old key (ITDEV-965), so both XML (GridGain 8)
       and JSON (GridGain 9) licenses exist.
     NOT verified: that GridGain 8's old license is XML (taken from the existing page, Allen Herrera's
     request for XML examples on 2026-12-04, and the XML sample in gg-dr-connector). Unhide only after
     8.10.3 and 9.2.0 are released, or reword the hint to say the key format is coming. -->

## License keys

MariaDB MaxScale and MariaDB AI RAG use a **license key**: a signed token that you paste into the
product's configuration. You get the key from the MariaDB License Portal.

A MariaDB Enterprise Platform subscription comes with one license key that covers the products in
your subscription. MariaDB issues the key under your support contract, so it is already in the
License Portal when you sign in. You do not need a separate key for each product.

### Get a license key

1. Navigate to the [MariaDB License Portal](https://customers.mariadb.com/license/).
2. Sign in with your MariaDB ID. If you do not have an account, you can create one using your
   email, Google, GitHub, or LinkedIn credentials.
3. On the **License Products** page, select the **Enterprise** tab. On the card for your
   subscription, click **View License Keys**. The card is named after your subscription tier, for
   example **MariaDB Enterprise Platform** or **MariaDB Enterprise Platform Plus**.

   If you are evaluating a product, select the **Trial** tab instead, click **Get License** on the
   product's trial card, and then click **Generate License**.
4. In the list of license keys, reveal, copy, or download the key.
5. Install the key as described in the product's documentation.

To get a new key, for example to replace one that is about to expire, contact
[success@mariadb.com](mailto:success@mariadb.com).

{% hint style="info" %}
Trial license keys are valid for 30 days from the date they are issued. The duration of a
subscription key is set by your subscription.
{% endhint %}

### Install a license key

The key goes in a different place for each product:

{% tabs %}
{% tab title="MaxScale" %}
Add `license_key` to the `[maxscale]` section of `/etc/maxscale.cnf`. The value is either the key
itself or the absolute path to a file containing it.

```ini
[maxscale]
license_key=eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCIsImtpZCI6...
```

Full instructions, including renewal and troubleshooting:
[Install a MaxScale License Key](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/0pSbu5DcMSW4KwAkUcmX/maxscale-management/deployment/installation-and-configuration/maxscale-license-key).

On Kubernetes, MariaDB Enterprise Operator reads the key from a Secret and passes it to MaxScale.
See [MaxScale licensing](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/kuTXWg0NDbRx6XUeYpGD/enterprise/mariadb-enterprise-operator/topologies/maxscale#licensing)
in the Operator documentation.
{% endtab %}

{% tab title="AI RAG" %}
Set `MARIADB_LICENSE_KEY` in `config.env.secure`.

```bash
MARIADB_LICENSE_KEY=eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCIsImtpZCI6...
```

Full instructions: [AI RAG deployment](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/kuTXWg0NDbRx6XUeYpGD/enterprise/mariadb-ai-rag/deployment/overview).
{% endtab %}
{% endtabs %}

### What happens when a key is missing or expired

Both products validate the key at startup and **will not start** without a valid one. Check the
product's log for the reason. A malformed key and an expired key each produce a distinct
message.

Behavior differs once the product is already running:

* **MaxScale** stops when its license expires while it is running. Before that, it logs
  increasingly frequent messages about the expiry in the MaxScale log.
* **AI RAG** validates only at startup, so a lapsed license takes effect the next time it
  restarts.

## GridGain license files

GridGain products use a GridGain license: a license file signed by GridGain, issued to you by the
sales team, carrying a license type, an expiry date, and node and CPU quotas. GridGain 8 uses an XML
file, and GridGain 9 uses a JSON file. GridGain licenses are issued separately from a MariaDB
Enterprise Platform subscription.

{% hint style="info" %}
Starting with GridGain 8.10.3 and 9.2.0, GridGain also accepts a GridGain license key in the same
format that MaxScale uses. If your account has one, it is on its own card, such as **GridGain 8**,
on the License Portal's **Enterprise** tab. Earlier versions accept only the XML license (GridGain 8)
or the JSON license (GridGain 9), and existing license files keep working after an upgrade, so this
page covers the license files.
{% endhint %}

There are two of them, and they are separate things:

* The **Control Center product license**, which licenses the Control Center installation itself.
* The **cluster license**, installed on the GridGain cluster, which licenses the cluster and
  declares which features it is entitled to.

To install one, see:

<!-- DOCS-6634: Igor Gusev (2026-11-25) chose the GridGain 8 Licensing page and, for GridGain 9,
     Start a GridGain 9 Cluster until he adds a dedicated license page. Swap the GridGain 9 link
     when that page exists. -->

{% content-ref url="https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/ArQLGGUSG0VzKl1t2Y53/gridgain8-management/licensing-and-support/licensing" %}
GridGain 8 Licensing
{% endcontent-ref %}

{% content-ref url="https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/oHbGEk22iR73P3x6DryR/gridgain9-get-started/start-cluster" %}
Start a GridGain 9 Cluster
{% endcontent-ref %}

{% content-ref url="https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/kuTXWg0NDbRx6XUeYpGD/enterprise/control-center/getting-started/adding-license" %}
Install Control Center and Add License
{% endcontent-ref %}

{% content-ref url="https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/kuTXWg0NDbRx6XUeYpGD/enterprise/control-center/admin-guide/license" %}
Managing License
{% endcontent-ref %}

## Get help

If the **Enterprise** tab shows **No Enterprise Licenses**, or you need a new key or a license
file reissued, contact [success@mariadb.com](mailto:success@mariadb.com) or your account
representative.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
