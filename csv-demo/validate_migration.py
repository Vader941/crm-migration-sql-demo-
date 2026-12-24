import csv

match_counts = {}
source_names = {}
exception_count = 0

with open("contacts_target.csv", encoding="utf-8-sig", newline="") as target_file:
    target_rows = csv.DictReader(target_file)

    for row in target_rows:
        target_id = row["ContactID"]
        legacy_id = row["LegacyContactID"]

        if legacy_id != "":
            print(f"Target {target_id} claims legacy ID {legacy_id}")
            match_counts[legacy_id] = match_counts.get(legacy_id,0) +1

with open("contacts_source.csv", encoding="utf-8-sig", newline="") as source_file:
    source_rows = csv.DictReader(source_file)

    for row in source_rows:
        source_id = row["ContactID"]
        is_active = row["IsActive"]
        full_name = row["FullName"]
        source_names[source_id] = full_name
        match_count = match_counts.get(source_id, 0)
        if is_active == "1" and match_count != 1:
            print(f"Contact {full_name}, ID {source_id} has a count of {match_count}")
            exception_count += 1

with open("contacts_target.csv", encoding="utf-8-sig", newline="") as target_file:
    target_rows = csv.DictReader(target_file)

    for row in target_rows:
        target_id = row["ContactID"]
        legacy_id = row["LegacyContactID"]
        target_name = row["FullName"]

        if legacy_id in source_names:
            source_name = source_names[legacy_id]

            if source_name != target_name:
                displayed_target_name = target_name or "MISSING"
                print(f"Target {target_id} expected {source_name} but found {displayed_target_name}")
                exception_count += 1
        if legacy_id !="" and legacy_id not in source_names:
            print(f"Contact {target_id} has an invalid Legacy ID of {legacy_id}")
            exception_count +=1
print(f"Total exceptions found: {exception_count}")