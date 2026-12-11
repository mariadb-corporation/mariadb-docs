---
description: >-
  Used to load REST services, content sets and MRS projects.
---

# rest.load

A collection of functions to load REST services, upload directories to REST content sets and load MRS projects

## Functions

| Function | Description |
| --- | --- |
| [`content_set()`](#content_set) | Uploads the files of a directory to a new REST content set. |
| [`service()`](#service) | Runs the REST SQL script of a REST service written by rest.dump.service. |
| [`service_project()`](#service_project) | Loads a previously dumped REST service project. |

## content_set()

Uploads the files of a directory to a new REST content set.

```python
rest.load.content_set([directory][, content_set_path][, kwargs])
```

| Parameter | Description |
| --- | --- |
| `directory` | String - The directory holding the files. Not given with open\_api\_ui. |
| `content_set_path` | String - The request path of the content set. With open\_api\_ui, /openApiUi when not given. |
| `kwargs` | Dictionary - Additional options. |

Sends a CREATE REST CONTENT SET statement and one CREATE REST CONTENT FILE statement per file, and registers the MRS scripts of the files with ALTER REST CONTENT SET ... LOAD TYPESCRIPT SCRIPTS.

With open\_api\_ui, the files are the REST service's OpenAPI UI instead, Swagger UI downloaded from github.com and patched to show the service's OpenAPI catalog and to sign in with the REST Daemon. No directory is given then.

### Returns

A dict with the request paths of the uploaded files and the result message

The kwargs parameter accepts the following options:

* service\_path: String - The request path of the REST service, by default the current one.
* ignore\_list: String - The list of file patterns to ignore, separated by comma, matched against the path relative to the directory. Default "\*node\_modules/\*, \*/.\*". Not with open\_api\_ui.
* load\_scripts: Bool - Register the MRS scripts of the files. By default they are registered if the directory holds any. Not with open\_api\_ui.
* replace: Bool - Replace the content set, if it already exists.
* open\_api\_ui: Bool - Upload the REST service's OpenAPI UI instead of a directory's files. Default False.
* requires\_auth: Bool - Whether the content set and its files require authentication. By default they do, except the OpenAPI UI.
* session: Object - The database session to use.
* send\_gui\_message: Object - The function to send a message to the GUI.

## service()

Runs the REST SQL script of a REST service written by rest.dump.service.

```python
rest.load.service(file_path[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `file_path` | String - The path of the REST SQL script. |
| `kwargs` | Dictionary - Additional options. |

The script starts with CREATE OR REPLACE REST SERVICE, so it replaces a REST service of the same path. Its statements commit one by one: when a later one fails, the service stays as far as the script got, and a service it replaced is gone.

### Returns

None

The kwargs parameter accepts the following options:

* as\_path: String - Create the REST service under this request path instead of the one in the script.
* session: Object - The database session to use.

## service_project()

Loads a previously dumped REST service project.

```python
rest.load.service_project([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Options to determine what should be generated. |

Loads the database schemas of the project, then creates its REST services. The database schemas may exist already (a dump is loaded with ignoreExistingObjects); a REST service of the project must not exist yet. When creating a REST service fails, the services this load created are dropped again; the database schemas stay as far as they were loaded.

The kwargs parameter accepts the following options:

* source: String - The path where to store the file.
* session: Object - The database session to use.
