# CRM Migration Acceptance Testing

I built this demo to answer a question a business team faces before signing off on a CRM migration: Did every required contact arrive exactly once, link back to the source, and keep its name?

I translated those requirements into three acceptance checks and implemented them two ways. The **SQL Server demo** checks records in database tables. The **Python demo** applies the same rules directly to CSV exports using the standard library. Both use synthetic data and show what the checks report before and after the seeded issues are fixed.

## Acceptance rules and expected results

| Acceptance rule | Expected exceptions in the original data |
| --- | --- |
| Every active source contact has exactly one target record. | **2.** Steven Strange (`102`) has two matches. Bruce Wayne (`105`) has none. |
| Every target record that claims a legacy ID points to an existing source contact. | **1.** Target `9009` claims legacy ID `110`, which is absent from the source. |
| Names carry over for matched source and target records. | **3.** Target `9002` has `Tony Starks` instead of `Tony Stark`. Targets `9004` and `9005` have missing names. |

A target contact created directly in the new CRM can have a `NULL` legacy ID in SQL Server or an empty legacy ID field in the CSV.

## Run the Python CSV demo

From the repository root, run the validator with Python 3:

```bash
cd csv-demo
python validate_migration.py
```

The last line should read `Total exceptions found: 6`. From the same directory, run the validator against the corrected exports:

```bash
(cd clean-case && python ../validate_migration.py)
```

The last line should now read `Total exceptions found: 0`. Both commands use the same validator. It reads `contacts_source.csv` and `contacts_target.csv` from the current working directory.

## Run the SQL Server demo

Use SQL Server and SQL Server Management Studio (SSMS). You’ll need permission to create a database and an instance where `CrmMigrationDemo` doesn’t already exist.

1. Run [CrmMigrationDemoSetup.sql](CrmMigrationDemoSetup.sql) to create `CrmMigrationDemo` and load the sample data.
2. Select `CrmMigrationDemo` in SSMS and run [CrmMigrationDemoTests.sql](CrmMigrationDemoTests.sql). The three result grids should contain **2, 1, and 3 rows**, respectively.
3. In the same database, run [CrmMigrationDemoFixes.sql](CrmMigrationDemoFixes.sql) to correct the seeded issues.
4. Rerun the tests. All three result grids should be empty.

## How the checks work

The completeness check starts with active **source contacts**, so it still finds a contact with no target match. SQL uses a `LEFT JOIN` and counts non-`NULL` target IDs. Python looks up each active source ID in a dictionary of target match counts and defaults to zero when the ID is absent.

The name check works at the **target record** level. Source contact `102` appears once in the completeness check with a count of two. Its two target records appear separately in the name check because each record has a missing name.