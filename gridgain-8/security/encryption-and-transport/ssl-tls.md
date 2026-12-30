---
description: >-
  Configure SSL/TLS encryption for GridGain cluster nodes and clients, enable
  client certificate authentication, and manage certificates.
---

# SSL/TLS

This page explains how to configure SSL/TLS encryption between cluster nodes (both server and client nodes) and thin clients that connect to your cluster.

## Considerations

To ensure a sufficient level of security, give each node (server or client) its own unique certificate in the node's key store, including the private key.
This certificate must be trusted by all other server nodes.

For step-by-step instructions and a script that generates the private keys and certificates, see [How to Configure SSL/TLS/HTTPS Security](../../gridgain8-get-started/how-to-guides/ssl-tls-step-by-step.md).

## Certificates from a Certificate Authority

A certificate you buy from a commercial CA is signed by an intermediate CA, not by the CA's root, so it comes with a chain of intermediate certificates that link it to that root.

- The **key store** holds the node's private key, the signed certificate, and every intermediate certificate above it. GridGain presents the whole chain during the handshake. A key store that holds the node certificate alone lets the node start, and then fails every client with `No trusted certificate found`.
- The **trust store** holds only the root certificate of the CA. Clients build the rest of the chain from the certificates the node sends them.
- If your CA is publicly trusted, leave `trustStoreFilePath` unset. GridGain then falls back to the JDK trust store, `$JAVA_HOME/lib/security/cacerts`, which already holds the public root certificates. Client authentication against a private CA still needs a trust store of its own.
- `keyStoreType` and `trustStoreType` both default to `JKS`. Set them to `PKCS12` for `.p12` stores, which is what OpenSSL produces.

