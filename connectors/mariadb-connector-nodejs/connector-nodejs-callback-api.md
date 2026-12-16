---
description: >-
  MariaDB Connector/Node.js Callback API provides MySQL and mysql2 compatible
  callback-style access to MariaDB, with connection, query, batch, and pool
  methods using familiar patterns.
---

# Connector/Node.js Callback API

## Connector/Node.js Callback API

There are two different connection implementations: one, the default, uses Promise, and the other uses Callback, allowing for compatibility with the MySQL and mysql2 API's. The documentation provided on this page follows Callback. If you want information on the Promise API, see the [PROMISE API](connector-nodejs-promise-api.md).

### Quick Start

Install the MariaDB Connector using npm

```sql
$ npm install mariadb
```

You can then use the Connector in your application code with the Callback API. For instance,

```js
  const mariadb = require('mariadb/callback');
  const conn = mariadb.createConnection({host: 'mydb.com', user:'myUser', password: 'myPwd'});
  conn.query("SELECT 1 as val", (err, rows) => {
      console.log(rows); //[ {val: 1}, meta: ... ]
      conn.query("INSERT INTO myTable value (?, ?)", [1, "mariadb"], (err, res) => {
        console.log(res); // { affectedRows: 1, insertId: 1, warningStatus: 0 }
        conn.end();
      });
  });
```

### Installation

In order to use the Connector, you first need to install it on your system. The installation process for Promise and Callback API is managed with the same package through npm.

```
$ npm install mariadb
```

To use the Connector, you need to import the package into your application code. Given that the Callback API is not the default, the `require()` statement is a little different.

```js
const mariadb = require('mariadb/callback');
```

This initializes the constant `mariadb`, which is set to use the Callback API rather than the default Promise API.

### Migrating from 2.x or mysql/mysql2 to 3.x

