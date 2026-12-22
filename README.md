# Olist E-Commerce Logistics & Customer Retention Analysis (SQL, Python & Tableau)
End-to-end analysis of 96,478 Olist e-commerce orders examining delivery delays and customer retention using MySQL, Python, and Tableau.





## Project Overview

An end-to-end data analytics pipeline examining 96,478 delivered orders from the Olist Brazilian E-Commerce Dataset (2016–2018). Approaching commercial operations through a quantitative behavioural lens, this project measures how delivery delays affect customer satisfaction, regional service equity, and repeat-purchasing behaviour.

[![Olist Executive Dashboard Preview](dashboard/dashboard_preview.png)](https://public.tableau.com/views/OlistE-CommerceLogisticsCustomerRetention/Dashboard1?:language=en-GB&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)


## Key Findings

• The 4-Day Satisfaction Cliff: Orders delivered early or on time maintain high ratings (4.15–4.31 ★, with only 6.4%–7.7% 1-star reviews). Slightly late deliveries (1–3 days) drop moderately to 3.75 ★ (14.2% 1-star), whereas delays of 4–7 days collapse ratings to 2.30 ★ (53.4% 1-star), and delays >7 days fall to 1.73 ★ (68.6% 1-star).

• First-Order Delays Reduce Retention: Customers whose initial order arrives late return at a 2.49% rate compared to 3.05% for on-time first orders—an 18.4% relative reduction in repeat purchasing.

• Regional Logistics Disparities: Cross-state fulfilment creates sharp geographic differences in late-delivery rates and freight-to-price ratios between southeastern hubs and northern/northeastern states.

## Tech Stack & Pipeline Architecture

1. **Relational Modelling & Querying (MySQL / SQL):**
   
	• Loaded 6 normalised relational tables (`orders`, `order_items`, `order_reviews`, `customers`, `products`, `category_translation`) into a relational database schema (`olist_db`).


	• Built an analytical view (`v_order_performance`) using multi-table `JOIN`s, `CTE`s, `CASE WHEN` logic, `TIMESTAMPDIFF` calculations, and window functions (`RANK()`).

2. **Statistical & Cohort Analysis (Python):**
   
	• Used pandas, numpy, and scipy.stats in JupyterLab to segment delay severity buckets, evaluate first-order retention cohorts, and verify rank correlation between delivery delays and review scores.


	• Exported clean, aggregated summary tables to dashboard/ for fast BI rendering.


3. **Executive Visualisation (Tableau Public):**

   • Designed a single-page executive dashboard featuring KPI cards, a dual-axis delay-cliff combo chart, a regional late-delivery map of Brazil, and top-revenue product categories colored by customer satisfaction.
  
	• **View the live interactive dashboard:**  (https://public.tableau.com/views/OlistE-CommerceLogisticsCustomerRetention/Dashboard1?:language=en-GB&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)



## Actionable Recommendations

• **Prioritize Pre-Day-4 Carrier Intervention:** Because satisfaction drops sharply after Day 3 of delay, logistics alerts should trigger when shipments reach 1–2 days past estimated delivery to recover at-risk orders before the 4-day cliff.

• **Adjust Estimated Delivery Windows by Region:** Recalibrate delivery estimates in high-delay northern/northeastern states to set realistic customer expectations and reduce 1-star review spikes.

• **Target Late First-Time Buyers with Recovery Vouchers:** Automated post-delivery outreach for first-time customers experiencing delays >3 days can help close the 18.4% retention gap.

## How to Reproduce

1. Download the dataset from Kaggle and place the CSV files inside a local data/ folder.

2. Install dependencies: pip install pandas numpy scipy jupyterlab.

3.	Open and run `01_olist_sqlite_and_analysis.ipynb` (or execute `sql/queries.sql` in MySQL 8.0+) 
