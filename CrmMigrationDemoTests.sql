-- Test 1 · Every active source contact must migrate exactly once
Select c.ContactID as SourceID, c.FullName, count(m.ContactID) as TargetMatches
From dbo.Contacts as c
left join dbo.MigratedContacts as m
	on c.ContactID = m.LegacyContactID
where c.IsActive = 1
group by c.ContactID, c.FullName
having count(m.ContactID) <> 1;

--Test 2 · Every claimed legacy ID must exist in the source
Select m.ContactID, m.FullName, m.LegacyContactID
From dbo.MigratedContacts as m
Left join dbo.Contacts as c
	on m.LegacyContactID = c.ContactID
where m.LegacyContactID is not null and c.ContactID is null

--Test 3 · Names must carry over for matched contacts
Select m.ContactID as TargetID, m.FullName as TargetName, c.ContactID as SourceID, c.FullName as SourceName
From dbo.MigratedContacts as m
inner join dbo.Contacts as c
	on c.ContactID = m.LegacyContactID
where m.FullName <> c.FullName or m.FullName is null