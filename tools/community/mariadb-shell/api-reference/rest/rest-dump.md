---
description: >-
  Used to dump MRS SDK files, services, projects and the audit log.
---

# rest.dump

A collection of functions to dump MRS SDK files, REST services, MRS projects and the audit log

## Functions

| Function | Description |
| --- | --- |
| [`audit_log()`](#audit_log) | Exports the MRS audit log to a file |
| [`sdk_service_files()`](#sdk_service_files) | Dumps the SDK service files for a REST Service |
| [`service()`](#service) | Writes the REST SQL script that recreates a REST service to a file. |
| [`service_project()`](#service_project) | Dump a REST Service as a project. In this project, you can add the necessary services and schemas. |

## audit_log()

Exports the MRS audit log to a file

```python
rest.dump.audit_log(file_path[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `file_path` | String - The file path to write the audit log to. |
| `kwargs` | Dictionary - Additional keyword arguments. |

### Returns

None

The kwargs parameter accepts the following options:

* audit\_log\_position\_file: String - The file containing the audit log position. If not provided, a mrs\_audit\_log\_position.json file next to the file\_path will be created. It also lists the ids exported recently: audit log ids are not in commit order (concurrent writers, Galera with several write nodes), so every export looks again at the last 1000 ids below the position and writes the rows that committed late.
* audit\_log\_position: Integer - The audit log position to export from, everything up to it counts as exported. Defaults to the position in the position file, else 0.
* starting\_from\_today: Bool - Whether to start exporting from today. Defaults to true.
* when\_server\_is\_writeable: Bool - Whether to only write out the log when the server is not read only. Defaults to false.
* session: Object - The database session to use.

## sdk_service_files()

Dumps the SDK service files for a REST Service

```python
rest.dump.sdk_service_files([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Options to determine what should be generated. |

### Returns

True on success

The kwargs parameter accepts the following options:

* directory: String - The directory to store the .mrs.sdk folder with the files.
* options: Dictionary - Several options how the SDK should be created.
* session: Object - The database session to use.

The options option accepts the following options:

* service\_id: String - The ID of the service the SDK should be generated for. If not specified, the service identified by the url\_context\_root parameter is used.
* url\_context\_root: String - The request path of the service the SDK should be generated for. If not specified, the default service is used.
* db\_connection\_uri: String - The dbConnectionUri that was used to export the SDK files.
* sdk\_language: String - The SDK language to generate.
* add\_app\_base\_class: String - The additional AppBaseClass file name.
* service\_url: String - The url of the service.
* version: Integer - The version of the generated files.
* generationDate: String - The generation date of the SDK files.
* header: String - The header to use for the SDK files.

## service()

Writes the REST SQL script that recreates a REST service to a file.

```python
rest.dump.service(service_path, file_path[, kwargs])
```

| Parameter | Description |
| --- | --- |
| `service_path` | String - The request path of the REST service. |
| `file_path` | String - The path of the file to write. |
| `kwargs` | Dictionary - Additional options. |

The script is the result of SHOW CREATE REST SERVICE ... INCLUDING &lt;endpoints&gt; ENDPOINTS. It does not include the database schemas the service is based on.

### Returns

None

The kwargs parameter accepts the following options:

* endpoints: String - The endpoints to include: DATABASE, DATABASE AND STATIC, DATABASE AND STATIC AND DYNAMIC or ALL. Default DATABASE. An empty string includes only the CREATE REST SERVICE statement.
* overwrite: Bool - Overwrite the file, if it already exists.
* session: Object - The database session to use.

## service_project()

Dump a REST Service as a project. In this project, you can add the necessary services and schemas.

```python
rest.dump.service_project([kwargs])
```

| Parameter | Description |
| --- | --- |
| `kwargs` | Dictionary - Options to determine what should be generated. |

### Allowed options for services

name (str): The name of the service. include\_database\_endpoints (str): If the database endpoints are to be included. include\_static\_endpoints (str): If the static endpoints are to be included. include\_dynamic\_endpoints (str): If the dynamic endpoints are to be included.

### Allowed options for schemas

name (str): The name of the schema. file\_path (str): The schema file path.

### Returns

True if the file was saved.

The kwargs parameter accepts the following options:

* services: Array - The list of services to include in the project.
* schemas: Array - The list of schemas to include in the project.
* settings: Dictionary - The details for the project.
* destination: String - The destination where the project should be created.
* overwrite: Bool - Overwrite the file, if already exists.
* zip: Bool - The final directory is to be zipped.
* session: Object - The database session to use.

The settings option accepts the following options:

* name: String - The name of the project.
* icon\_path: String - The path for the project icon.
* description: String - A project description.
* publisher: String - The publisher name.
* version: String - The project version.
