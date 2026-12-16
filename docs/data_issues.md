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
