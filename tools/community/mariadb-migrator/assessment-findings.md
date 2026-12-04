---
description: >-
  What the MySQL to MariaDB Migrator assessment reports before a migration:
  load failures, objects that break when used, sign-off items, and the report.
---

# Assessment Findings

{% hint style="info" %}
**MariaDB tool.** The MySQL to MariaDB Migrator is proprietary MariaDB software, provided free to MariaDB customers and partners under approved usage terms.
{% endhint %}

The assess phase inspects the source and reports anything that will not survive the migration unchanged, before any data is moved. Each finding says what happens when the dump is loaded into MariaDB: the load stops, an object breaks the first time it is used, or an object loads and then behaves differently. Fix blockers on the source before you migrate, and read the sign-off items so that someone accepts each change.

## Finding Classes

Every finding has a class, which appears as `class` in `report.json` and as a section heading in the report:

| Class          | Report heading   | What happens on MariaDB                                                                                                                                                     |
| -------------- | ---------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `LOAD_FAIL`    | LOAD FAILURES    | The load stops partway through. The client reports the error and quits, leaving the target partly migrated with no clean point to resume from.                              |
| `RUNTIME_FAIL` | BREAKS WHEN USED | The object loads without error and the migration reports success. It fails the first time something calls it, possibly long after cutover.                                  |
| `SIGN_OFF`     | SIGN-OFF         | The object loads, then behaves differently. Nothing errors and nothing warns, so someone needs to see the change and accept it.                                              |
| `INFO`         | —                | Resolved on this target. Recorded for completeness.                                                                                                                          |

Load failures and objects that break when used are both **blockers**. The report lists blockers first.

Findings also carry a `severity` (`HIGH`, `MEDIUM`, or `LOW`), kept so that existing consumers of `report.json` keep working. Severity and class are independent: a `HIGH` sign-off item loads silently, while a `MEDIUM` load failure stops the load.

## What the Assessment Detects

### Load Failures

* A character set or collation that the target does not have (errors 1115 and 1273), including `gb18030` and language-specific `_0900_` collations.
* `LATERAL`, the JSON `->` and `->>` operators, or `MEMBER OF` in a view, routine, trigger, or event (error 1064).
* A functional (expression) index (error 1064). The `CREATE TABLE` fails, so the index is never dropped silently.
* A MariaDB reserved word used without quotes in a routine, trigger, or event (error 1064). See [Reserved Words](#reserved-words).
* A table with `ENCRYPTION='Y'` (error 1911).
* A `CHECK ... NOT ENFORCED` constraint whose table already holds rows that violate it (error 4025).

### Breaks When Used

* A MySQL-only function in stored code. Function names are resolved when the code runs, not when it is parsed, so the object stores without error and its first call raises error 1305.

### Sign-Off Items

These arrive inside MySQL version comments, which MariaDB skips, so nothing errors and nothing warns when they are loaded:

* Invisible columns and invisible indexes become visible. The optimizer starts using an index that was invisible.
* A spatial column's `SRID` restriction is dropped.
* A `CHECK ... NOT ENFORCED` constraint with no violating rows starts being enforced for future writes.
* A table in an InnoDB general tablespace moves to its own file-per-table tablespace.
* `AUTOEXTEND_SIZE` is dropped.
* A database's `DEFAULT ENCRYPTION='Y'` is dropped, so tables created later in that database are not encrypted.
* A table, view, or column named after a MariaDB reserved word loads, because the dump quotes every name, but application SQL that uses the name without backticks fails afterward.
* In Replication (`binlog`) mode, a `replicate_do_db` or `replicate_ignore_db` filter on the target. See [Target Replication Filters](migrate-with-replication.md#target-replication-filters).

### Info

* A MySQL `_0900_` collation without a language tag, which the target provides as an alias of a `uca1400` collation. It loads and sorts, but see [Limitations](#limitations).

## Checking Against the Target

Character sets, collations, and MySQL-only constructs are checked against the target itself rather than against its version number, because support varies by build. For example, the JSON `->>` operator parses on MariaDB 13.1.1 but not on 11.8.9 or 12.3.3. The assessment reads the target's `information_schema.COLLATIONS` and runs a set of read-only probes, using the `TGT_*` credentials already set for the migration. Nothing is created on the target. A construct the target supports produces no blocker.

If the target cannot be reached, for example in Offline Copy (`staged`) `dump_only`, where there may be no target yet, findings fall back to a static table and are marked unverified.

Some checks on the source need extra privileges. Reading general tablespaces, `AUTOEXTEND_SIZE`, and inherited encryption needs the `PROCESS` privilege. See [User Privileges](installation-and-first-run.md#user-privileges).

## Reserved Words

The assessment looks for words that MariaDB reserves and MySQL does not, such as `OFFSET`, `VECTOR`, `RETURNING`, and `CURRENT_ROLE`:

* In routine, trigger, and event bodies, an unquoted reserved word stops the load, so it is a load failure. The bodies are tokenized rather than matched by pattern, so uses such as `LIMIT ... OFFSET`, or words inside comments and string literals, are not reported.
* A table, view, or column named after a reserved word is a sign-off item.
* A word that MariaDB reserves only from a later release, such as `VECTOR` (from 11.8), is reported with a version note.

Words inside dynamic SQL strings are not found; they fail when the statement runs, not at load time. The check does not cover MySQL 5.7 sources.

## Reports

The assess phase writes these files to its output directory, `artifacts/assess_<timestamp>/`:

* `load_failure_report.txt` — the findings, blockers first, with the affected objects and remedies.
* `load_failures.count` and `sign_off.count` — the number of blockers and of sign-off items.
* `report.json` — the full assessment, with the findings under `inventory.load_failures`.

The console shows a summary, followed by one line for the result. For a source with no findings:

```
ASSESSMENT: COMPLETE -- 0 blockers, 0 sign-off items
  Findings:  artifacts/assess_<timestamp>/load_failure_report.txt
  Detail:    artifacts/assess_<timestamp>/report.json, run.log
```

`COMPLETE` means that the assessment ran, not that the source is free of findings. When a hard gate fails, such as a JSON column in Replication mode, the line reads `ASSESSMENT: FAIL` with the number of failed gates.

In Offline Copy (`staged`), the dump phase copies the report into the dump directory. The operator who runs `load_only` on another host, where there is no source to assess, sees the findings, stamped with the source and the time of the assessment.

## Continuing After Findings

When the source has blockers or sign-off items, the interactive launcher shows the report between the assess and plan phases and asks whether to continue. The prompt defaults to **no**:

* With blockers, it asks `Proceed anyway?`. Proceeding also accepts the sign-off items.
* With sign-off items only, it asks `Sign off on these and continue?`.

The prompt is deliberately not a hard stop: some constructs can be fixed on request, and an operator who knows that the affected objects are out of scope should not be blocked. Fixing the blockers on the source before you migrate is the recommended path.

`migrationctl run` checks for load failures in the same way. Non-interactive runs continue and write the report to the log; set `MIGRATOR_BLOCK_ON_LOAD_FAILURES=1` to make them stop instead. See [Environment Variables](environment-variables.md#assessment-findings).

## Limitations

* Findings in view, routine, trigger, and event bodies, other than reserved words, are found by matching text, so a construct named inside a string literal or a comment is reported.
* Weight differences between the UCA 9.0.0 `_0900_` collations of MySQL and the UCA 14.0.0 `uca1400` collations of MariaDB are not detected. Strings that compare as equal on one may not on the other, which on a unique index changes which rows collide.
* The `SRID` check covers `geometry`, `point`, `linestring`, and `polygon` columns. A constrained `multipoint`, `multipolygon`, or `geometrycollection` column is not reported.

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
