---
description: >-
  Best practices and procedures for performing rolling updates and version
  upgrades for MariaDB Enterprise Server and MaxScale without downtime.
---

# Updates

By leveraging the automation provided by MariaDB Enterprise Kubernetes Operator, you can declaratively manage large fleets of databases using CRs. This also covers day two operations, such as upgrades, which can be risky when rolling out updates to thousands of instances simultaneously.

To mitigate this, and to give you full control on the upgrade process, you are able to choose between multiple update strategies described in the following sections.

## Update strategies

In order to provide you with flexibility for updating `MariaDB` reliably, this operator supports multiple update strategies:

* [ReplicasFirstPrimaryLast](updates.md#replicasfirstprimarylast): Roll out replica `Pods` one by one, wait for each of them to become ready, and then proceed with the primary `Pod`.
* [RollingUpdate](updates.md#rollingupdate): Utilize the rolling update strategy from Kubernetes.
* [OnDelete](updates.md#ondelete): Updates are performed manually by deleting `Pods`.
* [Never](updates.md#never): Pause updates.

## Configuration

The update strategy can be configured in the `updateStrategy` field of the `MariaDB` resource:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MariaDB
metadata:
  name: mariadb
spec:
  # [...]
  updateStrategy:
    type: ReplicasFirstPrimaryLast
  # [...]
```

It defaults to `ReplicasFirstPrimaryLast` if not provided.

## Trigger updates

Updates are not limited to updating the `image` field in the `MariaDB` resource, an update will be triggered whenever any field of the `Pod` template is changed. This translates into making changes to `MariaDB` fields that map directly or indirectly to the `Pod` template, for instance, the CPU and memory resources:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MariaDB
metadata:
  name: mariadb
spec:
  # [...]
- image: docker.mariadb.com/enterprise-server:10.6.18-14.2
+ image: docker.mariadb.com/enterprise-server:10.6.19-15.1
  resources:
    requests:
      cpu: 200m
      memory: 128Mi
    limits:
-     memory: 1Gi
+     memory: 2Gi
  # [...]
```

Once the update is triggered, the operator manages it differently based on the selected update strategy.

## `ReplicasFirstPrimaryLast`

This role-aware update strategy consists in rolling out the replica `Pods` one by one first, waiting for each of them become ready (i.e. readiness probe passed), and then proceed with the primary `Pod`. This is the default update strategy, as it can potentially meet various reliability requirements and minimize the risks associated with updates:

* Write operations won't be affected until all the replica `Pods` have been rolled out. If something goes wrong in the update, such as an update to an incompatible MariaDB version, this is detected early when the replicas are being rolled out and the update operation will be paused at that point.
* Read operations impact is minimized by only rolling one replica `Pod` at a time.
* Waiting for every `Pod` to be synced minimizes the impact in the clustering protocols and the network.

How the primary is handled depends on the topology:

* **Replication:** after all replicas have been updated, the operator performs a primary switchover to the most up-to-date replica, through MaxScale if the `MariaDB` references one, and then updates the old primary `Pod`.
* **Galera:** there's no switchover. The primary `Pod` is simply updated last.
* **Arbitrator:** if a replication cluster has an [arbitrator](topologies/high-availability/replication.md#two-node-clusters), the operator restarts the arbitrator `Pod` on its own, never together with a data `Pod`, so that the cluster keeps enough votes for a failover.

The update waits, rather than failing, while any of these is the case:

* a backup is being restored
* the storage is being resized
* a primary switchover is in progress
* the Galera cluster isn't ready, for example during a cluster recovery
* replicas are being recovered
* not all `Pods` are ready, or a referenced `MaxScale` isn't ready

If an update doesn't progress, check the `MariaDB` status and events for one of these conditions. The update resumes on its own once it clears.

## `RollingUpdate`

This strategy leverages the rolling update strategy from the [StatefulSet resource](https://kubernetes.io/docs/concepts/workloads/controllers/statefulset/#rolling-updates), which, unlike [ReplicasFirstPrimaryLast](updates.md#replicasfirstprimarylast), does not take into account the role of the `Pods`(primary or replica). Instead, it rolls out the `Pods` one by one, from the highest to the lowest `StatefulSet` index.

With this strategy, the operator doesn't control the order of the restarts. If a replication cluster has an [arbitrator](topologies/high-availability/replication.md#two-node-clusters), Kubernetes may restart the arbitrator at the same time as a data `Pod`, leaving too few votes for a failover during that time. Use `ReplicasFirstPrimaryLast` for clusters with an arbitrator.

You are able to pass extra parameters to this strategy via the `rollingUpdate` object:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MariaDB
metadata:
  name: mariadb
spec:
  # [...]
  updateStrategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 1
  # [...]
```

## `OnDelete`

This strategy aims to provide a method to update `MariaDB` resources manually by allowing the user to restart the `Pods` individually. This way, the user has full control over the update process and can decide which `Pods` are rolled out at any given time.

Whenever an [update is triggered](updates.md#trigger-updates), the `MariaDB` will be marked as pending to update:

```sh
kubectl get mariadbs
NAME             READY   STATUS           PRIMARY            UPDATES    AGE
mariadb-galera   True    Pending update   mariadb-galera-0   OnDelete   5m17s
```

From this point, you are able to delete the `Pods` to trigger the update, which will result the `MariaDB` marked as updating:

```sh
kubectl get mariadbs
NAME             READY   STATUS         PRIMARY            UPDATES    AGE
mariadb-galera   True    Updating       mariadb-galera-0   OnDelete   9m50s
```

Once all the `Pods` have been rolled out, the `MariaDB` resource will be back to a ready state:

```sh
NAME             READY   STATUS         PRIMARY            UPDATES    AGE
mariadb-galera   True    Running        mariadb-galera-0   OnDelete   12m
```

## `Never`

The operator will not perform updates on the `StatefulSet` whenever this update strategy is configured. This could be useful in multiple scenarios:

* Progressive fleet upgrades: If you're managing large fleets of databases, you likely prefer to roll out updates progressively rather than simultaneously across all instances.
* Operator upgrades: When upgrading the operator, changes to the `StatefulSet` or the `Pod` template may occur from one version to another, which could trigger a rolling update of your `MariaDB` instances.

## Major version upgrades

When the `image` crosses a major version of MariaDB Enterprise Server (for example, from `11.8` to `12.3`), the system schema must be migrated with `mariadb-upgrade`. Set `updateStrategy.mariadbAutoUpgradeEnabled` to `true` **before** changing the `image`, so that the official image entrypoint runs `mariadb-upgrade` when the `Pods` start:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MariaDB
metadata:
  name: mariadb
spec:
  # [...]
  image: docker.mariadb.com/enterprise-server:12.3.3-1
  updateStrategy:
    type: ReplicasFirstPrimaryLast
    mariadbAutoUpgradeEnabled: true
  # [...]
```

It defaults to `false`. Under the hood it sets `MARIADB_AUTO_UPGRADE=true` in the `mariadb` container, which can be overridden with `spec.env`.

## Data-plane updates

Highly available topologies rely on [data-plane containers](topologies/data-plane.md) that run alongside MariaDB to enable the remote management of the database instances. These containers use the `mariadb-enterprise-operator` image, which can be automatically updated by the operator based on its image version:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MariaDB
metadata:
  name: mariadb-repl
spec:
  # [...]
  updateStrategy:
    autoUpdateDataPlane: true
  # [...]
```

By default, `updateStrategy.autoUpdateDataPlane` is `false`, which means that no automatic upgrades will be performed, but you can opt-in/opt-out from this feature at any point in time by updating this field. For instance, you may want to selectively enable `updateStrategy.autoUpdateDataPlane` in a subset of your `MariaDB` instances after the operator has been upgraded to a newer version, and then disable it once the upgrades are completed.

It is important to note that this feature is fully compatible with the [Never](updates.md#never) strategy: no upgrades will happen when `updateStrategy.autoUpdateDataPlane=true` and `updateStrategy.type=Never`.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}