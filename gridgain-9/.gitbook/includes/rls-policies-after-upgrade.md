If you use [row-level security](../../security/authentication-and-authorization/row-level-security.md) and created policies on 9.1.30 or earlier, the upgrade does not update them. As a result, `ALTER TABLE ... DROP COLUMN` may fail for a column that no policy uses, or may check the wrong column. To fix this, save the predicate of every such policy again:

```sql
SELECT POLICY_NAME, CONDITION FROM SYSTEM.POLICIES;

ALTER POLICY <policy_name> USING (<condition>);
```
