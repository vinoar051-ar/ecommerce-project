CREATE  OR ALTER PROCEDURE Load_bronze AS

BEGIN

    PRINT('======================================================')
    PRINT('Bulk Inserting csv files ')
    PRINT('======================================================')

    BEGIN TRY
        SET NOCOUNT ON;
        DECLARE @start_time DATETIME , @end_time DATETIME ,@batchstart_time DATETIME , @batchend_time DATETIME

        SET @batchstart_time = GETDATE()

        SET @start_time = GETDATE()

        -- To drop the existing table and insert the new one...
        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_customers]')
        PRINT('======================================================')
        TRUNCATE TABLE bronze.olist_customers;

        PRINT('INSERTING TABLE:[olist_customers]')

        BULK INSERT bronze.olist_customers

        FROM "C:\Users\Lenovo\Desktop\ecommerce-project\archive\olist_customers_dataset.csv"

        WITH(

            FIRSTROW = 2, 
            FIELDTERMINATOR = ',',
            FORMAT = 'csv',
            ROWTERMINATOR = '0x0a',
            TABLOCK
        );
        
        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        SET @start_time = GETDATE()

        -- To drop the existing table and insert the new one...
        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_geolocation]')
        PRINT('======================================================')

        TRUNCATE TABLE bronze.olist_geolocation;

        PRINT('INSERTING TABLE:[olist_geolocation]')

        BULK INSERT bronze.olist_geolocation

        FROM "C:\Users\Lenovo\Desktop\ecommerce-project\archive\olist_geolocation_dataset.csv"

        WITH(

            FIRSTROW = 2, 
            FIELDTERMINATOR = ',',
            FORMAT = 'csv',
            ROWTERMINATOR = '0x0a',
            TABLOCK
        );

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        SET @start_time = GETDATE()
        
        -- To drop the existing table and insert the new one...
        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_order_items]')
        PRINT('======================================================')

        TRUNCATE TABLE bronze.olist_order_items;

        PRINT('INSERTING TABLE:[olist_order_items]')

        BULK INSERT bronze.olist_order_items

        FROM "C:\Users\Lenovo\Desktop\ecommerce-project\archive\olist_order_items_dataset.csv"

        WITH(

            FIRSTROW = 2, 
            FIELDTERMINATOR = ',',
            FORMAT = 'csv',
            ROWTERMINATOR = '0x0a',
            TABLOCK
        );

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')


        SET @start_time = GETDATE()

            -- To drop the existing table and insert the new one...
        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_order_payments]')
        PRINT('======================================================')

        TRUNCATE TABLE bronze.olist_order_payments;

        PRINT('INSERTING TABLE:[olist_order_payments]')

        BULK INSERT bronze.olist_order_payments

        FROM "C:\Users\Lenovo\Desktop\ecommerce-project\archive\olist_order_payments_dataset.csv"

        WITH(

            FIRSTROW = 2, 
            FIELDTERMINATOR = ',',
            FORMAT = 'csv',
            ROWTERMINATOR = '0x0a',
            TABLOCK
        );

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')


        SET @start_time = GETDATE()

        -- To drop the existing table and insert the new one...
        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_order_reviews]')
        PRINT('======================================================')

        TRUNCATE TABLE bronze.olist_order_reviews;

        PRINT('INSERTING TABLE:[olist_order_reviews]')

        BULK INSERT bronze.olist_order_reviews

        FROM "C:\Users\Lenovo\Desktop\ecommerce-project\archive\olist_order_reviews_dataset.csv"

        WITH(

            FIRSTROW = 2, 
            FIELDTERMINATOR = ',',
            FORMAT = 'csv',
            TABLOCK
        );

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')


        SET @start_time = GETDATE()

        -- To drop the existing table and insert the new one...
        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_orders]')
        PRINT('======================================================')

        TRUNCATE TABLE bronze.olist_orders;

        PRINT('INSERTING TABLE :[olist_orders]')

        BULK INSERT bronze.olist_orders

        FROM "C:\Users\Lenovo\Desktop\ecommerce-project\archive\olist_orders_dataset.csv"

        WITH(

            FIRSTROW = 2, 
            FIELDTERMINATOR = ',',
            FORMAT = 'csv',
            ROWTERMINATOR = '0x0a',
            TABLOCK
        );

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        SET @start_time = GETDATE()

        -- To drop the existing table and insert the new one...
        PRINT('======================================================');
        PRINT('TRUNCATING TABLE:[olist_products]');
        PRINT('======================================================');

        TRUNCATE TABLE bronze.olist_products;

        PRINT('INSERTING TABLE:[olist_products]');

        BULK INSERT bronze.olist_products

        FROM "C:\Users\Lenovo\Desktop\ecommerce-project\archive\olist_products_dataset.csv"

        WITH(

            FIRSTROW = 2, 
            FIELDTERMINATOR = ',',
            FORMAT = 'csv',
            ROWTERMINATOR = '0x0a',
            TABLOCK
        );

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')


        SET @start_time = GETDATE()

        -- To drop the existing table and insert the new one...
        PRINT('======================================================');
        PRINT('TRUNCATING TABLE:[olist_sellers]');
        PRINT('======================================================');

        TRUNCATE TABLE bronze.olist_sellers;

        PRINT('INSERTING TABLE:[olist_sellers]');

        BULK INSERT bronze.olist_sellers

        FROM "C:\Users\Lenovo\Desktop\ecommerce-project\archive\olist_sellers_dataset.csv"

        WITH(

            FIRSTROW = 2, 
            FIELDTERMINATOR = ',',
            FORMAT = 'csv',
            ROWTERMINATOR = '0x0a',
            TABLOCK
        );

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')


        SET @start_time = GETDATE()

        -- To drop the existing table and insert the new one...
        PRINT('======================================================');
        PRINT('TRUNCATING TABLE:[olist_category_name_translation]');
        PRINT('======================================================');

        TRUNCATE TABLE bronze.olist_category_name_translation;

        PRINT('INSERTING TABLE:[olist_category_name_translation]')

        BULK INSERT bronze.olist_category_name_translation

        FROM "C:\Users\Lenovo\Desktop\ecommerce-project\archive\product_category_name_translation.csv"

        WITH(

            FIRSTROW = 2, 
            FIELDTERMINATOR = ',',
            FORMAT = 'csv',
            ROWTERMINATOR = '0x0a',
            TABLOCK
        );


        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        SET @batchend_time = GETDATE()
        PRINT('WHOLE TABLE LOAD DURATION '+ CAST(DATEDIFF(SECOND,@batchstart_time,@batchend_time) AS NVARCHAR)+ ' seconds')

    END TRY

    BEGIN CATCH 

        PRINT('Error Message:'+ ERROR_MESSAGE());
        PRINT('Error Number:'+ CAST(ERROR_NUMBER() AS VARCHAR));
        PRINT('Error_line:'+CAST(ERROR_LINE() AS VARCHAR));
        THROW;

    END CATCH

END

EXEC Load_bronze

