---
description: >-
  This page contains a full list of fixed security vulnerabilities in all versions
  and series of MariaDB MaxScale.
---

# Security Vulnerabilities Fixed in MariaDB MaxScale

The list is updated continuously. CVEs may be added retroactively to already-released versions, as vulnerabilities can be reported to and assigned by CVE Numbering Authorities (CNAs) after the corresponding fix has been released. As a result, a release may receive additional CVE entries over time even after it has been published.

For vulnerabilities fixed in MariaDB Enterprise Server, see [Security Vulnerabilities (CVE) Fixed in MariaDB Enterprise Server](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/SsmexDFPv2xG2OTyO5yV/security/cve/enterprise-server).

## List of Fixed Security Vulnerabilities

| CVE ID                                                            | MXS Issue                                            | CVE Published | CVSS base score (v3.1) | MariaDB MaxScale Releases                                                                                                                                                                                      |
| ----------------------------------------------------------------- | ---------------------------------------------------- | ------------- | ---------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [CVE-2023-40354](https://nvd.nist.gov/vuln/detail/CVE-2023-40354) | [MXS-4681](https://jira.mariadb.org/browse/MXS-4681) | 2023-08-14    | 6.5                    | [23.02.3](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/aEnK0ZXmUbJzqQrTjFyb/maxscale/23.02/23.02.3) (2023-08-04), [22.08.8](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/aEnK0ZXmUbJzqQrTjFyb/maxscale/22.08/22.08.8) (2023-08-30), 6.4.9 (2023-08-21), [2.5.28](https://app.gitbook.com/o/diTpXxF5WsbHqTReoBsS/s/aEnK0ZXmUbJzqQrTjFyb/maxscale/old-releases/2.5/2.5.28) (2023-08-21) |

## Vulnerabilities in Third-Party Components

These CVEs affect third-party libraries and components that MariaDB MaxScale uses, not MaxScale code itself. Each was resolved by upgrading the component. The release notes of each listed release also report the fix under "External CVEs resolved".

| CVE ID | MXS Issue | Component | MariaDB MaxScale Releases |
| --- | --- | --- | --- |
| [CVE-2017-7186](https://www.cve.org/CVERecord?id=CVE-2017-7186) | [MXS-4804](https://jira.mariadb.org/browse/MXS-4804) | PCRE2 10.36 | [2.5.29]({release-notes}/maxscale/old-releases/2.5/2.5.29) |
| [CVE-2017-8399](https://www.cve.org/CVERecord?id=CVE-2017-8399) | [MXS-4804](https://jira.mariadb.org/browse/MXS-4804) | PCRE2 10.36 | [2.5.29]({release-notes}/maxscale/old-releases/2.5/2.5.29) |
| [CVE-2017-8786](https://www.cve.org/CVERecord?id=CVE-2017-8786) | [MXS-4804](https://jira.mariadb.org/browse/MXS-4804) | PCRE2 10.36 | [2.5.29]({release-notes}/maxscale/old-releases/2.5/2.5.29) |
| [CVE-2020-7105](https://www.cve.org/CVERecord?id=CVE-2020-7105) | [MXS-4757](https://jira.mariadb.org/browse/MXS-4757) | hiredis 1.0.2 | [2.5.29]({release-notes}/maxscale/old-releases/2.5/2.5.29), [22.08.9]({release-notes}/maxscale/22.08/22.08.9) |
| [CVE-2022-1586](https://www.cve.org/CVERecord?id=CVE-2022-1586) | [MXS-4806](https://jira.mariadb.org/browse/MXS-4806) | PCRE2 10.42 | [2.5.29]({release-notes}/maxscale/old-releases/2.5/2.5.29), [22.08.9]({release-notes}/maxscale/22.08/22.08.9), [23.02.5]({release-notes}/maxscale/23.02/23.02.5), [23.08.2]({release-notes}/maxscale/23.08/23.08.2) |
| [CVE-2022-1587](https://www.cve.org/CVERecord?id=CVE-2022-1587) | [MXS-4806](https://jira.mariadb.org/browse/MXS-4806) | PCRE2 10.42 | [2.5.29]({release-notes}/maxscale/old-releases/2.5/2.5.29), [22.08.9]({release-notes}/maxscale/22.08/22.08.9), [23.02.5]({release-notes}/maxscale/23.02/23.02.5), [23.08.2]({release-notes}/maxscale/23.08/23.08.2) |
| [CVE-2022-41409](https://www.cve.org/CVERecord?id=CVE-2022-41409) | [MXS-4806](https://jira.mariadb.org/browse/MXS-4806) | PCRE2 10.42 | [2.5.29]({release-notes}/maxscale/old-releases/2.5/2.5.29), [22.08.9]({release-notes}/maxscale/22.08/22.08.9), [23.02.5]({release-notes}/maxscale/23.02/23.02.5), [23.08.2]({release-notes}/maxscale/23.08/23.08.2) |
| [CVE-2023-0437](https://www.cve.org/CVERecord?id=CVE-2023-0437) | [MXS-5400](https://jira.mariadb.org/browse/MXS-5400) | MongoC driver 1.27.5 | [21.06.18]({release-notes}/maxscale/21.06/21.06.18), [22.08.15]({release-notes}/maxscale/22.08/22.08.15), [23.02.12]({release-notes}/maxscale/23.02/23.02.12), [23.08.8]({release-notes}/maxscale/23.08/23.08.8), [24.02.4]({release-notes}/maxscale/24.02/24.02.4) |
| [CVE-2023-1667](https://www.cve.org/CVERecord?id=CVE-2023-1667) | [MXS-5011](https://jira.mariadb.org/browse/MXS-5011) | libssh 0.10.6 | [22.08.12]({release-notes}/maxscale/22.08/22.08.12), [23.02.9]({release-notes}/maxscale/23.02/23.02.9), [23.08.5]({release-notes}/maxscale/23.08/23.08.5), [24.02.1]({release-notes}/maxscale/24.02/24.02.1) |
| [CVE-2023-2283](https://www.cve.org/CVERecord?id=CVE-2023-2283) | [MXS-5011](https://jira.mariadb.org/browse/MXS-5011) | libssh 0.10.6 | [22.08.12]({release-notes}/maxscale/22.08/22.08.12), [23.02.9]({release-notes}/maxscale/23.02/23.02.9), [23.08.5]({release-notes}/maxscale/23.08/23.08.5), [24.02.1]({release-notes}/maxscale/24.02/24.02.1) |
| [CVE-2023-6004](https://www.cve.org/CVERecord?id=CVE-2023-6004) | [MXS-5011](https://jira.mariadb.org/browse/MXS-5011) | libssh 0.10.6 | [22.08.12]({release-notes}/maxscale/22.08/22.08.12), [23.02.9]({release-notes}/maxscale/23.02/23.02.9), [23.08.5]({release-notes}/maxscale/23.08/23.08.5), [24.02.1]({release-notes}/maxscale/24.02/24.02.1) |
| [CVE-2023-6918](https://www.cve.org/CVERecord?id=CVE-2023-6918) | [MXS-5011](https://jira.mariadb.org/browse/MXS-5011) | libssh 0.10.6 | [22.08.12]({release-notes}/maxscale/22.08/22.08.12), [23.02.9]({release-notes}/maxscale/23.02/23.02.9), [23.08.5]({release-notes}/maxscale/23.08/23.08.5), [24.02.1]({release-notes}/maxscale/24.02/24.02.1) |
| [CVE-2023-27371](https://www.cve.org/CVERecord?id=CVE-2023-27371) | [MXS-4751](https://jira.mariadb.org/browse/MXS-4751) | libmicrohttpd 0.9.76 | [2.5.29]({release-notes}/maxscale/old-releases/2.5/2.5.29), [22.08.9]({release-notes}/maxscale/22.08/22.08.9), [23.02.5]({release-notes}/maxscale/23.02/23.02.5), [23.08.1]({release-notes}/maxscale/23.08/23.08.1) |
| [CVE-2023-39410](https://www.cve.org/CVERecord?id=CVE-2023-39410) | [MXS-5454](https://jira.mariadb.org/browse/MXS-5454) | Apache Avro C 1.11.4 | [25.01.2]({release-notes}/maxscale/25.01/25.01.2) |
| [CVE-2023-48795](https://www.cve.org/CVERecord?id=CVE-2023-48795) | [MXS-5011](https://jira.mariadb.org/browse/MXS-5011) | libssh 0.10.6 | [22.08.12]({release-notes}/maxscale/22.08/22.08.12), [23.02.9]({release-notes}/maxscale/23.02/23.02.9), [23.08.5]({release-notes}/maxscale/23.08/23.08.5), [24.02.1]({release-notes}/maxscale/24.02/24.02.1) |
| [CVE-2024-7553](https://www.cve.org/CVERecord?id=CVE-2024-7553) | [MXS-5400](https://jira.mariadb.org/browse/MXS-5400) | MongoC driver 1.27.5 | [21.06.18]({release-notes}/maxscale/21.06/21.06.18), [22.08.15]({release-notes}/maxscale/22.08/22.08.15), [23.02.12]({release-notes}/maxscale/23.02/23.02.12), [23.08.8]({release-notes}/maxscale/23.08/23.08.8), [24.02.4]({release-notes}/maxscale/24.02/24.02.4) |
| [CVE-2024-21538](https://www.cve.org/CVERecord?id=CVE-2024-21538) | [MXS-5478](https://jira.mariadb.org/browse/MXS-5478) | Container image | [21.06.19]({release-notes}/maxscale/21.06/21.06.19) |
| [CVE-2025-59288](https://www.cve.org/CVERecord?id=CVE-2025-59288) | [MXS-5994](https://jira.mariadb.org/browse/MXS-5994) | GUI dependencies | [25.10.1]({release-notes}/maxscale/25.10/25.10.1) |
| [CVE-2025-62410](https://www.cve.org/CVERecord?id=CVE-2025-62410) | [MXS-5994](https://jira.mariadb.org/browse/MXS-5994) | GUI dependencies | [25.10.1]({release-notes}/maxscale/25.10/25.10.1) |
| [CVE-2025-62522](https://www.cve.org/CVERecord?id=CVE-2025-62522) | [MXS-5994](https://jira.mariadb.org/browse/MXS-5994) | GUI dependencies | [25.10.1]({release-notes}/maxscale/25.10/25.10.1) |

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
