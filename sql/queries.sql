-- 1. Master Order-Level Analytical View 
CREATE OR REPLACE VIEW v_order_performance AS
WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS item_count,
        ROUND(SUM(price), 2) AS order_revenue,
        ROUND(SUM(freight_value), 2) AS freight_total
    FROM order_items
    GROUP BY order_id
),
review_dedup AS (
    SELECT
        order_id,
        ROUND(AVG(review_score), 2) AS review_score
    FROM order_reviews
    GROUP BY order_id
)
SELECT
    o.order_id,
    c.customer_unique_id,
    c.customer_state,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    ROUND(TIMESTAMPDIFF(HOUR, o.order_estimated_delivery_date, o.order_delivered_customer_date) / 24.0, 1) AS delay_days,
    CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late'
        ELSE 'On Time'
    END AS delivery_status,
    i.item_count,
    i.order_revenue,
    i.freight_total,
    r.review_score
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN item_totals i ON o.order_id = i.order_id
LEFT JOIN review_dedup r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;

-- 2. Impact of Delivery Delays on Customer Review Scores
SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders,
    ROUND(AVG(review_score), 2) AS avg_review_score,
    ROUND(100.0 * SUM(CASE WHEN review_score = 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS one_star_pct
FROM v_order_performance
WHERE review_score IS NOT NULL
GROUP BY delivery_status;

-- 3. Regional Logistics Performance by Customer State
SELECT
    customer_state,
    COUNT(*) AS total_orders,
    ROUND(AVG(delay_days), 1) AS avg_days_vs_estimate,
    ROUND(100.0 * SUM(CASE WHEN delivery_status = 'Late' THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_rate_pct,
    ROUND(AVG(freight_total / NULLIF(order_revenue, 0)) * 100, 1) AS freight_to_price_pct,
    ROUND(AVG(review_score), 2) AS avg_review_score
FROM v_order_performance
GROUP BY customer_state
ORDER BY total_orders DESC;

-- 4. Top Product Categories by Revenue & Satisfaction (Window Function)
SELECT
    COALESCE(ct.product_category_name_english, p.product_category_name, 'Unknown') AS category,
    COUNT(DISTINCT oi.order_id) AS orders,
    ROUND(SUM(oi.price), 0) AS total_revenue,
    RANK() OVER (ORDER BY SUM(oi.price) DESC) AS revenue_rank,
    ROUND(AVG(v.review_score), 2) AS avg_review_score,
    ROUND(100.0 * SUM(CASE WHEN v.delivery_status = 'Late' THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_rate_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation ct ON p.product_category_name = ct.product_category_name
JOIN v_order_performance v ON oi.order_id = v.order_id
GROUP BY 1
ORDER BY total_revenue DESC
LIMIT 15;
