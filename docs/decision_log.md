\# EPA TRI Environmental Justice Analysis — Decision Log



This log records the choices made during the data preparation and analysis,

along with the reasons for those choices and their effect on the project.

The entries follow the order of the work as closely as possible.



\## Project Scope

\- \*\*Date:\*\* 21/11/2026

\- \*\*Years selected:\*\* 2018, 2019, 2020, 2021, 2022

\- \*\*Reason:\*\* Covers pre-pandemic (2018–2019), pandemic disruption

&#x20; (2020), and recovery (2021–2022). Industrial activity dropped

&#x20; sharply in 2020 — this creates a natural experiment for whether

&#x20; communities with higher baseline toxic burden recovered faster

&#x20; or slower. A five-year window gives enough data to examine trends without

&#x20; being unmanageable.

\- \*\*Geographic scope:\*\* Continental US + Alaska + Hawaii

&#x20; (all US states). US territories (Puerto Rico, Guam etc.)

&#x20; TBD based on what's in the data.

\- \*\*Analytical question:\*\* Which US counties bear the highest

&#x20; industrial toxic release burden, does that burden correlate

&#x20; with lower income or higher minority population (environmental

&#x20; justice), and has it improved or worsened 2018–2022?







\## Decision #001 — Raw File Format

\- \*\*Stage:\*\* Excel Audit

\- \*\*What I found:\*\* EPA TRI Basic Data Files are comma-delimited

&#x20; CSVs with 122 columns and \~80,000 rows per year. Column headers

&#x20; include EPA form section numbers as prefixes (e.g. "51. 5.1 -

&#x20; FUGITIVE AIR") — these are display labels, not part of the

&#x20; actual data field names.

\- \*\*Decision made:\*\* Load using standard comma delimiter. Strip numeric

&#x20; prefixes from column names during Python cleaning for readability.

\- \*\*Result:\*\* All pandas loads use default sep=','



\## Decision #002 — Unit of Measure Standardization

\- \*\*Stage:\*\* Excel Audit

\- \*\*What I found:\*\* Only 2 unit values exist — Pounds and Grams.

&#x20; Unlike FAERS (18 UOM values) or EDGAR (14 currencies), this is

&#x20; a simple two-way conversion.

\- \*\*Decision made:\*\* Convert all Grams values to Pounds by multiplying

&#x20; by 0.00220462. Create a single standardized 'releases\_lbs'

&#x20; column. Drop original unit column after conversion.

\- \*\*Reason:\*\* All cross-facility and cross-chemical comparisons

&#x20; require a single consistent unit. Pounds is the TRI standard

&#x20; unit and what EPA uses in all published statistics.

\- \*\*Result:\*\* This left one consistent numeric column for release quantities.



\## Decision #003 — US Territories Scope

\- \*\*Stage:\*\* Excel Audit

\- \*\*What I found:\*\* 56 state codes include 5 US territories

&#x20; (AS, GU, MP, PR, VI) plus DC. Territories are legally required

&#x20; to report to TRI the same as states.

\- \*\*Options considered:\*\*

&#x20; A) Include all 56 — maximizes coverage, includes PR which

&#x20;    has well-documented environmental justice concerns

&#x20; B) 50 states + DC only — cleaner Census demographic join

&#x20;    (Census has strong state-level coverage)

&#x20; C) 50 states + DC + PR — PR has the most data and strongest

&#x20;    environmental justice story of the territories

\- \*\*Decision made:\*\* Option B — 50 states + DC.

\- \*\*Reason:\*\* Census demographic data joins most reliably at the

&#x20; county level for the 50 states + DC. Territory demographic

&#x20; data requires separate Census sources with different geographic

&#x20; coding. Territories are documented as excluded scope, not an

&#x20; oversight.

\- \*\*Result:\*\* Filter ST NOT IN ('AS', 'GU', 'MP', 'PR', 'VI')



