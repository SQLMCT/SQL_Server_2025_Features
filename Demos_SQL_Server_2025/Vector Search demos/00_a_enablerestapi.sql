USE master;
GO
sp_configure 'external rest endpoint enabled', 1;
GO
RECONFIGURE WITH OVERRIDE;
GO

-- Grant permission (database-scoped)
GRANT EXECUTE ANY EXTERNAL ENDPOINT TO [NORTHAMERICA\jodeardu];
