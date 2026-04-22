USE Datawarehouse_Gravity_Books;
GO

ALTER USER [NT SERVICE\MSOLAP$HAGERKH]
WITH LOGIN = [NT SERVICE\MSOLAP$HAGERKH];


EXEC sp_addrolemember 'db_datareader', 'NT SERVICE\MSOLAP$HAGERKH';


SELECT 
    name AS LoginName,
    type_desc,
    create_date,
    is_disabled
FROM sys.server_principals
WHERE type IN ('S', 'U', 'G')
ORDER BY name;