\## Decision #004 — SIC Columns Dropped

\- \*\*Stage:\*\* Excel Audit

\- \*\*What I found:\*\* Columns PRIMARY SIC, SIC 2, SIC 3, SIC 4

&#x20; are blank in 80,040 of 80,041 rows (99.9%+ empty). EPA

&#x20; transitioned from SIC to NAICS industry classification —

&#x20; SIC columns exist for legacy compatibility only.

\- \*\*Decision made:\*\* Drop all SIC columns. Use NAICS codes for

&#x20; industry classification. Also drop HORIZONTAL DATUM

&#x20; (99.9%+ empty — GPS precision metadata not needed for

&#x20; county-level analysis).

\- \*\*Result:\*\* Column count reduced. Industry analysis uses

&#x20; NAICS codes.



\## Decision #005 — Extreme Release Outlier (327M lbs)

\- \*\*Stage:\*\* Excel Audit

\- \*\*What I found:\*\* Maximum TOTAL RELEASES = 327,375,324 lbs

&#x20; from a single facility in a single year. This is not an error

&#x20; — large coal plants and mining operations legitimately report

&#x20; hundreds of millions of pounds of certain chemicals (fly ash,

&#x20; wastewater). TRI records the amount released; it does not directly measure how toxic that amount is.

\- \*\*Decision made:\*\* Keep the value as-is. Document it. Add a

&#x20; 'toxicity-weighted' analysis later that accounts for how

&#x20; dangerous each pound actually is (using EPA's risk-screening

&#x20; environmental indicators — RSEI scores if available).

\- \*\*Reason:\*\* Dropping the outlier would misrepresent reality.

&#x20; However, raw pounds alone are misleading — 327M lbs of

&#x20; nitrogen (low toxicity) is less concerning than 1,000 lbs

&#x20; of dioxin (extremely high toxicity). Both raw and

&#x20; toxicity-weighted metrics will be computed.

\- \*\*Result:\*\* Two analysis tracks — raw pounds and

&#x20; toxicity-adjusted where data permits.





\## Decision #006 — Release Pathway Consolidation

\- \*\*Stage:\*\* Excel Audit

\- \*\*What I found:\*\* 14 separate release quantity columns

&#x20; covering sub-categories of 5 main pathways. EPA also provides

&#x20; pre-computed ON-SITE RELEASE TOTAL (col 65) and TOTAL RELEASES

&#x20; (col 107) as validation totals.

\- \*\*Decision made:\*\* Consolidate into 5 clean pathway columns:

&#x20; - air\_lbs = 5.1 FUGITIVE AIR + 5.2 STACK AIR

&#x20; - water\_lbs = 5.3 WATER

&#x20; - underground\_lbs = 5.4 UNDERGROUND (all sub-classes)

&#x20; - land\_lbs = 5.5.1 through 5.5.4 (all land disposal types)

&#x20; - offsite\_lbs = 6.1 POTW + 6.2 and all off-site transfer cols

&#x20; - total\_onsite\_lbs = air + water + underground + land

&#x20;   (cross-check against EPA's column 65)

&#x20; - total\_releases\_lbs = onsite + offsite

&#x20;   (cross-check against EPA's column 107)

\- \*\*Reason:\*\* Sub-categories add analytical complexity without

&#x20; proportional value for county-level environmental justice

&#x20; analysis. The 5-pathway structure matches how EPA itself

&#x20; reports TRI summary statistics publicly.

\- \*\*Validation:\*\* Our computed totals will be compared against

&#x20; EPA's pre-computed totals — any significant discrepancy

&#x20; flags a cleaning error.

\- \*\*Result:\*\* 14 raw columns → 7 clean numeric columns.



\## Decision #007 — Industry Classification: NAICS + Sector

\- \*\*Stage:\*\* Excel Audit

\- \*\*What I found:\*\* Two industry classification systems