In 2.x versions and in the mysql/mysql2 drivers, [BIGINT](https://app.gitbook.com/s/SsmexDFPv2xG2OTyO5yV/reference/data-types/numeric-data-types/bigint) / [DECIMAL](https://app.gitbook.com/s/SsmexDFPv2xG2OTyO5yV/reference/data-types/numeric-data-types/decimal) values are decoded as a JavaScript [Number](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Number) object by default. BIGINT/DECIMAL values might not be in the safe range, resulting in approximate results.

Since the 3.x version, the driver has a reliable default, returning:

* DECIMAL => JavaScript String
* BIGINT => JavaScript [BigInt](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/BigInt) object

For compatibility with the previous version or MySQL/mysql driver, four options have been added to return BIGINT/DECIMAL as a number, as the previous defaults.

|               option | description                                                                                                                                                                 |    type    | default |
| -------------------: | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :--------: | :-----: |
| **insertIdAsNumber** | Whether the query should return the last insert ID from the INSERT/UPDATE command as BigInt or Number. default return BigInt                                                |  _boolean_ |  false  |
|  **decimalAsNumber** | Whether the query should return a decimal as a number. If enabled, it might return approximate values.                                                                      |  _boolean_ |  false  |
|   **bigIntAsNumber** | Whether the query should return the BigInt data type as a number. If enabled, it might return approximate values.                                                           |  _boolean_ |  false  |
| **checkNumberRange** | when used in conjunction with decimalAsNumber, insertIdAsNumber, or bigIntAsNumber, if conversion to a number is not exact, the connector will throw an error (since 3.0.1) | _boolean_ |  false   |

Previous options `supportBigNumbers` and `bigNumberStrings` still exist for compatibility, but are now deprecated.

**Other considerations**

MySQL has an experimental syntax permitting the use of `??` characters as a placeholder to escape ID. This isn't implemented in the MariaDB driver, permitting the same query syntax for [Connection.query](connector-nodejs-callback-api.md#connection.query-sql-values-callback-greater-than-emitter) and [Connection.execute](connector-nodejs-promise-api.md#connection.execute-sql-values-promise).

Example:

```js
  conn.query('call ??(?)', [myProc, 'myVal'], (err, res) => {});
```

To use explicit escapeId:

```js
  Conn.query(`call ${conn.escapeId(myProc)}(?)`, ['myVal'], (err, res) => {});
```

Cluster configuration `removeNodeErrorCount` defaults to `Infinity` when mysql/mysql2 defaults to the value `5`. This avoids removing nodes without explicitly saying so.

### Recommendation

#### Timezone consideration

The connector writes and reads `Date` values in the timezone of Node.js. The server uses the timezone of the session to convert `TIMESTAMP` values, and for functions such as `NOW()`. When these two timezones differ, dates are offset.

The `timezone` option sets the timezone of the session. It doesn't change how the connector converts `Date` values. Possible values are:

* 'local' (default): the session timezone isn't changed. Use it when Node.js and the server share the same timezone.
* 'auto': the connector retrieves the server timezone and, if it differs from the timezone of Node.js, sets the session timezone to the one of Node.js.
* IANA timezone or offset, for example 'America/New\_York' or '+06:00': the connector sets the session timezone to this value. It must be the timezone of Node.js, not the one of the server.

(Before 3.1, the connector converted dates to the server timezone, which didn't solve all timezone issues.)

**IANA timezone / offset**

The server must know the IANA timezone, whether it is set explicitly or by 'auto'. If its timezone tables aren't loaded, the connection fails with the error `ER_WRONG_IANA_TIMEZONE` (see [mariadb timezone documentation](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/reference/data-types/string-data-types/character-sets/internationalization-and-localization/time-zones)).

An offset doesn't need these tables, but doesn't follow daylight saving time. The sign of `Etc/GMT` timezones is inverted: 'Etc/GMT+12' is the offset '-12:00'.

**Timezone setting recommendation**

* If Node.js and the server share the same timezone, keep the default value 'local'.
* If they differ, use 'auto', so that the session uses the timezone of Node.js:

```js
const conn = mariadb.createConnection({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PWD,
    timezone: 'auto'
});
```

* To exchange dates in UTC whatever these timezones are, use the `utcDates` option described in the next section.

[`connection.changeUser()`](connector-nodejs-callback-api.md#connection.changeuser-options-callback) resets the session timezone to the default one of the server, even when the `timezone` or `utcDates` option is set. Set it again after this call, for example with `SET time_zone='+00:00'` for `utcDates`.

**UTC dates**

Since 3.5.6, the `utcDates` option exchanges `Date` values in UTC, whatever the timezones of Node.js and of the server are. The server doesn't have to be configured in UTC: when connecting, the connector sets the timezone of its own session to UTC, and the global timezone of the server is unchanged. The `timezone` option must therefore be left unset or be UTC:

```js
const conn = mariadb.createConnection({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PWD,
    utcDates: true
});
conn.query('SELECT ? AS d', [new Date('2024-02-29T23:30:15Z')], (err, rows) => { }); // sent as '2024-02-29 23:30:15'
```

With this option:

* `TIMESTAMP` values are correct whatever the server timezone is, because the server converts them to the session timezone.
* `DATETIME` and `DATE` values are stored without a timezone and are read as UTC. If existing values were written in another timezone, such as the local time of the server, they are read as the wrong instant. Don't enable this option on such data without converting it first.
* `NOW()`, `CURRENT_TIMESTAMP`, `CURRENT_DATE` and `CURRENT_TIME` return the UTC date and time, not the local ones of the server. `CURRENT_DATE` can therefore be the previous or the next day compared to the local date, and conditions such as `WHERE day = CURRENT_DATE` use the UTC day. `DATETIME`, `DATE` and `TIME` columns filled by these functions contain UTC values.

#### Security consideration

Connection details such as URL, username, and password are better hidden in environment variables. using code like :

```js
  const mariadb = require('mariadb');

  const conn = mariadb.createConnection({host: process.env.DB_HOST, user: process.env.DB_USER, password: process.env.DB_PWD});
```

Then, for example, run node.js setting those environment variables :

```
$ DB_HOST=localhost DB_USER=test DB_PASSWORD=secretPasswrd node my-app.js
```

Another solution is using `dotenv` package. Dotenv loads environment variables from .env files into the process.env variable in Node.js :

```
$ npm install dotenv
```

then configure dotenv to load all .env files

```js
const mariadb = require('mariadb');
require('dotenv').config()
const conn = await mariadb.createConnection({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PWD
});
```

with a .env file containing

```
DB_HOST=localhost
DB_USER=test
DB_PWD=secretPasswrd
```

.env files must NOT be pushed into the repository, using .gitignore

Alternatively, Node.js 20.0 introduced the experimental feature of using the `node --env-file=.env` syntax to load environment variables without the need for external dependencies. WE can then simply write.

```js
const mariadb = require('mariadb');

const conn = await mariadb.createConnection({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PWD
});
```

Assuming the presence of the same .env file as previously described.

## Callback API

The Connector with the Callback API is similar to the one using Promise, but with a few differences.

**Base:**

* [`createConnection(options) → Connection`](connector-nodejs-callback-api.md#createconnection-options-connection): Creates a connection to a MariaDB Server.
* [`createPool(options) → Pool`](connector-nodejs-callback-api.md#createpool-options-pool) : Creates a new Pool.
* [`createPoolCluster(options) → PoolCluster`](connector-nodejs-callback-api.md#createpoolcluster-options-poolcluster) : Creates a new pool cluster.
* [`importFile(options [, callback])`](connector-nodejs-callback-api.md#importfile-options-callback) : import Sql file
* [`version → String`](connector-nodejs-callback-api.md#version-string) : Return library version.
* [`defaultOptions(options) → Json`](connector-nodejs-callback-api.md#defaultoptions-options-json) : list options with default values

**Connection:**

* [`connection.query(sql [, values][, callback]) → Emitter`](connector-nodejs-callback-api.md#connection.query-sql-values-callback-greater-than-emitter): Executes a query.
* [`connection.batch(sql, values [, callback])`](connector-nodejs-callback-api.md#connection.batch-sql-values-callback): fast batch processing.
* [`connection.beginTransaction([callback])`](connector-nodejs-callback-api.md#connection.begintransaction-callback): Begins a transaction
* [`connection.commit([callback])`](connector-nodejs-callback-api.md#connection.commit-callback): Commit the current transaction, if any.
* [`connection.rollback([callback])`](connector-nodejs-callback-api.md#connection.rollback-callback): Rolls back the current transaction, if any.
* [`connection.changeUser(options [, callback])`](connector-nodejs-callback-api.md#connection.changeuser-options-callback): Changes the current connection user.
* [`connection.ping([callback])`](connector-nodejs-callback-api.md#connection.ping-callback): Sends an empty packet to the server to check that connection is active.
* [`connection.end([callback])`](connector-nodejs-callback-api.md#connection.end-callback): Gracefully closes the connection.
* [`connection.reset([callback])`](connector-nodejs-callback-api.md#connection.reset-callback): reset current connection state.
* [`connection.isValid() → boolean`](connector-nodejs-callback-api.md#connection.isvalid-boolean): Checks that the connection is active without checking socket state.
* [`connection.destroy()`](connector-nodejs-callback-api.md#connection.destroy): Forces the connection to close.
* [`connection.escape(value) → String`](connector-nodejs-callback-api.md#connection.escape-value-string): escape parameter
* [`connection.escapeId(value) → String`](connector-nodejs-callback-api.md#connection.escapeid-value-string): escape identifier
* [`connection.pause()`](connector-nodejs-callback-api.md#connection.pause): Pauses the socket output.
* [`connection.resume()`](connector-nodejs-callback-api.md#connection.resume): Resumes the socket output.
* [`connection.serverVersion()`](connector-nodejs-callback-api.md#connection.serverversion): Retrieves the current server version.
* [`connection.importFile(options [, callback])`](connector-nodejs-callback-api.md#connection.importfile-options-callback) : import Sql file
* [`events`](connector-nodejs-callback-api.md#events): Subscribes to connection error events.

**Pool:**

* [`pool.getConnection([callback])`](connector-nodejs-callback-api.md#pool.getconnection-callback) : Creates a new connection.
* [`pool.query(sql [, values][, callback])`](connector-nodejs-callback-api.md#pool.query-sql-values-callback): Executes a query.
* [`pool.execute(sql [, values][, callback])`](connector-nodejs-callback-api.md#pool.execute-sql-values-callback): Prepares and executes a query.
* [`pool.batch(sql, values [, callback])`](connector-nodejs-callback-api.md#pool.batch-sql-values-callback): Executes a batch
* [`pool.end([callback])`](connector-nodejs-callback-api.md#pool.end-callback): Gracefully closes the connection.
* [`pool.escape(value) → String`](connector-nodejs-callback-api.md#pool.escape-value-string): escape parameter
* [`pool.escapeId(value) → String`](connector-nodejs-callback-api.md#pool.escapeid-value-string): escape identifier
* [`pool.importFile(options [, callback])`](connector-nodejs-callback-api.md#pool.importfile-options-callback) : import Sql file
* `pool.activeConnections() → Number`: Gets current active connection number.
* `pool.totalConnections() → Number`: Gets current total connection number.
* `pool.idleConnections() → Number`: Gets current idle connection number.
* `pool.taskQueueSize() → Number`: Gets current stacked request.
* [`pool events`](connector-nodejs-callback-api.md#pool-events-1): Subscribes to pool events.

**PoolCluster**

* [`poolCluster.add(id, config)`](connector-nodejs-callback-api.md#poolcluster.add-id-config) : add a pool to cluster.
* [`poolCluster.remove(pattern)`](connector-nodejs-callback-api.md#poolcluster.remove-pattern) : remove and end pool according to pattern.
* [`poolCluster.end([callback])`](connector-nodejs-callback-api.md#poolcluster.end-callback) : end cluster.
* [`poolCluster.getConnection([pattern, ][selector, ]callback)`](connector-nodejs-callback-api.md#poolcluster.getconnection-pattern-selector-callback) : return a connection from cluster.
* [`poolCluster events`](connector-nodejs-callback-api.md#poolcluster-events): Subscribes to pool cluster events.
* [`poolCluster.of(pattern, selector) → FilteredPoolCluster`](connector-nodejs-callback-api.md#poolcluster.of-pattern-selector-filteredpoolcluster) : return a subset of cluster.

## Base API

### `createConnection(options) → Connection`

> * `options`: _JSON/String_ Uses the same options as Promise API. For a complete list, see [option documentation](node-js-connection-options.md).
>
> Returns a Connection object

Creates a new connection.

The difference between this method and the same with the Promise API is that this method returns a `Connection` object, rather than a Promise that resolves to a `Connection` object.

```javascript
const mariadb = require('mariadb/callback');
const conn = mariadb.createConnection({
      host: 'mydb.com', 
      user:'myUser',
      password: 'myPwd'
    });
conn.connect(err => {
  if (err) {
    console.log("not connected due to error: " + err);
  } else {
    console.log("connected ! connection id is " + conn.threadId);
  }
});
```

#### Connection options

Essential options list:

|               option | description                                                                                                                                                              |    type   |   default   |
| -------------------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | :-------: | :---------: |
|           **`user`** | User to access database.                                                                                                                                                 |  _string_ |             |
|       **`password`** | User password.                                                                                                                                                           |  _string_ |             |
|           **`host`** | IP address or DNS of the database server. _Not used when using option `socketPath`_.                                                                                     |  _string_ | "localhost" |
|           **`port`** | Database server port number. _Not used when using option `socketPath`_                                                                                                   | _integer_ |     3306    |
|            **`ssl`** | Enables TLS support. For more information, see the [`ssl` option](node-js-connection-options.md#ssl) documentation.                                                      |  _mixed_  |             |
|       **`database`** | Default database to use when establishing the connection.                                                                                                                |  _string_ |             |
|     **`socketPath`** | Permits connections to the database through the Unix domain socket or named pipe.                                                                                        |  _string_ |             |
|       **`compress`** | Compresses the exchange with the database through gzip. This permits better performance when the database is not in the same location.                                   | _boolean_ |    false    |
| **`connectTimeout`** | Sets the connection timeout in milliseconds.                                                                                                                             | _integer_ |    1 000    |
|  **`socketTimeout`** | Sets the socket timeout in milliseconds after connection succeeds. A value of `0` disables the timeout.                                                                  | _integer_ |      0      |
|   **`queryTimeout`** | Set maximum query time in ms (an error will be thrown if limit is reached). 0 or undefined meaning no timeout. This can be superseded for a query using `timeout` option |   _int_   |      0      |
|    **`rowsAsArray`** | Returns result-sets as arrays, rather than JSON. This is a faster way to get results. For more information, see Query.                                                   | _boolean_ |    false    |

For more information, see the [Connection Options](node-js-connection-options.md) documentation.

#### Connecting to Local Databases

When working with a local database (that is, cases where MariaDB and your Node.js application run on the same host), you can connect to MariaDB through the Unix socket or Windows named pipe for better performance, rather than using the TCP/IP layer.

In order to set this up, you need to assign the connection a `socketPath` value. When this is done, the Connector ignores the `host` and `port` options.

The specific socket path you need to set is defined by the [`socket`](https://app.gitbook.com/s/SsmexDFPv2xG2OTyO5yV/server-management/variables-and-modes/server-system-variables#socket) server system variable. If you don't know it offhand, you can retrieve it from the server.

```sql
SHOW VARIABLES LIKE 'socket';
```

It defaults to `/tmp/mysql.sock` on Unix-like operating systems and `MySQL` on Windows. Additionally, on Windows, this feature only works when the server is started with the `--enable-named-pipe` option.

For instance, on Unix a connection might look like this:

```javascript
const mariadb = require('mariadb/callback');
const conn = mariadb.createConnection({ socketPath: '/tmp/mysql.sock', user: 'root' });
conn.connect(err => {
  //do something with connection
  conn.end();
});

```

It has a similar syntax on Windows:

```javascript
const mariadb = require('mariadb/callback');
const conn = mariadb.createConnection({ socketPath: '\\\\.\\pipe\\MySQL', user: 'root' });
```

### `createPool(options) → Pool`

> * `options`: _JSON/string_ [pool options](connector-nodejs-callback-api.md#pool-options)
>
> Returns a [Pool](connector-nodejs-callback-api.md#pool-api) object.

Creates a new pool.

**Example:**

```javascript
const mariadb = require('mariadb/callback');
const pool = mariadb.createPool({ host: 'mydb.com', user: 'myUser', connectionLimit: 5 });
pool.getConnection((err, conn) => {
  if (err) {
    console.log("not connected due to error: " + err);
  } else {
    console.log("connected ! connection id is " + conn.threadId);
    conn.end(); //release to pool
  }
});
```

#### Pool options

Pool options includes [connection option documentation](connector-nodejs-callback-api.md#connection-options) that will be used when creating new connections.

Specific options for pools are :

<table><thead><tr><th align="right">option</th><th width="272">description</th><th width="95" align="center">type</th><th align="center">default</th></tr></thead><tbody><tr><td align="right"><strong><code>acquireTimeout</code></strong></td><td>Timeout to get a new connection from pool in ms.</td><td align="center"><em>integer</em></td><td align="center">10000</td></tr><tr><td align="right"><strong><code>connectionLimit</code></strong></td><td>Maximum number of connection in pool.</td><td align="center"><em>integer</em></td><td align="center">10</td></tr><tr><td align="right"><strong><code>idleTimeout</code></strong></td><td>Indicate idle time after which a pool connection is released. Value must be lower than <a href="https://app.gitbook.com/s/SsmexDFPv2xG2OTyO5yV/server-management/variables-and-modes/server-system-variables#wait_timeout">@@wait_timeout</a>. In seconds (0 means never release)</td><td align="center"><em>integer</em></td><td align="center">1800</td></tr><tr><td align="right"><strong><code>initializationTimeout</code></strong></td><td>Pool will retry creating connection in loop, emitting 'error' event when reaching this timeout. In milliseconds</td><td align="center"><em>integer</em></td><td align="center"><code>acquireTimeout</code> − 100 ms (min 100 ms)</td></tr><tr><td align="right"><strong><code>minimumIdle</code></strong></td><td>Permit to set a minimum number of connection in pool. <strong>Recommendation is to use fixed pool, so not setting this value</strong>.</td><td align="center"><em>integer</em></td><td align="center"><em>set to connectionLimit value</em></td></tr><tr><td align="right"><strong><code>minDelayValidation</code></strong></td><td>When asking a connection to pool, the pool will validate the connection state. "minDelayValidation" permits disabling this validation if the connection has been borrowed recently avoiding useless verifications in case of frequent reuse of connections. 0 means validation is done each time the connection is asked. (in ms)</td><td align="center"><em>integer</em></td><td align="center">500</td></tr><tr><td align="right"><strong><code>noControlAfterUse</code></strong></td><td>After giving back connection to pool (connection.end) connector will reset or rollback connection to ensure a valid state. This option permit to disable those controls</td><td align="center"><em>boolean</em></td><td align="center">false</td></tr><tr><td align="right"><strong><code>resetAfterUse</code></strong></td><td>When a connection is given back to pool, reset the connection if the server allows it. If disabled or server version doesn't allows reset, pool will only rollback open transaction if any</td><td align="center"><em>boolean</em></td><td align="center">false</td></tr><tr><td align="right"><strong><code>leakDetectionTimeout</code></strong></td><td>Permit to indicate a timeout to log connection borrowed from pool. When a connection is borrowed from pool and this timeout is reached, a message will be logged to console indicating a possible connection leak. Another message will tell if the possible logged leak has been released. A value of 0 (default) meaning Leak detection is disable</td><td align="center"><em>integer</em></td><td align="center">0</td></tr></tbody></table>

#### Pool events

<table><thead><tr><th width="114" align="right">event</th><th>description</th></tr></thead><tbody><tr><td align="right"><strong><code>acquire</code></strong></td><td>This event emits a connection is acquired from pool.</td></tr><tr><td align="right"><strong><code>connection</code></strong></td><td>This event is emitted when a new connection is added to the pool. Has a connection object parameter</td></tr><tr><td align="right"><strong><code>enqueue</code></strong></td><td>This event is emitted when a command cannot be satisfied immediately by the pool and is queued.</td></tr><tr><td align="right"><strong><code>release</code></strong></td><td>This event is emitted when a connection is released back into the pool. Has a connection object parameter</td></tr><tr><td align="right"><strong><code>error</code></strong></td><td>When pool fails to create new connection after reaching <code>initializationTimeout</code> timeout</td></tr></tbody></table>

**Example:**

```javascript
pool.on('connection', (conn) => console.log(`connection ${conn.threadId} has been created in pool`));
```

### `createPoolCluster(options) → PoolCluster`

> * `options`: _JSON_ [poolCluster options](connector-nodejs-callback-api.md#poolcluster-options)
>
> Returns a [PoolCluster](connector-nodejs-callback-api.md#pool-cluster-api) object,

Creates a new pool cluster. Cluster handles multiple pools, giving high availability / distributing load (using round robin / random / ordered ).

**Example:**

```javascript
const mariadb = require('mariadb/callback');

const cluster = mariadb.createPoolCluster();
cluster.add("master", { host: 'mydb1.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave1", { host: 'mydb2.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave2", { host: 'mydb3.com', user: 'myUser', connectionLimit: 5 });

//getting a connection from slave1 or slave2 using round-robin
cluster.getConnection(/^slave*$/, "RR", (err, conn) => {
  conn.query("SELECT 1", (err, rows) => {
     conn.end();
     return row[0]["@node"];
  });
});
```

#### PoolCluster options

Pool cluster options include [pool option documentation](connector-nodejs-callback-api.md#pool-options) that will be used when creating new pools.

Specific options for the pool cluster are :

|                     option | description                                                                                                                                                                                    |    type   |  default |
| -------------------------: | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------: | :------: |
|             **`canRetry`** | When getting a connection from pool fails, can cluster retry with other pools                                                                                                                  | _boolean_ |   true   |
| **`removeNodeErrorCount`** | Maximum number of consecutive connection fail from a pool before pool is removed from cluster configuration. Infinity means node won't be removed. Default to Infinity since 3.0, was 5 before | _integer_ | Infinity |
|   **`restoreNodeTimeout`** | delay before a pool can be reused after a connection fails. 0 = can be reused immediately (in ms)                                                                                              | _integer_ |   1000   |
|      **`defaultSelector`** | default pools selector. Can be 'RR' (round-robin), 'RANDOM' or 'ORDER' (use in sequence = always use first pools unless fails)                                                                 |  _string_ |   'RR'   |

### `importFile(options[, callback])`

> * `options`: _JSON/String_ [connection option documentation](connector-nodejs-callback-api.md#connection-options) + one additional options `file`
> * callback function that returns an error if fails or nothing if success.

Import an sql file

**Example:**

```javascript
    mariadb.importFile({ host: 'localhost', user: 'root', file: '/tmp/tools/data-dump.sql'}, (err) => {
        if (err) console.log(err);
    });
```

### `version → String`

> Returns a String that is the library version. example '2.1.2'.

### `defaultOptions(options) → Json`

> * `options`: _JSON/String_ [connection option documentation](connector-nodejs-callback-api.md#connection-options) (non-mandatory)
>
> Returns a JSON value containing options default value.

permit listing the default options that will be used.

```js
const mariadb = require('mariadb');
console.log(mariadb.defaultOptions({ timezone: '+00:00' }));
/*
{
   host: 'localhost',
   port: 3306,
   user: 'root',
   password: undefined,
   database: undefined,
   collation: Collation { index: 224, name: 'UTF8MB4_UNICODE_CI', charset: 'utf8' },
   timezone: '+00:00',
   ...
}
*/        
```

## Connection API

### `connection.query(sql[, values][, callback])` -> `Emitter`

> * `sql`: _string | JSON_ An SQL string value or JSON object to supersede default connections options. If a JSON object, it must have an `"sql"` property. For example: `{dateStrings:true, sql:'SELECT NOW()'}`
> * `values`: _array | object_ Placeholder values. Usually an array, but in cases of just one placeholder, it can be given as is.
> * `callback`: _function_ Callback function with arguments (error, results, metadata).
>
> Returns an Emitter object that can emit four different types of event:
>
> * error: Emits an [Error](connector-nodejs-callback-api.md#error) object, when query failed.
> * fields: Emits when column metadata from the result-set are received (parameter is an array of [Metadata fields](connector-nodejs-promise-api.md#connection.query-sql-values-greater-than-promise)).
> * data: Emits each time a row is received (parameter is a row).
> * end: Emits when the query ends (no parameter).

Sends query to the database with a Callback function to call when done.

In cases where the query returns huge result-sets, this means that all data is stored in memory. You may find it more practical to use the `Emitter` object to handle the rows one by one, to avoid overloading memory resources.

For example, issuing a query with an SQL string:

```js
connection.query("SELECT NOW()", (err, rows, meta) => {
  if (err) throw err;
  console.log(rows); //[ { 'now()': 2018-07-02T17:06:38.000Z } ]
});
```

Using JSON objects:

```js
connection.query({dateStrings:true, sql:'SELECT now()'}, (err, rows, meta) => {
  if (err) throw err;
  console.log(rows); //[ { 'now()': '2018-07-02 19:06:38' } ]
});
```

#### Placeholder

To avoid SQL Injection attacks, queries permit the use of a question mark as a placeholder. The Connector escapes values according to their type. You can use any native JavaScript type, Buffer, `Uint8Array` (since 3.5.6), Readable, or any object with a `toSqlString` method in these values. All other objects are stringified using the `JSON.stringify` method.

The Connector automatically streams objects that implement Readable. In these cases, check the values on the following server system variables, as they may interfere:

* [`net_read_timeout`](https://app.gitbook.com/s/SsmexDFPv2xG2OTyO5yV/server-management/variables-and-modes/server-system-variables#net_write_timeout): The server must receive the query in full from the Connector before timing out. The default value for this system variable is 30 seconds.
* [`max_allowed_packet`](https://app.gitbook.com/s/SsmexDFPv2xG2OTyO5yV/server-management/variables-and-modes/server-system-variables#max_allowed_packet): Using this system variable, you can control the maximum amount of data the Connector can send to the server.

```js
// Sends INSERT INTO someTable VALUES (1, _BINARY '.''.st', 'mariadb')
connection.query(
  "INSERT INTO someTable VALUES (?, ?, ?)",
  [1, Buffer.from("c327a97374", "hex"), "mariadb"],
  (err, result) => {
	if (err) throw err;
	console.log(result);
	//log : { affectedRows: 1, insertId: 1, warningStatus: 0 }
  }
);
```

You can also issue the same query using Streaming.

```javascript
const https = require("https");
https.get("https://node.green/#ES2018-features-Promise-prototype-finally-basic-support",
  readableStream => {
    connection.query("INSERT INTO StreamingContent (b) VALUE (?)", [readableStream], (err, res) => {
       if (err) throw err;
       //inserted
    });
  }
)
```

#### Query Results

Queries issued from the Connector return two different kinds of results: a JSON object and an array, depending on the type of query you issue. Queries that write to the database, such as `INSERT`, `DELETE` and `UPDATE` commands return a JSON object with the following properties:

* `affectedRows`: An integer listing the number of affected rows.
* `insertId`: An integer noting the auto-increment ID. In case multiple rows have been inserted, this corresponds to the FIRST auto-increment value.
* `warningStatus`: An integer indicating whether the query ended with a warning.

```js
connection.query(
  "CREATE TABLE animals (" +
	"id MEDIUMINT NOT NULL AUTO_INCREMENT," +
	"name VARCHAR(30) NOT NULL," +
	"PRIMARY KEY (id))",
  err => {
	connection.query("INSERT INTO animals(name) value (?)", ["sea lions"], (err, res) => {
	  if (err) throw err;
	  console.log(res);
	  //log : { affectedRows: 1, insertId: 1, warningStatus: 0 }
	});
  }
);
```

**Result-set array**

Queries issued from the Connector return two different kinds of results: a JSON object and an array, depending on the type of query you issue. When the query returns multiple rows, the Connector returns an array, representing the data for each row in the array. It also returns a `meta` object, containing query metadata.

You can format the data results using the `nestTables` and `rowsAsArray` options. By default, it returns a JSON object for each row.

```javascript
connection.query('select * from animals', (err, res, meta) => {
  console.log(res); 
  // [ 
  //    { id: 1, name: 'sea lions' }, 
  //    { id: 2, name: 'bird' }, 
  //    meta: [ ... ]
  // ]  
});
```

#### Streaming

```javascript
connection.query("SELECT * FROM mysql.user")
      .on("error", err => {
        console.log(err); //if error
      })
      .on("fields", meta => {
        console.log(meta); // [ ... ]
      })
      .on("data", row => {
        console.log(row);
      })
      .on("end", () => {
        //ended
      });
```

**Piping**

piping can be used using the.stream () function on a query that returns a Readable object that will emit rows objects.

```
const logRes = new Writable({
  objectMode: true,
  decodeStrings: false,
  write: (row, encoding, callback) => {
    console.log(row);
    callback();
  }
});

connection.query("SELECT * FROM mysql.user")
  .stream()
  .pipe(logRes);
```

### `connection.batch(sql, values [, callback])`

> * `sql`: _string | JSON_ SQL string value or JSON object to supersede default connections options. JSON objects must have an `"sql"` property. For instance, `{ dateStrings: true, sql: 'SELECT now()' }`
> * `values`: _array_ Array of parameter (array of array or array of object if using named placeholders).
> * `callback`: _function_ Callback function with arguments (error, results, metadata).
>
> callback either returns an [`Error`](#error) with results/metadata null or with error empty and results/metadata

Implementation depends on the server type. For MariaDB servers, the implementation uses dedicated bulk protocol.

For other, insert queries will be rewritten for optimization. example: insert into ab (i) values (?) with first batch values = 1, second = 2 will be rewritten insert into ab (i) values (1), (2).

If a query cannot be re-writen will execute a query for each value.

the result difference compared to executing multiple single query inserts is that only the first generated insert id will be returned.

For instance,

```javascript
  connection.query(
    "CREATE TEMPORARY TABLE batchExample(id int, id2 int, id3 int, t varchar(128), id4 int)"
  );
  connection
    .batch("INSERT INTO `batchExample` values (1, ?, 2, ?, 3)", [[1, "john"], [2, "jack"]], (err, res) => {
      if (err) {
        console.log('handle error');
      } else {
      console.log(res.affectedRows); // 2
      }
    });

```

### `connection.beginTransaction([callback])`

> * `callback`: _function_ Callback function with argument [Error](connector-nodejs-callback-api.md#error) if any error.

Begins a new transaction.

### `connection.commit([callback])`

> * `callback`: _function_ callback function with argument [Error](connector-nodejs-callback-api.md#error) if any error.

Commits the current transaction if there is one active. The Connector keeps track of the current transaction state on the server. When there isn't an active transaction, this method sends no commands to the server.

### `connection.rollback([callback])`

> * `callback`: _function_ Callback function with argument [Error](connector-nodejs-callback-api.md#error) if any error.

Rolls back the current transaction if there is one active. The Connector keeps track of the current transaction state on the server. Where there isn't an active transaction, this method sends no commands to the server.

```javascript
conn.beginTransaction(err => {
  if (err) {
    //handle error
  } else {
    conn.query("INSERT INTO testTransaction values ('test')", (err) => {
      if (err) {
        //handle error
      } else {
        conn.query("INSERT INTO testTransaction values ('test2')", (err) => {
          if (err) {
            conn.rollback(err => {
              if (err) {
                //handle error
              }
            });
          } else {
            conn.commit(err => {
              if (err) {
                //handle error
              }
            });
          }
        });
      }
    })
  }
});
```

### `connection.changeUser(options[, callback])`

> * `options`: _JSON_, subset of [connection option documentation](connector-nodejs-callback-api.md#connection-options) = database / charset / password / user
> * `callback`: _function_ callback function with argument [Error](connector-nodejs-callback-api.md#error) if any error.

Resets the connection and re-authenticates with the given credentials. This is the equivalent of creating a new connection with a new user, reusing the existing open socket.

```javascript
conn.changeUser({user: 'changeUser', password: 'mypassword'}, err => {
  if (err) {
    //handle error
  } else {
    //connection user is now changed.
  }
});
```

### `connection.ping([callback])`

> * `callback`: _function_ Callback function with argument [Error](connector-nodejs-callback-api.md#error) if any error.

Sends a one-byte packet to the server to check that the connection is still active.

```javascript
conn.ping(err => {
  if (err) {
    //handle error
  } else {
    //connection is valid
  }
})
```

### `connection.end([callback])`

> * `callback`: _function_ Callback function with argument [Error](connector-nodejs-callback-api.md#error) if any error.

Closes the connection gracefully. That is, the Connector waits for current queries to finish their execution, then closes the connection.

```javascript
conn.end(err => {
  //handle error
})
```

### `connection.reset([callback])`

> * `callback`: _function_ Callback function with argument [Error](connector-nodejs-callback-api.md#error) if any error.

reset the connection. Reset will:

* rollback any open transaction
* reset transaction isolation level
* reset session variables
* delete user variables
* remove temporary tables
* remove all PREPARE statement

This command is only available for MariaDB >=10.2.4 or MySQL >= 5.7.3. the function will be rejected with the error "Reset command not permitted for server XXX" if the server version doesn't permit reset.

For previous MariaDB version, reset connection can be done using [`connection.changeUser(options [, callback])`](connector-nodejs-callback-api.md#connection.changeuser-options-callback) that do the same + redo authentication phase.

### `connection.isValid() → boolean`

> Returns a boolean

Indicates the connection state as the Connector knows it. If it returns false, there is an issue with the connection, such as the socket disconnected without the Connector knowing about it.

### `connection.destroy()`

Closes the connection without waiting for any currently executing queries. These queries are interrupted. MariaDB logs the event as an unexpected socket close.

When a query is running, the connector opens a short-lived connection to kill it on the server. This connection targets the configured `host`. If that host name resolves to several servers, set the [`useIpForKillQuery`](node-js-connection-options.md#other-options) option (since 3.5.6) to target the server running the query.

### `connection.escape(value) → String`

This function permits escaping a parameter properly, according to a parameter type, to avoid injection. See [mariadb String literals](https://app.gitbook.com/s/SsmexDFPv2xG2OTyO5yV/reference/sql-structure/sql-language-structure/string-literals) for escaping.

Escaping has some limitations:

* doesn't permit [Stream](https://nodejs.org/api/stream.html#stream_readable_streams) parameters
* this is less efficient compared to using standard `conn.query()`, it will stream data to socket, avoiding string concatenation and using memory unnecessary

escape per type:

* boolean: explicit `true` or `false`
* number: string representation. ex: 123 => '123'
* Date: String representation using `YYYY-MM-DD HH:mm:ss.SSS` format
* Buffer: \_binary''
* object with toSqlString function: String an escaped result of toSqlString
* Array: list of escaped values. ex: `[true, "o'o"]` => `true,'o''o'`
* geoJson: MariaDB transformation to corresponding geotype. ex: `{ type: 'Point', coordinates: [20, 10] }` => `"ST_PointFromText('POINT(20 10)')"`
* JSON: Stringification of JSON, or if `permitSetMultiParamEntries` is enable, key escaped as identifier + value
* String: escaped value: `'` is doubled, and the `\u0000`, `"`, `\b`, `\n`, `\r`, `\t`, `\u001A`, and `\` characters are escaped with `\`

Escape is done for [sql\_mode](https://app.gitbook.com/s/SsmexDFPv2xG2OTyO5yV/server-management/variables-and-modes/sql_mode) value without NO\_BACKSLASH\_ESCAPES that disable \ escaping (default); Escaping API are meant to prevent [SQL injection](https://en.wikipedia.org/wiki/SQL_injection). However, privilege the use of [`connection.query(sql [, values][, callback])`](connector-nodejs-callback-api.md#connection.query-sql-values-callback-greater-than-emitter) and avoid building the command manually.

```javascript
const myColVar = "let'go";
const myTable = "table:a"
const cmd = 'SELECT * FROM ' + conn.escapeId(myTable) + ' where myCol = ' + conn.escape(myColVar);
// cmd value will be:
// "SELECT * FROM `table:a` where myCol = 'let''go'"
```

### `connection.escapeId(value) → String`

This function permits escaping an Identifier properly. See [Identifier Names](https://app.gitbook.com/s/SsmexDFPv2xG2OTyO5yV/reference/sql-structure/sql-language-structure/identifier-names) for escaping. The value is **always** enclosed by '\`' characters (even when it contains no special characters), so that reserved words can be used as identifiers; any '\`' character inside the value is escaped by doubling it.

```javascript
const myColVar = "let'go";
const myTable = "table:a"
const cmd = 'SELECT * FROM ' + conn.escapeId(myTable) + ' where myCol = ' + conn.escape(myColVar);
// cmd value will be:
// "SELECT * FROM `table:a` where myCol = 'let''go'"

// using template literals:
con.query(`SELECT * FROM ${con.escapeId(myTable)} where myCol = ?`, [myColVar], (err, rows) => { });
```

### `connection.pause()`

Pauses data reads.

### `connection.resume()`

Resumes data reads from a pause.

### `connection.serverVersion()`

> Returns a string

Retrieves the version of the currently connected server. Throws an error when not connected to a server.

```javascript
  console.log(connection.serverVersion()); //10.2.14-MariaDB
```

### `connection.importFile(options[, callback])`

> * `options` _JSON_: > \*\* file: file path (mandatory) > \*\* database: database if different that current connection database (optional)
> * callback _function_ that returns an error if fails, nothing if success

Import sql file. If database is set, database will be use, then after file import, database will be reverted

```javascript
    await conn.importFile({ file: '/tmp/someFile.sql', database: 'myDb'}, (err) => {
        if (err) {
            console.log(err);
        }
    });
```

### `Error`

When the Connector encounters an error, Promise returns an [`Error`](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Error) object. In addition to the standard properties, this object has the following properties:

* `fatal`: A boolean value indicating whether the connection remains valid.
* `errno`: The error number.
* `sqlState`: The SQL state code.
* `code`: The error code.

Example on `console.log(error)`:

```
{ Error: (conn:116, no: 1146, SQLState: 42S02) Table 'testn.falsetable' doesn't exist
  sql: INSERT INTO falseTable(t1, t2, t3, t4, t5) values (?, ?, ?, ?, ?)  - parameters:[1,0x01ff,'hh','01/01/2001 00:00:00.000',null]
      ...
      at Socket.Readable.push (_stream_readable.js:134:10)
      at TCP.onread (net.js:559:20)
    From event:
      at C:\mariadb-connector-nodejs\lib\connection.js:185:29
      at Connection.query (C:\mariadb-connector-nodejs\lib\connection.js:183:12)
      at Context.<anonymous> (C:\mariadb-connector-nodejs\test\integration\test-error.js:250:8)
    fatal: false,
    errno: 1146,
    sqlState: '42S02',
    code: 'ER_NO_SUCH_TABLE' } }
```

Errors contain an error stack, query, and parameter values (the length of which is limited to 1,024 characters, by default). To retrieve the initial stack trace (shown as `From event...` in the example above), you must have the Connection option `trace` enabled.

For more information on error numbers and SQL state signification, see the [MariaDB Error Code](https://app.gitbook.com/s/SsmexDFPv2xG2OTyO5yV/reference/error-codes) documentation.

### `events`

Connection object that inherits from the Node.js [`EventEmitter`](https://nodejs.org/api/events.html). Emits an error event when the connection closes unexpectedly.

```javascript
  const conn = mariadb.createConnection({user: 'root', password: 'myPwd', host: 'localhost', socketTimeout: 100})
  conn.on('error', err => {
    //will be executed after 100ms due to inactivity, socket has closed. 
    console.log(err);
    //log : 
    //{ Error: (conn:6283, no: 45026, SQLState: 08S01) socket timeout
    //    ...
    //    at Socket.emit (events.js:208:7)
    //    at Socket._onTimeout (net.js:410:8)
    //    at ontimeout (timers.js:498:11)
    //    at tryOnTimeout (timers.js:323:5)
    //    at Timer.listOnTimeout (timers.js:290:5)
    //  fatal: true,
    //  errno: 45026,
    //  sqlState: '08S01',
    //  code: 'ER_SOCKET_TIMEOUT' }
  });
```

## Pool API

Each time a connection is asked if the pool contains a connection that is not used, the pool will validate the connection, exchanging an empty MySQL packet with the server to ensure the connection state, then give the connection. The pool reuses connection intensively, so this validation is done only if a connection has not been used for a period (specified by the "minDelayValidation" option with the default value of 500ms).

If no connection is available, the request for a connection will be put in a queue until connection timeout. When a connection is available (new creation or released to the pool), it will be used to satisfy queued requests in FIFO order.

When a connection is given back to the pool, any remaining transactions will be rolled back.

### `pool.getConnection(callback)`

> * `callback`: _function_ Callback function with arguments ([Error](connector-nodejs-callback-api.md#error), [Connection](connector-nodejs-callback-api.md#connection-api)).

Creates a new [Connection](connector-nodejs-callback-api.md#connection-api) object. Connection must be given back to pool with the connection.end() method.

**Example:**

```javascript
const mariadb = require('mariadb/callback');
const pool = mariadb.createPool({ host: 'mydb.com', user:'myUser' });
pool.getConnection((err, conn => {
  if (err) {
    console.log("not connected due to error: " + err);
  } else {
    console.log("connected ! connection id is " + conn.threadId);
    conn.end(); //release to pool
  }
}));
```

### `pool.query(sql[, values][, callback])`

> * `sql`: _string | JSON_ SQL string or JSON object to supersede default connection options. When using JSON object, object must have an "sql" key. For instance, `{ dateStrings: true, sql: 'SELECT now()' }`
> * `values`: _array | object_ Placeholder values. Usually an array, but in cases of only one placeholder, it can be given as is.
> * `callback`: _function_ Callback function with arguments (error, results, metadata).

This is a shortcut to get a connection from the pool, execute a query, and release the connection. It works like [`connection.query()`](connector-nodejs-callback-api.md#connection.query-sql-values-callback-greater-than-emitter): the query is sent with the text protocol, and placeholder values are escaped client-side into the query text. To run the statement as a server-side prepared statement instead, use [`pool.execute()`](connector-nodejs-callback-api.md#pool.execute-sql-values-callback). Both methods bind placeholder values safely. Only the protocol differs.

```javascript
const mariadb = require('mariadb/callback');
const pool = mariadb.createPool({ host: 'mydb.com', user:'myUser' });
pool.query("SELECT NOW()", (err, results, metadata) => {
  if (err) {
    //handle error
  } else {
    console.log(results); //[ { 'NOW()': 2018-07-02T17:06:38.000Z }, meta: [ ... ] ]
  }
});
```

### `pool.execute(sql[, values][, callback])`

> * `sql`: _string | JSON_ SQL string or JSON object to supersede default connection options. When using JSON object, object must have an "sql" key. For instance, `{ dateStrings: true, sql: 'SELECT now()' }`
> * `values`: _array | object_ Placeholder values. Usually an array, but in cases of only one placeholder, it can be given as is.
> * `callback`: _function_ Callback function with arguments (error, results, metadata).

This is a shortcut to get a connection from the pool, prepare and execute a query, and release the connection. The statement runs as a server-side prepared statement, like [`connection.execute()`](connector-nodejs-promise-api.md#connection.execute-sql-values-promise) in the Promise API, so placeholder values are sent with the binary protocol rather than escaped into the query text.

```javascript
const mariadb = require('mariadb/callback');
const pool = mariadb.createPool({ host: 'mydb.com', user:'myUser' });
pool.execute("SELECT id, name FROM users WHERE id = ?", [1], (err, results, metadata) => {
  if (err) {
    //handle error
  } else {
    console.log(results); //[ { id: 1, name: 'john' }, meta: [ ... ] ]
  }
});
```

### `pool.batch(sql, values[, callback])`

> * `sql`: _string | JSON_ SQL string or JSON object to supersede default connection options. When using JSON object, object must have an "sql" key. For instance, `{ dateStrings: true, sql: 'SELECT now()' }`
> * `values`: _array_ array of Placeholder values. Usually an array of array, but in cases of only one placeholder per value, it can be given as a single array.
> * `callback`: _function_ Callback function with arguments (error, results, metadata).

This is a shortcut to get a connection from pool, execute a batch and release the connection.

```javascript
const mariadb = require('mariadb/callback');
const pool = mariadb.createPool({ host: 'mydb.com', user:'myUser' });
pool.query(
  "CREATE TABLE parse(autoId int not null primary key auto_increment, c1 int, c2 int, c3 int, c4 varchar(128), c5 int)"
);
pool
  .batch("INSERT INTO `parse`(c1,c2,c3,c4,c5) values (1, ?, 2, ?, 3)", 
    [[1, "john"], [2, "jack"]],
    (err, res) => {
      if (err) {
        //handle error
      } else {
        //res = { affectedRows: 2, insertId: 1, warningStatus: 0 }
        assert.equal(res.affectedRows, 2);
        pool.query("select * from `parse`", (err, res) => {
            /*
            res = [ 
                { autoId: 1, c1: 1, c2: 1, c3: 2, c4: 'john', c5: 3 },
                { autoId: 2, c1: 1, c2: 2, c3: 2, c4: 'jack', c5: 3 },
                meta: ...
              }
            */ 
        });
      }
  });
```

### `pool.end([callback])`

> * `callback`: _function_ Callback function with argument ([Error](connector-nodejs-callback-api.md#error)).

Closes the pool and underlying connections gracefully.

```javascript
pool.end(err => {
  if (err) {
    //handle error
    console.log(err);
  } else {
    //connections have been ended properly    
  }
});
```

### `pool.escape(value) → String`

This is an alias for [`connection.escape(value) → String`](connector-nodejs-callback-api.md#connection.escape-value-string) to escape parameters

### `pool.escapeId(value) → String`

This is an alias for [`connection.escapeId(value) → String`](connector-nodejs-callback-api.md#connection.escapeid-value-string) to escape Identifier

### `pool.importFile(options[, callback])`

> * `options` : > \*\* file: file path (mandatory) > \*\* database: database if different that current connection database (optional)
> * callback function that returns an error if fails, nothing if success

Import SQL file. If a database is set, the database will be used, then after file import, the database will be reverted to the initial value.

```javascript
    pool.importFile({ file: '/tmp/someFile.sql', database: 'myDb'}, (err) => {
        if (err) console.log(err);
    });
```

### Pool events

|            event | description                                                                                               |
| ---------------: | --------------------------------------------------------------------------------------------------------- |
|    **`acquire`** | This event emits a connection is acquired from pool.                                                      |
| **`connection`** | This event is emitted when a new connection is added to the pool. Has a connection object parameter       |
|    **`enqueue`** | This event is emitted when a command cannot be satisfied immediately by the pool and is queued.           |
|    **`release`** | This event is emitted when a connection is released back into the pool. Has a connection object parameter |

**Example:**

```javascript
pool.on('connection', (conn) => console.log(`connection ${conn.threadId} has been created in pool`));
```

## Pool cluster API

Cluster handles multiple pools according to patterns and handles failover / distributed load (round-robin / random / ordered).

### `poolCluster.add(id, config)`

> * `id`: _string_ node identifier. example : 'master'
> * `config`: _JSON_ [pool options](connector-nodejs-callback-api.md#pool-options) to create pool.

Add a new Pool to the cluster.

**Example:**

```javascript
const mariadb = require('mariadb/callback');
const cluster = mariadb.createPoolCluster();
cluster.add("master", { host: 'mydb1.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave1", { host: 'mydb2.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave2", { host: 'mydb3.com', user: 'myUser', connectionLimit: 5 });
```

### `poolCluster.remove(pattern)`

> * `pattern`: _string_ regex pattern to select pools. Example, `"slave*"`

remove and end pool(s) configured in the cluster.

### `poolCluster.end([callback])`

> * `callback`: _function_ Callback function with argument ([Error](connector-nodejs-callback-api.md#error)).

Closes the pool cluster and underlying pools.

```javascript
poolCluster(err => {
  if (err) {
    //handle error
    console.log(err);
  } else {
    //pools have been ended properly    
  }
});
```

### `poolCluster.getConnection([pattern, ][selector, ]callback)`

> * `pattern`: _string_ used to match pool node identifiers. Internally, the value is considered as a regex. Default: `'*'` (matches all pools).
> * `selector`: _string_ pools selector. Can be 'RR' (round-robin), 'RANDOM' or 'ORDER' (use in sequence = always use first pools unless fails). default to the cluster option `defaultSelector` if set, 'RR' if not
> * `callback`: _function_ Callback function with arguments ([Error](connector-nodejs-callback-api.md#error), [Connection](connector-nodejs-callback-api.md#connection-api)).

Creates a new [Connection](connector-nodejs-callback-api.md#connection-api) object. Connection must be given back to pool with the connection.end() method.

**Note**: The `pattern` parameter must be specified as a string. Even though the input is internally converted into a regular expression, passing a `Regex` object is not supported in TypeScript and may lead to inconsistencies.

Avoid using patterns such as `slave*`, as they are not valid regular expressions. Use expressions like `^slave` instead.

**Example:**

```javascript
const mariadb = require('mariadb/callback');
const cluster = mariadb.createPoolCluster();
cluster.add("master", { host: 'mydb1.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave1", { host: 'mydb2.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave2", { host: 'mydb3.com', user: 'myUser', connectionLimit: 5 });
cluster.getConnection("^slave", (err, conn) => {
  //use connection and handle possible error
})
```

### `poolCluster events`

PoolCluster object inherits from the Node.js [`EventEmitter`](https://nodejs.org/api/events.html). Emits 'remove' event when a node is removed from configuration once the node's consecutive connection failures reach `removeNodeErrorCount` (default `Infinity`, so removal is disabled unless this option is set). (if other nodes are present, each attempt will wait for value of the option `restoreNodeTimeout`)

```javascript
const mariadb = require('mariadb/callback');
const cluster = mariadb.createPoolCluster({ removeNodeErrorCount: 20, restoreNodeTimeout: 5000 });
cluster.add("master", { host: 'mydb1.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave1", { host: 'mydb2.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave2", { host: 'mydb3.com', user: 'myUser', connectionLimit: 5 });
cluster.on('remove', node => {
  console.log(`node ${node} was removed`);
})
```

### `poolCluster.of(pattern, selector) → FilteredPoolCluster`

> * `pattern`: _string_ used to match pool node identifiers. Internally, the value is considered as a regex. Example: `"^slave"`. Default: `'*'`.
> * `selector`: _string_ pools selector. Can be 'RR' (round-robin), 'RANDOM' or 'ORDER' (use in sequence = always use first pools unless fails). default to the
>
> Returns :
>
> * resolves with a [filtered pool cluster](connector-nodejs-callback-api.md#filtered-pool-cluster) object,
> * raises an [Error](connector-nodejs-callback-api.md#error).

Creates a new [filtered pool cluster](connector-nodejs-callback-api.md#filtered-pool-cluster) object that is a subset of cluster.

**Note**: The `pattern` parameter must be specified as a string. Passing a `Regex` object (e.g., `/^slave/`) is not supported in TypeScript and may cause inconsistencies.

**Example:**

```javascript
const mariadb = require('mariadb/callback')

const cluster = mariadb.createPoolCluster();
cluster.add("master-north", { host: 'mydb1.com', user: 'myUser', connectionLimit: 5 });
cluster.add("master-south", { host: 'mydb1.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave1-north", { host: 'mydb2.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave2-north", { host: 'mydb3.com', user: 'myUser', connectionLimit: 5 });
cluster.add("slave1-south", { host: 'mydb2.com', user: 'myUser', connectionLimit: 5 });

const masterCluster = cluster.of('master*');
const northSlaves = cluster.of(/^slave[12]-north/, 'RANDOM');
northSlaves.getConnection((err, conn) => {
    //use that connection
});
```

**Note**: The pattern type definition in TypeScript supports `string`, `false`, `null`, or `undefined`. Although passing a `RegExp` object literal will result in a TypeScript type error, it is acceptable at the JavaScript runtime level (the constructor accepts `RegExp | text`). For complete TypeScript compatibility, use a string pattern.

#### `filtered pool cluster`

* `filteredPoolCluster.getConnection(callback)` : Creates a new connection from pools that corresponds to pattern.
* `filteredPoolCluster.query(sql[, values][, callback])` : this is a shortcut to get a connection from pools that corresponds to pattern, execute a query and release connection.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
