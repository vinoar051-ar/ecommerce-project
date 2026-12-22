PRINT('========================================================')
PRINT('Loading Silver Table')
PRINT('========================================================')

--olist_customers

TRUNCATE TABLE silver.olist_customers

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

--olist_geolocation

TRUNCATE TABLE silver.olist_geolocation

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

--olist_order_items

TRUNCATE TABLE silver.olist_order_items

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

--olist_orders
TRUNCATE TABLE silver.olist_orders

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

--olist_order_payments
TRUNCATE TABLE silver.olist_order_payments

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

--olist_order_reviews
TRUNCATE TABLE silver.olist_order_reviews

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

--olist_products
TRUNCATE TABLE silver.olist_products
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
)t;

--

TRUNCATE TABLE silver.olist_sellers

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
)t;

--olist_category_name_translation

TRUNCATE TABLE silver.olist_category_name_translation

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











