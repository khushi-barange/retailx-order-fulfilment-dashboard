# Order Fulfilment Performance — Insight & Recommendation Summary

**Prepared for:** Operations Management
**Data period:** 2016–2018 (Olist Brazilian E-Commerce Dataset)
**Scope:** 99,441 orders across 27 Brazilian states

---

## The Business Question

Which states have the weakest order fulfilment performance, and does late delivery
measurably hurt customer satisfaction? The goal: identify where logistics investment
(regional warehousing, carrier partnerships) would have the greatest impact.

---

## Headline Finding: Late Delivery Nearly Halves Customer Satisfaction

| Delivery Status | Avg Review Score | Order Count |
|---|---|---|
| On-Time | 4.3 / 5 | 88,168 |
| Late | 2.3 / 5 | 7,662 |

A **~2-star swing** between on-time and late deliveries — one of the strongest
satisfaction drivers in the dataset. This isn't a minor operational inconvenience;
it's a direct, quantifiable hit to customer experience and, by extension, repeat
purchase likelihood and brand reputation.

---

## Priority States: Where to Invest First

Fixing the states with the *worst percentages* isn't the highest-leverage move —
those states (AL, MA, PI, CE, SE) have low on-time rates but very low order volume,
so improving them barely moves company-wide numbers. Instead, prioritize states that
combine **real order volume** with **real performance gaps**:

| State | % of Total Volume | Avg Cycle Time | On-Time Rate | Verdict |
|---|---|---|---|---|
| **RJ** (Rio de Janeiro) | 12.9% | 15.3 days | 86.5% | 🔴 Priority — high volume, underperforming |
| **BA** (Bahia) | 3.4% | 19.3 days | 86.0% | 🔴 Priority — slowest of the meaningful-volume states |
| **SP** (São Paulo) | 42.0% | 8.7 days | 94.1% | 🟢 Benchmark — model for what "good" looks like |

**Why this matters:** RJ alone represents nearly 1 in 8 orders company-wide. A 5-point
on-time rate improvement in RJ affects far more customers than the same improvement
in a state with 400 total orders.

---

## Recommendation

**1. Prioritize logistics investment in RJ and BA**, not the states with the lowest
raw percentages. Consider regional warehousing or renegotiated carrier partnerships
specifically serving these two states, using SP's fulfilment model (8.7-day average
cycle time) as the performance benchmark to target.

**2. Treat this as urgent, not incremental.** The review-score gap in RJ and BA is
*larger* than in SP (RJ: 2.11-point gap, BA: 1.60-point gap, vs. SP: 1.42-point gap) —
meaning customers in these priority states are more sensitive to lateness, not less.
Delays there cost more in satisfaction per late order than delays elsewhere.

**3. Monitor — don't assume the trend is stable.** On-time rate improved from the
mid-80s (late 2017) to a peak of ~98.6% in June 2018, but slipped back to 89.6% by
August 2018. Recent gains are real but fragile; this supports a recommendation for
structural fixes (capacity, partnerships) over one-off operational pushes.

---

## Method Note

Findings are based on 7 SQL queries against a cleaned, deduplicated dataset (see
`cleaning_log.md` for full data-quality documentation). All comparisons use `on_time`
status defined as `order_delivered_customer_date ≤ order_estimated_delivery_date`, and
exclude orders with no recorded delivery date.
