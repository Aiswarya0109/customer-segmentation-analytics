# Data Exploration Findings (Task 1)

## Dataset overview
- 1,067,371 rows · 53,628 invoices · 5,942 known customers · 5,305 products · 43 countries
- Period: 1 Dec 2009 – 9 Dec 2011 (~2 years)

## Data quality issues
| Issue | Rows | Plan |
|---|---|---|
| Missing customer ID | 243,007 (22.8%) | Remove – can't segment unknown customers |
| Missing description | 4,382 | Check in Python; minor |
| Cancelled invoices (start with "C") | 19,494 | Remove from purchase behaviour |
| Adjustment invoices (start with "A") | 6 | Remove – accounting entries |
| Zero or negative quantity | 22,950 | Remove – 3,456 are not cancellations (likely stock write-offs) |
| Zero or negative price | 6,207 | Remove – free items or adjustments |

## Business observations
- UK = 84.9% of revenue → heavy dependence on one market
- Ireland (EIRE) = 2nd by revenue with only 5 customers → likely wholesale buyers
- Figures above are before cleaning

## Python EDA findings (Task 2)
- Cancelled bulk orders (80,995 and 74,215 units) were reversed within minutes → remove the original order as well as the cancellation
- Non-product codes found: POST, DOT, C2, M, D, S, BANK CHARGES, AMAZONFEE, ADJUST, CRUK, TEST001, gift vouchers → exclude by name (DCGS… and PADS are real products, keep them)
- customer_id stored as decimal because of missing values → convert to integer after cleaning
- Revenue peaks in November; Dec 2011 is a partial month
- Spend is right-skewed (median £899, mean £3,019) → log-transform before clustering
- Top 20% of customers = 77% of revenue

## Python EDA findings (Task 2)
- Cancelled bulk orders (80,995 and 74,215 units) were reversed within minutes → remove the original order as well as the cancellation
- Non-product codes found: POST, DOT, C2, M, D, S, BANK CHARGES, AMAZONFEE, ADJUST, CRUK, TEST001, gift vouchers → exclude by name (DCGS… and PADS are real products, keep them)
- customer_id stored as decimal because of missing values → convert to integer after cleaning
- Revenue peaks in November; Dec 2011 is a partial month
- Spend is right-skewed (median £899, mean £3,019) → log-transform before clustering
- Top 20% of customers = 77% of revenue

## Cleaning log (Task 3)
| Rule | Rows removed | Rows left |
|---|---|---|
| 1. Missing customer ID | 243,007 | 824,364 |
| 2. Exact duplicate rows | 26,479 | 797,885 |
| 3. Adjustment invoices (A) | 0 | 797,885 |
| 4. Non-product codes | 3,641 | 794,244 |
| 5a. Original orders later cancelled | 6,609 | 787,635 |
| 5b. Cancellation rows | 17,587 | 770,048 |
| 6. Zero/negative quantity or price | 61 | 769,987 |

**Result:** 769,987 rows (72.1%) · 5,835 customers · £16.5M revenue

**Assumptions:** identical rows treated as system double-entries; unmatched cancellations (62%) are partial or pre-Dec 2009 orders.

## RFM findings (Task 4)
- Frequency scored with business rules (1, 2, 3–4, 5–9, 10+) instead of NTILE, because NTILE split identical customers into different scores
- 1,609 customers (28%) ordered only once
- Champions: 24% of customers → 69.7% of revenue
- At Risk: 700 previously regular customers, inactive ~1 year, 8.2% of revenue → win-back opportunity
- Lost + Hibernating: 28% of customers → 4.4% of revenue
