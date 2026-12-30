---
description: >-
  Set up SSL/TLS to secure GridGain node-to-node, thin-client (ODBC/JDBC), and HTTPS REST traffic with a self-signed certificate authority.
---

# How to Configure SSL/TLS/HTTPS Security

## Prerequisites

- A **GridGain 8** cluster
- **OpenSSL** 1.1.1 or later
- **JDK 17, 21, or 25** (OpenJDK)
- The Java **keytool** utility

## Overview

GridGain's distributed processing sends data between nodes, thin clients, and other applications connected to the cluster. By default it sends that data in plain text, which may not be safe for your organization's most sensitive data.

This guide explains how to use SSL/TLS to secure the connections between cluster nodes, thin clients, and HTTPS clients.

## Configuration and Preparation

This example uses the following applications:

| Item | Version |
| --- | --- |
| GridGain | 8.10.X |
| Security Protocol Version | TLSv1.3 (the JDK default) |
| OpenSSL | 3.6 |
| JDK | OpenJDK 17 |

Your JDK may support the [standard SSLContext algorithms](https://docs.oracle.com/en/java/javase/17/docs/specs/security/standard-names.html#sslcontext-algorithms). Check the release documentation of your JDK to see which of them it supports. By default, Java 17 enables the following protocols:

- TLSv1.2
- TLSv1.3

TLSv1 and TLSv1.1 are disabled by the default JDK security policy. The example sets no `protocol` property on `SslContextFactory`, so connections negotiate the highest protocol both ends support, which is TLSv1.3.

To obtain an SSL certificate from a certificate authority (CA), you generate a certificate signing request (CSR). A CSR holds the public key of a key pair and the subject fields that describe its owner. Both are copied into the certificate when it is signed.

This guide creates its own certificate authority, so that you can follow it end to end on a single machine. If you buy your certificates instead, see [Using Certificates from a Certificate Authority](#using-certificates-from-a-certificate-authority).

Create a certificate authority to sign the certificates of your GridGain nodes:

Steps 1 to 4 below explain each command. Step 5 collects them into one script that runs the whole sequence, so you can read the steps first and then run the script.

{% hint style="warning" %}
Run every command in this guide in an empty working directory. The script in step 5 starts by deleting files that match patterns such as `ca.*`, `trust*`, `in*`, and `*pem`, including the ones you create in steps 1 to 4.
{% endhint %}

The commands use a shell variable for the store password. Set it before you start:

```bash
export PASS=qwerty
```

1. Write the subject fields of the CA into a configuration file (`ca_key.conf`):

   ```bash
   cat << EOF > ca_key.conf
   [req]
   prompt                 = no
   distinguished_name     = dn
   req_extensions         = req_ext
   [ dn ]
   countryName            = US
   stateOrProvinceName    = New York
   localityName           = New York
   organizationName       = GridGain
   commonName             = localhost
   organizationalUnitName = IT
   emailAddress           = node@test.local
   [ req_ext ]
   subjectAltName         = @alt_names
   [ alt_names ]
   DNS.1                  = localhost
   EOF
   ```

   Set the fields to match your organization:

   | Field | Value |
   | --- | --- |
   | `countryName` | The two-letter country code where your company is legally located. |
   | `stateOrProvinceName` | The state or province where your company is legally located. |
   | `localityName` | The city where your company is legally located. |
   | `organizationName` | Your company's legally registered name, such as `YourCompany, Inc.` |
   | `organizationalUnitName` | The name of your department within the organization. |
   | `commonName` | The fully qualified domain name, such as `www.example.com`. |
   | `emailAddress` | Your email address. |

   Then generate a CSR and a private key:

   ```bash
   openssl req -new -newkey rsa:2048 -nodes -config ca_key.conf -out ca.csr -keyout ca.key
   ```

   The following options are used here:

   - `-new` - a CSR is being generated
   - `-newkey rsa:2048` - the key is a 2048-bit RSA key
   - `-nodes` - the private key is *not* encrypted with a passphrase
   - `-config` - the file that supplies the subject fields

   Because `ca_key.conf` sets `prompt = no`, the command reads the subject from the file instead of asking for it. This creates the `ca.csr` and `ca.key` files.

2. Generate the CA certificate.

   First write the extensions that mark the certificate as a certificate authority (`ca_ext.cnf`):

   ```bash
   cat << EOF > ca_ext.cnf
   basicConstraints     = critical,CA:TRUE
   keyUsage             = critical,keyCertSign,cRLSign
   subjectKeyIdentifier = hash
   EOF
   ```

   Then sign the request with its own key:

   ```bash
   openssl x509 -trustout -signkey ca.key -req -in ca.csr -extfile ca_ext.cnf -days 3650 -out ca.pem
   ```

   The following options are used here:

   - `-req` - the input is a CSR
   - `-signkey` - the key that signs the certificate, which makes it self-signed
   - `-trustout` - marks the output as a trusted certificate
   - `-extfile` - the extensions to write into the certificate
   - `-days` - how long the certificate stays valid
   - `-in` - which CSR will be used
   - `-out` - path to the generated certificate

   {% hint style="info" %}
   Keep `-days` too. Without it `openssl x509` issues the certificate for 30 days, while `ca.cnf` gives every certificate the CA signs 365 days. The CA would then expire first and break the whole chain, with the node and client certificates still looking valid.
   {% endhint %}

   This creates `ca.pem`, the self-signed certificate of the new CA. You can now use it to sign certificates. Browsers and other HTTPS clients reject it, because anyone could have issued it, but it is sound for cluster nodes as long as `ca.key` stays private.

   {% hint style="warning" %}
   Keep `-extfile ca_ext.cnf`. Without `basicConstraints = CA:TRUE`, `ca.pem` is not a valid CA certificate, and any client that validates the full certificate path rejects the chain. OpenSSL fails with `error 79 ... invalid CA certificate`, so the ODBC driver and a Jetty listener that requires client certificates both refuse the connection. Node-to-node and thin JDBC connections do not expose the problem, because `SslContextFactory` uses the legacy `SunX509` trust manager, which does not validate the path.
   {% endhint %}

3. Put the CA certificate into a Java trust store:

   ```bash
   keytool -deststorepass ${PASS} -noprompt -import -file ca.pem -alias CertificateAuthority -keystore trust.jks
   ```

   The following options are used here:

   - `-import` - add a certificate to the store
   - `-file` - the certificate to add
   - `-keystore` - the store to add it to
   - `-alias` - a unique name for the certificate within the store
   - `-deststorepass` - the password of the store

   This creates the `trust.jks` file. Every node has its own private key and its own certificate, each signed by this CA.

4. Prepare the configuration file (`ca.cnf`):

   ```bash
   cat << EOF > ca.cnf
   [ ca ]
   default_ca = CertificateAuthority

   [ CertificateAuthority ]
   certificate = ./ca.pem
   database = ./index.txt
   private_key = ./ca.key
   new_certs_dir = ./
   default_md = sha256
   policy = policy_match
   serial = ./serial
   default_days = 365

   [policy_match]
   commonName = supplied
   EOF
   ```

   Then create the `index.txt` and `serial` files that `openssl ca` keeps its records in:

   ```bash
   touch index.txt
   echo 01 > serial
   ```

   Now you are ready to configure SSL in the GridGain cluster. Make sure that you have all the following files:

   ```
   ca.cnf  ca.csr  ca_ext.cnf  ca.key  ca_key.conf  ca.pem  index.txt  serial  trust.jks
   ```

5. Use the following script to generate the certificates for your GridGain cluster.

   {% hint style="warning" %}
   The script starts by deleting every file that matches `node.*`, `client.*`, `rest.*`, `ca.*`, `in*`, `seri*`, `trust*`, `*pem`, `*cnf`, and `*conf`. Run it in a directory that holds nothing else.
   {% endhint %}

   ```bash
   #!/usr/bin/env bash

   set -x

   # Certificates password.
   PASS=qwerty

   # Server.
   SERVER_DN="CN=localhost,OU=ID,O=GG,L=Hursley,ST=Hants,C=GB"

   # Client.
   CLIENT_DN="CN=client.com,OU=Qs,O=GG,L=WEWe,ST=Asda,C=GB"

   # Cleanup.
   rm -vf node.*
   rm -vf client.*
   rm -vf rest.*
   rm -vf ca.*
   rm -vf in*
   rm -vf seri*
   rm -vf trust*
   rm -vf *pem
   rm -vf *cnf
   rm -vf *conf

   # ca key config.
   cat << EOF > ca_key.conf
   [req]
   prompt                 = no
   distinguished_name     = dn
   req_extensions         = req_ext
   [ dn ]
   countryName            = US
   stateOrProvinceName    = New York
   localityName           = New York
   organizationName       = GridGain
   commonName             = localhost
   organizationalUnitName = IT
   emailAddress           = node@test.local
   [ req_ext ]
   subjectAltName         = @alt_names
   [ alt_names ]
   DNS.1                  = localhost
   EOF

   # ca configuration file
   cat << EOF > ca.cnf
   [ ca ]
   default_ca = CertificateAuthority

   [ CertificateAuthority ]
   certificate = ./ca.pem
   database = ./index.txt
   private_key = ./ca.key
   new_certs_dir = ./
   default_md = sha256
   policy = policy_match
   serial = ./serial
   default_days = 365

   [policy_match]
   commonName = supplied
   EOF

   # ca extensions: without these, ca.pem is not a valid CA certificate
   cat << EOF > ca_ext.cnf
   basicConstraints     = critical,CA:TRUE
   keyUsage             = critical,keyCertSign,cRLSign
   subjectKeyIdentifier = hash
   EOF

   touch index.txt
   echo 01 > serial

   # Generate CA
   openssl req -new -newkey rsa:2048 -nodes -config ca_key.conf -out ca.csr -keyout ca.key
   openssl x509 -trustout -signkey ca.key -req -in ca.csr -extfile ca_ext.cnf -days 3650 -out ca.pem
   keytool -deststorepass ${PASS} -noprompt -import -file ca.pem -alias CertificateAuthority -keystore trust.jks

   # Generate node certificates
   keytool -genkey -keyalg RSA -keysize 2048 -alias node -deststorepass ${PASS} -keystore node.jks -noprompt \
    -dname ${SERVER_DN} \
    -storepass ${PASS} \
    -keypass ${PASS}
   keytool -deststorepass ${PASS} -certreq -alias node -file node.csr -keystore node.jks
   openssl ca -batch -config ca.cnf -out node.pem -infiles node.csr
   keytool -deststorepass ${PASS} -import -alias ca -keystore node.jks -file ca.pem -noprompt
   keytool -deststorepass ${PASS} -import -alias node -keystore node.jks -file node.pem -noprompt

   # Generate Client certificates
   keytool -genkey -keyalg RSA -keysize 2048 -alias client -deststorepass ${PASS} -keystore client.jks -noprompt \
    -dname ${CLIENT_DN} \
    -storepass ${PASS} \
    -keypass ${PASS}
   keytool -deststorepass ${PASS} -certreq -alias client -file client.csr -keystore client.jks
   openssl ca -batch -config ca.cnf -out client.pem -infiles client.csr
   keytool -deststorepass ${PASS} -import -alias ca -keystore client.jks -file ca.pem -noprompt
   keytool -deststorepass ${PASS} -import -alias client -keystore client.jks -file client.pem -noprompt
   keytool -importkeystore -srcstoretype JKS -deststoretype PKCS12 -srckeystore client.jks -destkeystore client.p12 -srcstorepass ${PASS} -deststorepass ${PASS} -srcalias client -destalias client -noprompt
   openssl pkcs12 -in client.p12 -out client_odbc.pem -passin pass:${PASS} -nodes
   ```

   The script generates the following files:

   - `node.jks` - the key store of a cluster node
   - `trust.jks` - the trust store that holds the CA certificate, used by every node and Java client
   - `client.jks` - a key store for thin client connections; any cluster node can use it too
   - `client_odbc.pem` - the client certificate and private key, for ODBC connections
   - `ca.pem` - the CA certificate, used as the CA file by ODBC and other OpenSSL-based clients


## Using Certificates from a Certificate Authority

The steps above create a private CA, which suits a test cluster. In production you usually buy certificates from a commercial CA instead. The commands below use the `PASS` variable set at the start of this guide.

A commercial CA signs your certificate with an intermediate CA, not with its root, so the signed certificate arrives with a **chain**: the intermediate certificates that link it to the root. The node presents that chain to its clients during the handshake, so the chain has to be in the key store. Everything after this section then works unchanged, because the result is still a `node.jks` key store and a `trust.jks` trust store.

### Request the Certificate

1. Create the key store and the key pair, and list every host name and IP address that clients use to reach the node:

   ```bash
   keytool -genkeypair -alias node -keyalg RSA -keysize 2048 \
     -dname "CN=node1.example.com, O=My Company, C=US" \
     -ext "san=dns:node1.example.com,ip:10.0.0.11" \
     -keystore node.jks -storepass ${PASS} -keypass ${PASS}
   ```

2. Create the certificate signing request. Repeat the host names, because the request carries its own copy of them:

   ```bash
   keytool -certreq -alias node -file node.csr -keystore node.jks -storepass ${PASS} \
     -ext "san=dns:node1.example.com,ip:10.0.0.11"
   ```

3. Send `node.csr` to your CA. Never send `node.jks`, which holds the private key.

   The CA returns the signed certificate, and either a separate chain file or a bundle that holds the certificate and the chain together. File names differ between authorities. The examples below call them `node.crt`, `intermediate.pem`, and `root.pem`.

   {% hint style="warning" %}
   Ask for an RSA certificate if ODBC clients connect to your cluster. The ODBC driver reads `SSL_KEY_FILE` as an RSA key and cannot load an ECDSA key.
   {% endhint %}

### Import the Signed Certificate

`keytool` installs a signed certificate only if it can follow the chain from that certificate up to a self-signed root. Put the whole chain into one file, your certificate first, then import it:

```bash
cat node.crt intermediate.pem root.pem > node_fullchain.pem

keytool -importcert -noprompt -alias node -file node_fullchain.pem \
  -keystore node.jks -storepass ${PASS}
```

```
Certificate reply was installed in keystore
```

Use the same alias as in step 1. With a different alias, `keytool` reports `Certificate was added to keystore` and files the certificate as a separate trusted entry, leaving your private key with the self-signed certificate it was created with.

{% hint style="warning" %}
`Failed to establish chain from reply` means the file is missing part of the chain. Add the root certificate as well: the intermediate certificates alone are not enough.
{% endhint %}

### Build the Key Store from PEM Files

Follow this section instead of the previous one when you created the private key with OpenSSL rather than `keytool`. Pass the chain with `-certfile`:

```bash
cat intermediate.pem root.pem > chain.pem

openssl pkcs12 -export -in node.crt -inkey node.key -certfile chain.pem \
  -name node -out node.p12 -passout pass:${PASS}
```

Without `-certfile`, the key store holds your certificate alone and clients cannot verify it.

This produces a PKCS12 key store, so set `keyStoreType` to `PKCS12` in the node configuration. The default is `JKS`.

### Set Up the Trust Store

The trust store needs only the root certificate of the CA. The node sends the intermediate certificates itself, so clients build the rest of the chain from what they receive:

```bash
keytool -importcert -noprompt -alias ca-root -file root.pem \
  -keystore trust.jks -storepass ${PASS}
```

Clients need the same root certificate, unless your CA is publicly trusted.

{% hint style="info" %}
A publicly trusted CA needs no trust store at all. Leave `trustStoreFilePath` unset and GridGain falls back to the JDK trust store, `$JAVA_HOME/lib/security/cacerts`, which already holds the public root certificates. A JDBC connection then needs only `sslMode=require`, and an ODBC connection needs no `SSL_CA_FILE`. Client authentication against a private CA still needs a trust store of its own.
{% endhint %}

{% hint style="warning" %}
A JDBC connection cannot name a trust store on its own. Any `ssl` parameter besides `sslMode` makes the driver require a client key store as well. Pass `sslClientCertificateKeyStoreUrl` and its password alongside the trust store parameters, even when the node asks clients for no certificate. Without them the connection fails with `Failed to connect to server`, and the real cause arrives as a suppressed exception: `NullPointerException: Ouch! Argument cannot be null: keyStoreFilePath`.
{% endhint %}

### Verify the Chain

Check the key store before you start the node. The chain length counts your certificate plus every CA certificate above it, so it is at least two:

```bash
keytool -list -v -alias node -keystore node.jks -storepass ${PASS} | grep "Certificate chain length"
```

```
Certificate chain length: 3
```

Once the node runs, check what it sends:

```bash
openssl s_client -connect localhost:11110 -CAfile root.pem < /dev/null
```

The output lists every certificate of the chain and ends with `Verify return code: 0 (ok)`.

A chain length of 1 means the key store holds your certificate alone. The node starts normally, and clients fail at the handshake instead: `unable to verify the first certificate` for OpenSSL-based clients, and `No trusted certificate found` for Java clients.

## SSL/TLS for Cluster Nodes

Before you configure a GridGain node, generate a private key for it. The steps below cover one node; repeat them for each node in the cluster.

They use the `PASS` and `SERVER_DN` shell variables from the script in step 5. Set them first if you run the commands by hand:

```bash
export PASS=qwerty
export SERVER_DN="CN=localhost,OU=ID,O=GG,L=Hursley,ST=Hants,C=GB"
```

1. Generate the key pair for the node:

   ```bash
   keytool -genkey -keyalg RSA -keysize 2048 -alias node -deststorepass ${PASS} -keystore node.jks -noprompt \
    -dname ${SERVER_DN} \
    -storepass ${PASS} \
    -keypass ${PASS}
   ```

   This creates the `node.jks` file.

2. Generate the CSR for the node:

   ```bash
   keytool -deststorepass ${PASS} -certreq -alias node -file node.csr -keystore node.jks
   ```

   This creates the `node.csr` file.

3. Using the previously created `ca.cnf`, create a signed certificate for the node:

   ```bash
   openssl ca -batch -config ca.cnf -out node.pem -infiles node.csr
   ```

   This creates the `node.pem` certificate.

4. Add the `node.pem` and `ca.pem` certificates to the node key store:

   ```bash
   keytool -deststorepass ${PASS} -import -alias ca -keystore node.jks -file ca.pem -noprompt
   keytool -deststorepass ${PASS} -import -alias node -keystore node.jks -file node.pem -noprompt
   ```

   The `node.jks` file now holds the node's private key, its signed certificate, and the CA certificate. Use `node.jks` and `trust.jks` in the node configuration:

   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <beans xmlns="http://www.springframework.org/schema/beans"
          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
          xsi:schemaLocation="
          http://www.springframework.org/schema/beans
          http://www.springframework.org/schema/beans/spring-beans.xsd">

       <bean id="grid.cfg"
             class="org.apache.ignite.configuration.IgniteConfiguration">
           <property name="sslContextFactory">
               <bean class="org.apache.ignite.ssl.SslContextFactory">
                   <property name="keyStoreFilePath" value="node.jks"/>
                   <property name="keyStorePassword" value="qwerty"/>
                   <property name="trustStoreFilePath" value="trust.jks"/>
                   <property name="trustStorePassword" value="qwerty"/>
               </bean>
           </property>
           <property name="connectorConfiguration">
               <bean class="org.apache.ignite.configuration.ConnectorConfiguration">
                   <property name="sslEnabled" value="true"/>
                   <property name="sslClientAuth" value="true"/>
                   <property name="jettyPath" value="jetty.xml" />
               </bean>
           </property>
           <property name="clientConnectorConfiguration">
               <bean class="org.apache.ignite.configuration.ClientConnectorConfiguration">
                   <property name="host" value="127.0.0.1"/>
                   <property name="port" value="11110"/>
                   <property name="portRange" value="10"/>
                   <property name="sslEnabled" value="true"/>
                   <property name="useIgniteSslContextFactory" value="false"/>
                   <property name="sslClientAuth" value="true"/>
                   <property name="sslContextFactory">
                       <bean class="org.apache.ignite.ssl.SslContextFactory">
                           <property name="keyStoreFilePath" value="node.jks"/>
                           <property name="keyStorePassword" value="qwerty"/>
                           <property name="trustStoreFilePath" value="trust.jks"/>
                           <property name="trustStorePassword" value="qwerty"/>
                       </bean>
                   </property>
               </bean>
           </property>
           <property name="discoverySpi">
               <bean class="org.apache.ignite.spi.discovery.tcp.TcpDiscoverySpi">
                   <property name="ipFinder">
                       <bean
                           class="org.apache.ignite.spi.discovery.tcp.ipfinder.vm.TcpDiscoveryVmIpFinder">
                           <property name="addresses">
                               <list>
                                   <value>127.0.0.1:47500..47510</value>
                               </list>
                           </property>
                       </bean>
                   </property>
               </bean>
           </property>
           <property name="communicationSpi">
               <bean
                   class="org.apache.ignite.spi.communication.tcp.TcpCommunicationSpi">
                   <property name="localPort" value="48100"/>
                   <property name="localPortRange" value="10"/>
                   <property name="socketWriteTimeout" value="300000"/>
               </bean>
           </property>
           <property name="pluginConfigurations">
               <bean class="org.gridgain.grid.configuration.GridGainConfiguration"/>
           </property>
       </bean>
   </beans>
   ```

5. Start the nodes.

   Java 17 and later enable TLSv1.2 and TLSv1.3 by default, so the example needs no extra JVM options. To pin the protocol, set `-Djdk.tls.client.protocols=TLSv1.2` on the client side and `-Djdk.tls.server.protocols=TLSv1.2` on the server side. Both properties restrict the protocols in use rather than enable new ones.

Now check the logs:

```
[19:02:58] Security status [authentication=off, tls/ssl=on]
```

TLS/SSL is now working. It encrypts the traffic between nodes and proves each node's identity. It grants no permissions. To control what a user may do, see [Authentication](../../security/authentication-and-authorization/authentication.md).

Check what happens when you add a client without the correct certificates:

- A client node with no `SslContextFactory`:

  ```
  Caused by: class org.apache.ignite.spi.IgniteSpiException: Unable to establish secure connection. Was remote cluster configured with SSL? [rmtAddr=/127.0.0.1:47500, errMsg="Failed to deserialize object with given class loader: sun.misc.Launcher$AppClassLoader@18b4aac2"]
  ```

- A client node with an incorrect certificate:

  ```
  Server:

  [19:11:19] Failed to initialize connection (missing SSL configuration on remote node?) [rmtAddr=/127.0.0.1]
  [19:16:45] Failed to initialize connection (missing SSL configuration on remote node?) [rmtAddr=/127.0.0.1]

  Client:

  [19:16:59] Failed to connect to any address from IP finder (will retry to join topology every 2000 ms; change 'reconnectDelay' to configure the frequency of retries): [/127.0.0.1:47500, /127.0.0.1:47501, /127.0.0.1:47502, /127.0.0.1:47503, /127.0.0.1:47504, /127.0.0.1:47505, /127.0.0.1:47506, /127.0.0.1:47507, /127.0.0.1:47508, /127.0.0.1:47509]
  ```

When everything is configured correctly, both nodes discover each other:

```
[19:23:32] Ignite node started OK (id=f0969bc7, instance name=client)
[19:23:32] Topology snapshot [ver=2, locNode=f0969bc7, servers=1, clients=1, state=ACTIVE, CPUs=4, offheap=6.4GB, heap=15.0GB]
```

Everything that starts from an `IgniteConfiguration` uses this method:

- GridGain server nodes (Java, .NET, C++)
- GridGain thick clients (Java, .NET, C++)
- The GridGain thick JDBC driver

The following sections describe how to configure SSL/TLS for thin clients (ODBC/JDBC) and for REST over HTTPS.

## SSL/TLS for Thin Clients (ODBC/JDBC)

To use SSL/TLS between your GridGain cluster and thin clients, configure the `ClientConnectorConfiguration` bean in your nodes' XML configuration:

```xml
<property name="clientConnectorConfiguration">
    <bean class="org.apache.ignite.configuration.ClientConnectorConfiguration">
        <property name="host" value="127.0.0.1"/>
        <property name="port" value="11110"/>
        <property name="portRange" value="10"/>
        <property name="sslEnabled" value="true"/>
        <property name="useIgniteSslContextFactory" value="false"/>
        <property name="sslClientAuth" value="true"/>
        <property name="sslContextFactory">
            <bean class="org.apache.ignite.ssl.SslContextFactory">
                <property name="keyStoreFilePath" value="node.jks"/>
                <property name="keyStorePassword" value="qwerty"/>
                <property name="trustStoreFilePath" value="trust.jks"/>
                <property name="trustStorePassword" value="qwerty"/>
            </bean>
        </property>
    </bean>
</property>
```

{% hint style="warning" %}
`useIgniteSslContextFactory` must be `false` whenever you set `sslContextFactory` on `ClientConnectorConfiguration`. It defaults to `true`, and at that setting the client connector ignores its own factory and uses the one on `IgniteConfiguration` instead. If there is none, the node fails to start with `Failed to create client listener (SSL is enabled but factory is null)`.
{% endhint %}

### Thin JDBC Client

The GridGain thin JDBC driver secures the connection between the driver and the node, including the initial handshake.

The following example opens a secure thin JDBC connection:

```java
String pathToClientJks = "/path/to/client.jks";
String clientPassword = "qwerty";
String pathToTrustStoreJks = "/path/to/trust.jks";
String trustStorePassword = "qwerty";

// Register JDBC driver.
Class.forName("org.apache.ignite.IgniteJdbcThinDriver");

// Open the JDBC connection.
try (Connection conn = DriverManager.getConnection("jdbc:ignite:thin://127.0.0.1:11110?" +
    "sslMode=require&" +
    "sslClientCertificateKeyStoreUrl=" + pathToClientJks + "&" +
    "sslClientCertificateKeyStorePassword=" + clientPassword + "&" +
    "sslTrustCertificateKeyStoreUrl=" + pathToTrustStoreJks + "&" +
    "sslTrustCertificateKeyStorePassword=" + trustStorePassword)) {
    conn.createStatement().executeQuery("select 1");

    System.out.println("Done");
}
catch (SQLException e) {
    e.printStackTrace();
}
```

The following properties are used here:

- `sslMode` - the SSL mode of the connection. `require` enables SSL on the client, which then accepts only SSL connections. `disable`, the default, turns SSL off and accepts only plain connections.
- `sslClientCertificateKeyStoreUrl` - URL of the client key store file
- `sslClientCertificateKeyStorePassword` - client key store password
- `sslTrustCertificateKeyStoreUrl` - URL of the trust store file
- `sslTrustCertificateKeyStorePassword` - trust store password

For the other JDBC parameters, see [JDBC Driver](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/CjGYMsT2MVP4nd3IyW2L/gridgain-8/sql/jdbc/jdbc-driver#parameters).

### Thin ODBC Client

The ODBC driver is native code and cannot read a JKS store, so an ODBC client needs its certificate and key in PEM form. The server node keeps using `node.jks`; export the client credentials from `client.jks`:

```bash
# Extract the client certificate and key into a PEM file.
# This is the private credentials file of the ODBC client.
keytool -importkeystore -srcstoretype JKS -deststoretype PKCS12 -srckeystore client.jks -destkeystore client.p12 -srcstorepass ${PASS} -deststorepass ${PASS} -srcalias client -destalias client -noprompt
openssl pkcs12 -in client.p12 -out client_odbc.pem -passin pass:${PASS} -nodes
```

The CA file is `ca.pem`, the certificate you generated in step 2. No export is needed for it.

{% hint style="danger" %}
Do not build the CA file by exporting `node.jks`. A PEM written from the node key store with `-nodes` contains the node's private key, and the CA file is handed to every ODBC client.
{% endhint %}

Now you are ready to make the ODBC connection using the following connection string:

```
DRIVER={Apache Ignite};ADDRESS=127.0.0.1:11110;SCHEMA=PUBLIC;SSL_MODE=require;SSL_KEY_FILE=client_odbc.pem;SSL_CERT_FILE=client_odbc.pem;SSL_CA_FILE=ca.pem;
```

The driver verifies the node's certificate against `SSL_CA_FILE` and closes the connection if the chain does not validate.

For the full connection string reference, see [Connection String and DSN](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/CjGYMsT2MVP4nd3IyW2L/gridgain-8/sql/odbc/connection-string-dsn#supported-arguments).

## HTTPS for REST

REST can also use a secured connection to the cluster. Configure the Jetty HTTPS server and perform the following additional steps:

1. Prepare the configuration file for generating the certificates:

   ```bash
   cat << EOF > rest.conf
   [req]
   prompt                 = no
   distinguished_name     = dn
   req_extensions         = req_ext
   [ dn ]
   countryName            = US
   stateOrProvinceName    = New York
   localityName           = New York
   organizationName       = GridGain
   commonName             = localhost
   organizationalUnitName = IT
   emailAddress           = rest@test.local
   [ req_ext ]
   subjectAltName         = @alt_names
   [ alt_names ]
   DNS.1                  = localhost
   IP.1                   = 127.0.0.1
   EOF
   ```

   The `commonName` and `alt_names` entries must match the host that clients use to reach the REST endpoint. Otherwise, a client that checks the hostname fails the handshake.

2. Generate the private key and certificate for REST:

   ```bash
   openssl genrsa -des3 -passout pass:${PASS} -out rest.key 2048
   openssl req -new -passin pass:${PASS} -key rest.key -config rest.conf -out rest.csr
   openssl x509 -req -days 365 -in rest.csr -CA ca.pem -CAkey ca.key -set_serial 01 -extensions req_ext -extfile rest.conf -out rest.crt
   openssl pkcs12 -export -in rest.crt -inkey rest.key -passin pass:${PASS} -certfile rest.crt -out rest.p12 -passout pass:${PASS}
   keytool -importkeystore -srckeystore rest.p12 -srcstoretype PKCS12 -destkeystore rest.jks -deststoretype JKS -noprompt -srcstorepass ${PASS} -deststorepass ${PASS}
   ```

3. Prepare the Jetty configuration file for HTTPS support:

   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <!--
   Copyright (C) GridGain Systems. All Rights Reserved.
   _________        _____ __________________        _____
   __  ____/___________(_)______  /__  ____/______ ____(_)_______
   _  / __  __  ___/__  / _  __  / _  / __  _  __ `/__  / __  __ \
   /  /_/ /  _  /    _  /  / /_/ /  / /_/ /  / /_/ / _  /  _  / / /
   \____/   /_/     /_/   \_,__/   \____/   \__,_/  /_/   /_/ /_/
   -->
   <!DOCTYPE Configure PUBLIC "-//Jetty//Configure//EN" "http://www.eclipse.org/jetty/configure.dtd">
   <Configure id="Server" class="org.eclipse.jetty.server.Server">
       <Arg name="threadPool">
           <!-- Default queued blocking thread pool -->
           <New class="org.eclipse.jetty.util.thread.QueuedThreadPool">
               <Set name="minThreads">10</Set>
               <Set name="maxThreads">200</Set>
           </New>
       </Arg>
       <New id="httpsCfg" class="org.eclipse.jetty.server.HttpConfiguration">
           <Set name="secureScheme">https</Set>
           <Set name="securePort">
               <SystemProperty name="IGNITE_JETTY_PORT" default="8443" />
           </Set>
           <Set name="sendServerVersion">true</Set>
           <Set name="sendDateHeader">true</Set>
           <Call name="addCustomizer">
               <Arg>
                   <New class="org.eclipse.jetty.server.SecureRequestCustomizer" />
               </Arg>
           </Call>
       </New>
       <New id="sslContextFactory" class="org.eclipse.jetty.util.ssl.SslContextFactory$Server">
           <Set name="keyStorePath">rest.jks</Set>
           <Set name="keyStorePassword">qwerty</Set>
           <Set name="keyManagerPassword">qwerty</Set>
           <Set name="trustStorePath">trust.jks</Set>
           <Set name="trustStorePassword">qwerty</Set>
       </New>
       <Call name="addConnector">
           <Arg>
               <New class="org.eclipse.jetty.server.ServerConnector">
                   <Arg>
                       <Ref refid="Server" />
                   </Arg>
                   <Arg>
                       <Array type="org.eclipse.jetty.server.ConnectionFactory">
                           <Item>
                               <New class="org.eclipse.jetty.server.SslConnectionFactory">
                                   <Arg>
                                       <Ref refid="sslContextFactory" />
                                   </Arg>
                                   <Arg>http/1.1</Arg>
                               </New>
                           </Item>
                           <Item>
                               <New class="org.eclipse.jetty.server.HttpConnectionFactory">
                                   <Arg>
                                       <Ref refid="httpsCfg" />
                                   </Arg>
                               </New>
                           </Item>
                       </Array>
                   </Arg>
                   <!--
                       Note that in order to override local host and port values,
                       system properties must have names IGNITE_JETTY_HOST and
                       IGNITE_JETTY_PORT accordingly.
                   -->
                   <Set name="host">
                       <SystemProperty name="IGNITE_JETTY_HOST" default="0.0.0.0" />
                   </Set>
                   <Set name="port">
                       <SystemProperty name="IGNITE_JETTY_PORT" default="8443" />
                   </Set>
                   <Set name="idleTimeout">30000</Set>
                   <Set name="reuseAddress">true</Set>
               </New>
           </Arg>
       </Call>
       <Set name="stopAtShutdown">false</Set>
   </Configure>
   ```

4. Make sure the `ignite-rest-http` module is on the node's classpath. It serves the REST endpoint, and without it `jettyPath` has no effect.

   A node started from the binary distribution needs nothing here: GridGain 8.10 ships the module in `libs/ignite-rest-http`, where it is already active.

   For a node you embed in your own application, add the dependency to your `pom.xml` file:

   ```xml
   <dependency>
       <groupId>org.gridgain</groupId>
       <artifactId>ignite-rest-http</artifactId>
       <version>${ignite.version}</version>
   </dependency>
   ```

5. Add the path for Jetty configuration into `connectorConfiguration`:

   ```xml
   <property name="connectorConfiguration">
       <bean class="org.apache.ignite.configuration.ConnectorConfiguration">
           <property name="sslEnabled" value="true"/>
           <property name="sslClientAuth" value="true"/>
           <property name="jettyPath" value="jetty.xml" />
       </bean>
   </property>
   ```

   {% hint style="info" %}
   `sslClientAuth` on `ConnectorConfiguration` applies to the TCP connector on port `11211`, not to Jetty. To require a client certificate for REST requests, add `<Set name="needClientAuth">true</Set>` to the `sslContextFactory` bean in `jetty.xml`. The handshake then fails for a client that sends no certificate, and for one whose certificate does not validate against the Jetty trust store.
   {% endhint %}

6. After configuring the HTTPS Jetty web server, call the REST endpoint:

   ```bash
   curl --cacert ca.pem 'https://localhost:8443/ignite?cmd=version'
   ```

   If you see output similar to the following, HTTPS is configured correctly:

   ```json
   {"successStatus":0,"error":null,"response":"8.10.0","sessionToken":null}
   ```

   The same URL works in a browser, which warns about the certificate until you add `ca.pem` to the trust store of the operating system.

## Related

- [SSL/TLS](../../security/encryption-and-transport/ssl-tls.md) - Configuration reference for `SslContextFactory` and client certificate authentication.
- [JDBC Driver](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/CjGYMsT2MVP4nd3IyW2L/gridgain-8/sql/jdbc/jdbc-driver) - Additional thin JDBC driver parameters, including the full SSL parameter table.
- [Connection String and DSN](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/CjGYMsT2MVP4nd3IyW2L/gridgain-8/sql/odbc/connection-string-dsn) - Full ODBC connection string reference.
- [ODBC Driver](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/CjGYMsT2MVP4nd3IyW2L/gridgain-8/sql/odbc/odbc-driver) - Building and installing the ODBC driver.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