&#x20; available: INDUSTRY SECTOR (col 23, readable text, \~33

&#x20; categories) and PRIMARY NAICS (col 30, 6-digit numeric,

&#x20; standard federal classification). Up to 6 NAICS codes

&#x20; per facility (PRIMARY + 5 secondary).

\- \*\*Decision made:\*\* Use INDUSTRY SECTOR as the primary grouping

&#x20; variable for visualization and sector-level analysis

&#x20; (readable, 33 categories is the right granularity for

&#x20; charts). Use PRIMARY NAICS as a secondary variable for

&#x20; statistical modeling and Census crosswalks (NAICS is the

&#x20; standard for government data joins).

\- \*\*Reason:\*\* INDUSTRY SECTOR is pre-cleaned readable text —

&#x20; no decoding needed. PRIMARY NAICS enables joining with

&#x20; other federal datasets that use NAICS codes. Both are

&#x20; kept — they serve different analytical purposes.

\- \*\*Result:\*\* sector and primary\_naics both retained as

&#x20; separate columns in cleaned dataset.



\## Decision #008 — Column Selection (122 → 37)

\- \*\*Stage:\*\* Python — Initial load

\- \*\*What we kept:\*\* 37 columns covering facility identity,

&#x20; geography, industry classification, chemical properties,

&#x20; release quantities by pathway, and EPA pre-computed totals.

\- \*\*What we dropped and why:\*\*

&#x20; - SIC 1-6: 99.9% empty — EPA moved to NAICS

&#x20; - HORIZONTAL DATUM: 99.9% empty — GPS precision not needed

&#x20; - M-code columns (69-105): Off-site waste management

&#x20;   sub-codes (recycling, treatment, energy recovery) —

&#x20;   not environmental releases; use pre-computed

&#x20;   OFF-SITE RELEASE TOTAL instead

&#x20; - Section 8 columns (108-119): Waste management tracking

&#x20;   — supplementary data beyond scope

&#x20; - NAICS 2-6, SIC 2-6: Secondary classification codes —

&#x20;   PRIMARY NAICS sufficient for industry analysis

&#x20; - Parent co DB nums, Foreign parent co info: Internal

&#x20;   database IDs not needed for analysis

&#x20; - FRS ID, SRS ID, DOC\_CTRL\_NUM: EPA internal system IDs

&#x20;   — TRIFD and CAS# are sufficient unique identifiers

&#x20; - BIA, TRIBE: Tribal land indicators — very sparse and

&#x20;   outside scope of county-level analysis

&#x20; - TRI CHEMICAL/COMPOUND ID: Redundant with CAS#

&#x20; - ELEMENTAL METAL INCLUDED, CLEAN AIR ACT CHEMICAL,

&#x20;   METAL CATEGORY, FORM TYPE: Supplementary chemical

&#x20;   metadata beyond scope

\- \*\*Validation approach:\*\* Keep EPA's pre-computed

&#x20; ON-SITE RELEASE TOTAL and TOTAL RELEASES columns

&#x20; to cross-validate our own computed pathway totals.

\- \*\*Result:\*\* This reduced the column count by about 70% while retaining all

&#x20; data needed for environmental justice analysis.





\## Decision #009 — Unit Conversion: Grams to Pounds

\- \*\*Stage:\*\* Python Cleaning

\- \*\*What I found:\*\* Two unit values — Pounds (majority) and

&#x20; Grams (small minority). Need to identify which chemicals

&#x20; are reported in grams and why.

\- \*\*Decision made:\*\* Multiply all release quantity columns by

&#x20; 0.00220462 for grams rows. Set unit\_of\_measure = 'Pounds'

&#x20; for all rows after conversion. All subsequent analysis

&#x20; uses pounds as the single unit.

\- \*\*Why grams exist:\*\* Certain extremely toxic chemicals

&#x20; (dioxins, persistent bioaccumulative toxics) are released

&#x20; in such small quantities that reporting in pounds would

