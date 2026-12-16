-- 1. How big is the data?
SELECT
    COUNT(*)                     AS total_rows,
    COUNT(DISTINCT invoice)      AS invoices,
    COUNT(DISTINCT customer_id)  AS customers,
    COUNT(DISTINCT stock_code)   AS products,
    COUNT(DISTINCT country)      AS countries,
    MIN(invoice_date)            AS first_date,
    MAX(invoice_date)            AS last_date
FROM raw_transactions;

-- 2. Missing values
SELECT
    SUM(customer_id IS NULL)                                AS missing_customer,
    ROUND(100.0 * SUM(customer_id IS NULL) / COUNT(*), 1)   AS pct_missing_customer,
    SUM(description IS NULL)                                AS missing_description
FROM raw_transactions;

-- 3. Cancellations and bad values
SELECT
    SUM(invoice LIKE 'C%')   AS cancelled_rows,
    SUM(invoice LIKE 'A%')   AS adjustment_rows,
    SUM(quantity <= 0)       AS zero_or_negative_qty,
    SUM(price <= 0)          AS zero_or_negative_price
FROM raw_transactions;

-- 4. Top 10 countries by revenue
SELECT
    country,
    COUNT(DISTINCT customer_id)                        AS customers,
    ROUND(SUM(quantity * price), 0)                    AS revenue,
    ROUND(100.0 * SUM(quantity * price) /
          (SELECT SUM(quantity * price) FROM raw_transactions), 1) AS pct_revenue
FROM raw_transactions
GROUP BY country
ORDER BY revenue DESC
LIMIT 10;
