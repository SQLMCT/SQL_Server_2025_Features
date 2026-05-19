RESTORE FILELISTONLY FROM DISK = 'C:\DemoFiles\AdventureWorks2025.bak'
GO
RESTORE DATABASE AdventureWorks2025 FROM DISK = 'C:\DemoFiles\AdventureWorks2025.bak'
WITH MOVE 'AdventureWorks' TO 'C:\Data\AdventureWorks.mdf',
MOVE 'AdventureWorks_Log' TO 'C:\Data\AdventureWorks_log.ldf'
GO