&#x20; give meaningless small decimals. EPA allows grams reporting

&#x20; for these chemicals.

\- \*\*Result:\*\* I normalized all 12 release quantity columns

&#x20; to pounds. Using one unit makes direct cross-chemical

&#x20; and cross-facility comparison.



\## Decision #010 — Pathway Consolidation and Validation

\- \*\*Stage:\*\* Python Cleaning

\- \*\*What I did:\*\* Summed individual pathway sub-columns

&#x20; into 5 consolidated pathway columns: air\_lbs, water\_lbs,

&#x20; underground\_lbs, land\_lbs, offsite\_lbs. Computed

&#x20; total\_onsite\_computed and total\_releases\_computed.

\- \*\*Validation:\*\* Cross-checked our computed totals against

&#x20; EPA's pre-computed ON-SITE RELEASE TOTAL and TOTAL RELEASES

&#x20; columns. Differences near zero confirm no calculation errors.

\- \*\*Result:\*\* 12 raw pathway columns → 7 clean analysis

&#x20; columns. EPA pre-computed columns retained as validation

&#x20; reference but excluded from primary analysis.





\## Decision #011 — Use EPA Pre-computed Total as Primary Release Metric

\- \*\*Stage:\*\* Python — Validation

\- \*\*What I found:\*\* Our computed total\_releases\_computed matches

&#x20; EPA's total\_releases\_reported exactly at the aggregate level

&#x20; (0.0000% difference). However, 6.07% of individual rows show

&#x20; >1% discrepancy. Root cause: off-site-heavy facilities

&#x20; (particularly large industrial plants sending waste off-site

&#x20; for disposal) have their off-site releases distributed across

&#x20; M-code transfer columns (cols 69-105) that we dropped during

&#x20; column selection. Our offsite\_lbs only captures the aggregate

&#x20; OFF-SITE RELEASE TOTAL column, which does not perfectly

&#x20; reconstruct EPA's calculation for all facilities.

\- \*\*Decision made:\*\* Use EPA's pre-computed total\_releases\_reported

&#x20; as the PRIMARY metric for all ranking, mapping, and

&#x20; environmental justice analysis. Use our pathway columns

&#x20; (air\_lbs, water\_lbs, land\_lbs, underground\_lbs) only for

&#x20; pathway-specific breakdowns where on-site calculations

&#x20; are unaffected by the M-code issue.

\- \*\*Why this is correct:\*\* EPA's pre-computed totals are the

&#x20; official, audited figures. Using them for primary analysis

&#x20; is more defensible than using our reconstructed totals,

&#x20; especially for high-stakes environmental justice findings.

\- \*\*Result:\*\* total\_releases\_reported = primary analysis column.

&#x20; Pathway columns = secondary breakdown only.



\## Decision #012 — Chemical Name Standardization via CAS#

\- \*\*Stage:\*\* Python — Chemical cleaning

\- \*\*What I found:\*\* 15 CAS numbers map to multiple chemical

&#x20; names across years. Example: CAS# N495 appears as both

&#x20; "Nickel compounds" (3,064 rows) and "Nickel And Nickel

&#x20; Compounds" (2,506 rows). Same pattern for Lead, Manganese,

&#x20; Chromium compound naming conventions — EPA updated their

&#x20; official chemical names between years, creating apparent

&#x20; duplicates.

\- \*\*Decision made:\*\* For each CAS#, assign a single canonical

&#x20; chemical name = the most frequently used name across all

&#x20; 5 years. Apply this canonical name to all rows with that

&#x20; CAS#, replacing inconsistent historical names.

\- \*\*Why CAS# is the right key:\*\* CAS (Chemical Abstracts

&#x20; Service) registry numbers are the globally recognized,

&#x20; immutable identifier for chemical substances. Same CAS# =

&#x20; definitively same chemical regardless of naming convention.

