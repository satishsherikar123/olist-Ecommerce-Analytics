-- =====================================================
-- OLIST E-COMMERCE ANALYTICS PROJECT
-- FILE 01: DATA IMPORT AND QUALITY CHECKS
-- Database: ecommerce_analytics
-- =====================================================

USE ecommerce_analytics;


-- 1. CHECK TABLES
SHOW TABLES;


-- 2. CHECK ROW COUNTS
SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;


-- 3. CHECK DUPLICATE CUSTOMER IDs
SELECT customer_id, COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- 4. CHECK DUPLICATE ORDER IDs
SELECT order_id, COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;


-- 5. CHECK DUPLICATE PRODUCT IDs
SELECT product_id, COUNT(*) AS duplicate_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;


-- 6. CHECK MISSING CUSTOMER IDs
SELECT COUNT(*) AS missing_customer_ids
FROM customers
WHERE customer_id IS NULL;


-- 7. CHECK MISSING ORDER STATUS
SELECT COUNT(*) AS missing_order_status
FROM orders
WHERE order_status IS NULL;


-- 8. CHECK ORDER STATUS DISTRIBUTION
SELECT order_status, COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- 9. CHECK MISSING PRODUCT CATEGORIES
SELECT COUNT(*) AS missing_categories
FROM products
WHERE product_category_name IS NULL;


-- 10. CHECK ZERO PRODUCT WEIGHTS
SELECT COUNT(*) AS zero_weight_products
FROM products
WHERE product_weight_g = 0;


-- 11. CHECK ZERO PAYMENT VALUES
SELECT COUNT(*) AS zero_payment_records
FROM payments
WHERE payment_value = 0;


-- 12. CHECK PAYMENT TYPE DISTRIBUTION
SELECT
    payment_type,
    COUNT(*) AS total_records,
    ROUND(SUM(payment_value), 2) AS total_payment
FROM payments
GROUP BY payment_type
ORDER BY total_payment DESC;


-- 13. CHECK INVALID DELIVERY DATES
SELECT COUNT(*) AS invalid_delivery_dates
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp;


-- 14. CHECK UNMATCHED CUSTOMER REFERENCES
SELECT COUNT(*) AS unmatched_customers
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 15. CHECK UNMATCHED ORDER REFERENCES IN ORDER ITEMS
SELECT COUNT(*) AS unmatched_orders
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 16. CHECK UNMATCHED PRODUCT REFERENCES
SELECT COUNT(*) AS unmatched_products
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;


-- 17. CHECK UNMATCHED SELLER REFERENCES
SELECT COUNT(*) AS unmatched_sellers
FROM order_items oi
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;


-- 18. CHECK DUPLICATE REVIEW AND ORDER COMBINATIONS
SELECT
    review_id,
    order_id,
    COUNT(*) AS duplicate_count
FROM reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;


-- 19. CHECK REVIEW SCORE DISTRIBUTION
SELECT
    review_score,
    COUNT(*) AS total_reviews
FROM reviews
GROUP BY review_score
ORDER BY review_score;


-- 20. CHECK DATASET DATE RANGE
SELECT
    MIN(order_purchase_timestamp) AS first_order_date,
    MAX(order_purchase_timestamp) AS last_order_date
FROM orders;


-- END OF FILE 01