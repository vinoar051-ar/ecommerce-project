CREATE  OR ALTER PROCEDURE Load_silver AS

BEGIN

    PRINT('======================================================')
    PRINT('Loading Silver Tables ')
    PRINT('======================================================')

    BEGIN TRY
        SET NOCOUNT ON;
        DECLARE @start_time DATETIME , @end_time DATETIME ,@batchstart_time DATETIME , @batchend_time DATETIME

        SET @batchstart_time = GETDATE()

        ------------------------------------------------------------------ olist_customers
        SET @start_time = GETDATE()

        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_customers]')
        PRINT('======================================================')
        TRUNCATE TABLE silver.olist_customers;

        PRINT('INSERTING TABLE:[olist_customers]')

        INSERT INTO silver.olist_customers(
            customer_id ,
            customer_unique_id,
            customer_zip_code_prefix,
            customer_city,
            customer_state
        )
        SELECT 
            customer_id,
            customer_unique_id,
            customer_zip_code_prefix,
            customer_city,
            customer_state
        FROM (
            SELECT
                NULLIF(TRIM(customer_id),'') AS customer_id,
                NULLIF(TRIM(customer_unique_id),'') AS customer_unique_id,
                customer_zip_code_prefix,
                NULLIF(TRIM(customer_city),'') AS customer_city,
                NULLIF(TRIM(customer_state),'') AS customer_state
            FROM bronze.olist_customers
        )t

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        ------------------------------------------------------------------ olist_geolocation
        SET @start_time = GETDATE()

        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_geolocation]')
        PRINT('======================================================')
        TRUNCATE TABLE silver.olist_geolocation;

        PRINT('INSERTING TABLE:[olist_geolocation]')

        INSERT INTO silver.olist_geolocation(
            geolocation_zip_code_prefix,
            geolocation_lat,
            geolocation_lng,
            geolocation_city,
            geolocation_state
        )
        SELECT
            geolocation_zip_code_prefix,
            geolocation_lat,
            geolocation_lng,
            NULLIF(TRIM(geolocation_city),'') AS geolocation_city,
            NULLIF(TRIM(geolocation_state),'') AS geolocation_state
        FROM(
            SELECT 
                geolocation_zip_code_prefix,
                AVG(geolocation_lat) AS geolocation_lat,
                AVG(geolocation_lng) AS geolocation_lng,
                MIN(geolocation_city) AS geolocation_city,
                MIN(geolocation_state) AS geolocation_state
            FROM bronze.olist_geolocation
            GROUP BY geolocation_zip_code_prefix
        )t

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        ------------------------------------------------------------------ olist_order_items
        SET @start_time = GETDATE()

        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_order_items]')
        PRINT('======================================================')
        TRUNCATE TABLE silver.olist_order_items;

        PRINT('INSERTING TABLE:[olist_order_items]')

        INSERT INTO silver.olist_order_items(
            order_id,
            order_item_id,
            product_id,
            seller_id,
            shipping_limit_date,
            price,
            freight_value,
            free_shipping
        )
        SELECT 
            order_id,
            order_item_id,
            product_id,
            seller_id,
            shipping_limit_date,
            price,
            freight_value,
            free_shipping
        FROM (
            SELECT    
                NULLIF(TRIM(order_id),'') AS order_id,
                order_item_id,
                NULLIF(TRIM(product_id),'') AS product_id,
                NULLIF(TRIM(seller_id),'') AS seller_id,
                TRY_CONVERT(DATETIME2,STUFF(shipping_limit_date,7,0,'20'),105) AS shipping_limit_date,
                price,
                freight_value,
                CASE WHEN freight_value = 0 THEN 1
                     ELSE 0
                END AS free_shipping
            FROM bronze.olist_order_items
        )t

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        ------------------------------------------------------------------ olist_orders
        SET @start_time = GETDATE()

        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_orders]')
        PRINT('======================================================')
        TRUNCATE TABLE silver.olist_orders;

        PRINT('INSERTING TABLE:[olist_orders]')

        INSERT INTO silver.olist_orders(
            order_id,
            customer_id,
            order_status,
            order_purchase_timestamp,
            order_approved_at,
            missing_approval,
            order_delivered_carrier_date,
            has_shipped,
            order_delivered_customer_date,
            has_delivered,
            order_estimated_delivery_date
        )
        SELECT
            order_id,
            customer_id,
            order_status,
            order_purchase_timestamp,
            order_approved_at,
            missing_approval,
            order_delivered_carrier_date,
            has_shipped,
            order_delivered_customer_date,
            has_delivered,
            order_estimated_delivery_date
        FROM(
            SELECT  
                NULLIF(TRIM(order_id),'') AS order_id,
                NULLIF(TRIM(customer_id),'') AS customer_id,
                NULLIF(TRIM(order_status),'') AS order_status,
                order_purchase_timestamp,
                order_approved_at,
                CASE WHEN order_approved_at IS NULL THEN 1
                     ELSE 0
                END missing_approval,
                order_delivered_carrier_date,
                CASE WHEN order_delivered_carrier_date IS NULL THEN 0
                     ELSE 1
                END has_shipped,
                order_delivered_customer_date,
                CASE WHEN order_delivered_customer_date IS NULL THEN 0
                     ELSE 1
                END has_delivered,
                order_estimated_delivery_date
            FROM bronze.olist_orders
        )t

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        ------------------------------------------------------------------ olist_order_payments
        SET @start_time = GETDATE()

        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_order_payments]')
        PRINT('======================================================')
        TRUNCATE TABLE silver.olist_order_payments;

        PRINT('INSERTING TABLE:[olist_order_payments]')

        INSERT INTO silver.olist_order_payments(
            order_id,
            payment_sequential,
            payment_type,
            payment_installments,
            payment_value
        )
        SELECT 
            order_id,
            payment_sequential,
            payment_type,
            payment_installments,
            payment_value
        FROM (
            SELECT  
                NULLIF(TRIM(order_id),'') AS order_id,
                payment_sequential,
                NULLIF(TRIM(payment_type),'') AS payment_type,
                payment_installments,
                payment_value
            FROM bronze.olist_order_payments
        )t

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        ------------------------------------------------------------------ olist_order_reviews
        SET @start_time = GETDATE()

        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_order_reviews]')
        PRINT('======================================================')
        TRUNCATE TABLE silver.olist_order_reviews;

        PRINT('INSERTING TABLE:[olist_order_reviews]')

        INSERT INTO silver.olist_order_reviews(
            review_id,
            order_id,
            review_score,
            review_comment_title,
            review_comment_message,
            review_creation_date,
            review_answer_timestamp
        )
        SELECT 
            review_id,
            order_id,
            review_score,
            review_comment_title,
            review_comment_message,
            review_creation_date,
            review_answer_timestamp
        FROM (
            SELECT  
                NULLIF(TRIM(review_id),'') AS review_id,
                NULLIF(TRIM(order_id),'') AS order_id,
                review_score,
                NULLIF(TRIM(review_comment_title),'') AS review_comment_title,
                NULLIF(TRIM(review_comment_message),'') AS review_comment_message,
                review_creation_date,
                review_answer_timestamp
            FROM bronze.olist_order_reviews
        )t

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        ------------------------------------------------------------------ olist_products
        SET @start_time = GETDATE()

        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_products]')
        PRINT('======================================================')
        TRUNCATE TABLE silver.olist_products;

        PRINT('INSERTING TABLE:[olist_products]')

        INSERT INTO silver.olist_products(
            product_id,
            product_category_name,
            product_name_lenght,
            product_description_lenght,
            product_photos_qty,
            product_weight_g,
            product_length_cm,
            product_height_cm,
            product_width_cm  
        )
        SELECT
            product_id,
            product_category_name,
            product_name_lenght,
            product_description_lenght,
            product_photos_qty,
            product_weight_g,
            product_length_cm,
            product_height_cm,
            product_width_cm
        FROM(
            SELECT  
                NULLIF(TRIM(product_id),'') AS product_id,
                NULLIF(TRIM(product_category_name),'') AS product_category_name,
                product_name_lenght,
                product_description_lenght,
                product_photos_qty,
                product_weight_g,
                product_length_cm,
                product_height_cm,
                product_width_cm
            FROM bronze.olist_products
        )t

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        ------------------------------------------------------------------ olist_sellers
        SET @start_time = GETDATE()

        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_sellers]')
        PRINT('======================================================')
        TRUNCATE TABLE silver.olist_sellers;

        PRINT('INSERTING TABLE:[olist_sellers]')

        INSERT INTO silver.olist_sellers(
            seller_id,
            seller_zip_code_prefix,
            seller_city,
            seller_state
        )
        SELECT  
            seller_id,
            seller_zip_code_prefix,
            seller_city,
            seller_state
        FROM(
            SELECT  
                NULLIF(TRIM(seller_id),'') AS seller_id,
                seller_zip_code_prefix,
                NULLIF(TRIM(seller_city),'') AS seller_city,
                NULLIF(TRIM(seller_state),'') AS seller_state
            FROM bronze.olist_sellers
        )t

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        ------------------------------------------------------------------ olist_category_name_translation
        SET @start_time = GETDATE()

        PRINT('======================================================')
        PRINT('TRUNCATING TABLE:[olist_category_name_translation]')
        PRINT('======================================================')
        TRUNCATE TABLE silver.olist_category_name_translation;

        PRINT('INSERTING TABLE:[olist_category_name_translation]')

        INSERT INTO silver.olist_category_name_translation(
            product_category_name,
            product_category_name_english
        )
        SELECT  
            product_category_name,
            product_category_name_english
        FROM(
            SELECT  
                NULLIF(TRIM(product_category_name),'') AS product_category_name,
                NULLIF(TRIM(product_category_name_english),'') AS product_category_name_english
            FROM bronze.olist_category_name_translation
        )t

        SET @end_time = GETDATE()

        PRINT('LOAD DURATION '+ CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' seconds')

        ------------------------------------------------------------------ done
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






