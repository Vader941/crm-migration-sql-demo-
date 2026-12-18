# CRM Migration SQL Demo

This project uses SQL Server to check whether contact records migrated correctly from a legacy CRM to a new CRM. The sample data includes missing records, duplicate migrations, invalid legacy IDs, and names that changed or went missing.

The source table stores the original contact ID. The target table assigns its own contact ID and uses `LegacyContactID` to link back to the source. A new contact created directly in the target CRM can have a `NULL` legacy ID.

## Run the demo

You'll need SQL Server and SQL Server Management Studio (SSMS), with permission to create a database.

1. Open and run `CrmMigrationDemoSetup.sql` in SSMS. The script creates `CrmMigrationDemo` and loads five source contacts and six target contacts. Use an instance where `CrmMigrationDemo` doesn't already exist.
2. Open `CrmMigrationDemoChecks.sql` and select `CrmMigrationDemo` in the database dropdown.
3. Run the script and compare the three result grids with the expected results below.

## Acceptance checks

Each query returns only records that break its rule. The demo data contains deliberate failures, so the expected result grids contain two, one, and three rows, respectively.

| Test | Acceptance rule | Expected results |
| --- | --- | --- |
| 1. Migration completeness | Every active source contact has exactly one target record. | Source `102` (Steven Strange) has **2** matches. Source `105` (Bruce Wayne) has **0**. |
| 2. Legacy ID validity | Every target record that claims a legacy ID points to an existing source contact. | Target `9009` (Diana Prince) claims legacy ID `110`, which is absent from the source. |
| 3. Name preservation | For each matched source and target record, the target name is present and matches the source name. | Target `9002` contains `Tony Starks` where the source has `Tony Stark`. Targets `9004` and `9005` both have `NULL` names. |

## Why the result counts differ

Source contact `102` appears once in Test 1 because the query groups by source contact and counts its target matches. It appears twice in Test 3 because that query checks each matched target record separately. Both target records for `102` have missing names.

For Test 1, the `LEFT JOIN` preserves active source contacts even when they have no target match. `COUNT(m.ContactID)` skips the `NULL` target ID for those contacts, so the query correctly reports zero matches.
