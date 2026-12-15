# 🍽️ Zomato Bangalore Market & Restaurant Performance Analysis

An end-to-end data analytics and business intelligence pipeline analyzing **51,717 Zomato restaurant listings** across Bangalore. This project transforms raw, multi-line, unstandardized web-scraped records into a relational **MySQL** database, an interactive **Microsoft Excel Pivot Dashboard**, and a **3-page Power BI executive report** uncovering neighborhood supply density, cuisine economics, pricing tiers, and digital ordering/booking adoption.

## 📋 Table of Contents

* [Business Problem & Objectives](#-business-problem--objectives)

* [End-to-End Architecture](#-end-to-end-architecture)

* [Key Findings & Executive Insights](#-key-findings--executive-insights)

* [Data Cleaning & Feature Engineering (Python)](#-data-cleaning--feature-engineering-python)

* [SQL Exploratory & Business Analysis](#-sql-exploratory--business-analysis)

* [Excel Interactive Pivot Dashboard](#-excel-interactive-pivot-dashboard)

* [Power BI Dashboard Showcase](#-power-bi-dashboard-showcase)

* [Repository Structure](#-repository-structure)

* [How to Reproduce](#-how-to-reproduce)

## 🎯 Business Problem & Objectives

Food-tech platforms and restaurant operators entering or scaling in hyper-competitive metro markets like Bangalore need granular visibility into supply saturation, customer engagement, and unit pricing. This project answers four core business questions:

1. **Geographic Supply vs. Engagement:** Which Bangalore neighborhoods have the highest concentration of restaurants, and do high-supply zones maintain strong customer ratings?

2. **Digital Channel Impact:** How do **Online Ordering** and **Table Booking** capabilities correlate with average restaurant ratings and approximate cost for two?

3. **Cuisine & Format Economics:** Which primary cuisines and restaurant formats dominate supply versus command premium ratings?

4. **Price Tier & Affordability Performance:** How are listings distributed across Budget, Mid-Range, Upscale, and Premium price segments, and which neighborhoods offer the best value for money?

## 🔄 End-to-End Architecture

```
┌───────────────────────────┐     ┌──────────────────────────────────┐     ┌─────────────────────────────┐
│   Raw Zomato Dataset      │     │   Python Data Engineering        │     │   MySQL Relational DB       │
│  • 51,717 raw records     │────▶│  • Regex & string normalization  │────▶│  • zomato_restaurants table │
│  • Corrupted columns &    │     │  • Null imputation & type casts  │     │  • Aggregated KPI & segment │
│    nested review strings  │     │  • Feature extraction (20 cols)  │     │    analytical queries       │
└───────────────────────────┘     └────────────────┬─────────────────┘     └──────────────┬──────────────┘
                                                   │                                      │
                                                   ▼                                      ▼
                                    ┌──────────────────────────────┐       ┌─────────────────────────────┐
                                    │   Excel Pivot Dashboard      │       │   Power BI Executive Report │
                                    │  • KPIs, Slicers & Macros    │       │  • Page 1: Market Overview  │
                                    │  • Top 10 & Affordability    │       │  • Page 2: Cuisine & Price  │
                                    │  • Pivot Tables & Raw Data   │       │  • Page 3: Market Data Grid │
                                    └──────────────────────────────┘       └─────────────────────────────┘
```

## 💡 Key Findings & Executive Insights

| Metric | Value | Business Takeaway |
| :--- | :---: | :--- |
| **Total Restaurant Listings** | **51,717** | Dense market concentration led by **BTM (5,125)**, **HSR (2,524)**, and **Koramangala 5th Block (2,507)**. |
| **Market Average Rating** | **3.69 / 5.0** | Only **24.12%** of listings achieve a high rating ($\ge 4.0$), signaling strong differentiation among top operators. |
| **Average / Median Cost for Two** | **₹555 / ₹400** | Right-skewed pricing driven by fine-dining outliers up to ₹6,000; **57.49%** of the market sits in the **Mid-Range (₹300–₹700)** tier. |
| **Total Customer Votes** | **14.67M** | Average of **284 votes per listing**, heavily concentrated in established dine-out hubs like Koramangala and Indiranagar. |
| **Online Order Adoption** | **58.87%** | Delivery-enabled outlets average **3.71 rating** (vs. **3.65** without) at a lower average cost (**₹525** vs. **₹598**). |
| **Table Booking Adoption** | **12.47%** | Table-booking venues command a significantly higher average rating (**4.14** vs. **3.63**) and **2.6x higher spend** (**₹1,300** vs. **₹500**). |

### Strategic Takeaways

* **The Volume vs. Quality Trade-Off:** *Delivery* accounts for the largest service-type volume (\~26K listings) but holds the lowest average rating (**3.65**), whereas experiential formats like *Pubs & Bars* (**4.02**) and *Drinks & Nightlife* (**4.02**) lead customer satisfaction.

* **Cuisine Saturation:** **North Indian (12,299 listings)** and **South Indian (5,010 listings)** dominate supply across **89 active primary cuisines** and **24 restaurant formats** (*Quick Bites* alone represents **19,521** listings).

* **Price-Rating Correlation:** Customer ratings scale steadily with price tier—rising from **3.58** in *Budget ($< ₹300$)* and **3.62** in *Mid-Range ($₹300–₹700$)* to **3.95** in *Upscale ($₹701–₹1,500$)* and **4.15** in *Premium ($> ₹1,500$)*.

* **Top Affordable Value Zones:** Neighborhoods such as **Yelahanka** (**3.63** avg rating, **₹308** avg cost for two), **City Market** (**3.57** rating, **₹306** cost), **CV Raman Nagar** (**3.54** rating, **₹311** cost), and **Ejipura** (**3.54** rating, **₹321** cost) deliver strong customer satisfaction at budget-friendly price points.

## 🧹 Data Cleaning & Feature Engineering (Python)

Implemented in `scripts/clean_zomato_data.py` using `pandas`, `numpy`, and `re` on `zomato.csv` (`latin1` encoding), standardizing raw records into `cleaned_zomato_data.csv` (and `cleaned_zomato_data.xlsx`):

* **Schema Standardization & Keys:** Normalized column names to `snake_case`, inserted a sequential `restaurant_id` primary key (`1` to `N`), stripped carriage returns/newlines (`[\r\n]+`) across text columns, and dropped redundant raw columns (`phone`, `cuisines`, `approx_cost(for_two_people)`, and `reviews_list`) after cleaning.
* **Numeric & Flag Normalization:**
  * `rate`: Removed `/5` suffixes, validated numeric values within `0.0`–`5.0`, coerced invalid/non-numeric entries (`NEW`, `-`, etc.) to `NaN`, and rounded to 1 decimal place.
  * `approx_cost_for_two`: Stripped commas, `₹`, and `Rs.` prefixes from `approx_cost(for_two_people)` and parsed clean numeric costs.
  * `votes`: Coerced to numeric, rejected negative values as `NaN`, and cast to nullable integer (`Int64`).
  * `online_order` & `book_table`: Trimmed whitespace and standardized case variations (`yes`/`YES` $\rightarrow$ `Yes`, `no`/`NO` $\rightarrow$ `No`).
* **Phone & Categorical Formatting:** Extracted 10-digit `+91` mobile numbers and 8-digit `080` Bangalore landline numbers into `phone_clean` with uniform spacing, collapsed excess whitespace, and title-cased `location`, `rest_type`, `listed_in(type)`, `listed_in(city)`, and `cuisines_clean`.
* **Feature Engineering & Bridge Table:**
  * `primary_cuisine` & `primary_rest_type`: Extracted the first listed cuisine and restaurant format from comma-separated values.
  * `extracted_review_ratings_count`: Counted `Rated X.X` occurrences inside `reviews_list` via regex.
  * `cuisines_bridge`: Exploded multi-cuisine listings into a deduplicated `(restaurant_id, cuisine)` mapping structure.
* **Missing Value Imputation:** Backfilled `location` from `listed_in(city)` (then `"Unknown"`), set `"Unknown"` for `cuisines_clean`, `primary_cuisine`, `rest_type`, and `primary_rest_type`, `"Not Available"` for `phone_clean`, `"Not Specified"` for `dish_liked`, `"Not Listed"` for `menu_item`, and imputed `approx_cost_for_two` and `rate` using `primary_rest_type` group medians with global median fallback.
  
## 🗄️ SQL Exploratory & Business Analysis

The cleaned dataset was loaded into MySQL (`zomato_restaurants`) to execute production analytical queries (`zomato_restorents.sql`):

* **Top-Rated Cuisines (Engagement-Filtered):** Ranked top 10 `primary_cuisine` categories by average rating and cost for two, filtering out low-sample noise (`WHERE votes >= 100`).

* **Channel Cross-Tabulation:** Grouped by `online_order` and `book_table` combinations to measure listing volume, rating uplift, and average check size.

* **Neighborhood Hotspots:** Aggregated top 15 Bangalore locations by supply count, average rating, and cumulative votes (`HAVING total_votes >= 100`).

* **Dynamic Price Tier Segmentation:** Used SQL `CASE` expressions and window functions (`SUM(COUNT(*)) OVER ()`) to calculate listing share, average rating, and average votes across four price tiers.

* **Crowd-Favorite Benchmarking:** Identified top 25 high-trust venues meeting strict quality and volume thresholds (`rate >= 4.2 AND votes >= 500`).

## 📈 Excel Interactive Pivot Dashboard

Built a Zomato-branded interactive workbook (`zomato_market_analysis1.xlsx`) backed by dynamic Pivot Tables, interactive Slicers (`book_table`, `online_order`, `service_type`, `city_zone`), and one-click navigation buttons (**DATA**, **PIVOT TABLE**, **RESET**):

* **Executive KPI Strip:** Tracks Total Listings (`51,717`), Avg. Rating (`3.69`), Avg. Cost for Two (`555`), and Total Votes (`14.67M`).

* **Supply & Channel Analytics:** Features Top 10 Locations by Listings horizontal bar chart, Listings & Avg. Rating combo chart by Service Type, and Online Order (`58.87%`) / Book Table (`12.47%`) availability pie charts.

* **8 Most Affordable Locations by Rating:** Dual-axis combo chart comparing Average Rating against Approx. Cost for Two across Bangalore's lowest-cost neighborhoods (*Yelahanka*, *City Market*, *CV Raman Nagar*, *Ejipura*, *South Bangalore*, *Magadi Road*, *North Bangalore*, and *Peenya*).
* ![Excel Dashboard](assets/excel_dashboard.png)

## 📊 Power BI Dashboard Showcase

Designed a custom Zomato-themed, interactive **3-page Power BI report** (`zomato_market_analysis.pbix`) featuring global slicers (**City Zones**, **Service Type**, **Online Order**, **Book Table**) and seamless page navigation buttons:

### 1. Market Overview & Restaurant Performance

* **KPI Cards:** Total Listings (`51.72K`), Avg Rating (`3.69`), Avg Cost for Two (`555`), Total Votes (`14.67M`), Online Order % (`58.87%`), and Table Booking % (`12.47%`).

* **Visuals:** Top 10 Locations horizontal bar chart, Listings & Avg Rating combo chart by Service Type, Online Order / Table Booking donut breakdowns with comparative rating/cost bars, and a Top Neighborhoods Summary Table.
* ![Market Overview](assets/market_overview.png)

### 2. Cuisine, Pricing & Format Deep Dive

* **KPI Cards:** Active Cuisines (`89`), Restaurant Types (`24`), Avg Votes per Listing (`284`), Median Cost (`400`), and High-Rated % $\ge 4.0$ (`24.12%`).

* **Visuals:** Top 10 Primary Cuisines by Listings, Top 10 Listings & Avg Rating combo chart by Restaurant Format, Price Segment Distribution donut chart with tier-level rating/cost comparisons, and a Top Crowd-Favorite Restaurants Table.
* ![Cuisine and Pricing](assets/cuisine_pricing.png)

### 3. Zomato Market Data (Record-Level Explorer)

* **Interactive Data Grid:** Searchable, filterable record-level table displaying `Restaurant ID`, `Restaurant Name`, `Location`, `Primary Rest Type`, `Cuisines`, `Online Order`, `Book Table`, `Rating`, `Votes`, and `Cost for Two` for on-demand operational drill-down.
* ![Market Data](assets/market_data.png)

## 📁 Repository Structure

```
zomato-bangalore-market-analysis/
├── assets/
│   ├── excel_dashboard.png           # Excel interactive pivot dashboard screenshot
│   ├── market_overview.png           # Page 1 Power BI dashboard screenshot
│   ├── cuisine_pricing.png           # Page 2 Power BI dashboard screenshot
│   └── market_data.png               # Page 3 Power BI dashboard screenshot
├── data/
│   ├── uncleaned_data_small_part.csv # Sample of raw uncleaned Zomato data (999 rows)
│   └── cleaned_zomato_data.csv       # Full cleaned & feature-engineered dataset (51,717 rows)
├── scripts/
    ├──clean_zomato_data.py
├── excel/
│   └── zomato_market_analysis1.xlsx  # Interactive Excel Pivot Dashboard & underlying tables
├── sql/
│   └── zomato_restorents.sql         # MySQL business analysis & segmentation queries
├── powerbi/
│   └── zomato_market_analysis.pbix   # Interactive 3-page Power BI report
└── README.md                         # Project documentation
```

## 🚀 How to Reproduce

1. **Clone the Repository**

   ```bash
   git clone https://github.com/sreeharibepu777-lgtm/zomato-bangalore-market-analysis.git
   cd zomato-bangalore-market-analysis
   ```

2. **Explore the Data**

   * Inspect `data/uncleaned_data_small_part.csv` alongside `data/cleaned_zomato_data.csv` to review schema transformations and feature engineering outputs.

3. **Run MySQL Queries**

   * Import `data/cleaned_zomato_data.csv` into a MySQL database (`techpanda_assignment.zomato_restaurants`) and execute `sql/zomato_restorents.sql`.

4. **Explore the Excel Dashboard**

   * Open `excel/zomato_market_analysis1.xlsx` in **Microsoft Excel** to interact with the Pivot Tables, slicers, and navigation buttons (`DATA`, `PIVOT TABLE`, `RESET`).

5. **Open the Power BI Report**

   * Open `powerbi/zomato_market_analysis.pbix` in **Power BI Desktop** (March 2026 or later) and refresh the data source path if prompted.

  
## 🔒 Security Note

*Database credentials used during local development in the notebook should be stored in environment variables (`.env`) rather than hardcoded prior to deploying in a shared environment.*

## 👤 Author

**\[Sreehari P\]**

*Data Analyst | SQL • Python • Power BI • Excel*

[LinkedIn][https://linkedin.com/in/your-profile](https://www.linkedin.com/in/sreehari-p-a82916251/) 