\- \*\*Result:\*\* This prevents artificial splits in chemical-level

&#x20; aggregations. Lead analysis will correctly consolidate

&#x20; "Lead", "Lead compounds", and "Lead And Lead Compounds"

&#x20; into one entry per facility.





\## Decision #013 — Underground Release Column: All Zeros

\- \*\*Stage:\*\* Python — Validation

\- \*\*What I found:\*\* underground\_release (5.4 - UNDERGROUND)

&#x20; = 0.0 across all 397,316 rows in all 5 years. Confirmed

&#x20; against raw 2022 source file — genuinely all zeros at

&#x20; source level, not a loading or processing error.

\- \*\*Reason:\*\* EPA's TRI instruction manual notes that Class I

&#x20; underground injection well reporting was substantially

&#x20; reclassified to the separate Underground Injection Control

&#x20; (UIC) program after 2008. The column is retained in TRI

&#x20; data files for legacy compatibility but no facilities

&#x20; report non-zero underground injection values in 2018–2022.

\- \*\*Decision made:\*\* Retain the column as-is (all zeros). Do not

&#x20; attempt to impute or supplement with UIC data — that would

&#x20; require a separate data source and join logic outside the

&#x20; current project scope. Document as a known limitation:

&#x20; underground injection releases are not captured in this

&#x20; analysis.

\- \*\*Result:\*\* Environmental release analysis covers 4 pathways

&#x20; (air, water, land, off-site) rather than 5. Underground

&#x20; injection excluded with documented reason.



\## Decision #014 — County Name Special Characters Retained

\- \*\*Stage:\*\* Python — Geographic cleaning

\- \*\*What I found:\*\* 1,550 unique county names include

&#x20; legitimate special formats: hyphenated (MIAMI-DADE),

&#x20; parish designations (ST. CHARLES PARISH), independent

&#x20; cities (BALTIMORE (CITY), RICHMOND (CITY)),

&#x20; apostrophes (PRINCE GEORGE'S), and Alaska census

&#x20; areas (VALDEZ-CORDOVA CENSUS AREA).

\- \*\*Decision made:\*\* Retain these names as-is after title case

&#x20; conversion. These match Census Bureau geographic

&#x20; designations and are required for accurate

&#x20; county-level demographic joins in the next stage.

\- \*\*Reason:\*\* Normalizing these (e.g. removing "(CITY)")

&#x20; would cause mismatches against Census data which

&#x20; also uses these exact designations. The special

&#x20; characters are meaningful geographic identifiers,

&#x20; not data entry errors.

\- \*\*Result:\*\* County join with Census data will require

&#x20; careful fuzzy matching for edge cases.









\## Statistical Finding #001 — Year-over-Year Decline is Real

\- \*\*Test:\*\* Wilcoxon signed-rank (paired, non-parametric)

\- \*\*Why non-parametric:\*\* Release volumes are extremely

&#x20; right-skewed (Red Dog Operations alone = 20% of all releases).

&#x20; Parametric t-test would be inappropriate.

\- \*\*Finding:\*\* Releases declined significantly from 2018 to 2022

&#x20; among the same 18,912 facilities (p≈0, -10.69%). This confirms

&#x20; the visual trend is statistically real, not random variation.

\- \*\*Nuance:\*\* Total decline does not guarantee distributional

&#x20; improvement — concentration effects require the Census

&#x20; demographic join to evaluate properly.



\## Statistical Finding #002 — Carcinogen Volume Paradox

\- \*\*Test:\*\* Mann-Whitney U (two independent groups)

\- \*\*Finding:\*\* Non-carcinogenic chemicals are released in

&#x20; statistically higher volumes than carcinogenic ones (p≈0).

&#x20; At first this looks counterintuitive, but it is explained by the chemical

&#x20; composition of top releases: Zinc, Nitrates, Ammonia

&#x20; (non-carcinogens) dominate by mass. Carcinogens are

