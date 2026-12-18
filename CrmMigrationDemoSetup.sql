--Create Starter Tables
Create Database CrmMigrationDemo;
go
use CrmMigrationDemo;
go
Create Table dbo.Contacts(
	ContactID int primary key,
	FullName Nvarchar(100) not null,
	EmailAddress nvarchar(254) null,
	IsActive bit not null default (1)
);
Create Table dbo.MigratedContacts(
	ContactID int primary key,
	LegacyContactID int null,
	FullName nvarchar(100) null,
	EmailAddress nvarchar(254) null
);
--Insert Starter Data
insert into dbo.Contacts (ContactID, FullName, EmailAddress, IsActive)
	Values (101, N'Peter Parker', N'pparker@example.com', 1),
			(102, N'Steven Strange', N'bestdoctorever@example.com', 1),
			(103, N'Bruce Banner', N'hulk@example.com', 0),
			(104, N'Tony Stark', N'jarvis@example.com', 1),
			(105, N'Bruce Wayne', null, 1);

insert into dbo.MigratedContacts (ContactID, LegacyContactID, FullName)
	Values (9001, 101, N'Peter Parker'),
			(9002, 104, N'Tony Starks'),
			(9003, null, N'Clark Kent'),
			(9004, 102, null),
			(9005, 102, null),
			(9009, 110, N'Diana Prince');