# Data Cleaning Log — RetailX Order Fulfilment Dashboard

## 1. Duplicate Reviews
**Issue:** Some orders had 2+ reviews attached (customer updated their review later).
**Found:** 551 duplicate review rows (out of 99,224 total review rows).
**Fix:** Sorted Reviews by `review_answer_timestamp` (newest first), removed duplicates
keeping the first occurrence — ensuring the most recent review per order was retained.
**Result:** 98,673 unique reviews remaining.

## 2. Missing Reviews
**Issue:** Not every order has an associated review.
**Found:** 768 orders have no review at all.
**Decision:** Left as "No Review" (not an error) — expected in real e-commerce data,
since review submission is optional for customers.

## 3. Delivered but Missing Delivery Date
**Issue:** A small number of orders are marked `order_status = "delivered"` but have
no `order_delivered_customer_date` recorded.
**Found:** 8 orders.
**Decision:** Flagged as a data quality issue, left as blank (NULL) — too few to
materially affect analysis, noted here for transparency.

## 4. Negative Cycle Times
**Issue:** Checked whether any order showed a delivery date earlier than its purchase
date (would indicate corrupted timestamps).
**Found:** 0 orders.
**Decision:** No action needed — confirms no timestamp corruption in the dataset.

## 5. Formula Bug — on_time Column (Google Sheets)
**Issue:** During fill-down of the `on_time` formula in Cleaned_Data, Sheets failed to
adjust cell references per row — every row was silently evaluating row 2's formula
(`E2<=F2`) instead of its own row's data.
**Symptom:** On-time rate appeared as ~0% across the entire dataset (99,440 FALSE vs
1 TRUE) — clearly unrealistic given the underlying delivery/estimate dates.
**Fix:** Deleted and rebuilt the `on_time` column (K2:K99442) using Name Box range
selection instead of manual drag-fill, then verified formulas correctly referenced
their own row (e.g., row 100 referenced E100/F100, not E2/F2).
**Verification:** Post-fix, on-time count = 88,649 TRUE / 7,827 FALSE — a realistic
~91.9% on-time rate, consistent with typical e-commerce fulfilment benchmarks.

## 6. MySQL Import — Boolean Text Mismatch
**Issue:** Google Sheets exports TRUE/FALSE as text strings; MySQL's boolean columns
expect numeric 1/0.
**Fix:** Used `LOAD DATA INFILE` with staging variables and a `SET` clause:
`is_delivered = IF(@raw = 'TRUE', 1, 0)`, applied the same pattern for `on_time`.

## 7. MySQL Import — Blank Dates
**Issue:** Empty date strings ('') from Sheets are rejected by MySQL's DATETIME
columns, which require NULL instead.
**Fix:** Routed `order_delivered_customer_date` and `cycle_time_days` through staging
variables, applied `NULLIF(@raw, '')` before insert.

## 8. MySQL Import — Windows Line Endings
**Issue:** The CSV, exported on Windows, uses `\r\n` line endings. The initial
`LOAD DATA INFILE` statement was configured with `LINES TERMINATED BY '\n'` only,
leaving a stray `\r` character attached to the last column (`on_time`) on every row —
silently corrupting all TRUE/FALSE comparisons during import (everything evaluated
to FALSE, regardless of actual value).
**Fix:** Changed to `LINES TERMINATED BY '\r\n'` to match the actual file format.
**Verification:** Post-fix, `on_time` distribution in MySQL (88,649 on-time vs 10,792
not-on-time, where the 10,792 includes both genuinely late orders and non-delivered
orders with a blank flag) matched the Sheets-side counts exactly.

---

**Final validated row count:** 99,441 orders
**Final delivered order count:** 96,476
**Data validated as of:** 01/08/2026
