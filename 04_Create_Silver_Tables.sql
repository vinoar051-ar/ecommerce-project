IF OBJECT_ID('silver.olist_customers','U') IS NOT NULL
DROP TABLE silver.olist_customers;
GO

CREATE TABLE silver.olist_customers(
   customer_id NVARCHAR(50),
   customer_unique_id NVARCHAR(50),
   customer_zip_code_prefix INT,
   customer_city NVARCHAR(50),
   customer_state NVARCHAR(50),
   db_create_date DATETIME2 DEFAULT GETDATE()
   CONSTRAINT PK_silver_cust PRIMARY KEY(customer_id)

);

IF OBJECT_ID('silver.olist_geolocation','U') IS NOT NULL
DROP TABLE silver.olist_geolocation;
GO

CREATE TABLE silver.olist_geolocation(
   geolocation_zip_code_prefix INT,
   geolocation_lat FLOAT,
   geolocation_lng FLOAT,
   geolocation_city NVARCHAR(50),
   geolocation_state NVARCHAR(50),
   db_create_date DATETIME2 DEFAULT GETDATE()
   CONSTRAINT PK_silver_geo PRIMARY KEY(geolocation_zip_code_prefix)

);

IF OBJECT_ID('silver.olist_order_items','U') IS NOT NULL
DROP TABLE silver.olist_order_items;
GO

CREATE TABLE silver.olist_order_items(
   order_id NVARCHAR(50),
   order_item_id INT,
   product_id NVARCHAR(50),
   seller_id NVARCHAR(50),
   shipping_limit_date DATETIME2,
   price FLOAT,
   freight_value FLOAT,
   free_shipping INT,
   db_create_date DATETIME2 DEFAULT GETDATE()
   CONSTRAINT PK_silver_order_items PRIMARY KEY(order_id,order_item_id)

);

IF OBJECT_ID('silver.olist_order_payments','U') IS NOT NULL
DROP TABLE silver.olist_order_payments;
GO

CREATE TABLE silver.olist_order_payments(
   order_id NVARCHAR(50),
   payment_sequential INT,
   payment_type NVARCHAR(50),
   payment_installments INT,
   payment_value FLOAT,
   db_create_date DATETIME2 DEFAULT GETDATE()
   CONSTRAINT PK_silver_pay PRIMARY KEY(order_id,payment_sequential)
);

IF OBJECT_ID('silver.olist_order_reviews','U') IS NOT NULL
DROP TABLE silver.olist_order_reviews;
GO

CREATE TABLE silver.olist_order_reviews(
   review_id NVARCHAR(50),
   order_id NVARCHAR(50),
   review_score INT,
   review_comment_title NVARCHAR(50),
   review_comment_message NVARCHAR(MAX),
   review_creation_date DATETIME2,
   review_answer_timestamp DATETIME2,
   db_create_date DATETIME2 DEFAULT GETDATE()
   CONSTRAINT PK_silver_rev PRIMARY KEY(review_id,order_id)
);

IF OBJECT_ID('silver.olist_orders','U') IS NOT NULL
DROP TABLE silver.olist_orders;
GO

CREATE TABLE silver.olist_orders(
   order_id NVARCHAR(50),
   customer_id NVARCHAR(50),
   order_status NVARCHAR(50),
   order_purchase_timestamp DATETIME2,
   order_approved_at DATETIME2,
   missing_approval INT,
   order_delivered_carrier_date DATETIME2,
   has_shipped INT,
   order_delivered_customer_date DATETIME2,
   has_delivered INT,
   order_estimated_delivery_date DATETIME2,
   db_create_date DATETIME2 DEFAULT GETDATE(),
   CONSTRAINT PK_silver_orders PRIMARY KEY(order_id)

);


IF OBJECT_ID('silver.olist_products','U') IS NOT NULL
DROP TABLE silver.olist_products;
GO

CREATE TABLE silver.olist_products(
   product_id NVARCHAR(50),
   product_category_name NVARCHAR(50),
   product_name_lenght INT,
   product_description_lenght INT,
   product_photos_qty INT,
   product_weight_g INT,
   product_length_cm INT,
   product_height_cm INT,
   product_width_cm INT,
   db_create_date DATETIME2 DEFAULT GETDATE() 
   CONSTRAINT PK_silver_prod PRIMARY KEY(product_id)
);

IF OBJECT_ID('silver.olist_sellers','U') IS NOT NULL
DROP TABLE silver.olist_sellers;
GO

CREATE TABLE silver.olist_sellers(
   seller_id NVARCHAR(50),
   seller_zip_code_prefix INT,
   seller_city NVARCHAR(50),
   seller_state NVARCHAR(50),
   db_create_date DATETIME2 DEFAULT GETDATE()
   CONSTRAINT PK_silver_sell PRIMARY KEY(seller_id)
);

IF OBJECT_ID('silver.olist_category_name_translation','U') IS NOT NULL
DROP TABLE silver.olist_category_name_translation;
GO

CREATE TABLE silver.olist_category_name_translation(
   product_category_name NVARCHAR(50),
   product_category_name_english NVARCHAR(50),
   db_create_date DATETIME2 DEFAULT GETDATE()
   CONSTRAINT PK_silver_name PRIMARY KEY(product_category_name)
);
