-- Disable Accelerated Database Recovery is required for row versioning in support of Optimized Locking.
USE [master];
GO
ALTER DATABASE [AdventureWorks2025]
SET ACCELERATED_DATABASE_RECOVERY = OFF
WITH ROLLBACK IMMEDIATE;
GO

-- Disable Optimized Locking 
USE MASTER;
GO
ALTER DATABASE [AdventureWorks2025]
SET OPTIMIZED_LOCKING = OFF
WITH ROLLBACK IMMEDIATE;
GO

-- Disable RCSI 
USE [master];
GO
ALTER DATABASE [AdventureWorks2025]
SET READ_COMMITTED_SNAPSHOT OFF
WITH ROLLBACK IMMEDIATE;
GO

-- Switch to correct database
USE AdventureWorks2025
GO

-- Check Isolation Status Settings
SELECT database_id,
	snapshot_isolation_state_desc as Is_Snapshot_On,
	is_read_committed_snapshot_on as Is_RCSI_ON,
	is_accelerated_database_recovery_on as is_ADR_ON,
	is_optimized_locking_on as IS_OPLOCK_ON
FROM sys.databases
WHERE database_id = DB_ID()

-- Enable RCSI which is required for Lock After Qualification (LAQ)
USE [master];
GO
ALTER DATABASE [AdventureWorks2025]
SET READ_COMMITTED_SNAPSHOT ON
WITH ROLLBACK IMMEDIATE;
GO

-- Switch to correct database
USE AdventureWorks2025
GO

-- Check Isolation Status Settings
SELECT database_id,
	snapshot_isolation_state_desc as Is_Snapshot_On,
	is_read_committed_snapshot_on as Is_RCSI_ON,
	is_accelerated_database_recovery_on as is_ADR_ON,
	is_optimized_locking_on as IS_OPLOCK_ON
FROM sys.databases
WHERE database_id = DB_ID()

/*	Demonstration Basic Locking
	Run the script 04. updatefreightsmall
	Run the script 03. getlocks
*/

-- Locate the TransactionID for the Active Transaction
SELECT * FROM Sys.dm_tran_active_transactions
WHERE name = 'UpdateSmallFrieght'

/*	Demonstration Rollback Transaction
	Rollback transaction 04. updatefreightsmall
	Run the script 03. getlocks
*/

/*	Demonstration Lock Escalation (Saves Memory, but Locks Table)
	Execute 05. updatefreightbig.sql script DO NOT RUN THE ROLLBACK TRAN
	Execute the 03.getlocks.sql script
*/

/* Demonstration Blocking Locks
	Execute the 06. updatefreightmax.sql
	Execute 07. showblocking.sql to show blocking
	Execute the ROLLBACK TRAN in 05 and 06
*/

-- Enable Optimized Locking 
USE MASTER;
GO
ALTER DATABASE [AdventureWorks2025]
SET OPTIMIZED_LOCKING = ON
WITH ROLLBACK IMMEDIATE;
GO

-- Enable Accelerated Database Recovery is required for row versioning in support of Optimized Locking.
USE [master];
GO
ALTER DATABASE [AdventureWorks2025]
SET ACCELERATED_DATABASE_RECOVERY = ON
WITH ROLLBACK IMMEDIATE;
GO

/*	Investigate the new behavior with optimized locking
	Execute 04. updatefreightsmall.sql
	Execute 03. getlocks.sql

	You will see an OBJECT IX lock as seen before but now only a XACT X lock. 
	This is because the transaction ID lock is held for the duration of the transaction. 
	KEY and PAGE locks are released as soon as each row is updated. 
	This allows for more concurrency.
*/

/*	Investigate Lock Escalation Behavior with optimized locking

	ROLLBACK the transactions in 04. updatefreightsmall.sql
	Rerun the 05. updatefreightbig.sql this will not escalate!
	Verify with 03. getlocks.sql You will see an OBJECT IX lock and a XACT X lock. 
	There is no lock escalation.
*/

/*	Investigate Blocking Behavior with optimized lockin

	Execute the 06. updatefreightmax.sql
	Execute 07. showblocking.sql
	ROLLBACK TRAN for 06. updatefreightbig.sql
	Execute the ROLLBACK TRAN in 05 and 06
*/
















/*
This Sample Code is provided for the purpose of illustration only and is not intended to be used in a production environment.  
THIS SAMPLE CODE AND ANY RELATED INFORMATION ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND, EITHER EXPRESSED OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE IMPLIED WARRANTIES OF MERCHANTABILITY AND/OR FITNESS FOR A PARTICULAR PURPOSE.  
We grant You a nonexclusive, royalty-free right to use and modify the 
Sample Code and to reproduce and distribute the object code form of the Sample Code, provided that You agree: (i) to not use Our name, logo, or trademarks to market Your software product in which the Sample Code is embedded; 
(ii) to include a valid copyright notice on Your software product in which the Sample Code is 
embedded; and 
(iii) to indemnify, hold harmless, and defend Us and Our suppliers from and against any claims or lawsuits, including attorneys’ fees, that arise or result from the use or distribution of the Sample Code.
Please note: None of the conditions outlined in the disclaimer above will supercede the terms and conditions contained within the Premier Customer Services Description.
*/		