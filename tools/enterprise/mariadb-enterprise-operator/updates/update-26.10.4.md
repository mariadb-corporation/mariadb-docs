---
description: >-
  Step-by-step guide for updating MariaDB Enterprise Kubernetes Operator to
  26.10.4 from a previous version.
---

# 26.10.4 update guide

This guide illustrates, step by step, how to update to `26.10.4` from `26.10.3`. If you are updating from a version prior to `26.10.3`, follow the [26.10.3 update guide](update-26.10.3.md) first, and apply the changes described there before continuing with this one.

{% hint style="info" %}
**Updating the** [**data-plane**](../topologies/data-plane.md) **to `26.10.4` is optional for the bug fixes, but required for the security fix.** The replication fixes in this release are entirely in the operator. However, the fix for [CVE-2026-114437](https://github.com/advisories/GHSA-j6qf-3m9c-vwj3) is in the agent, which runs as part of the data-plane, so it only applies once the data-plane is updated to `26.10.4`. If you keep `updateStrategy.autoUpdateDataPlane` set to `false` (the default), your current data-plane version is kept and your `MariaDB` instances are not rolled.
{% endhint %}

- If you want to update the data-plane to `26.10.4` to keep it in sync with the operator, set `updateStrategy.autoUpdateDataPlane=true` in your `MariaDB` resources before updating the operator. Then, once updated, the operator will also update the data-plane based on its version. Bear in mind that this triggers a rolling update of your `MariaDB` instances:

```diff
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MariaDB
metadata:
  name: mariadb-repl
spec:
  updateStrategy:
+   autoUpdateDataPlane: true
```

- Then, the CRDs must be updated to `26.10.4`:

```bash
helm repo update mariadb-enterprise-operator
helm upgrade --install mariadb-enterprise-operator-crds mariadb-enterprise-operator/mariadb-enterprise-operator-crds --version 26.10.4
```

- At this point, the operator can be updated to `26.10.4`:

```bash
helm repo update mariadb-enterprise-operator
helm upgrade --install mariadb-enterprise-operator mariadb-enterprise-operator/mariadb-enterprise-operator --version 26.10.4
```

- If you enabled `updateStrategy.autoUpdateDataPlane`, wait until the data-plane update has completed: all `MariaDB` Pods must be ready and the `MariaDB` resources must report the `Ready` condition before proceeding.

- Consider reverting `updateStrategy.autoUpdateDataPlane` back to `false` in your `MariaDB` objects to avoid unexpected updates:

```diff
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MariaDB
metadata:
  name: mariadb-repl
spec:
  updateStrategy:
-   autoUpdateDataPlane: true
+   autoUpdateDataPlane: false
```

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
