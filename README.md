# RetailX Order Fulfilment Dashboard

**Which Brazilian states have the weakest order fulfilment performance, and how much
does late delivery actually cost the business in customer satisfaction?**

Built end-to-end from raw e-commerce data to a decision-ready dashboard: cleaned and
validated in Google Sheets, analyzed with SQL, visualized in Power BI.

![Dashboard Overview](dashboard/screenshots/dashboard_overview.png)

---

## The Business Question

An operations manager needs to decide where to prioritize logistics investment
(regional warehousing, carrier partnerships) to reduce delivery delays. This project
answers three things:

1. Which states have the longest delivery cycle times and most late deliveries?
2. Does late delivery measurably affect customer satisfaction (review scores)?
3. Is fulfilment performance improving or declining over time?

**Dataset:** [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle) — 99,441 orders, 2016–2018.

---

## Key Findings

**Late delivery nearly halves customer satisfaction.**
On-time orders average **4.3 / 5 stars**; late orders average **2.3 / 5 stars** — a
gap large enough to be one of the strongest satisfaction drivers in the dataset.

**RJ and BA are the real priority states — not the ones with the worst percentages.**
States like AL, MA, and PI have lower on-time rates, but with only a few hundred
orders each, fixing them barely moves company-wide numbers. RJ (12.9% of all orders)
and BA (3.4%) combine meaningful volume with below-benchmark performance — fixing
these two moves the needle for far more customers.

| State | % of Volume | Avg Cycle Time | On-Time Rate |
|---|---|---|---|
| SP (benchmark) | 42.0% | 8.7 days | 94.1% |
| RJ (priority) | 12.9% | 15.3 days | 86.5% |
| BA (priority) | 3.4% | 19.3 days | 86.0% |

**Recent gains are fragile.** On-time rate climbed from the mid-80s (late 2017) to a
peak of ~98.6% in June 2018, then slipped back to 89.6% by August 2018 — evidence
that improvement is possible, but not yet stable without structural investment.

Full analysis and recommendation: [`insights/recommendation_summary.md`](insights/recommendation_summary.md)

---

## Project Workflow

| Stage | Tool | Output |
|---|---|---|
| 1. Data cleaning & deduplication | Google Sheets | Removed 551 duplicate reviews, validated anomalies, built lookup/derived columns |
| 2. Load & validate | MySQL Workbench | 99,441 rows loaded, cross-checked against source |
| 3. Business analysis | SQL | 7 queries answering the core business question |
| 4. Visualization | Power BI | 5-visual dashboard for an operations-manager audience |
| 5. Findings | Markdown | Insight & recommendation summary |

Full data-quality process, including two non-obvious bugs caught and fixed during
the build (a silent formula fill-down failure and a CSV line-ending import bug):
[`cleaning/cleaning_log.md`](cleaning/cleaning_log.md)

---

## Repository Structure

```
retailx-order-fulfilment-dashboard/
├── README.md
├── data/
│   └── cleaned_orders.csv
├── sql/
│   └── analysis_queries.sql
├── cleaning/
│   └── cleaning_log.md
├── dashboard/
│   ├── retailx_dashboard.pbix
│   └── screenshots/
│       └── dashboard_overview.png
└── insights/
    └── recommendation_summary.md
```

---

## Dashboard

The dashboard includes:
- **KPI banner** — Total Orders, On-Time Rate, Avg Cycle Time, Avg Review Score
- **On-Time Rate: Priority States vs. Benchmark** — SP vs. RJ vs. BA
- **On-Time Rate by Order Month** — 2016–2018 trend
- **Customer Satisfaction: On-Time vs. Late Delivery** — the core satisfaction-impact chart
- **Priority Matrix** — order volume vs. on-time rate by state, sized by volume

---

## Tools Used

Google Sheets · MySQL · SQL · Power BI

---

## Data Source

[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), Kaggle. Used under the dataset's original license for portfolio/educational purposes.
