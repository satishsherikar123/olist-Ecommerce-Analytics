-- =====================================================
-- OLIST E-COMMERCE ANALYTICS PROJECT
-- FILE 02: DATA CLEANING
-- Database: ecommerce_analytics
-- =====================================================

USE ecommerce_analytics;


-- 1. CHECK MISSING PRODUCT CATEGORIES
SELECT COUNT(*) AS missing_categories
FROM products
WHERE product_category_name IS NULL;


-- 2. REPLACE MISSING PRODUCT CATEGORIES WITH UNKNOWN
UPDATE products
SET product_category_name = 'Unknown'
WHERE product_category_name IS NULL;


-- 3. VERIFY PRODUCT CATEGORY CLEANING
SELECT COUNT(*) AS remaining_missing_categories
FROM products
WHERE product_category_name IS NULL;


-- 4. CHECK PRODUCTS WITH ZERO WEIGHT
SELECT COUNT(*) AS zero_weight_products
FROM products
WHERE product_weight_g = 0;


-- 5. CONVERT INVALID ZERO PRODUCT WEIGHTS TO NULL
UPDATE products
SET product_weight_g = NULL
WHERE product_weight_g = 0;


-- 6. VERIFY PRODUCT WEIGHT CLEANING
SELECT COUNT(*) AS remaining_zero_weights
FROM products
WHERE product_weight_g = 0;


-- 7. CHECK ZERO PAYMENT RECORDS
-- These records were retained and documented.
SELECT COUNT(*) AS zero_payment_records
FROM payments
WHERE payment_value = 0;


-- 8. CHECK INVALID DELIVERY TIMESTAMP SEQUENCES
-- These records were documented, not deleted.
SELECT
    order_id,
    order_purchase_timestamp,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp;


-- 9. FINAL PRODUCT DATA VALIDATION
SELECT
    COUNT(*) AS total_products,
    COUNT(product_category_name) AS available_categories,
    COUNT(product_weight_g) AS available_weights
FROM products;


-- 10. FINAL PAYMENT DATA VALIDATION
SELECT
    COUNT(*) AS total_payment_records,
    SUM(CASE WHEN payment_value = 0 THEN 1 ELSE 0 END)
        AS zero_payment_records
FROM payments;


-- END OF FILE 02