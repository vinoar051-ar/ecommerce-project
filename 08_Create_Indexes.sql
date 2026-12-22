

CREATE INDEX IX_items_products
ON silver.olist_order_items(product_id);

GO

CREATE INDEX IX_items_seller
ON silver.olist_order_items(seller_id);

GO

CREATE INDEX IX_orders_customers
ON silver.olist_orders(customer_id);