&#x20; released in smaller quantities but carry disproportionate

&#x20; public health risk per pound — directly motivating

&#x20; toxicity-weighted analysis.

\- \*\*Implication:\*\* Raw pounds is a misleading metric for

&#x20; public health risk. Volume-only rankings overstate

&#x20; mining chemical burden and understate carcinogen burden.



\## Statistical Finding #003 — Sector is a Strong Predictor

\- \*\*Test:\*\* Kruskal-Wallis H-test (8 sectors)

\- \*\*Finding:\*\* H=12,604, p≈0. Release volume distributions

&#x20; differ significantly across sectors — Plastics \& Rubber

&#x20; median 603 lbs vs Nonmetallic Mineral Products 0.7 lbs

&#x20; (861x difference). Industry sector is the strongest

&#x20; structural predictor of local toxic burden.





\## Decision #015 — County Name Join Strategy

\- \*\*Stage:\*\* Python — Census Demographic Join

\- \*\*What I found:\*\* Direct join on uppercase county name

&#x20; achieved 95.0% match (2,374/2,499 counties). Remaining

&#x20; 125 unmatched were almost entirely Alaska geographic units

&#x20; (Borough, Census Area, Municipality) where TRI retains

&#x20; the geographic type suffix but Census strips it during

&#x20; our cleaning step.

\- \*\*Decision made:\*\* Two-stage join strategy:

&#x20; 1. Strip geographic type suffixes (County, Parish, Borough,

&#x20;    Census Area, Municipality, City) from TRI county names

&#x20;    before joining — same as Census cleaning already did

&#x20; 2. Apply fuzzy string matching (difflib, cutoff=0.75) for

&#x20;    remaining unmatched after suffix stripping

\- \*\*Why cutoff=0.75:\*\* High enough to avoid false matches

&#x20; between similarly-named counties in the same state

&#x20; (e.g. "Wayne" vs "Warren"), low enough to catch

&#x20; truncated names (TRI truncates long county names

&#x20; at a character limit).

\- \*\*Result:\*\* The match rate improved from 95.0%, with a target of at least 97%.

&#x20; I logged every fuzzy match for manual review.







\## Decision #016 — Unmatched Counties Retained as Missing

\- \*\*Stage:\*\* Python — Census Demographic Join

\- \*\*Final match rate:\*\* 98.8% (2,474/2,505 counties)

\- \*\*Unmatched 31 counties — three explainable categories:\*\*

&#x20; 1. Connecticut (8): CT abolished county government in 1960.

&#x20;    2022 ACS reclassified CT counties as "planning regions" —

&#x20;    names and boundaries no longer match TRI's county fields.

&#x20;    Genuinely unresolvable without a separate CT-specific

&#x20;    crosswalk table.

&#x20; 2. Virginia independent cities (20): 38 Virginia cities are

&#x20;    legally independent from any county — Census treats each

&#x20;    as a county-equivalent with its own FIPS code. TRI uses

&#x20;    the city name without a consistent county equivalent.

&#x20;    Fuzzy matching rescued 10 of 30 (Hampton, Newport News,

&#x20;    Virginia Beach, Harrisonburg, Harrisonburg, Falls Church,

&#x20;    Newport News, Buena Vista, Colonial Heights, Newport News).

&#x20; 3. Other special cases (3): Baltimore City (MD),

&#x20;    St. Louis City (MO), Carson City (NV) — independent

&#x20;    cities; St. Croix Island (WI) — island facility with

&#x20;    non-standard county reporting.

\- \*\*Decision made:\*\* Retain these 31 as null demographic values.

&#x20; They represent 1.2% of county-level observations. Their

&#x20; release data is fully intact — only the demographic

&#x20; join fields (income, minority %, poverty) are missing.

&#x20; These counties are excluded from the environmental

&#x20; justice correlation analysis but included in all

&#x20; release-volume analyses.

