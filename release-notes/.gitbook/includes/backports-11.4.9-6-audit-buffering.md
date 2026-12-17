---
title: backports-11.4.9-6-audit-buffering
---

* Log write buffering added to the [SERVER\_AUDIT](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/reference/plugins/mariadb-audit-plugin) and [SERVER\_AUDIT2](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/reference/plugins/mariadb-enterprise-audit) plugins ([MENT-2438](https://jira.mariadb.org/browse/MENT-2438))
  * The buffering is controlled by the added variables:
    * `server_audit_file_buffer_size` defines the size of the buffer. The default value is `0`, meaning there is no buffering. A non-zero value enables buffering with a buffer of the specified size, aligned to `8192`. The maximum value is `65536`.
    * `server_audit_sync_log_file` flushes the buffer to the log file. While a record is in the buffer, it cannot be seen in the log file, so `SET GLOBAL server_audit_sync_log_file=1;` forces the buffer to be written.
