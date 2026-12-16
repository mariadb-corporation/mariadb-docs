---
title: backports-12.3.4-2
---

* **Semisynchronous replication with the InnoDB-based binary log**: from MariaDB Enterprise Server 12.3.4-2, semisynchronous replication works when the primary uses the InnoDB-based binary log; only the `AFTER_COMMIT` wait point is available, and semisynchronous replicas must also run Enterprise Server 12.3.4-2 or later; replication to Community Server 12.3 works only asynchronously; see [Using Semisynchronous Replication with the InnoDB-Based Binary Log](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/ha-and-performance/standard-replication/semisynchronous-replication#using-semisynchronous-replication-with-the-innodb-based-binary-log) ([MENT-2876](https://jira.mariadb.org/browse/MENT-2876))
