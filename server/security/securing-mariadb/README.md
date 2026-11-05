---
description: >-
  Overview of security best practices for MariaDB, covering privilege
  separation, mandatory access control (SELinux), and vulnerability tracking.
layout:
  width: default
  title:
    visible: true
  description:
    visible: true
  tableOfContents:
    visible: true
  outline:
    visible: true
  pagination:
    visible: false
  metadata:
    visible: true
  tags:
    visible: true
---

# Securing MariaDB

{% columns %}
{% column %}
{% content-ref url="running-mariadbd-as-root.md" %}
[running-mariadbd-as-root.md](running-mariadbd-as-root.md)
{% endcontent-ref %}


{% endcolumn %}

{% column %}
Understand the implications of running MariaDB Server as root. This section highlights security risks and provides guidance on configuring MariaDB Server to operate with less privileged user accounts.
{% endcolumn %}
{% endcolumns %}

{% columns %}
{% column %}
{% content-ref url="selinux.md" %}
[selinux.md](selinux.md)
{% endcontent-ref %}


{% endcolumn %}

{% column %}
Secure MariaDB Server with SELinux. This section guides you through configuring SELinux policies to enhance the security posture of your MariaDB deployments on Linux systems.
{% endcolumn %}
{% endcolumns %}

{% columns %}
{% column %}
{% content-ref url="../../server-management/server-monitoring-logs/securing-mariadb-logs.md" %}
[securing-mariadb-logs.md](../../server-management/server-monitoring-logs/securing-mariadb-logs.md)
{% endcontent-ref %}


{% endcolumn %}

{% column %}
Learn how to harden MariaDB log files by implementing at-rest encryption, TLS for transit, strict OS permissions, and automated rotation to ensure data integrity and regulatory compliance.
{% endcolumn %}
{% endcolumns %}

{% columns %}
{% column %}
{% content-ref url="mariadb-enterprise-server-stig.md" %}
[mariadb-enterprise-server-stig.md](mariadb-enterprise-server-stig.md)
{% endcontent-ref %}
{% endcolumn %}

{% column %}
The DISA Security Technical Implementation Guide (STIG) for MariaDB Enterprise Server: which versions it covers, where to download it, and how to use it.
{% endcolumn %}
{% endcolumns %}

{% columns %}
{% column %}
{% content-ref url="../cve/" %}
[cve](../cve/)
{% endcontent-ref %}
{% endcolumn %}

{% column %}
This is the master list of CVEs fixed across all versions of MariaDB.
{% endcolumn %}
{% endcolumns %}

{% columns %}
{% column %}
{% content-ref url="../cve/security-vulnerabilities-in-oracle-mysql-that-did-not-exist-in-mariadb.md" %}
[security-vulnerabilities-in-oracle-mysql-that-did-not-exist-in-mariadb.md](../cve/security-vulnerabilities-in-oracle-mysql-that-did-not-exist-in-mariadb.md)
{% endcontent-ref %}
{% endcolumn %}

{% column %}
This page lists all CVEs that were fixed in MySQL and mentioned in Oracle CPU Advisories, but that — to the best of our knowledge — were never present in MariaDB.
{% endcolumn %}
{% endcolumns %}

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
