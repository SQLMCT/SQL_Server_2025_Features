USE AdventureWorks2025;
GO

-- Clear the procedure cache to ensure that the next queries
-- will be compiled and not reused from cache
DBCC FREEPROCCACHE;

-- Execute the same query multiple times to see how the 
-- execution plan is reused or not
DECLARE @sql NVARCHAR(MAX);

SET @sql = N'
SELECT SalesOrderID, CustomerID, TotalDue
FROM Sales.SalesOrderHeader
WHERE CustomerID = 11000';
EXEC(@sql);

SET @sql = N'
SELECT SalesOrderID, CustomerID, TotalDue
FROM Sales.SalesOrderHeader
WHERE CustomerID = 29825';
EXEC(@sql);

SET @sql = N'
SELECT SalesOrderID, CustomerID, TotalDue
FROM Sales.SalesOrderHeader
WHERE CustomerID = 11000';
EXEC(@sql);

--See how many plans are in cache and their use counts
SELECT cp.usecounts, st.text
FROM sys.dm_exec_cached_plans cp
CROSS APPLY sys.dm_exec_sql_text(cp.plan_handle) st
WHERE st.text LIKE '%SalesOrderHeader%'
ORDER BY cp.usecounts DESC;

--Now let’s parameterize the query.
DECLARE @sql NVARCHAR(MAX);
DECLARE @CustomerID INT;

SET @sql = N'
SELECT SalesOrderID, CustomerID, TotalDue
FROM Sales.SalesOrderHeader
WHERE CustomerID = @CustomerID';

SET @CustomerID = 11000;
EXEC sp_executesql @sql, N'@CustomerID INT', @CustomerID;

SET @CustomerID = 29825;
EXEC sp_executesql @sql, N'@CustomerID INT', @CustomerID;

SET @CustomerID = 11000;
EXEC sp_executesql @sql, N'@CustomerID INT', @CustomerID;

--See how many plans are in cache and their use counts
SELECT cp.usecounts, st.text
FROM sys.dm_exec_cached_plans cp
CROSS APPLY sys.dm_exec_sql_text(cp.plan_handle) st
WHERE st.text LIKE '%SalesOrderHeader%'
ORDER BY cp.usecounts DESC;

-- The tradeoff is Parameter Sniffing
DBCC FREEPROCCACHE;
GO

DECLARE @sql NVARCHAR(MAX) = N'
SELECT SalesOrderID, CustomerID, TotalDue
FROM Sales.SalesOrderHeader
WHERE CustomerID = @CustomerID';

-- First execution (likely fewer rows)
EXEC sp_executesql 
    @sql, 
    N'@CustomerID INT', 
    @CustomerID = 29825;

-- Second execution (likely more rows)
EXEC sp_executesql 
    @sql, 
    N'@CustomerID INT', 
    @CustomerID = 11000;

-- The Hidden Problem is Compilation Storms
-- To simulate stress, you would normally run this concurrently (multiple sessions):
-- This will crash SSMS if run as is, so be cautious. You can adjust the number of iterations or run it in a separate session.

DECLARE @i INT = 0;
WHILE @i < 1000
BEGIN
    EXEC sp_executesql 
        N'
        SELECT SalesOrderID, CustomerID, TotalDue
        FROM Sales.SalesOrderHeader
        WHERE CustomerID = @CustomerID',
        N'@CustomerID INT',
        @CustomerID = 11000;

    SET @i += 1;
END

-- In SQL Server 2025, you can enable optimized execution for sp_executesql 
-- to mitigate the compilation storm issue. 
-- This will allow SQL Server to reuse execution plans more effectively, even for parameterized queries.

ALTER DATABASE SCOPED CONFIGURATION 
SET OPTIMIZED_SP_EXECUTESQL = ON;
GO