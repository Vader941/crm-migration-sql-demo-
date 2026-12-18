# CRM Migration Acceptance Testing

I built this SQL Server demo to answer a question a business team faces before signing off on a CRM migration: Did every required contact arrive exactly once, link back to the right source record, and keep its name?

I translated those requirements into three T-SQL checks that return the exact records a reviewer needs to investigate. The demo uses synthetic data and can be run before and after applying fixes to show how the same checks behave in both cases.

## What the checks find

| Acceptance rule | Expected exceptions in the sample data |
| --- | --- |
| Every active source contact has exactly one target record. | **2 rows.** Steven Strange (`102`) has two target records. Bruce Wayne (`105`) has none. |
| Every target record that claims a legacy ID points to an existing source contact. | **1 row.** Target `9009` claims legacy ID `110`, which is absent from the source. Contacts created directly in the new CRM can have a `NULL` legacy ID. |
| Names carry over for matched source and target records. | **3 rows.** Target `9002` contains `Tony Starks` where the source has `Tony Stark`. Targets `9004` and `9005` have missing names. |

## Reproduce the results

Use SQL Server and SQL Server Management Studio (SSMS). You’ll need permission to create a database and an instance where `CrmMigrationDemo` doesn’t already exist.

1. Run [CrmMigrationDemoSetup.sql](CrmMigrationDemoSetup.sql). It creates `CrmMigrationDemo` and loads five source contacts and six target records.
2. Select `CrmMigrationDemo` in the SSMS database dropdown and run [CrmMigrationDemoTests.sql](CrmMigrationDemoTests.sql). The three result grids should contain **2, 1, and 3 rows**, respectively.
3. In the same demo database, run [CrmMigrationDemoFixes.sql](CrmMigrationDemoFixes.sql) to correct the seeded issues.
4. Rerun the tests. All three result grids should now be **empty**.

## How the SQL supports the business rules

The completeness check uses a `LEFT JOIN` to keep active source contacts even when no target record matches. `COUNT` on the target contact ID gives those contacts zero matches, and `HAVING` reports any count other than one.

The name check reports one row per matched target record. That’s why source contact `102` appears once in the completeness report with a count of two, and twice in the name report, where each target record needs its own correction.
