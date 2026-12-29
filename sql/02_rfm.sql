-- Raw RFM values per customer
WITH snapshot AS (
    SELECT DATE(MAX(invoice_date), '+1 day') AS ref_date
    FROM clean_transactions
),
customer_rfm AS (
    SELECT
        customer_id,
        CAST(julianday((SELECT ref_date FROM snapshot))
             - julianday(MAX(invoice_date)) AS INTEGER)  AS recency_days,
        COUNT(DISTINCT invoice)                          AS frequency,
        ROUND(SUM(revenue), 2)                           AS monetary
    FROM clean_transactions
    GROUP BY customer_id
)
SELECT
    COUNT(*)                  AS customers,
    MIN(recency_days)         AS min_recency,
    MAX(recency_days)         AS max_recency,
    ROUND(AVG(frequency), 1)  AS avg_orders,
    ROUND(AVG(monetary), 0)   AS avg_spend
FROM customer_rfm;
