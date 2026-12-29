---
description: >-
  Step-by-step guide for updating MariaDB Enterprise Kubernetes Operator to
  26.10.5 from a previous version.
---

# 26.10.5 update guide

This guide illustrates, step by step, how to update to `26.10.5` from `26.10.4`. If you are updating from a version prior to `26.10.4`, follow the [26.10.4 update guide](update-26.10.4.md) first, and apply the changes described there before continuing with this one.

{% hint style="info" %}
**Updating the** [**data-plane**](../topologies/data-plane.md) **to `26.10.5` is optional.** All the fixes in this release are in the operator. If you keep `updateStrategy.autoUpdateDataPlane` set to `false` (the default), your current data-plane version is kept and your `MariaDB` instances are not rolled.
{% endhint %}

{% hint style="warning" %}
**Check that there are no unfinished point-in-time recoveries before updating.** In the replication topology, the `MariaDB` and `MaxScale` `Services` managed by the operator now have no endpoints until the binary logs have been replayed. If a `MariaDB` was bootstrapped from a `PointInTimeRecovery` and the replay never completed, its `Services` will stop routing traffic after the update.
{% endhint %}

- List the `MariaDB` resources with an unfinished point-in-time recovery:

```bash
kubectl get mariadbs.enterprise.mariadb.com -A -o json | jq -r '.items[]
  | select(.spec.replication.enabled and .spec.bootstrapFrom.pointInTimeRecoveryRef)
  | select(any(.status.conditions[]?; .type=="BinlogsReplayed" and .status=="True") | not)
  | "\(.metadata.namespace)/\(.metadata.name)"'
```

If the command returns any resource, complete or repeat its restoration before updating the operator. Refer to the [point-in-time recovery troubleshooting](../backup-and-restore/pitr.md#troubleshooting).

- If you want to update the data-plane to `26.10.5` to keep it in sync with the operator, set `updateStrategy.autoUpdateDataPlane=true` in your `MariaDB` resources before updating the operator. Then, once updated, the operator will also update the data-plane based on its version. Bear in mind that this triggers a rolling update of your `MariaDB` instances:

```diff
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MariaDB
metadata:
  name: mariadb-repl
spec:
  updateStrategy:
+   autoUpdateDataPlane: true
```

- Then, the CRDs must be updated to `26.10.5`:

```bash
helm repo update mariadb-enterprise-operator
helm upgrade --install mariadb-enterprise-operator-crds mariadb-enterprise-operator/mariadb-enterprise-operator-crds --version 26.10.5
```

- At this point, the operator can be updated to `26.10.5`:

```bash
helm repo update mariadb-enterprise-operator
helm upgrade --install mariadb-enterprise-operator mariadb-enterprise-operator/mariadb-enterprise-operator --version 26.10.5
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

## Point-in-time recovery after the update

Take into account the following when performing a [point-in-time restoration](../backup-and-restore/pitr.md#point-in-time-restoration) in the replication topology:

- Clients cannot connect through the `MariaDB` and `MaxScale` `Services` managed by the operator until the binary logs have been replayed. `Services` that you have defined yourself are not affected, so make sure that clients do not write through them during the replay.
- If you recreate a `MariaDB` and keep its `MaxScale`, restart MaxScale right after recreating the `MariaDB`. Otherwise, the client sessions that are already established can still write during the replay. Refer to the [MaxScale documentation](../topologies/maxscale.md#point-in-time-recovery).
- Instances restored with a previous version are not repaired by this update. If their binary logs contain duplicate GTIDs, perform the restoration again after updating.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
