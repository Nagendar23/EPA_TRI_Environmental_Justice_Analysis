# Environmental Protection Agency Toxics Release Inventory (EPA TRI) — Environmental Justice Analysis (2018–2022)

This project looks at industrial toxic releases reported to the US Environmental Protection Agency (EPA) between 2018 and 2022. I combined EPA's Toxics Release Inventory (TRI) data with county-level demographic information from the US Census Bureau to explore where reported releases were concentrated and whether those patterns were associated with income and minority population.

The analysis covers **397,316 facility–chemical–year records**. It includes data preparation, SQL analysis, statistical testing, and a Tableau workbook with five interactive dashboards.

## Tools and Technologies

| Stage | Tool | How it was used |
|---|---|---|
| Data Review | Microsoft Excel | Inspected source files, checked columns and missing values, and identified differences in measurement units |
| Data Cleaning and Analysis | Python (Pandas, NumPy, SciPy) | Combined five years of data, standardized chemical names, converted units, joined Census data, and ran statistical tests |
| Database Analysis | MySQL 8.0 | Queried and combined data using joins, CTEs, window functions, and aggregations |
| Visualization | Tableau Desktop | Built five dashboards to explore release trends, facilities, sectors, chemicals, and environmental justice patterns |

## Data Sources

- **EPA TRI:** [TRI Basic Data Files](https://www.epa.gov/toxics-release-inventory-tri-program/tri-basic-plus-data-files-calendar-years-1987-2023)
- **Demographic Data:** US Census Bureau, American Community Survey (ACS) 2022 5-Year Estimates, retrieved through the Census API.

**Coverage:** 2018–2022, including the 50 US states and Washington, DC. US territories were excluded because county-level demographic data could not be joined consistently for this analysis.

**Dataset size:** 397,316 facility–chemical–year records, covering 22,068 facilities, 577 chemicals, and 51 state/DC jurisdictions.

## Project Structure

```text
EPA_TRI_Analysis/
├── data/
│   ├── raw/                         # Original EPA files (download separately)
│   └── processed/                   # Cleaned CSVs and EDA summary files
├── notebooks/
│   └── 01_EPA_TRI_Loading_Cleaning.ipynb
├── sql/
│   ├── epa_tri_analysis_queries.sql
│   └── epa_tri_dashboard_tables.sql
├── tableau/
│   ├── EPA_TRI_Analysis.twbx
│   └── extracts/                    # Local Tableau .hyper extracts; not committed
├── dashboard_images/                # Dashboard screenshots
├── docs/
│   └── decision_log.md              # Project decisions and reasoning
├── .gitignore
└── README.md
```

The original EPA files and standalone Tableau `.hyper` extracts are not included in the repository. The raw files can be downloaded using the instructions below. The extracts are generated for Tableau and can be recreated from the processed data and database tables.

## Running the Project

### Prerequisites

- Python 3.9 or later
- MySQL 8.0
- Tableau Desktop
- Python packages: `pandas`, `numpy`, `scipy`, `requests`, `census`, `us`, `pymysql`, and `sqlalchemy`

Install the required Python packages:

```bash
pip install pandas numpy scipy requests census us pymysql sqlalchemy
```

### Step 1: Download the EPA Data

Download the **Basic Data Files** for calendar years 2018–2022 from the [EPA TRI data page](https://www.epa.gov/toxics-release-inventory-tri-program/tri-basic-plus-data-files-calendar-years-1987-2023).

Extract each year's file into its corresponding folder:

```text
data/raw/2018/2018_us.csv
data/raw/2019/2019_us.csv
data/raw/2020/2020_us.csv
data/raw/2021/2021_us.csv
data/raw/2022/2022_us.csv
```

### Step 2: Get a Census API Key

Request a free key from the [Census API key page](https://api.census.gov/data/key_signup.html). Add the key where the notebook asks for it.

### Step 3: Run the Cleaning Notebook

Open `notebooks/01_EPA_TRI_Loading_Cleaning.ipynb`.

Before running it, update the Census API key and your local MySQL connection details. Then run the notebook to load, clean, and prepare the data.

### Step 4: Set Up MySQL

Create the database:

```sql
CREATE DATABASE epa_tri_analysis;
USE epa_tri_analysis;
```

Run `sql/epa_tri_dashboard_tables.sql` to create and populate the tables used by the Tableau dashboards. The analytical queries are available in `sql/epa_tri_analysis_queries.sql`.

### Step 5: Open Tableau

Open `tableau/EPA_TRI_Analysis.twbx`. If Tableau asks for a connection, point the data sources to your local MySQL database or the corresponding extracts.

## Data Preparation and Analysis

### 1. Reviewing the Source Files

I started by inspecting the 2022 EPA file in Excel. It was a pipe-delimited file with 122 columns. That review surfaced several issues that needed to be handled before analysis:

- The file used both pounds and grams. Grams were reported for Dioxin, so those records needed unit conversion.
- The underground injection column (5.4) contained only zero values. EPA had moved this reporting area to its separate Underground Injection Control (UIC) programme after 2008.
- SIC industry code columns were almost entirely empty, while NAICS information was available.
- Release information was spread across multiple sub-columns and needed to be grouped into broader pathways for analysis.

### 2. Cleaning and Combining the Data in Python

I combined the five annual files, which contained roughly 80,000 records each. I reduced the working dataset from 122 columns to 29, keeping the fields needed for the analysis.

**Unit conversion:** There were 4,172 Dioxin records reported in grams. I converted those values to pounds using the factor `0.00220462`.

**Chemical names:** Some CAS numbers had different chemical names across reporting years because of changes in EPA terminology. I used the most frequently occurring name for each CAS number as its standard name. This reduced the number of distinct chemical names from 592 to 577.

**Release totals:** I compared the totals calculated from the individual release fields with EPA's pre-calculated total. The aggregate totals matched, although 6.07% of individual records differed by more than 1%, largely because of off-site M-code transfers. I therefore used EPA's pre-calculated total as the main release measure.

**Geographic scope:** I excluded American Samoa, Guam, the Northern Mariana Islands, Puerto Rico, and the US Virgin Islands. The county-level Census demographic join was more consistent for the 50 states and Washington, DC, so I kept the analysis within that scope.

**Census join:** I matched county records to the 2022 ACS data in two stages. First, I matched county names after removing geographic suffixes. Then I used fuzzy string matching for cases such as Alaska boroughs and Virginia independent cities. The final match rate was 98.8% (2,474 of 2,505 county records).

### 3. Analysing the Data in MySQL

I loaded three main tables into MySQL:

- `tri_facilities` — 397,316 records
- `county_demographics` — 2,505 records
- `chemical_reference` — 577 records

The SQL analysis includes eight queries covering year-over-year comparisons, joins, conditional aggregations, CTEs, `HAVING` filters, pivot-style comparisons, and corporate-level rankings.

I also created six pre-aggregated tables for Tableau: `tb_yearly`, `tb_chemical`, `tb_sector`, `tb_facility`, `tb_parent`, and `tb_county_ej`. Using these tables allowed the dashboards to work from prepared extracts rather than repeatedly running complex live queries.

### 4. Building the Tableau Dashboards

The Tableau workbook contains five dashboards:

1. **Overview** — release trends, release pathways, and leading chemicals.
2. **Facility & Sector Signals** — sector comparisons, changes around 2020, and facility locations.
3. **Environmental Justice** — county-level release burden alongside income and minority-population measures.
4. **Chemical Hazards** — release volumes for carcinogens, PBTs, and PFAS, plus leading carcinogens.
5. **Corporate Rankings** — parent-company comparisons and the relationship between facility counts and release volumes.

The workbook uses Tableau extracts built from the pre-aggregated MySQL tables.

## Key Findings

The following are the main results recorded during the analysis.

### 1. Releases Declined Between 2018 and 2022 Among the Facilities Compared

For 18,912 facilities present in both periods, the Wilcoxon signed-rank test showed a 10.7% decline in releases between 2018 and 2022 (`p` approximately 0). The comparison indicates that releases from this matched group were lower in 2022 than in 2018. It does not, on its own, establish that the pandemic caused the decline.

### 2. Metal Mining Accounted for a Large Share of Reported Releases

The analysis identified 106 Metal Mining facilities reporting 7.42 billion pounds over the five-year period, representing 44% of the releases in the comparison. The Chemicals sector, with 3,961 facilities, reported 2.50 billion pounds. Red Dog Operations in Alaska accounted for 20.4% of the reported US total in this dataset.

### 3. Lower-Income Counties Tended to Have Higher Release Burdens per Person

The county-level Spearman correlation between median household income and releases per capita was negative (`r = -0.090`, `p < 0.001`). This is a weak relationship, although it was statistically significant. The direction was negative across all ten sectors tested. Wood Products (`r = -0.317`) and Plastics & Rubber (`r = -0.308`) showed the strongest relationships. The lowest-income quartile had a median per-capita release measure 1.8 times that of the highest-income quartile.

### 4. Carcinogens Made Up a Substantial Share of Reported Releases

The analysis recorded 2.25 billion pounds of carcinogens released between 2018 and 2022, or 13.3% of total releases. Arsenic compounds accounted for 1.26 billion pounds. Plastics & Rubber had the highest carcinogen share among the sectors, at 50.3%.

### 5. PBT Chemicals Require More Than a Volume-Based Comparison

The analysis recorded 2.98 billion pounds of Persistent, Bioaccumulative, and Toxic (PBT) chemicals. Lead was the largest PBT carcinogen by reported release volume, at 56 million pounds. The decision log notes that release weight alone does not capture the different levels of toxicity or potential risk associated with individual chemicals.

### 6. Sumter County, Alabama, Stood Out in the County-Level PFAS Comparison

Sumter County had a 74.5% minority population, a median household income of $31,726, and 147,530 pounds of reported PFAS releases. It was the leading county in the analysis for PFAS releases.

### 7. Carcinogens Had Lower Median Release Amounts per Reporting Record

The Mann–Whitney test found a difference between the median release amounts for carcinogens and non-carcinogens (`p` approximately 0). The median was 26 pounds for carcinogens and 180 pounds for non-carcinogens. High-volume chemicals such as zinc, nitrates, and ammonia contributed to the larger non-carcinogen volumes. This is one reason total weight should not be treated as a direct measure of health risk.

## Data Quality, Decisions, and Limitations

I kept a decision log in `docs/decision_log.md` to record the choices made during data preparation and analysis, along with the reasons for them. It covers:

- Form-type filtering and unit conversion
- Release pathway consolidation
- Chemical name standardization using CAS numbers
- Exclusion of US territories from the county-level demographic analysis
- County-name matching using exact and fuzzy matching
- The all-zero underground injection field and the related EPA reporting change
- Comparison of calculated release totals with EPA's pre-calculated totals
- Selection of non-parametric statistical tests for skewed data

### Known Limitations

- **Connecticut:** The Census Bureau changed county geography to planning regions in 2022. Eight Connecticut county records did not have a demographic match.
- **Virginia:** Some independent cities had incomplete demographic matches. These cases are documented individually.
- **Release weight is not the same as risk:** Pounds released do not account for differences in toxicity, exposure, or environmental fate. EPA's Risk-Screening Environmental Indicators (RSEI) data would be a useful addition to a future version of this analysis.
- **County averages can hide local differences:** County-level comparisons may conceal disparities within a county. Census tract or ZIP-code-level analysis could provide a more detailed picture, where suitable data is available.

## Dashboard Screenshots

### Overview

![Overview dashboard](dashboard_images/01_Overview.png)

### Facility & Sector Signals

![Facility and Sector Signals dashboard](dashboard_images/02_Facility_Sector_Signals.png)

### Environmental Justice

![Environmental Justice dashboard](dashboard_images/03_Environmental_Justice.png)

### Chemical Hazards

![Chemical Hazards dashboard](dashboard_images/04_Chemical_Hazards.png)

### Corporate Rankings

![Corporate Rankings dashboard](dashboard_images/05_Corporate_Rankings.png)

---

## Project by

**Nagendar Varkala**

- LinkedIn: [linkedin.com/in/nagendar-varkala](https://linkedin.com/in/nagendar-varkala)
- GitHub: [github.com/Nagendar23](https://github.com/Nagendar23)
- Portfolio: [nagendar-dev.vercel.app](https://nagendar-dev.vercel.app/)
- Email: varkalanagendar777@gmail.com
