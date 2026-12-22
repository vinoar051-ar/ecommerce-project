-- ============================================================
-- DQ NOTES (Data Quality notes)
-- Rule: every quirk found = one row. Decided = documented.
-- Layer rule: silver keeps truth; gold applies NULLIF/COALESCE
-- ============================================================
IF OBJECT_ID('gold.dq_notes','U') IS NOT NULL
DROP TABLE gold.dq_notes;
GO

CREATE TABLE gold.dq_notes (
    dq_id           INT IDENTITY(1,1) PRIMARY KEY,
    source_table    NVARCHAR(60)  NOT NULL,   -- bronze/silver table
    source_column   NVARCHAR(60)  NULL,       -- NULL = table-level note
    issue           NVARCHAR(200) NOT NULL,   -- what is wrong/weird
    row_count       INT           NULL,       -- how many rows affected
    severity        NVARCHAR(10)  NOT NULL,   -- info | warn
    decision        NVARCHAR(200) NOT NULL,   -- what we chose and why
    gold_action     NVARCHAR(200) NULL        -- how gold handles it
);
TRUNCATE TABLE gold.dq_notes

INSERT INTO gold.dq_notes (source_table, source_column, issue, row_count, severity, decision, gold_action) VALUES

-- ---------- orders ----------
('olist_orders', 'order_delivered_customer_date',
 'NULL delivered date (not yet delivered / canceled)', 2965, 'info',
 'Kept - structural NULL (event has not happened)',
 'NULL = not delivered; has_delivered flag = 0'),

('olist_orders', 'order_approved_at',
 'NULL approved_at: 141 canceled, 5 created, 14 delivered', 160, 'warn',
 'Kept - the 14 delivered-without-approval are source anomalies',
 'missing_approval flag = 1; anomaly noted for audit'),

('olist_orders', 'order_delivered_carrier_date',
 'NULL carrier date', 1783, 'info',
 'Kept - 0 among status=shipped (consistent); 14 delivered anomalies as above',
 'has_shipped flag = 0'),

('olist_orders', NULL,
 'Orders with zero item rows', 775, 'info',
 'Kept - real orders, no purchases recorded',
 'LEFT JOIN items; show as orders-without-items in gold'),

-- ---------- order_items ----------
('olist_order_items', 'freight_value',
 'freight_value = 0', 383, 'info',
 'Kept - legitimate free-shipping promotions',
 'free_shipping flag = 1; keep 0 in silver'),

('olist_order_items', 'shipping_limit_date',
 'dd-mm-yy strings required STUFF+TRY_CONVERT(105)', 112650, 'info',
 'Converted at silver load (dates now datetime2)',
 'pass-through'),

-- ---------- payments ----------
('olist_order_payments', 'payment_installments',
 'installments = 0 on credit_card rows', 2, 'info',
 'Kept - source quirk (0.002%), not fixed (no basis to guess intent)',
 'include as-is; do not treat as missing'),

('olist_order_payments', 'payment_type',
 'payment_type = not_defined', 3, 'info',
 'Kept - source category as-is',
 'show literally or bucket as Unknown in gold'),

-- ---------- reviews ----------
('olist_order_reviews', 'review_id',
 'Same review_id linked to 2-3 different order_ids', 1603, 'warn',
 'Kept all - each (order_id, review_id) pair is unique (0 dup pairs), not deletable',
 'PK = (order_id, review_id); COUNT rows vs COUNT DISTINCT review_id chosen per metric'),

('olist_order_reviews', 'order_id',
 'Orders carrying more than one distinct review', 547, 'info',
 'Kept - source characteristic',
 'per-order review metrics must handle multiples'),

('olist_order_reviews', 'review_comment_message',
 'NULL message (star-only reviews; 63% of them are 5-star)', 58247, 'info',
 'Kept NULL - optional field, majority-missing is healthy',
 'COALESCE(message, ''No comment'') for display only'),

('olist_order_reviews', 'review_comment_title',
 'NULL title', 87656, 'info',
 'Kept NULL - optional field (88%)',
 'COALESCE for display only'),

('olist_order_reviews', 'review_comment_message',
 'Blank (space-only) strings in source', 9, 'info',
 'TRIM + NULLIF at silver load -> real NULL',
 'none needed after load'),

-- ---------- products ----------
('olist_products', 'product_category_name',
 'NULL category (seller did not assign)', 610, 'info',
 'Kept NULL - optional field, product still valid',
 'LEFT JOIN translation (never INNER); gold COALESCE(category, ''Uncategorized'')'),

('olist_products', 'product_weight_g',
 'weight = 0 with valid dims 30x30x25 cm - physically impossible', 4, 'warn',
 'Kept 0 - recording gap (unit/rounding theories disproven: 22L box, dataset in grams min 2g)',
 'AVG(NULLIF(weight,0)); optional density estimate in separate flagged column'),

('olist_products', 'product_weight_g',
 'NULL weight', 2, 'info',
 'Kept NULL',
 'same AVG(NULLIF(...)) treatment'),

-- ---------- geolocation ----------
('olist_geolocation', NULL,
 'Multiple rows per zip (city/state variants)', 1000163, 'info',
 'Aggregated in silver: GROUP BY zip, AVG(lat/lng), MIN(city/state) -> 19015 rows',
 'none - silver already consolidated'),

-- ---------- customers ----------
('olist_customers', 'customer_unique_id',
 'customer_unique_id appears on multiple rows (same person, multiple orders)', 2997, 'info',
 'Kept - customer_id is the PK (per-order), unique_id is the person key (96096 persons)',
 'person-level metrics use customer_unique_id, order-level use customer_id');
