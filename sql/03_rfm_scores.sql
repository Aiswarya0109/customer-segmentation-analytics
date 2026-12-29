DROP TABLE IF EXISTS customer_rfm;

CREATE TABLE customer_rfm AS
WITH snapshot AS (
    SELECT DATE(MAX(invoice_date), '+1 day') AS ref_date
    FROM clean_transactions
),
rfm AS (
    SELECT
        customer_id,
        MAX(country)                                     AS country,
        CAST(julianday((SELECT ref_date FROM snapshot))
             - julianday(MAX(invoice_date)) AS INTEGER)  AS recency_days,
        COUNT(DISTINCT invoice)                          AS frequency,
        ROUND(SUM(revenue), 2)                           AS monetary
    FROM clean_transactions
    GROUP BY customer_id
)
SELECT
    *,
    NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,   -- recent = 5
    CASE                                                     -- business rules: ties get same score
        WHEN frequency = 1 THEN 1
        WHEN frequency = 2 THEN 2
        WHEN frequency <= 4 THEN 3
        WHEN frequency <= 9 THEN 4
        ELSE 5
    END                                        AS f_score,
    NTILE(5) OVER (ORDER BY monetary ASC)      AS m_score    -- big spender = 5
FROM rfm;

-- Check: frequency range inside each f_score
SELECT f_score,
       COUNT(*)        AS customers,
       MIN(frequency)  AS min_orders,
       MAX(frequency)  AS max_orders
FROM customer_rfm
GROUP BY f_score
ORDER BY f_score;

-- Name the segments (order of rules matters: first match wins)
ALTER TABLE customer_rfm ADD COLUMN segment TEXT;
UPDATE customer_rfm SET segment = CASE
    WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
    WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
    WHEN r_score >= 4 AND f_score = 1  THEN 'New Customers'
    WHEN r_score >= 3                  THEN 'Potential Loyalists'
    WHEN f_score >= 3                  THEN 'At Risk'
    WHEN r_score = 2                   THEN 'Hibernating'
    ELSE 'Lost'
END;

-- Segment summary
SELECT segment,
       COUNT(*)                                                   AS customers,
       ROUND(AVG(recency_days), 0)                                AS avg_days,
       ROUND(AVG(frequency), 1)                                   AS avg_orders,
       ROUND(AVG(monetary), 0)                                    AS avg_spend,
       ROUND(100.0 * SUM(monetary) / (SELECT SUM(monetary) FROM customer_rfm), 1) AS pct_revenue
FROM customer_rfm
GROUP BY segment
ORDER BY pct_revenue DESC;
