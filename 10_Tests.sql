--Check for Null values in olist_customers

SELECT 
customer_id

FROM bronze.olist_customers
WHERE customer_id IS NULL OR customer_id =''

--Duplicates

SELECT 
    customer_id,
    COUNT(customer_id)

FROM bronze.olist_customers

GROUP BY customer_id

HAVING COUNT(customer_id) > 1


--For customer_unique_id

-- List of repeated buyers [# not a duplicate]

-- Checking NULL values 

SELECT 
customer_unique_id

FROM bronze.olist_customers
WHERE customer_unique_id IS NULL OR customer_unique_id =''

--Checking Duplicates

SELECT 
    customer_unique_id,
    COUNT(customer_unique_id)

FROM bronze.olist_customers

GROUP BY customer_unique_id

HAVING COUNT(customer_unique_id) > 1

--For customer_zip_code_prefix

SELECT 
    customer_zip_code_prefix

FROM bronze.olist_customers

WHERE customer_zip_code_prefix IS NULL --None

--For customer_city

SELECT 
    customer_city

FROM bronze.olist_customers

WHERE customer_city IS NULL OR customer_city = '' --None

--For customer_state

SELECT 
    customer_state

FROM bronze.olist_customers

WHERE customer_state IS NULL OR customer_state = '' --None

-- Tests for olist_geolocation

SELECT * FROM bronze.olist_geolocation

--Checking NULL and Duplicate values in [geolocation_zip_code_prefix]

SELECT
    geolocation_zip_code_prefix

FROM bronze.olist_geolocation
WHERE geolocation_zip_code_prefix IS NULL OR geolocation_zip_code_prefix = '' 

--Duplicates

SELECT 
    geolocation_zip_code_prefix,
    COUNT(geolocation_zip_code_prefix)

FROM bronze.olist_geolocation  --silver.olist_geolocation has no duplicates

GROUP BY geolocation_zip_code_prefix

HAVING COUNT(geolocation_zip_code_prefix) > 1

-- --Checking NULL values in [geolocation_city]

SELECT 
    geolocation_city

FROM bronze.olist_geolocation
WHERE geolocation_city IS NULL OR geolocation_city = ''

-- --Checking NULL values in [geolocation_state]

SELECT 
    geolocation_state

FROM bronze.olist_geolocation

WHERE geolocation_state IS NULL OR geolocation_state = ''

--Tests for bronze.olist_order_items

--Checking NULL values in order_id  and order_item_id

SELECT 
    order_id,
    order_item_id

FROM bronze.olist_order_items

WHERE order_id IS NULL OR order_id = '' OR order_item_id IS NULL

-- Checking Null values in product_id and seller_id

SELECT 
    product_id,
    seller_id

FROM bronze.olist_order_items

WHERE product_id IS NULL OR seller_id IS NULL OR product_id = '' OR seller_id = ''

-- Checking whether all product_id exists in olist_products (orphan items)
SELECT
    ord.product_id
FROM bronze.olist_order_items ord
FULL JOIN bronze.olist_products prod
       ON ord.product_id = prod.product_id
WHERE prod.product_id IS NULL   -- item with no matching product = ORPHAN (expect 0 rows)

-- Products never ordered (kept: useful different question)
SELECT
    prod.product_id
FROM bronze.olist_products prod
FULL JOIN bronze.olist_order_items ord
       ON prod.product_id = ord.product_id
WHERE ord.product_id IS NULL    -- product with no items = never sold

-- Orphan check: items -> orders (expect 0 rows)
SELECT ord.order_id
FROM bronze.olist_order_items ord
FULL JOIN bronze.olist_orders o ON ord.order_id = o.order_id
WHERE o.order_id IS NULL

-- Orphan check: items -> sellers (expect 0 rows)
SELECT ord.seller_id
FROM bronze.olist_order_items ord
FULL JOIN bronze.olist_sellers s ON ord.seller_id = s.seller_id
WHERE s.seller_id IS NULL

-- Orphan check: orders -> customers (expect 0 rows)
SELECT o.customer_id
FROM bronze.olist_orders o
FULL JOIN bronze.olist_customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

-- Orphan check: payments -> orders (expect 0 rows)
SELECT p.order_id
FROM bronze.olist_order_payments p
FULL JOIN bronze.olist_orders o ON p.order_id = o.order_id
WHERE o.order_id IS NULL

-- Orphan check: reviews -> orders (expect 0 rows)
SELECT r.order_id
FROM bronze.olist_order_reviews r
FULL JOIN bronze.olist_orders o ON r.order_id = o.order_id
WHERE o.order_id IS NULL

-- Categories in products with no translation (expect: the 610 NULL cats + any unmatched)
SELECT DISTINCT p.product_category_name
FROM bronze.olist_products p
LEFT JOIN bronze.olist_category_name_translation t
       ON p.product_category_name = t.product_category_name
WHERE t.product_category_name IS NULL

-- Checking DATES in shipping_limit_date
-- Converting it into DATETIME2

SELECT
 new_date

FROM(
SELECT 

    shipping_limit_date,
    TRY_CONVERT(DATETIME2,STUFF(shipping_limit_date,7,0,'20'),105) AS new_date
    
FROM bronze.olist_order_items
)t



-- Checking for Null and Negative values in price and NUll values in freight_value


SELECT 
    price,
    freight_value,      
    CASE WHEN freight_value = 0 THEN 'YES'
         ELSE 'NO'
    END free_shipping

FROM bronze.olist_order_items

WHERE price <=0 OR freight_value <0

--olist_orders

-- Checking null values in order_id

SELECT 
    order_id

FROM bronze.olist_orders
WHERE order_id IS NULL OR order_id = ''

-- Checking Duplicates
SELECT *
FROM(
    SELECT 
        order_id,
        COUNT(order_id) OVER(PARTITION BY order_id) AS flag

    FROM bronze.olist_orders
)t
WHERE t.flag > 1

-- Checking null values in customer_id

SELECT 
    customer_id

FROM bronze.olist_orders
WHERE customer_id IS NULL OR customer_id = ''

-- Checking Duplicates
SELECT *
FROM(
    SELECT 
        customer_id,
        COUNT(customer_id) OVER(PARTITION BY customer_id) AS flag

    FROM bronze.olist_orders
)t
WHERE t.flag > 1

--Checking Distinct Values for order_status

SELECT DISTINCT
    order_status

FROM bronze.olist_orders

-- Checking order_purchase_timestamp

SELECT
    order_purchase_timestamp

FROM bronze.olist_orders
WHERE order_purchase_timestamp IS NULL

-- Checking order_approved_at

SELECT
    order_approved_at
    
FROM bronze.olist_orders
WHERE order_approved_at IS NULL --Handling it with column missing_approval

-- Checking order_delivered_carrier_date

SELECT
    order_delivered_carrier_date
    
FROM bronze.olist_orders
WHERE order_delivered_carrier_date IS NULL --Handling it with column has_shipped

-- Checking order_delivered_customer_date

SELECT
    order_delivered_customer_date
    
FROM bronze.olist_orders
WHERE order_delivered_customer_date IS NULL  -- Handling it with the column has_delivered

-- Checking order_estimated_delivery_date

SELECT
    order_estimated_delivery_date
    
FROM bronze.olist_orders
WHERE order_estimated_delivery_date IS NULL 

-- olist_order_payments

-- Checking Null and Duplicate values in order_id

SELECT 
order_id

FROM bronze.olist_order_payments
WHERE order_id IS NULL OR order_id ='';

--Duplicates

SELECT 
    order_id,
    COUNT(order_id)

FROM bronze.olist_order_payments

GROUP BY order_id

HAVING COUNT(order_id) > 1 -- Not a primary Key

-- Checking Null and Duplicate values in payment_sequential

SELECT 
payment_sequential

FROM bronze.olist_order_payments
WHERE payment_sequential  IS NULL ;

--Duplicates

SELECT 
    payment_sequential,
    COUNT(payment_sequential)

FROM bronze.olist_order_payments

GROUP BY payment_sequential

HAVING COUNT(payment_sequential) > 1 -- Not a primary Key

-- Checking for composite Key

SELECT 
    order_id,
    payment_sequential,
    COUNT(*)

FROM bronze.olist_order_payments

GROUP BY order_id,payment_sequential

HAVING COUNT(*) > 1 -- Composite Key Exists

--payment_type

SELECT DISTINCT
    payment_type

FROM bronze.olist_order_payments

--payment_installments 
-- Checking for Null and Negative values in payment_installments

SELECT
    payment_installments

FROM bronze.olist_order_payments

WHERE payment_installments  < 0 OR payment_installments IS NULL 

-- Checking for Null and Negative values in payment_value

SELECT
    payment_value

FROM bronze.olist_order_payments

WHERE payment_value < 0 OR payment_value IS NULL 

--olist_order_reviews

--Checking NULL and Duplicate values in review_id

SELECT 
    review_id

FROM bronze.olist_order_reviews
WHERE review_id IS NULL OR review_id ='';

--Duplicates

SELECT 
    review_id,
    COUNT(*)

FROM bronze.olist_order_reviews

GROUP BY review_id

HAVING COUNT(*) > 1  -- Not a primary Key


--Checking NULL and Duplicate values in order_id

SELECT 
    order_id

FROM bronze.olist_order_reviews
WHERE order_id IS NULL OR order_id ='';

--Duplicates

SELECT 
    order_id,
    COUNT(*)

FROM bronze.olist_order_reviews

GROUP BY order_id

HAVING COUNT(*) > 1  -- Not a primary Key

-- Checking for composite Key

SELECT 
    review_id,
    order_id,
    COUNT(*)

FROM bronze.olist_order_reviews

GROUP BY review_id,order_id

HAVING COUNT(*) > 1

--review_score
SELECT 
    review_score

 FROM bronze.olist_order_reviews

 WHERE review_score <= 0

--olist_products

--Check for Null values in olist_products

--product_id

SELECT 
product_id

FROM bronze.olist_products
WHERE product_id IS NULL OR product_id =''

--Duplicates

SELECT 
    product_id,
    COUNT(product_id)

FROM bronze.olist_products

GROUP BY product_id

HAVING COUNT(product_id) > 1

--product_category_name

SELECT DISTINCT
    product_category_name

FROM bronze.olist_products --74 distinct names  including NULL


--Checking Zero and Negative values in product_name_lenght

SELECT
    product_name_lenght

FROM bronze.olist_products

WHERE product_name_lenght <=0


--Checking Zero and Negative values in product_description_lenght

SELECT
    product_description_lenght

FROM bronze.olist_products

WHERE product_description_lenght <=0

--Checking Zero and Negative values in product_photos_qty

SELECT
    product_photos_qty

FROM bronze.olist_products

WHERE product_photos_qty <=0

--Checking Zero and Negative values in product_weight_g

SELECT
    product_weight_g

FROM bronze.olist_products

WHERE product_weight_g <=0 -- Got 4 zero values

--Checking Zero and Negative values in product_length_cm

SELECT
    product_length_cm

FROM bronze.olist_products

WHERE product_length_cm <=0 

--Checking Zero and Negative values in product_height_cm

SELECT
    product_height_cm

FROM bronze.olist_products

WHERE product_height_cm <=0 

--Checking Zero and Negative values in product_width_cm

SELECT
    product_width_cm

FROM bronze.olist_products

WHERE product_width_cm <=0 

--Check for Null values in olist_sellers

--seller_id

SELECT 
seller_id

FROM bronze.olist_sellers
WHERE seller_id IS NULL OR seller_id =''

--Duplicates

SELECT 
    seller_id,
    COUNT(seller_id)

FROM bronze.olist_sellers

GROUP BY seller_id

HAVING COUNT(seller_id) > 1

--CHECKING NULL values in seller_zip_code_prefix

SELECT 
    seller_zip_code_prefix

FROM bronze.olist_sellers
WHERE seller_zip_code_prefix IS NULL 

--CHECKING NULL values in seller_city

SELECT 
    seller_city

FROM bronze.olist_sellers
WHERE seller_city IS NULL OR seller_city = ''

--Checking Distinct

SELECT DISTINCT
    seller_city

FROM bronze.olist_sellers

--CHECKING NULL values in seller_state

SELECT 
    seller_state

FROM bronze.olist_sellers
WHERE seller_state IS NULL OR seller_state = '' 

--Checking Distinct

SELECT DISTINCT
    seller_state

FROM bronze.olist_sellers

--olist_category_name_translation

--Checking Null values in product_category_name

SELECT 
    product_category_name   

FROM bronze.olist_category_name_translation

WHERE product_category_name IS NULL OR product_category_name = ''


--Checking Null values in product_category_name_english

SELECT 
    product_category_name_english  

FROM bronze.olist_category_name_translation

WHERE product_category_name_english IS NULL OR product_category_name_english = ''



-- SILVER RECONCILIATION (rerun after every silver load)
-- PASS = bronze_n = silver_n (geo is the one intentional difference)

SELECT 'customers' AS tbl, (SELECT COUNT(*) FROM bronze.olist_customers) bronze_n, (SELECT COUNT(*) FROM silver.olist_customers) silver_n
UNION ALL SELECT 'geolocation', (SELECT COUNT(*) FROM bronze.olist_geolocation), (SELECT COUNT(*) FROM silver.olist_geolocation)
UNION ALL SELECT 'order_items', (SELECT COUNT(*) FROM bronze.olist_order_items), (SELECT COUNT(*) FROM silver.olist_order_items)
UNION ALL SELECT 'orders', (SELECT COUNT(*) FROM bronze.olist_orders), (SELECT COUNT(*) FROM silver.olist_orders)
UNION ALL SELECT 'payments', (SELECT COUNT(*) FROM bronze.olist_order_payments), (SELECT COUNT(*) FROM silver.olist_order_payments)
UNION ALL SELECT 'reviews', (SELECT COUNT(*) FROM bronze.olist_order_reviews), (SELECT COUNT(*) FROM silver.olist_order_reviews)
UNION ALL SELECT 'products', (SELECT COUNT(*) FROM bronze.olist_products), (SELECT COUNT(*) FROM silver.olist_products)
UNION ALL SELECT 'sellers', (SELECT COUNT(*) FROM bronze.olist_sellers), (SELECT COUNT(*) FROM silver.olist_sellers)
UNION ALL SELECT 'translation', (SELECT COUNT(*) FROM bronze.olist_category_name_translation), (SELECT COUNT(*) FROM silver.olist_category_name_translation);

-- Flag sums must equal profiled source NULL counts (expect: 160 | 97658 | 96476 | 383 | 1)
SELECT
    SUM(missing_approval) AS missing_approval,   -- expect 160
    SUM(has_shipped)      AS has_shipped,        -- expect 97658
    SUM(has_delivered)    AS has_delivered       -- expect 96476
FROM silver.olist_orders;

SELECT SUM(free_shipping) AS free_shipping_yes, COUNT(*) AS items_total   -- expect 383 | 112650
FROM silver.olist_order_items;

-- Silver must contain no empty-string keys (NULLIF chain worked)
SELECT 'customers' tbl, COUNT(*) bad_rows FROM silver.olist_customers WHERE customer_id IS NULL OR customer_id = ''
UNION ALL SELECT 'orders', COUNT(*) FROM silver.olist_orders WHERE order_id IS NULL
UNION ALL SELECT 'items', COUNT(*) FROM silver.olist_order_items WHERE order_id IS NULL
UNION ALL SELECT 'payments', COUNT(*) FROM silver.olist_order_payments WHERE order_id IS NULL OR payment_sequential IS NULL
UNION ALL SELECT 'reviews', COUNT(*) FROM silver.olist_order_reviews WHERE review_id IS NULL OR order_id IS NULL
UNION ALL SELECT 'products', COUNT(*) FROM silver.olist_products WHERE product_id IS NULL
UNION ALL SELECT 'sellers', COUNT(*) FROM silver.olist_sellers WHERE seller_id IS NULL;

-- DATA PREVIEW (details) - quick peek at silver output
SELECT TOP 5 * FROM silver.olist_order_items;
SELECT TOP 5 * FROM silver.olist_orders;

-- DATA PREVIEW (details) - quick peek at gold views
SELECT TOP 5 * FROM gold.fact_order_items;
SELECT TOP 5 * FROM gold.fact_orders;
SELECT TOP 5 * FROM gold.dim_customers;
SELECT TOP 5 * FROM gold.dim_orders;
SELECT TOP 5 * FROM gold.dim_products;






















































