\- \*\*Result:\*\* 2,474 counties with full TRI + demographic

&#x20; data for environmental justice analysis.





\## Statistical Finding #004 — Environmental Justice: Income

\- \*\*Test:\*\* Spearman correlation, n=2,473 counties

\- \*\*Finding:\*\* r=-0.0898, p<0.001 — statistically significant

&#x20; negative correlation between median household income and

&#x20; log(releases per capita). Lower-income counties bear higher

&#x20; toxic release burdens per resident.

\- \*\*Effect size:\*\* Weak (|r|<0.1) but consistent and significant.

&#x20; The overall relationship is weak partly because extreme outliers

&#x20; (mining counties with high incomes AND high releases) that

&#x20; compress the correlation estimate. When analyzed by sector,

&#x20; all 10 sectors show negative r (range: -0.067 to -0.317),

&#x20; confirming the EJ pattern is systemic, not sector-specific.

\- \*\*Important analytical note:\*\* Mean-based quartile analysis

&#x20; shows Q4 (highest income) has the highest average releases

&#x20; per capita (1,225.83 lbs) — driven by a single outlier

&#x20; (Northwest Arctic Borough: 450,228 lbs/capita, mining).

&#x20; The median-based comparison shows Q4 counties have the

&#x20; LOWEST median releases per capita (4.35 lbs) — consistent

&#x20; with the Spearman finding. Mean vs. median distinction is

&#x20; critical when data has extreme outliers.



\## Statistical Finding #005 — Environmental Justice: Race/Ethnicity

\- \*\*Test:\*\* Spearman correlation, n=2,473 counties

\- \*\*Finding:\*\* r=+0.0399, p=0.047 — statistically significant

&#x20; positive correlation between minority population percentage

&#x20; and log(releases per capita). Counties with higher minority

&#x20; populations bear slightly higher toxic release burdens.

\- \*\*Effect size:\*\* Very weak (|r|<0.05). The relationship is

&#x20; real but modest at the county level — county-level analysis

&#x20; masks finer-grained within-county disparities that would

&#x20; likely show stronger effects at the ZIP code or Census

&#x20; tract level (beyond current project scope).



\## Statistical Finding #006 — Sector-Level EJ Pattern is Systemic

\- \*\*Finding:\*\* Every one of the top 10 sectors shows negative

&#x20; Spearman correlation between county income and releases per

&#x20; capita. Wood Products (r=-0.317) and Plastics \& Rubber

&#x20; (r=-0.308) are strongest. All 10 significant at p<0.05;

&#x20; 9 of 10 at p<0.001.

\- \*\*Significance:\*\* This cross-sector consistency is the

&#x20; strongest evidence of a systemic environmental justice

&#x20; pattern in the dataset. No single industry is "responsible"

&#x20; for the disparity — it appears across the entire industrial

&#x20; economy, suggesting structural, not coincidental,

&#x20; co-location of industrial facilities with lower-income

&#x20; communities.





\## SQL Finding #001 — Plastics \& Rubber Carcinogen Dominance

\- 50.34% of all Plastics \& Rubber sector releases are

&#x20; confirmed carcinogens — highest carcinogen share of any

&#x20; sector. Hazardous Waste at 27.11% is second.



\## SQL Finding #002 — Sumter County EJ Signal

\- Sumter County, AL: 74.51% minority, $31,726 median income,

&#x20; 6,794 lbs/capita toxic releases, 147,530 lbs PFAS releases.

&#x20; Appears in top rankings for both total burden AND PFAS

&#x20; specifically — the clearest single-county EJ case study.



\## SQL Finding #003 — DoD as a Top Polluter

\- US Department of Defense: 309 facilities, 145M lbs total

&#x20; releases 2018-2022. Federal facilities are subject to TRI

&#x20; reporting but face different regulatory enforcement than

&#x20; private facilities — a documented limitation of TRI's

&#x20; enforcement framework.

