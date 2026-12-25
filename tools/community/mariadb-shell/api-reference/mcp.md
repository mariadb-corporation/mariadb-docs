---
description: >-
  Hosts the MCP Server functionality for the MariaDB AI Plugins.
---

# mcp

This global object provides the Model Context Protocol (MCP) server that exposes MariaDB AI Plugin capabilities to MCP-compatible clients such as AI assistants and agent frameworks.

## Functions

| Function | Description |
| --- | --- |
| [`info()`](#info) | Returns basic information about this plugin. |
| [`setup()`](#setup) | Configures the MariaDB MCP server, interactively or from options. |
| [`setup_keycloak_realm()`](#setup_keycloak_realm) | Prepares a Keycloak realm to issue tokens for this MCP server. |
| [`setup_oauth()`](#setup_oauth) | Configures how a multi-tenant MCP server takes OAuth2 tokens. |
| [`start_server()`](#start_server) | Starts the MariaDB MCP server. |
| [`version()`](#version) | Returns the version number of the plugin. |

## info()

Returns basic information about this plugin.

```python
mcp.info()
```

### Returns

str

## setup()

Configures the MariaDB MCP server, interactively or from options.

```python
mcp.setup([options])
```

| Parameter | Description |
| --- | --- |
| `options` | Dictionary - Options saying what to configure. |

Called without options this is an interactive walkthrough. On the first run it walks through adding connections and allowed paths; on subsequent runs it presents a menu to add or delete connections, paths and cloud vendor API keys and to install or remove the MySQL-to-MariaDB migration tooling.

Called with any option it does exactly what the options say and asks nothing else, so it can run where there is no terminal - a provisioning script or a CI job. Every menu item has an option. Deletions are carried out before additions, and the migration tooling last, so passing both removeMigrator and installMigrator reinstalls it. Anything that fails stops the run, leaving what already succeeded in place and reported.

For each connection the URI is stored normalized, the password is verified by opening a session unless noVerify is given, and the password is kept in the shell's secret store rather than in any file. The allowed directories go into a settings.json file in the plugin data directory. The migration tooling is downloaded into '~/.local/share/mariadb-migrator/&lt;version&gt;', given a virtual environment built with the interpreter this shell bundles, and wrapped at '~/.local/bin/mariadb-migrator' so it can be run by name; no system Python is required, and as a POSIX shell program it is not offered on Windows at all.

In multi-tenant mode (multiTenant) the server serves several users, each authenticated with an API key and each with connections and allowed paths of their own. Users are added with addUser, which prints their API key, and are named in every other option by their id or by any of their identities, each being an email address, a user id of your choosing ('userId:&lt;id&gt;'), an OAuth identity ('oauth:&lt;issuer&gt;\|&lt;subject&gt;') or a MariaDB account ('mariadb:&lt;server&gt;\|&lt;account&gt;'). A user's secrets - their API key and their connection passwords - are kept in a secret group of their own. Groups keep users apart, they do not protect them from each other: run the server under an OS account of its own. In multi-tenant mode the connection and path options need user, naming whose they are.

### Returns

None

The options parameter accepts the following options:

* add\_connection: String - The URI of one connection to verify and store, for example user@host:3306. One per call, since each needs its own password. A URI carrying a password is refused: pass the password with one of the options below instead. Storing a connection that is already configured updates its password.
* password: String - The password for add\_connection. Discouraged: a command line is visible to other processes and lands in shell history. One of the three password options at most.
* password\_env: String - The NAME of an environment variable holding the password for add\_connection, so that the password itself never appears in the command line. The variable must be set; an empty value is taken as an empty password.
* password\_stdin: Bool - Read the password for add\_connection from the first line of stdin, for piping it in from a secret manager. Refused when stdin is a terminal, where it would wait for input nobody knows to type.
* no\_verify: Bool - Store the connection without opening a session to check it first, for configuring a server that is not up yet.
* delete\_connections: String - Comma-separated URIs of connections to delete. Any spelling that names a configured connection works.
* add\_paths: String - Comma-separated directories the MCP server may access. Each must already exist.
* delete\_paths: String - Comma-separated directories to stop allowing.
* install\_migrator: Bool - Download the configured release of the MySQL-to-MariaDB migration tooling, build its virtual environment and install its wrapper.
* remove\_migrator: Bool - Remove every installed release of the migration tooling, and its wrapper.
* non\_interactive: Bool - Never prompt. A password that was not supplied is an error rather than a question, so an automated run fails instead of waiting.
* show: Bool - Print the current configuration and do nothing else. Cannot be combined with the options that change something.
* json: Bool - Print what show reports as JSON. Also prints the API keys of add\_user, rotate\_api\_key and show\_api\_key as JSON, when those are the only options given.
* multi\_tenant: Bool - Turn multi-tenant mode on or off. Nothing is moved either way: the connections of each mode stay where they are.
* add\_user: String - Add a user, known by the given comma-separated identities, and print their API key.
* name: String - The name to show for the user add\_user adds.
* scopes: String - Comma-separated scopes the user add\_user adds may be granted: mcp:db. Defaults to mcp:db.
* remove\_user: String - Comma-separated users to remove, together with their API keys and connections.
* user: String - The user add\_connection, delete\_connections, add\_paths, delete\_paths, add\_identity, remove\_identity and set\_scopes work on, or the user show reports.
* add\_identity: String - Comma-separated identities to add to user.
* remove\_identity: String - Comma-separated identities to remove from user.
* disable\_user: String - Comma-separated users to disable. A disabled user keeps everything and is refused from their next request on.
* enable\_user: String - Comma-separated users to enable again.
* set\_scopes: String - Comma-separated scopes user may be granted.
* rotate\_api\_key: String - Comma-separated users to issue a new API key to. Their previous key stops working at once.
* show\_api\_key: String - Comma-separated users whose API key to print.
* all\_users: Bool - Make show report every user with their connections and allowed paths, and the secret groups that belong to no user.
* purge\_orphan\_groups: Bool - Delete the secret groups that belong to no user, as an interrupted remove\_user leaves behind.
* set\_default\_role: String - The MariaDB role the sessions of user run under. Empty uses the account's own default role.
* tool\_name\_separator: String - What separates a tool's group from its name in the published tool names, one of . \_ - (default .). Use \_ for gateways that refuse dots, such as Arcade: db\_list\_connections.
* lsp\_path: String - The mariadb-lsp binary the sql tools run, or the folder it is in. Empty searches the PATH, then ~/.local/bin; the sql group is offered only where one is found.
* extension\_groups: String - Comma-separated extension groups - the MCP tools other shell plugins offer with @plugin\_function(mcp=...) - that a server started without function\_groups serves. Empty serves none unless function\_groups names it. show lists the groups the loaded plugins offer.
* msm\_extensions: String - Comma-separated MSM extensions - functions other shell plugins offer with @plugin\_function(msm=...), e.g. msmCoreExt.generateAuditLogTriggers - that agents may list and run with msm.list\_extensions and msm.run\_extension on a server started without --gui. Empty allows none; the --gui server runs every one installed.
* set\_dba\_api\_key: String - The cloud vendor, e.g. hetzner, to store the REST API key of, for the dba tools an agent gets. The key is read from dba\_api\_key\_stdin or dba\_api\_key\_env, or prompted for. Needs the dba plugin.
* delete\_dba\_api\_key: String - The cloud vendor to delete the API key of.
* dba\_project: String - The project the API key of set\_dba\_api\_key or delete\_dba\_api\_key is for. Defaults to default.
* dba\_organization: String - The id of the vendor's organization the API key of set\_dba\_api\_key works in, for a key that reaches several (MariaDB Cloud). Omitted, the key works in its default organization and an organization stored before is deleted.
* dba\_api\_key\_env: String - The NAME of an environment variable holding the API key for set\_dba\_api\_key.
* dba\_api\_key\_stdin: Bool - Read the API key for set\_dba\_api\_key from the first line of stdin.
* allow\_dba\_billed\_objects: Bool - Whether agents may create and delete cloud objects with fixed or larger costs, such as a dedicated MariaDB Cloud service, with the dba tools. Off by default: they create and delete only pay-per-use ones at their smallest, such as a MariaDB Cloud serverless service with the smallest storage size. Needs the dba plugin.

## setup_keycloak_realm()

Prepares a Keycloak realm to issue tokens for this MCP server.

```python
mcp.setup_keycloak_realm([options])
```

| Parameter | Description |
| --- | --- |
| `options` | Dictionary - Options saying what to prepare. |

Run once by a Keycloak administrator. Anything not given as an option is asked for, the administrator password with a password prompt. Safe to run again: what exists already is left alone. In the realm it creates the client scope mcp:db, putting this server's public URL into the token's audience, the realm role mcp-user a user needs to be created at first sign-in, and a public PKCE client for MCP clients. With login\_theme it also selects the realm's login theme. It then points this server at the realm, unless configure\_server is false.

### Returns

None

The options parameter accepts the following options:

* server: String - The Keycloak base URL, such as https://kc.example.com.
* realm: String - The realm to prepare.
* admin\_realm: String - The realm the administrator signs in to. Defaults to master.
* admin\_user: String - The administrator's user name.
* admin\_password\_env: String - The NAME of an environment variable holding the administrator's password.
* admin\_password: String - The administrator's password. Discouraged: a command line is visible to other processes. Leave it out to be asked.
* mcp\_url: String - This server's public URL, which tokens are issued for. Defaults to the one set with mcp setup-oauth --publicUrl.
* client\_id: String - The id of the client created for MCP clients. Defaults to mariadb-mcp.
* direct\_grant: Bool - Also allow the password grant on that client, for the opt-in live test only - never on a production client.
* grant\_realm\_role\_to: String - Comma-separated user names or emails to give the realm role mcp-user.
* configure\_server: Bool - Also point this server at the realm (mode keycloak and its issuer). Defaults to true.
* login\_theme: String - A login theme to select for the realm, such as mariadb-mcp, which gives the sign-in pages the look of this server's own. It must be installed on the Keycloak server already; see the keycloak-theme folder of mcp\_plugin.
* non\_interactive: Bool - Never prompt: something not given is an error.

## setup_oauth()

Configures how a multi-tenant MCP server takes OAuth2 tokens.

```python
mcp.setup_oauth([options])
```

| Parameter | Description |
| --- | --- |
| `options` | Dictionary - Options saying what to configure. |

Called without options this is an interactive menu. Called with options it does exactly what they say. API keys keep working in every mode; OAuth adds tokens issued by Keycloak (mode keycloak) or by this server itself, which then signs users in with their MariaDB account (mode builtin). Tokens are only accepted when issued for the server's public URL, which every mode but none needs.

Clients of the built-in server are registered here too - a server-side gateway such as Arcade as a confidential client, whose secret is printed and can be shown again, and whose redirect URI can be set once the gateway has shown it.

### Returns

None

The options parameter accepts the following options:

* public\_url: String - The URL clients reach the MCP endpoint at, such as https://mcp.example.com/mcp, which tokens are issued for. Plain http is only accepted on loopback. An empty value clears it.
* mode: String - How OAuth2 tokens are taken besides API keys. One of none, keycloak or builtin.
* issuer: String - The Keycloak realm's issuer URL, such as https://kc.example.com/realms/mariadb. Checked by reading its OpenID configuration unless no\_verify is given.
* no\_verify: Bool - Save issuer without reading its configuration.
* verification: String - How Keycloak tokens are checked, jwt (their signature) or introspection (asking Keycloak, cached for 30s).
* introspection\_client\_id: String - The Keycloak client introspection authenticates as.
* introspection\_secret\_env: String - The NAME of an environment variable holding that client's secret.
* client\_ids: String - Comma-separated Keycloak clients whose tokens are accepted. Empty accepts any.
* link\_by\_verified\_email: Bool - Link a Keycloak sign-in to the user whose email identity is the token's verified email.
* required\_realm\_role: String - The Keycloak realm role a token needs for its user to be created at sign-in.
* add\_login\_server: String - Comma-separated MariaDB servers users sign in to the built-in server against, such as mariadb://db.example.com:3306.
* remove\_login\_server: String - Comma-separated login servers to remove.
* required\_role: String - The MariaDB role an account needs to sign in to the built-in server. Empty allows any account.
* grant\_max\_lifetime: Integer - How long a sign-in to the built-in server lasts, in seconds. Defaults to 90 days.
* grant\_idle\_timeout: Integer - How long a sign-in lasts without a token refresh, in seconds. 0 turns it off, the default.
* access\_token\_lifetime: Integer - How long an access token of the built-in server is valid, in seconds. Defaults to 3600.
* refresh\_grace\_period: Integer - How long a refresh token just replaced is still answered with the same new tokens, in seconds, for a client that refreshed twice in a race. Defaults to 30.
* login\_connection\_store: String - Where a sign-in's MariaDB connection is kept for as long as it lasts, secret-store or memory.
* allowed\_client\_networks: String - Comma-separated networks the MCP endpoint and the token endpoints accept requests from. Empty accepts any.
* dynamic\_client\_registration: Bool - Let clients register themselves with the built-in server.
* cimd: Bool - Accept clients that name an https Client ID Metadata Document as their client id.
* auto\_provision: Bool - Create a user at their first sign-in, in the configured mode.
* default\_scopes: String - Comma-separated scopes users created at sign-in may be granted.
* add\_client: String - Register a client of the built-in server under the given name, and print its id and, if confidential, its secret.
* confidential: Bool - Whether the client add\_client registers authenticates with a secret.
* redirect\_uris: String - Comma-separated redirect URIs for add\_client or set\_client\_redirect\_uris.
* set\_client\_redirect\_uris: String - The client whose redirect URIs to set to redirect\_uris.
* set\_client\_allowed\_roles: String - The client whose allowed roles to set to roles. A sign-in through it is refused unless the role the session would run under is one of them.
* roles: String - Comma-separated MariaDB roles for set\_client\_allowed\_roles. Empty allows any.
* show\_client\_secret: String - The client whose secret to print.
* rotate\_client\_secret: String - The client to give a new secret.
* remove\_client: String - The client to remove, ending every sign-in through it.
* list\_clients: Bool - Print the registered clients.
* rotate\_signing\_key: Bool - Replace the key the built-in server signs access tokens with. Tokens signed with the previous key stay valid until they expire, at most one access token lifetime.
* drop\_previous\_signing\_key: Bool - Stop accepting the tokens the previous signing key signed, at once - for a key that may have leaked.
* revoke\_tokens: String - Comma-separated users whose OAuth tokens to revoke, ending their sign-ins to the built-in server.
* show: Bool - Print the OAuth configuration and do nothing else.
* json: Bool - Print what show reports as JSON. Also prints the client ids and secrets of add\_client, show\_client\_secret, rotate\_client\_secret and list\_clients as JSON, when those are the only options given.

## start_server()

Starts the MariaDB MCP server.

```python
mcp.start_server([options])
```

| Parameter | Description |
| --- | --- |
| `options` | Dictionary - Options controlling how the server is started. |

Starts the Model Context Protocol server that exposes the MariaDB AI Plugin capabilities to MCP-compatible clients. This is meant to be launched from the command line; it serves in the foreground and blocks for the lifetime of the server.

With the default "streamable-http" transport it serves over HTTP on the given host and port. With the "stdio" transport it communicates over stdin/stdout and exits when stdin is closed.

The shell's interactive mode is disabled while the server runs.

Multi-tenant mode is not an option here but part of the configuration, turned on with mcp setup --multiTenant=true. Such a server serves its users over HTTP only, each authenticated with their API key as a bearer token, each with their own connections and allowed paths.

### Returns

None

The options parameter accepts the following options:

* host: String - The host address to bind the server to. Only used by the streamable-http transport. Defaults to 127.0.0.1.
* port: Integer - The TCP port to listen on. Only used by the streamable-http transport. Defaults to 8080.
* transport: String - The MCP transport to use, either "streamable-http" or "stdio". Defaults to streamable-http.
* function\_groups: Array - The function groups to expose, allowing them to be loaded independently. Supported groups are "db", "msm", "rest", "sandbox", "migrator", "util", "restd" and "sql". Defaults to all groups, or to "db" in multi-tenant mode, which serves no other. The "migrator" group registers its tools only where the MySQL-to-MariaDB migration tooling is installed (see mcp.setup), the "util" group only alongside "db", whose connections it works on, the "rest" group works on REST services only alongside "db", and the "restd" group sets a REST Daemon up only alongside "db". The "sql" group registers its tools only where the mariadb-lsp binary is found (mcp.setup's lspPath, else the PATH, else ~/.local/bin). Shell plugins can offer more groups, of their own functions (@plugin\_function(mcp={"group": ...})): such an extension group is served when named here, or by default when mcp.setup's extensionGroups lists it. Multi-tenant mode serves none.
* gui: Bool - Serve for the MariaDB VS Code extension. The extension is a user interface the user drives directly on this machine, not an autonomous client, so two things the allow-lists exist to ask such a client about are turned on: every local path is accessible without being added to the allowed paths with mcp.setup, and the configured connections can be managed over the protocol with the db.add\_connection and db.delete\_connection tools that only this mode serves. Those tools, and db.list\_connections, then take a "kind" naming which list of connections to work on: "mcp", the shared one mcp.setup curates, or "gui", the one the extension manages for itself. db.connect opens a connection from either, preferring the "gui" one where both name the same server.
* allowed\_hosts: Array - Additional values of the HTTP Host header to accept, for a server reached under a name that cannot be derived from the host it binds to - through a reverse proxy, a port forward or a DNS alias. Only used by the streamable-http transport. The names the bind address itself implies are always accepted, so this is only needed for those extra names; a request whose Host is none of them is refused, which is what protects an unauthenticated server from being driven by a page in a browser.
* ssl\_certfile: String - A PEM certificate (or certificate chain) file to serve HTTPS with. Requires ssl\_keyfile. Only used by the streamable-http transport.
* ssl\_keyfile: String - The PEM private key file of ssl\_certfile.
* max\_connections: Integer - The most database connections the server holds open at once, for all clients together. Defaults to 64.
* public\_url: String - The URL clients reach the MCP endpoint at, such as https://mcp.example.com/mcp, which OAuth tokens are issued for. Defaults to the one set with mcp setup --publicUrl.
* trusted\_proxies: Array - The reverse proxies in front of the server, as IP addresses or CIDR networks such as 192.0.2.0/24, IPv4 or IPv6. A request from one of them is seen as coming from the client its X-Forwarded-For header names, read from the right past every trusted proxy; a request from anywhere else is seen as coming from its own address, whatever its headers say. A network of every address is refused. Only used by the streamable-http transport. Defaults to none.
* tool\_name\_separator: String - What separates a tool's group from its name, ".", "\_" or "-", for this server only: "\_" publishes db\_list\_connections instead of db.list\_connections. Defaults to the mcp setup --toolNameSeparator setting ("." with gui).

## version()

Returns the version number of the plugin.

```python
mcp.version()
```

### Returns

str
