\# Environmental Protection Agency Toxics Release Inventory (EPA TRI) — Environmental Justice Analysis (2018–2022)



An end-to-end data analytics project analyzing \*\*1.97 billion pounds of industrial toxic releases\*\* across 397,316 facility-chemical-year records from the EPA's Toxics Release Inventory (TRI), joined with US Census demographic data to test whether toxic burden falls disproportionately on lower-income and higher-minority communities.



\---



\## Tools \& Technologies



| Stage | Tool | Purpose |

|---|---|---|

| Data Audit | Microsoft Excel | Schema inspection, missing value profiling, unit inconsistency discovery |

| Cleaning \& EDA | Python (Pandas, NumPy, SciPy) | 5-year ingestion, chemical standardization, unit conversion, Census join, statistical testing |

| Relational Analysis | MySQL 8.0 | Multi-table aggregations, window functions, CTEs, sector-level and corporate-level queries |

| Visualization | Tableau Desktop | 5-dashboard interactive workbook |



\---



\## Dataset



\*\*Source:\*\* \[EPA Toxics Release Inventory Basic Data Files](https://www.epa.gov/toxics-release-inventory-tri-program/tri-basic-plus-data-files-calendar-years-1987-2023)



\*\*Coverage:\*\* 2018–2022 (5 years, continental US + DC)



\*\*Demographic data:\*\* US Census Bureau American Community Survey (ACS) 5-Year Estimates 2022, pulled via Census API at the county level



\*\*Scale:\*\* 397,316 facility-chemical-year records across 22,068 unique facilities, 577 chemicals, 51 states/DC



\---



\## Project Structure



```

EPA\_TRI\_Analysis/

├── data/

│   ├── raw/              # Raw TRI files — NOT included (see download instructions)

│   └── processed/        # Cleaned CSVs and EDA summary tables

├── notebooks/

│   └── 01\_EPA\_TRI\_Loading\_Cleaning.ipynb

├── sql/

│   ├── epa\_tri\_analysis\_queries.sql     # 8 analytical queries

│   └── epa\_tri\_dashboard\_tables.sql     # Dashboard pre-aggregation tables

├── tableau/

│   └── EPA\_TRI\_Analysis.twbx

├── dashboard\_images/

├── docs/

│   └── decision\_log.md                  # 16 documented decisions

└── README.md

```



\---



\## Reproducing This Project



\### Prerequisites

Python 3.9+ with: `pandas`, `numpy`, `scipy`, `requests`, `census`, `us`, `pymysql`, `sqlalchemy`



\### Step 1: Download raw data

Download "Basic Data Files" ZIPs for 2018–2022 from \[EPA TRI](https://www.epa.gov/toxics-release-inventory-tri-program/tri-basic-plus-data-files-calendar-years-1987-2023). Extract each into `data/raw/YYYY/` as `YYYY\_us.csv`.



\### Step 2: Get a Census API key

Free registration at \[api.census.gov/data/key\_signup.html](https://api.census.gov/data/key\_signup.html). Takes 1 minute.



\### Step 3: Run the notebook

Open `notebooks/01\_EPA\_TRI\_Loading\_Cleaning.ipynb`. Replace the Census API key placeholder and MySQL credentials. Run all cells.



\### Step 4: Set up MySQL

```sql

CREATE DATABASE epa\_tri\_analysis;

USE epa\_tri\_analysis;

```

Run `sql/epa\_tri\_dashboard\_tables.sql` to create and populate all dashboard tables.



\### Step 5: Open Tableau

Open `tableau/EPA\_TRI\_Analysis.twbx`. Reconnect data sources to your local MySQL if prompted.



\---



\## Pipeline — What We Did and Why



\### Stage 1: Excel Audit

Opened `2022\_us.csv` as a 122-column pipe-delimited file. Key discoveries:

\- Two unit values (Pounds and Grams) — Grams used exclusively for Dioxin, the most toxic chemical in the dataset

\- Underground injection column (5.4) is all zeros — reclassified to separate EPA UIC program after 2008

\- SIC industry codes 99.9% empty — EPA migrated to NAICS; SIC columns dropped

\- Release pathways needed consolidation from 14 sub-columns into 5 meaningful categories



\### Stage 2: Python Cleaning



\*\*Loading:\*\* 5 years × \~80K rows = \~400K rows combined. Column selection reduced from 122 → 29 columns (76% reduction while retaining all analytical content).



\*\*Unit conversion:\*\* 4,172 Dioxin rows reported in grams converted to pounds by multiplying by 0.00220462. This is analytically significant — Dioxin is so toxic that even microgram quantities have public health significance, motivating the PBT/PFAS analysis track.



\*\*Chemical name standardization:\*\* 15 CAS# numbers mapped to multiple chemical names across years due to EPA taxonomy updates (e.g., CAS# N495 appeared as "Nickel compounds" and "Nickel And Nickel Compounds"). Fixed by assigning the most frequent name per CAS# as the canonical name. Reduced unique chemical names from 592 → 577.



\*\*Validation:\*\* Our computed total releases matched EPA's pre-computed total at 0.0000% difference at the aggregate level. 6.07% of individual rows showed >1% discrepancy due to off-site M-code transfers — resolved by using EPA's pre-computed total as the primary analysis metric.



\*\*US territories excluded:\*\* AS, GU, MP, PR, VI removed — Census demographic data joins most reliably at the county level for the 50 states + DC. Documented scope boundary, not an oversight.



\*\*Census demographic join:\*\* 2,473 counties joined with ACS 2022 data via two-stage matching: (1) exact name match after geographic type suffix stripping, (2) fuzzy string matching (difflib, cutoff=0.75) for Alaska boroughs and Virginia independent cities. Final match rate: 98.8% (2,474/2,505 counties).



\### Stage 3: SQL Analysis



Three linked tables loaded into MySQL: `tri\_facilities` (397,316 rows), `county\_demographics` (2,505 rows), `chemical\_reference` (577 rows).



8 queries demonstrating: year-over-year window functions, multi-table JOINs, conditional aggregation (CASE WHEN), CTEs, HAVING filters, pivot-style comparisons, and a corporate accountability ranking query.



Pre-aggregated 6 Tableau-ready summary tables (`tb\_yearly`, `tb\_chemical`, `tb\_sector`, `tb\_facility`, `tb\_parent`, `tb\_county\_ej`) to eliminate live query performance issues in Tableau.



\### Stage 4: Tableau

5-dashboard workbook using Extract connections to pre-aggregated MySQL tables. Dashboards: Overview, Facility \& Sector Signals, Environmental Justice, Chemical Hazards, Corporate Rankings.



\---



\## Key Findings



\*\*1. COVID-19 reduced industrial releases by 10.7% (2018→2022, same facilities)\*\*

Wilcoxon signed-rank test, n=18,912 paired facilities, p≈0. The 2020 dip was real and statistically significant, not noise. Notably, 2022 releases had not fully recovered to 2018 levels, suggesting some industrial contraction was permanent.



\*\*2. Metal Mining produces 70x more toxic waste per facility than the average sector\*\*

106 Metal Mining facilities produced 7.42 billion lbs over 5 years — 44% of all releases — while the next sector (Chemicals, 3,961 facilities) produced 2.50 billion lbs. Red Dog Operations (Alaska) alone accounts for 20.4% of all US industrial toxic releases in this dataset.



\*\*3. Lower-income counties bear significantly higher toxic release burdens\*\*

Spearman r = -0.090, p<0.001. The pattern holds across all 10 sectors tested, with Wood Products (r=-0.317) and Plastics \& Rubber (r=-0.308) showing the strongest income-burden relationships. Q1 (lowest income) counties have median releases per capita 1.8× higher than Q4 (highest income) counties.



\*\*4. 2.25 billion pounds of confirmed carcinogens released 2018–2022\*\*

13.3% of all releases are classified carcinogens. Arsenic compounds alone account for 1.26 billion lbs. Plastics \& Rubber sector has the highest carcinogen share at 50.3% — half of all releases from this sector are confirmed carcinogens.



\*\*5. 2.98 billion pounds of Persistent Bioaccumulative Toxic (PBT) chemicals\*\*

PBTs accumulate in ecosystems and human tissue indefinitely. Lead is the most released PBT carcinogen (56M lbs). Despite their extreme toxicity, PBTs represent only 0.002% of total releases by weight — volume alone dramatically understates their public health risk.



\*\*6. PFAS burden falls on the most vulnerable communities\*\*

Sumter County, Alabama — 74.5% minority population, $31,726 median household income — leads all US counties for PFAS chemical releases. This is the starkest single-county environmental justice case in the dataset.



\*\*7. Carcinogenic chemicals are released in lower volumes than non-carcinogens (Mann-Whitney p≈0)\*\*

Counterintuitively, carcinogens have a lower median release per report (26 lbs) than non-carcinogens (180 lbs). This is because the highest-volume chemicals (Zinc, Nitrates, Ammonia) are non-carcinogenic mining waste. Volume-only analysis systematically understates carcinogen public health risk.



\---



\## Data Quality \& Decisions



16 decisions documented in `docs/decision\_log.md` covering:

\- Form type filtering, unit conversion, pathway consolidation

\- Chemical name standardization via CAS# canonical mapping

\- US territory scope exclusion

\- County name join strategy (exact match + fuzzy matching)

\- Underground injection column (all zeros — documented EPA reclassification)

\- Validation of computed totals against EPA pre-computed columns (0.0000% aggregate difference)

\- Statistical test selection rationale (non-parametric due to extreme skew)



\*\*Known limitations:\*\*

\- Connecticut counties reclassified to planning regions in 2022 Census — 8 CT counties have no demographic match

\- Virginia independent cities (20) have incomplete matches — documented per-city

\- Raw pounds is an inadequate public health metric without toxicity weighting — RSEI scores (EPA's risk-screening tool) would strengthen the analysis and are identified as a natural extension

\- County-level analysis masks within-county disparities — ZIP code or Census tract level would reveal stronger EJ patterns



\---



\## Dashboard Screenshots



\### Overview

!\[Overview](dashboard\_images/01\_Overview.png)



\### Facility \& Sector Signals

!\[Facility \& Sector Signals](dashboard\_images/02\_Facility\_Sector\_Signals.png)



\### Environmental Justice

!\[Environmental Justice](dashboard\_images/03\_Environmental\_Justice.png)



\### Chemical Hazards

!\[Chemical Hazards](dashboard\_images/04\_Chemical\_Hazards.png)



\### Corporate Rankings

!\[Corporate Rankings](dashboard\_images/05\_Corporate\_Rankings.png)



\---



\## Author



\*\*Nagendar Varkala\*\*



\- LinkedIn: \[linkedin.com/in/nagendar-varkala](https://linkedin.com/in/nagendar-varkala)

\- GitHub: \[github.com/Nagendar23](https://github.com/Nagendar23)

\- Portfolio : https://nagendar-dev.vercel.app/

\- Email: varkalanagendar777@gmail.com