For the commands that create the request, import the signed reply with its chain, and build the trust store, see [Using Certificates from a Certificate Authority](../../gridgain8-get-started/how-to-guides/ssl-tls-step-by-step.md#using-certificates-from-a-certificate-authority).

## SSL/TLS for Nodes

To enable SSL/TLS for cluster nodes, configure an `SSLContext` factory in the node configuration.
Use `org.apache.ignite.ssl.SslContextFactory`, the default factory, which initializes the SSL context from a configurable key store.

The following example configures `SslContextFactory`:

{% tabs %}
{% tab title="XML" %}
```xml
<bean class="org.apache.ignite.configuration.IgniteConfiguration">

    <property name="sslContextFactory">
        <bean class="org.apache.ignite.ssl.SslContextFactory">
            <property name="keyStoreType" value="PKCS12"/>
            <property name="keyStoreFilePath" value="keystore/node.p12"/>
            <property name="keyStorePassword" value="123456"/>
            <property name="trustStoreType" value="PKCS12"/>
            <property name="trustStoreFilePath" value="keystore/trust.p12"/>
            <property name="trustStorePassword" value="123456"/>
            <property name="protocol" value="TLSv1.3"/>
        </bean>
    </property>

</bean>
```
{% endtab %}

{% tab title="Java" %}
```java
IgniteConfiguration igniteCfg = new IgniteConfiguration();

SslContextFactory factory = new SslContextFactory();

factory.setKeyStoreFilePath("keystore/node.p12");
factory.setKeyStorePassword("123456".toCharArray());
factory.setTrustStoreFilePath("keystore/trust.p12");
factory.setTrustStorePassword("123456".toCharArray());
factory.setProtocol("TLSv1.3");

igniteCfg.setSslContextFactory(factory);
```
{% endtab %}

{% tab title="C#/.NET" %}
```csharp
var cfg = new IgniteConfiguration
{
    SslContextFactory = new SslContextFactory
    {
        KeyStoreFilePath = "server.p12",
        KeyStorePassword = "123",
        TrustStoreFilePath = "trust.p12",
        TrustStorePassword = "345"
    }
};

Ignition.Start(cfg);
```
{% endtab %}

{% tab title="C++" %}
The C++ API has no `SslContextFactory`. A C++ node reads its SSL configuration from the Spring XML file you pass to `IgniteConfiguration::springCfgPath`, so use the XML form above.
{% endtab %}
{% endtabs %}

The key store must contain the node's certificate, including its private key.
The trust store must contain the trusted certificates for all other cluster nodes.

You can set other properties, such as the key algorithm, the key store type, or the trust manager. For the full list, see [SslContextFactory Properties](#sslcontextfactory-properties).

After the node starts, the log shows the following message:

```text
Security status [authentication=off, tls/ssl=on]
```

## SSL/TLS for Thin Clients and JDBC/ODBC

GridGain uses the same SSL/TLS properties for all clients, including thin clients and JDBC/ODBC connections. You set these properties in the client connector configuration, which is the `IgniteConfiguration.clientConnectorConfiguration` property.

To enable SSL/TLS for client connections, set the `sslEnabled` property to `true` in the client connector configuration.
The connector can use its own `SslContextFactory`, or reuse the [factory configured for nodes](#ssl-tls-for-nodes).

Give the client connector its own factory where you can. A single trust store guarding both the client connector and the discovery ports lets a server node join the cluster with a client certificate.

{% hint style="warning" %}
`useIgniteSslContextFactory` chooses between the two factories, and it defaults to `true`. Set it to `false` whenever you configure `ClientConnectorConfiguration.sslContextFactory`. At the default, the connector ignores that factory and looks for one on `IgniteConfiguration`. If there is none, the node fails to start with `Failed to create client listener (SSL is enabled but factory is null)`.
{% endhint %}

Then configure SSL on the client side the same way. See the documentation of the client you use for details.

The following example sets an `SslContextFactory` for client connections:

{% tabs %}
{% tab title="XML" %}
```xml
<property name="clientConnectorConfiguration">
    <bean class="org.apache.ignite.configuration.ClientConnectorConfiguration">
        <property name="sslEnabled" value="true"/>
        <property name="useIgniteSslContextFactory" value="false"/>
        <property name="sslContextFactory">
            <bean class="org.apache.ignite.ssl.SslContextFactory">
                <property name="keyStoreType" value="PKCS12"/>
                <property name="keyStoreFilePath" value="keystore/node.p12"/>
                <property name="keyStorePassword" value="123456"/>
                <property name="trustStoreType" value="PKCS12"/>
                <property name="trustStoreFilePath" value="keystore/client-trust.p12"/>
            </bean>
        </property>
    </bean>
</property>
```
{% endtab %}

{% tab title="Java" %}
```java
IgniteConfiguration igniteCfg = new IgniteConfiguration();

ClientConnectorConfiguration clientCfg = new ClientConnectorConfiguration();
clientCfg.setSslEnabled(true);
clientCfg.setUseIgniteSslContextFactory(false);
SslContextFactory sslContextFactory = new SslContextFactory();
sslContextFactory.setKeyStoreFilePath("/path/to/server.p12");
sslContextFactory.setKeyStorePassword("123456".toCharArray());

sslContextFactory.setTrustStoreFilePath("/path/to/client-trust.p12");
sslContextFactory.setTrustStorePassword("123456".toCharArray());

clientCfg.setSslContextFactory(sslContextFactory);

igniteCfg.setClientConnectorConfiguration(clientCfg);
```
{% endtab %}

{% tab title="C#/.NET" %}
The .NET `ClientConnectorConfiguration` exposes no SSL properties. Configure the client connector in the node's Spring XML configuration or in Java.

A .NET thin client then connects to it like this:

```csharp
var cfg = new IgniteClientConfiguration
{
    Endpoints = new[] {"127.0.0.1:10800"},
    SslStreamFactory = new SslStreamFactory
    {
        CertificatePath = ".../certs/client.pfx",
        CertificatePassword = "password",
    }
};
using (var client = Ignition.StartClient(cfg))
{
    //...
}
```
{% endtab %}

{% tab title="C++" %}
The C++ API has no client connector configuration. Configure the client connector in the node's Spring XML configuration or in Java.

A C++ thin client then connects to it over SSL through `IgniteClientConfiguration::SetSslMode`, `SetSslCertFile`, `SetSslKeyFile`, and `SetSslCaFile`.
{% endtab %}
{% endtabs %}

To reuse the SSLContext factory configured for nodes, set the `sslEnabled` property to `true` and leave `useIgniteSslContextFactory` at its default. `ClientConnectorConfiguration` then uses the SSLContext configured in `IgniteConfiguration`:

{% tabs %}
{% tab title="XML" %}
```xml
<property name="clientConnectorConfiguration">
    <bean class="org.apache.ignite.configuration.ClientConnectorConfiguration">
        <property name="sslEnabled" value="true"/>
    </bean>
</property>
```
{% endtab %}

{% tab title="Java" %}
```java
ClientConnectorConfiguration clientConnectionCfg = new ClientConnectorConfiguration();
clientConnectionCfg.setSslEnabled(true);
```
{% endtab %}

{% tab title="C#/.NET" %}
Not supported.
{% endtab %}

{% tab title="C++" %}
Not supported.
{% endtab %}
{% endtabs %}

## Configuring Client SSL/TLS Authentication

In most cases, SSL/TLS certificates on the server nodes are enough. Some security policies also require the server to validate client certificates, which is known as client SSL/TLS authentication, mutual authentication, or two-way SSL. You can configure it for every type of GridGain client.

### Thick Client SSL/TLS Authentication

By default, thick clients have certificate validation enabled.

To disable it, set `SslContextFactory.needClientAuth=false` on the server nodes.

### Thin Client SSL/TLS Authentication

By default, thin clients are not required to have client certificates.

To enable client certificate validation, set `ClientConnectorConfiguration.sslClientAuth=true` on the server nodes. This setting overrides `needClientAuth` on the factory that the client connector uses.

### Management Tool SSL/TLS Authentication

By default, management scripts such as `control.sh|bat`, `management.sh|bat`, and `snapshot-utility.sh|bat` are not required to have client certificates.

To enable client certificate validation, set `ConnectorConfiguration.sslClientAuth=true` on the server nodes. This setting applies to the TCP connector on port `11211`, which the management scripts use, and overrides `needClientAuth` on the factory.

### REST SSL/TLS Authentication

By default, REST does not require client certificate validation. The Jetty configuration controls this behavior, and `ConnectorConfiguration.sslClientAuth` has no effect on it.

To enable client certificate validation, use the following Jetty `SslContextFactory` configuration on the server nodes:

{% code title="XML" %}
```xml
<New id="sslContextFactory" class="org.eclipse.jetty.util.ssl.SslContextFactory$Server">
    <Set name="keyStorePath">server.p12</Set>
    <Set name="keyStorePassword">123456</Set>
    <Set name="keyStoreType">PKCS12</Set>
    <Set name="trustStorePath">trust.p12</Set>
    <Set name="trustStorePassword">123456</Set>
    <Set name="trustStoreType">PKCS12</Set>
    <Set name="needClientAuth">true</Set>
</New>
```
{% endcode %}

## Disabling Certificate Validation Completely

Disabling certificate validation is useful when you connect to a server that has a self-signed certificate.
To do so, pass the trust manager returned by `SslContextFactory.getDisabledTrustManager()` to the factory.

{% tabs %}
{% tab title="XML" %}
```xml
<bean class="org.apache.ignite.configuration.IgniteConfiguration">

    <property name="sslContextFactory">
        <bean class="org.apache.ignite.ssl.SslContextFactory">
            <property name="keyStoreType" value="PKCS12"/>
            <property name="keyStoreFilePath" value="keystore/node.p12"/>
            <property name="keyStorePassword" value="123456"/>
            <property name="trustManagers">
                <bean class="org.apache.ignite.ssl.SslContextFactory" factory-method="getDisabledTrustManager"/>
            </property>
        </bean>
    </property>

</bean>
```
{% endtab %}

{% tab title="Java" %}
```java
IgniteConfiguration igniteCfg = new IgniteConfiguration();

SslContextFactory factory = new SslContextFactory();

factory.setKeyStoreFilePath("keystore/node.p12");
factory.setKeyStorePassword("123456".toCharArray());
factory.setTrustManagers(SslContextFactory.getDisabledTrustManager());

igniteCfg.setSslContextFactory(factory);
```
{% endtab %}
{% endtabs %}

A disabled trust manager is not the same as disabled client authentication.
With `SslContextFactory.getDisabledTrustManager()`, every node still needs a certificate, but its validity is not checked.
With client authentication disabled, clients need no certificate at all.

## Upgrading Certificates

If your SSL certificates are about to expire or have been compromised, you can install new certificates without shutting down the whole cluster.

`SslContextFactory` caches the SSL context after it first creates one, so a node picks up a new certificate only when it restarts.

### Trusted Certificate

If all cluster nodes trust the new certificate, import it, including the private key, into the key store of the corresponding node, and remove the old certificate. Then gracefully restart the node. Repeat this procedure for every certificate you want to update.

### Untrusted Certificate

Use this approach when the new certificate is issued by the same certificate authority but is not yet trusted by every node.

Repeat the following procedure for the nodes where the certificate is not trusted:

1. Import the new certificate to the trusted store of the node.
2. Gracefully restart the node.
3. Repeat these steps for all server nodes.

### Certificate from a New Certificate Authority

Nodes can hold certificates from different authorities at the same time, provided every node trusts both. Move to a new CA in two passes, each one a rolling restart:

1. Import the root certificate of the new CA into the trust store of every node, then restart the nodes one at a time. Update the trust stores of your clients and tools in this pass as well.
2. Replace the key store of each node with its new certificate, then restart the nodes one at a time again.
3. Optionally, in a third pass, remove the old root certificate from the trust stores once no node presents a certificate from the old CA.

Keep the order. A node whose certificate the others do not yet trust fails to start with `Unable to establish secure connection. Was remote cluster configured with SSL?`, caused by `Received fatal alert: bad_certificate`. The running nodes log the misleading `Failed to initialize connection (missing SSL configuration on remote node?)`.

If a maintenance window is simpler, deactivate the cluster, stop the nodes, update every certificate, and restart instead.

## SslContextFactory Properties

`SslContextFactory` supports the following properties:

| Property | Description | Default |
|---|---|---|
|`cipherSuites`|The cipher suites to enable. When unset, the JDK defaults apply.|`N/A`|
|`keyAlgorithm`|The key manager algorithm used to create a key manager. Specifying a different trust manager algorithm is not supported.|The value of the `ssl.KeyManagerFactory.algorithm` system property, or `SunX509`|
|`keyStoreFilePath`|The path to the key store file. This is a mandatory parameter, because the SSL context cannot be initialized without a key manager.|`N/A`|
|`keyStorePassword`|The key store password.|`N/A`|
|`keyStoreType`|The key store type.|`JKS`, or the value of the `javax.net.ssl.keyStoreType` system property|
|`needClientAuth`|Whether the connecting clients are required to have a trusted SSL/TLS certificate. For thin clients and management tools, `ClientConnectorConfiguration.sslClientAuth` and `ConnectorConfiguration.sslClientAuth` override this value.|`true`|
|`protocol`|The protocol for secure transport. [Supported algorithms](https://docs.oracle.com/en/java/javase/17/docs/specs/security/standard-names.html#sslcontext-algorithms).|`TLS`|
|`protocols`|The protocol versions to enable. When unset, the JDK defaults apply.|`N/A`|
|`trustManagers`|A list of pre-configured trust managers. Set either this property or `trustStoreFilePath`.|`N/A`|
|`trustStoreFilePath`|The path to the trust store file. Set either this property or `trustManagers`. When neither is set, GridGain uses the JDK trust store, `$JAVA_HOME/lib/security/cacerts`.|`N/A`|
|`trustStorePassword`|The trust store password.|`N/A`|
|`trustStoreType`|The trust store type.|`JKS`, or the value of the `javax.net.ssl.keyStoreType` system property|

## See Also

- [How to Configure SSL/TLS/HTTPS Security](../../gridgain8-get-started/how-to-guides/ssl-tls-step-by-step.md)

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
