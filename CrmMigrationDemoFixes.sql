--Resove Duplicate Source
delete from dbo.MigratedContacts
where ContactID = 9005;

--Insert Missing Source
Insert into dbo.MigratedContacts(ContactID, LegacyContactID, FullName)
values (9006, 105, N'Bruce Wayne');

--Remove false LegacyID
update dbo.MigratedContacts
set LegacyContactID = null
where ContactID = 9009;

--Fix misspelled name
update dbo.MigratedContacts
set FullName = N'Tony Stark'
where ContactID = 9002;

--Fix missing Name
update dbo.MigratedContacts
set FullName = N'Steven Strange'
where ContactID = 9004;