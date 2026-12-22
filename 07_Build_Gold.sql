CREATE OR ALTER VIEW gold.dim_customers AS


    SELECT 
        c.customer_id ,
        c.customer_unique_id ,
        c.customer_city AS city,
        c.customer_state AS state,
        c.customer_zip_code_prefix AS zip_code,
        COALESCE(g.geolocation_lat,'N/A') AS latitude,
        COALESCE(g.geolocation_lng,'N/A') AS longitude


    FROM silver.olist_customers c
    LEFT JOIN silver.olist_geolocation g
    ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix

GO

CREATE OR ALTER VIEW gold.dim_orders AS

    SELECT
        c.customer_id,
        o.order_id,
        o.order_status,
        o.order_purchase_timestamp,
        o.order_delivered_carrier_date,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
        CASE WHEN missing_approval = 1 THEN 'YES'
             ELSE 'NO'
        END missing_approval,
        CASE WHEN has_shipped = 1 THEN 'YES'
             ELSE 'NO'
        END has_shipped,
        CASE WHEN has_delivered = 1 THEN 'YES'
             ELSE 'NO'
        END has_delivered
        
    FROM silver.olist_customers c
    LEFT JOIN silver.olist_orders o
    ON c.customer_id = o.customer_id

GO

CREATE OR ALTER VIEW gold.dim_products AS

SELECT
    p.product_id,
    COALESCE(p.product_category_name,'Uncategorized') AS category_name,
    COALESCE(cn.product_category_name_english,'Uncategorized') AS in_english,
    COALESCE(p.product_name_lenght,0) AS name_length,
    COALESCE(p.product_description_lenght,0) AS description_length,
    COALESCE(p.product_photos_qty,0) AS photos_qty,
    COALESCE(p.product_weight_g,0) AS weight_in_gram,
    COALESCE(p.product_length_cm,0) AS length_in_cm,
    COALESCE(p.product_height_cm,0) AS height_in_cm,
    COALESCE(p.product_width_cm,0) AS width_in_cm

FROM silver.olist_products p
LEFT JOIN silver.olist_category_name_translation cn
ON p.product_category_name = cn.product_category_name

GO

CREATE OR ALTER VIEW gold.fact_order_items AS

SELECT
    o.customer_id,
    i.order_id,
    i.order_item_id,
    i.product_id,
    p.category_name,
    p.in_english,
    i.shipping_limit_date,
    i.price,
    i.freight_value,
    CASE WHEN i.free_shipping = 1 THEN 'YES'
         ELSE 'NO'
    END free_shipping,
    CASE WHEN o.missing_approval = 1 THEN 'YES'
         ELSE 'NO'
    END missing_approval,
    CASE WHEN o.has_shipped = 1 THEN 'YES'
         ELSE 'NO'
    END has_shipped,
    CASE WHEN o.has_delivered = 1 THEN 'YES'
         ELSE 'NO'
    END has_delivered,
    i.seller_id,
    s.seller_city,
    s.seller_state,
    ROUND(i.price + i.freight_value,2) AS revenue
    

FROM silver.olist_order_items i

LEFT JOIN silver.olist_orders o
ON i.order_id = o.order_id

LEFT JOIN gold.dim_products p
ON i.product_id = p.product_id

LEFT JOIN silver.olist_sellers s
ON i.seller_id = s.seller_id

GO

CREATE OR ALTER VIEW gold.fact_orders AS

SELECT
     o.customer_id,
     o.order_id,
     o.order_purchase_timestamp,
     o.order_approved_at,
     o.order_delivered_carrier_date,
     o.order_delivered_customer_date,
     o.order_estimated_delivery_date,
     DATEDIFF(DAY,o.order_purchase_timestamp,o.order_delivered_customer_date) AS days_to_deliver,
     CASE WHEN o.missing_approval = 1 THEN 'YES'
          ELSE 'NO'
     END missing_approval,
     CASE WHEN o.has_shipped = 1 THEN 'YES'
          ELSE 'NO'
     END has_shipped,
     CASE WHEN o.has_delivered = 1 THEN 'YES'
          ELSE 'NO'
     END has_delivered,
     CASE WHEN o.order_delivered_customer_date IS NULL THEN NULL
          WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'YES'
          ELSE 'NO'
     END late_delivery,
     pay.payment_count,
     pay.total_paid,
     CAST(ROUND(rev.avg_rev_score,2) AS DECIMAL(4,2)) AS avg_rev_score

FROM silver.olist_orders o

LEFT JOIN (
     SELECT
          order_id,
          COUNT(*) AS payment_count,
          SUM(payment_value) AS total_paid
     FROM silver.olist_order_payments
     GROUP BY order_id
)pay ON o.order_id = pay.order_id

LEFT JOIN (
     SELECT
          order_id,
          AVG(CAST(review_score AS DECIMAL(3,2))) AS avg_rev_score
     FROM silver.olist_order_reviews
     GROUP BY order_id
)rev ON o.order_id = rev.order_id

GO











