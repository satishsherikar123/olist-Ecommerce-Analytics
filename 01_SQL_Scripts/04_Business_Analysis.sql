-- =====================================================
-- OLIST E-COMMERCE ANALYTICS PROJECT
-- FILE 04: ADVANCED BUSINESS ANALYSIS
-- Database: ecommerce_analytics
-- MySQL 8.0+
-- =====================================================

USE ecommerce_analytics;


-- 1. MONTH-OVER-MONTH REVENUE GROWTH
-- Uses LAG() window function

WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
),
revenue_comparison AS (
    SELECT
        order_month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY order_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    order_month,
    ROUND(revenue, 2) AS current_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        (revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0) * 100,
        2
    ) AS growth_percentage
FROM revenue_comparison
ORDER BY order_month;


-- 2. RANK PRODUCT CATEGORIES BY REVENUE
-- Uses DENSE_RANK()

WITH category_revenue AS (
    SELECT
        COALESCE(ct.product_category_name_english, 'Unknown')
            AS category,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY category
)
SELECT
    category,
    ROUND(revenue, 2) AS total_revenue,
    DENSE_RANK() OVER (
        ORDER BY revenue DESC
    ) AS revenue_rank
FROM category_revenue
ORDER BY revenue_rank;


-- 3. TOP SELLERS USING WINDOW FUNCTIONS
-- Uses ROW_NUMBER()

WITH seller_revenue AS (
    SELECT
        oi.seller_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
)
SELECT
    seller_id,
    total_orders,
    ROUND(revenue, 2) AS total_revenue,
    ROW_NUMBER() OVER (
        ORDER BY revenue DESC
    ) AS seller_rank
FROM seller_revenue
ORDER BY seller_rank
LIMIT 20;


-- 4. CUSTOMER REPEAT PURCHASE ANALYSIS
-- Uses CTE and conditional aggregation

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_spent
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN total_orders = 1 THEN 1 ELSE 0 END)
        AS one_time_customers,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
        AS repeat_customers,
    ROUND(
        100.0 * SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS repeat_customer_percentage,
    ROUND(AVG(
        CASE WHEN total_orders > 1 THEN total_spent END
    ), 2) AS average_repeat_customer_spend
FROM customer_orders;


-- 5. LATE DELIVERY PERCENTAGE
-- Uses conditional aggregation

SELECT
    COUNT(*) AS total_eligible_delivered_orders,
    SUM(
        CASE
            WHEN order_delivered_customer_date
                 > order_estimated_delivery_date
            THEN 1 ELSE 0
        END
    ) AS late_orders,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN order_delivered_customer_date
                     > order_estimated_delivery_date
                THEN 1 ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;


-- 6. REVIEW SCORE ANALYSIS BY DELIVERY PERFORMANCE

SELECT
    CASE
        WHEN o.order_delivered_customer_date
             <= o.order_estimated_delivery_date
        THEN 'On-Time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(r.review_id) AS review_records,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status;


-- 7. SELLER PERFORMANCE SEGMENTATION
-- Uses NTILE() to divide sellers into four revenue groups

WITH seller_revenue AS (
    SELECT
        oi.seller_id,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
),
seller_segments AS (
    SELECT
        seller_id,
        revenue,
        NTILE(4) OVER (
            ORDER BY revenue DESC
        ) AS performance_group
    FROM seller_revenue
)
SELECT
    CASE performance_group
        WHEN 1 THEN 'Top 25% Sellers'
        WHEN 2 THEN 'Second 25% Sellers'
        WHEN 3 THEN 'Third 25% Sellers'
        WHEN 4 THEN 'Bottom 25% Sellers'
    END AS seller_segment,
    COUNT(*) AS total_sellers,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM seller_segments
GROUP BY performance_group
ORDER BY performance_group;


-- 8. STATE-WISE REVENUE RANKING
-- Uses RANK()

WITH state_revenue AS (
    SELECT
        c.customer_state,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_state
)
SELECT
    customer_state,
    ROUND(revenue, 2) AS total_revenue,
    RANK() OVER (
        ORDER BY revenue DESC
    ) AS state_rank
FROM state_revenue
ORDER BY state_rank;


-- END OF FILE 04