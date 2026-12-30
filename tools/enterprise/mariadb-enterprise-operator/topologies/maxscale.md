# MaxScale Database Proxy

{% include "https://app.gitbook.com/s/GxVnu02ec8KJuFSxmB93/~/reusable/DobjxO0sqF3MWCEIIL8Z/" %}

MaxScale is a sophisticated database proxy, router, and load balancer designed specifically for and by MariaDB. It provides a range of features that ensure optimal high availability:

* Query-based routing: Transparently route write queries to the primary nodes and read queries to the replica nodes.
* Connection-based routing: Load balance connections between multiple servers.
* Automatic primary failover based on MariaDB internals.
* Replay pending transactions when a server goes down.
* Support for Galera and Replication.

To better understand what MaxScale is capable of you may check the [product page](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/0pSbu5DcMSW4KwAkUcmX/) and the [documentation](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/0pSbu5DcMSW4KwAkUcmX/).

## MaxScale resources

Prior to configuring MaxScale within Kubernetes, it's essential to have a basic understanding of the resources managed through its API.

#### Servers

A server defines the backend database servers that MaxScale forwards traffic to. For more detailed information, please consult the [server reference](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/reference/maxscale-rest-api/maxscale-server-resource).

#### Monitors

A monitor is an agent that queries the state of the servers and makes it available to the services in order to route traffic based on it. For more detailed information, please consult the [monitor reference](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/maxscale-old-versions/mariadb-maxscale-23.08/mariadb-maxscale-23-08-getting-started/mariadb-maxscale-2308-mariadb-maxscale-configuration-guide#monitor).

Depending on which highly available configuration your servers have, you will need to choose between the following modules:

* [Galera Monitor](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/reference/maxscale-monitors/galera-monitor): Detects whether servers are part of the cluster, ensuring synchronization among them, and assigning primary and replica roles as needed.
* [MariaDB Monitor](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/reference/maxscale-monitors/mariadb-monitor): Probes the state of the cluster, assigns roles to the servers, and executes failover, switchover, and rejoin operations as necessary.

#### Services

A service defines how the traffic is routed to the servers based on a routing algorithm that takes into account the state of the servers and its role. For more detailed information, please consult the [service reference](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/reference/maxscale-rest-api/maxscale-service-resource).

Depending on your requirements to route traffic, you may choose between the following routers:

* [Readwritesplit](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/reference/maxscale-routers/maxscale-readwritesplit): Route write queries to the primary server and read queries to the replica servers.
* [Readconnroute](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/reference/maxscale-routers/maxscale-readconnroute): Load balance connections between multiple servers.

#### Listeners

A listener specifies a port where MaxScale listens for incoming connections. It is associated with a service that handles the requests received on that port. For more detailed information, please consult the [listener reference](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/reference/maxscale-rest-api/maxscale-listener-resource).

## `MaxScale` CR

The minimal spec you need to provision a MaxScale instance is just a reference to a `MariaDB` resource:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  mariaDbRef:
    name: mariadb-galera
```

This will provision a new `StatefulSet` for running MaxScale and configure the servers specified by the `MariaDB` resource. Refer to the [Server configuration](maxscale.md#server-configuration) section if you want to manually configure the MariaDB servers.

The rest of the configuration uses reasonable [defaults](maxscale.md#defaults) set automatically by the operator. If you need a more fine grained configuration, you can provide this values yourself:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  mariaDbRef:
    name: mariadb-galera

  licenseSecretKeyRef:
    name: maxscale-license
    key: license

  services:
    - name: rw-router
      router: readwritesplit
      listener:
        port: 3306

  monitor:
    interval: 2s
    cooperativeMonitoring: majority_of_all
    params:
      disable_master_failback: "false"
      available_when_donor: "false"
      disable_master_role_setting: "false"

  kubernetesService:
    type: LoadBalancer
    metadata:
      annotations:
        metallb.universe.tf/loadBalancerIPs: 172.18.0.224
```

As you can see, the [MaxScale resources](maxscale.md#maxscale-resources) we previously mentioned have a counterpart resource in the `MaxScale` CR. The `spec.licenseSecretKeyRef` field is optional, see the [Licensing](maxscale.md#licensing) section.

The previous example configured a `MaxScale` for a Galera cluster, but you may also configure `MaxScale` with a `MariaDB` that uses replication. It is important to note that the monitor module is automatically inferred by the operator based on the `MariaDB` reference you provided, however, its parameters are specific to each monitor module:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-repl
spec:
  mariaDbRef:
    name: mariadb-repl

  services:
    - name: rw-router
      router: readwritesplit
      params:
        transaction_replay: "true"
        transaction_replay_attempts: "10"
        transaction_replay_timeout: "5s"
        max_slave_connections: "255"
        max_replication_lag: "3s"
        master_accept_reads: "true"
      listener:
        port: 3306
        protocol: MariaDBProtocol
        params:
          connection_metadata: "tx_isolation=auto"
    - name: rconn-master-router
      router: readconnroute
      params:
        router_options: "master"
        max_replication_lag: "3s"
        master_accept_reads: "true"
      listener:
        port: 3307
    - name: rconn-slave-router
      router: readconnroute
      params:
        router_options: "slave"
        max_replication_lag: "3s"
      listener:
        port: 3308

  monitor:
    interval: 2s
    cooperativeMonitoring: majority_of_all
    params:
      auto_failover: "true"
      auto_rejoin: "true"
      switchover_on_low_disk_space: "true"

  kubernetesService:
    type: LoadBalancer
    metadata:
      annotations:
        metallb.universe.tf/loadBalancerIPs: 172.18.0.214
```

You also need to set a reference in the `MariaDB` resource to make it `MaxScale`-aware. This is explained in the [MariaDB CR](maxscale.md#mariadb-cr) section.

Refer to the [API reference](../api-reference.md) for further detail.

## `MariaDB` CR

You can set a `spec.maxScaleRef` in your `MariaDB` resource to make it `MaxScale`-aware. By doing so, the primary server reported by `MaxScale` will be used in `MariaDB` and the high availability tasks such the primary failover will be delegated to `MaxScale`:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MariaDB
metadata:
  name: mariadb-galera
spec:
  storage:
    size: 1Gi
  maxScaleRef:
    name: maxscale-galera

  galera:
    enabled: true
```

Refer to the [API reference](../api-reference.md) for further detail.

## Defaults

MariaDB Enterprise Kubernetes Operator aims to provide highly configurable CRs, but at the same time maximize its usability by providing reasonable defaults. In the case of `MaxScale`, the following defaulting logic is applied:

* `spec.servers` are inferred from `spec.mariaDbRef`.
* `spec.monitor.module` is inferred from the `spec.mariaDbRef`.
* `spec.monitor.cooperativeMonitoring` is set if [high availability](maxscale.md#high-availability) is enabled.
* If `spec.services` is not provided, a `readwritesplit` service is configured on port `3306` by default.

## Server configuration

As an alternative to provide a reference to a `MariaDB` via `spec.mariaDbRef`, you can also specify the servers manually:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  servers:
    - name: mariadb-0
      address: mariadb-galera-0.mariadb-galera-internal.default.svc.cluster.local
    - name: mariadb-1
      address: mariadb-galera-1.mariadb-galera-internal.default.svc.cluster.local
    - name: mariadb-2
      address: mariadb-galera-2.mariadb-galera-internal.default.svc.cluster.local
  monitor:
    module: galeramon
  # [...]
```

`spec.mariaDbRef` and `spec.servers` are mutually exclusive, and exactly one of them is required: the validating webhook rejects a `MaxScale` that sets both, or neither. When you use `spec.servers`, `spec.monitor.module` is required too, and you need to provide the credentials in `spec.auth`, as shown in the next example.

As you could see, you can refer to in-cluser MariaDB servers by providing the DNS names of the `MariaDB` `Pods` as server addresses. In addition, you can also refer to external MariaDB instances running outside of the Kubernetes cluster where the operator was deployed:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  servers:
    - name: mariadb-0
      address: 172.18.0.140
      port: 3306
    - name: mariadb-1
      address: 172.18.0.141
    - name: mariadb-2
      address: 172.18.0.142

  monitor:
    name: mariadb-monitor
    module: galeramon
    interval: 2s
    cooperativeMonitoring: majority_of_all
    params:
      disable_master_failback: "false"
      available_when_donor: "false"
      disable_master_role_setting: "false"

  auth:
    adminUsername: mariadb-enterprise-operator
    adminPasswordSecretKeyRef:
      name: maxscale
      key: password
    clientUsername: maxscale-client
    clientPasswordSecretKeyRef:
      name: maxscale
      key: password
    serverUsername: maxscale-server
    serverPasswordSecretKeyRef:
      name: maxscale
      key: password
    monitorUsername: maxscale-monitor
    monitorPasswordSecretKeyRef:
      name: maxscale
      key: password
    syncUsername: maxscale-sync
    syncPasswordSecretKeyRef:
      name: maxscale
      key: password
```

Pointing to external MariaDBs has some limitations: Since the operator doesn't have a reference to a `MariaDB` resource (`spec.mariaDbRef`), it will be unable to perform the following actions:

* Infer the monitor module (`spec.monitor.module`), so it will need to be provided by the user.
* Autogenerate authentication credentials (`spec.auth`), so they will need to be provided by the user. See [Authentication](maxscale.md#authentication) section.

## Primary server switchover

{% hint style="info" %}
Only the MariaDB Monitor, to be used with MariaDB replication, supports the primary switchover operation.
{% endhint %}

You can declaratively select the primary server by setting `spec.primaryServer=<server>`:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-repl
spec:
  # [...]
  primaryServer: mariadb-repl-1
  # [...]
```

This will trigger a switchover operation and MaxScale will promote the specified server to be the new primary server.

```bash
kubectl patch maxscale maxscale-repl \
  --type='merge' \
  -p '{"spec":{"primaryServer":"mariadb-repl-1"}}'
  
kubectl get maxscale
NAME            READY   STATUS                                  PRIMARY          AGE
maxscale-repl   False   Switching primary to 'mariadb-repl-1'   mariadb-repl-0   2m15s
```

## Server maintenance

You can put servers in maintenance mode by setting the server field `maintenance=true`:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  # [...]
  servers:
    - name: mariadb-0
      address: mariadb-galera-0.mariadb-galera-internal.default.svc.cluster.local
      port: 3306
      protocol: MariaDBBackend
      maintenance: true
  # [...]
```

## Configuration

Similar to MariaDB, MaxScale allows you to provide global configuration parameters in a `maxscale.conf` file. You don't need to provide this config file directly, but instead you can use the `spec.config.params` to instruct the operator to create the `maxscale.conf`:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  mariaDbRef:
    name: mariadb-galera
  config:
    params:
      log_info: "true"
    volumeClaimTemplate:
      resources:
        requests:
          storage: 100Mi
      accessModes:
        - ReadWriteOnce
```

Both this global configuration and the resources created by the operator using the [MaxScale API](maxscale.md#maxscale-api) are stored under a volume provisioned by the `spec.config.volumeClaimTemplate`. Refer to the [troubleshooting](maxscale.md#troubleshooting) if you are getting errors writing on this volume.

Refer to the [MaxScale reference](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/reference/maxscale-configuration-settings) for more details about the supported parameters.

## Licensing

Starting with MaxScale 26.10, MaxScale Enterprise requires a license key (`license_key`) to start.

To avoid configuring a license on every `MaxScale` resource, the operator supports a single default Enterprise license, configured at the operator level via the `config.enterpriseLicenseKeyRef` Helm value (defaults to a Secret named `enterprise-license-key` with a `license` key, in the operator's own namespace).

The license is resolved in the following order:

1. The Secret referenced by `spec.licenseSecretKeyRef`, which always takes precedence.
2. The operator-level default.

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  mariaDbRef:
    name: mariadb-galera
  licenseSecretKeyRef:
    name: maxscale-license
    key: license
```

Licensing is enforced by the operator: when the image version of a `MaxScale` requires a license and none can be resolved from the operator-level default, the operator emits a `MaxScaleLicenseNotFound` Event and **fails reconciliation** (the `Ready` condition is set to `False`) instead of letting MaxScale start without one. If `spec.licenseSecretKeyRef` is set but its Secret or key cannot be found, reconciliation also fails and the error is reported in the `Ready` condition.

An expired license doesn't fail reconciliation. The operator emits a `MaxScaleLicenseExpired` warning Event with the expiry date and still passes the license to MaxScale. MaxScale itself decides how to behave with an expired license.

{% hint style="info" %}
Only MaxScale images that require a license, currently 26.10 and later, are licensed by the operator. For older images, such as 25.10.x, and for images whose version cannot be determined from the tag (custom images or digest references), the operator neither injects the default license nor fails when it is missing, so set `spec.licenseSecretKeyRef` explicitly if the MaxScale version requires one.
{% endhint %}

{% hint style="info" %}
The default license Secret must live in a namespace the operator watches. This is always the case for cluster-wide installs and for `currentNamespaceOnly` installs, but if the operator is restricted to a fixed set of namespaces that does not include its own (via `WATCH_NAMESPACE`), the default is not resolved and `spec.licenseSecretKeyRef` must be set on each `MaxScale` instead.
{% endhint %}

### License rotation

The resolved license key is embedded in the static `maxscale.cnf` (`license_key=...`), the same file that carries the rest of the global configuration. Because of that, **rotating the license key (via the default Secret or `spec.licenseSecretKeyRef`) changes the config hash and triggers a rolling restart of the MaxScale Pods**, following `spec.updateStrategy`, just like any other change to `spec.config.params`.

{% hint style="warning" %}
The operator only watches the Secret referenced by `spec.licenseSecretKeyRef`, and only when it carries the `enterprise.mariadb.com/watch` label. The default license Secret is not watched: after rotating it, the change is only picked up on the next reconciliation of each `MaxScale`.

To get the rotation picked up immediately, reference the license via `spec.licenseSecretKeyRef` and label the Secret:

```bash
kubectl label secret maxscale-license enterprise.mariadb.com/watch=""
```
{% endhint %}

## Authentication

MaxScale requires authentication with different levels of permissions for the following components/actors:

* [MaxScale API](maxscale.md#maxscale-api) consumed by MariaDB Enterprise Kubernetes Operator.
* Clients connecting to MaxScale.
* MaxScale connecting to MariaDB servers.
* MaxScale monitor connecting to MariaDB servers.
* MaxScale configuration syncer to connect to MariaDB servers. See [high availability](maxscale.md#high-availability) section.

By default, the operator generates this credentials when `spec.mariaDbRef` is set and `spec.auth.generate = true`, but you are still able to provide your own:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  mariaDbRef:
    name: mariadb-galera
  auth:
    generate: false
    adminUsername: mariadb-enterprise-operator
    adminPasswordSecretKeyRef:
      name: maxscale
      key: password
    deleteDefaultAdmin: true
    clientUsername: maxscale-client
    clientPasswordSecretKeyRef:
      name: maxscale
      key: password
    clientMaxConnections: 90
    serverUsername: maxscale-server
    serverPasswordSecretKeyRef:
      name: maxscale
      key: password
    serverMaxConnections: 90 
    monitorUsername: maxscale-monitor
    monitorPasswordSecretKeyRef:
      name: maxscale
      key: password
    monitorMaxConnections: 90 
    syncUsername: maxscale-sync
    syncPasswordSecretKeyRef:
      name: maxscale
      key: password
    syncMaxConnections: 90
```

As you could see, you are also able to limit the number of connections for each component/actor. Bear in mind that, when running in [high availability](maxscale.md#high-availability), you may need to increase this number, as more MaxScale instances implies more connections.

{% hint style="warning" %}
The `spec.auth` fields can't be changed once they have a value. This includes the user names, the `*MaxConnections` limits, `generate`, `deleteDefaultAdmin` and `adminPasswordSecretKeyRef`. The operator fills in defaults for the fields you leave out, so those are fixed from the first reconciliation on as well. Choose the connection limits before you create the `MaxScale`, with enough headroom for high availability.
{% endhint %}

## Immutable fields

The validating webhook rejects changes to these `MaxScale` fields after the resource has been created:

* `spec.mariaDbRef`
* `spec.services[].router`
* `spec.services[].listener.port`
* `spec.priorityClassName`

These fields can't be changed once they have a value, whether you set them or the operator filled them in:

* `spec.monitor.module`
* `spec.serviceAccountName`
* The `spec.auth` fields described in [Authentication](#authentication)

To change one of them, delete the `MaxScale` and create it again.

## Kubernetes `Services`

To enable your applications to communicate with MaxScale, a Kubernetes `Service` is provisioned with all the ports specified in the MaxScale listeners. You have the flexibility to provide a template to customize this `Service`:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  mariaDbRef:
    name: mariadb-galear
  kubernetesService:
    type: LoadBalancer
    metadata:
      annotations:
        metallb.universe.tf/loadBalancerIPs: 172.18.0.224
```

This results in the reconciliation of the following `Service`:

```yaml
apiVersion: v1
kind: Service
metadata:
  annotations:
    metallb.universe.tf/loadBalancerIPs: 172.18.0.229
  name: maxscale-galera
spec:
  # [...]
  ports:
  - name: admin
    port: 8989
    targetPort: 8989
  - name: rw-router-listener
    port: 3306
    targetPort: 3306
  selector:
    app.kubernetes.io/instance: maxscale-galera
    app.kubernetes.io/name: maxscale
  type: LoadBalancer
  # [...]
```

There is also another Kubernetes `Service` to access the GUI, please refer to the [MaxScale GUI](maxscale.md#maxscale-gui) section for further detail.

## Connection

You can leverage the `Connection` resource to automatically configure connection strings as `Secret` resources that your applications can mount:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: Connection
metadata:
  name: connection-maxscale
spec:
  # [...]
  maxScaleRef:
    name: maxscale-galera
  username: maxscale-galera-client
  passwordSecretKeyRef:
    name: maxscale-galera-client
    key: password
  secretName: conn-mxs
  port: 3306
  # [...]
```

Alternatively, you can also provide a connection template to your `MaxScale` resource:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  # [...]
  connection:
    secretName: mxs-galera-conn
    port: 3306
  # [...]
```

Note that, the `Connection` uses the `Service` described in the [Kubernetes Services](maxscale.md#kubernetes-services) section and you are able to specify which MaxScale service to connect to by providing the port (`spec.port`) of the corresponding MaxScale listener.

## High availability

To synchronize the configuration state across multiple replicas, MaxScale stores the configuration externally in a MariaDB table and conducts periodic polling across all replicas. By default, the table `mysql.maxscale_config` is used, but this can be configured by the user as well as the synchronization interval.

Another crucial aspect to consider regarding HA is that only one monitor can be running at any given time to avoid conflicts. This can be achieved via cooperative locking, which can be configured by the user. Refer to [MaxScale docs](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/reference/maxscale-monitors/mariadb-monitor#cooperative-monitoring) for more information.

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  mariaDbRef:
    name: mariadb-galera
  replicas: 2

  monitor:
    name: mariadb-monitor
    module: galeramon
    interval: 2s
    cooperativeMonitoring: majority_of_all
    params:
      disable_master_failback: "false"
      available_when_donor: "false"
      disable_master_role_setting: "false"   

  config:
    sync:
      database: mysql
      interval: 5s
      timeout: 10s
```

Multiple `MaxScale` replicas can be specified by providing the `spec.replicas` field. Note that, `MaxScale` exposes the [scale subresource](https://kubernetes.io/docs/tasks/extend-kubernetes/custom-resources/custom-resource-definitions/#scale-subresource), so you can scale/downscale it by running the following command:

```sh
kubectl scale maxscale maxscale-galera --replicas 3
```

Or even configuring an `HorizontalPodAutoscaler` to do the job automatically.

### Ephemeral runtime configuration

By default, each MaxScale replica persists its runtime configuration on its configuration volume and loads it again on startup. A copy persisted by an older MaxScale version can then conflict with the configuration synchronized from the cluster, for example after a MaxScale upgrade.

Set `spec.config.ephemeral: true` to avoid this:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  # [...]
  replicas: 2
  config:
    ephemeral: true
```

With an ephemeral runtime configuration, MaxScale neither persists nor loads runtime configuration changes from disk. To keep a restarting `Pod` self-sufficient, the operator renders the servers, the monitor and the configuration sync settings into the static configuration, and the `Pod` pulls the rest of the runtime configuration (services, listeners and so on) from the cluster through configuration sync.

`ephemeral` defaults to `false`, and it only takes effect with more than one replica, because it relies on configuration sync.

{% hint style="info" %}
After updating the operator from a version prior to `26.6.7`, every existing `MaxScale` receives one monitor `PATCH`, because the monitor spec hash (`status.monitorSpec`) now also covers `spec.servers`. As a consequence, `mariadbmon` re-acquires its cooperative monitoring locks and automatic failover is paused for about 5 monitor ticks. This does not trigger a switchover or a rolling update.
{% endhint %}

## Point-in-time recovery

While a binlog replay is pending in the related `MariaDB` (for example, when a `MariaDB` is recreated and bootstrapped from a `PointInTimeRecovery`), the MaxScale `Service` has no endpoints, so no new client connections reach MaxScale and no writes can advance the GTIDs during the replay. This is needed because MaxScale reaches the `MariaDB` `Pods` through the internal headless `Service`, which is not fenced. The `Service` routes traffic to MaxScale again once the replay completes.

{% hint style="warning" %}
Fencing the `Service` does not close the client sessions already established through it. By default, `readwritesplit` keeps idle sessions open when the `MariaDB` is recreated and reconnects them to the new primary (`master_reconnection`), so they can write during the replay and cause GTID conflicts.
{% endhint %}

To prevent this, perform a rolling restart of MaxScale right after recreating the `MariaDB`, by updating an annotation in `spec.podMetadata`. This closes the existing sessions, and clients cannot connect again until the replay completes:

```bash
kubectl patch maxscale maxscale-repl --type merge \
  -p "{\"spec\":{\"podMetadata\":{\"annotations\":{\"restartedAt\":\"$(date -u +%FT%TZ)\"}}}}"
```

## Suspend resources

In order to enable this feature, you must set the `--feature-maxscale-suspend` feature flag:

```sh
helm upgrade --install mariadb-enterprise-operator mariadb-enterprise-operator/mariadb-enterprise-operator --set extraArgs={--feature-maxscale-suspend}
```

Then you will be able to suspend any [MaxScale resources](maxscale.md#maxscale-resources), for instance, you can suspend a monitor:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  # [...]
  monitor:
    name: mariadb-monitor
    module: galeramon
    interval: 2s
    cooperativeMonitoring: majority_of_all
    params:
      disable_master_failback: "false"
      available_when_donor: "false"
      disable_master_role_setting: "false"   
    suspend: true
  # [...]
```

## MaxScale GUI

MaxScale offers a great user interface that provides very useful information about the [MaxScale resources](maxscale.md#maxscale-resources). You can enable it by providing the following configuration:

```yaml
apiVersion: enterprise.mariadb.com/v1alpha1
kind: MaxScale
metadata:
  name: maxscale-galera
spec:
  # [...]
  admin:
    port: 8989
    guiEnabled: true
  guiKubernetesService:
    type: LoadBalancer
    metadata:
      annotations:
        metallb.universe.tf/loadBalancerIPs: 172.18.0.231
  # [...]
```

The GUI is exposed via a dedicated Kubernetes `Service` in the same port as the [MaxScale API](maxscale.md#maxscale-api). Once you access, you will need to enter the [MaxScale API](maxscale.md#maxscale-api) credentials configured by the operator in a `Secret`. See the [Authentication](maxscale.md#authentication) section for more details.

![](../../../.gitbook/assets/maxscale-gui.png)

## MaxScale API

MariaDB Enterprise Kubernetes Operator interacts with the [MaxScale REST API](https://app.gitbook.com/s/0pSbu5DcMSW4KwAkUcmX/maxscale-old-versions/mariadb-maxscale-25-01/maxscale-25-01-rest-api) to reconcile the specification provided by the user, considering both the MaxScale status retrieved from the API and the provided spec.

[![Run In Postman](https://run.pstmn.io/button.svg)](https://god.gw.postman.com/run-collection/9776-74dfd54a-2b2b-451f-95ab-006e1d9d9998?action=collection%2Ffork\&source=rip_markdown\&collection-url=entityId%3D9776-74dfd54a-2b2b-451f-95ab-006e1d9d9998%26entityType%3Dcollection%26workspaceId%3Da184b7e4-b1f7-405e-b9ec-ec62ed36dd27)

## Troubleshooting

The operator tracks both the `MaxScale` status in regards to Kubernetes resources as well as the status of the [MaxScale API](maxscale.md#maxscale-api) resources. This information is available on the status field of the `MaxScale` resource, it may be very useful for debugging purposes:

```yaml
status:
  conditions:
  - lastTransitionTime: "2024-02-08T17:29:01Z"
    message: Running
    reason: MaxScaleReady
    status: "True"
    type: Ready
  configSync:
    databaseVersion: 20
    maxScaleVersion: 20
  listeners:
  - name: rw-router-listener
    state: Running
  monitor:
    name: galeramon-monitor
    state: Running
  primaryServer: mariadb-galera-1
  replicas: 1
  servers:
  - name: mariadb-galera-0
    state: Slave, Synced, Running
  - name: mariadb-galera-1
    state: Master, Synced, Running
  - name: mariadb-galera-2
    state: Slave, Synced, Running
  services:
  - name: rw-router
    state: Started
```

Kubernetes events emitted by `mariadb-enterprise-operator` may also be very relevant for debugging. For instance, an event is emitted whenever the primary server changes:

```sh
kubectl get events --field-selector involvedObject.name=mariadb-repl-maxscale --sort-by='.lastTimestamp'

LAST SEEN   TYPE      REASON                         OBJECT                           MESSAGE
24s         Normal    MaxScalePrimaryServerChanged   maxscale/mariadb-repl-maxscale   MaxScale primary server changed from 'mariadb-repl-0' to 'mariadb-repl-1'
```

The operator logs can also be a good source of information for troubleshooting. You can increase its verbosity and enable [MaxScale API](maxscale.md#maxscale-api) request logs by running:

```sh
helm upgrade --install mariadb-enterprise-operator mariadb-enterprise-operator/mariadb-enterprise-operator --set logLevel=debug --set extraArgs={--log-maxscale}
```

### Common errors

#### Permission denied writing `/var/lib/maxscale`

This error occurs when the user that runs the container does not have enough privileges to write in `/var/lib/maxscale`:

```sh
Failed to create directory '/var/lib/maxscale/maxscale.cnf.d': 13, Permission denied
```

To mitigate this, by default, the operator sets the following `securityContext` in the `MaxScale`'s `StatefulSet`:

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: maxscale-galera
spec:
  # [...]
  securityContext:
    fsGroup: 999
    runAsGroup: 999
    runAsNonRoot: true
    runAsUser: 999
  # [...]
```

This enables the `CSIDriver` and the kubelet to recursively set the ownership ofr the `/var/lib/maxscale` folder to the group `999`, which is the one expected by MaxScale. It is important to note that not all the `CSIDrivers` implementations support this feature, see the [CSIDriver documentation](https://kubernetes-csi.github.io/docs/support-fsgroup.html) for further information.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
