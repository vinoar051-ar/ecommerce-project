-- Checking the existence of the Database
IF EXISTS(
    SELECT 1 FROM sys.databases
    WHERE name = 'E-commerce'
)

BEGIN
    ALTER DATABASE [E-commerce] SET MULTI_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [E-commerce];

END;
GO
-- Creating the Database
CREATE DATABASE [E-commerce];

USE [E-commerce];

-- Creating Schemas 

CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO

