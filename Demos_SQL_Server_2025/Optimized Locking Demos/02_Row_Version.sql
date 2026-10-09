-- Find version store information from TempDB
SELECT * FROM sys.dm_tran_version_store
WHERE database_id = DB_ID()

-- Find persistent version store information from local database (If ADR is ON)
SELECT * FROM sys.dm_tran_persistent_version_store

-- Find persitent version store stats
SELECT * FROM sys.dm_tran_persistent_version_store_stats
WHERE database_id = DB_ID()