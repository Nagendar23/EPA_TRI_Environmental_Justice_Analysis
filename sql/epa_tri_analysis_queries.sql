create database epa_tri_analysis;

use epa_tri_analysis;

-- Table 1: Main facility-chemical release records(tri_facilities)
create table tri_facilities(
	year INT,
    trifd VARCHAR(20),
    facility_name VARCHAR(200),
    city VARCHAR(100),
    county  VARCHAR(100),
    state VARCHAR(5),
    zip INT,
    latitude FLOAT,
    longitude FLOAT,
    parent_co_name_std VARCHAR(200),
    federal_facility VARCHAR(5),
    industry_sector_code INT,
    industry_sector VARCHAR(100),
    primary_naics BIGINT,
    chemical VARCHAR(200),
    cas_number VARCHAR(20),
    classification VARCHAR(50),
    is_metal VARCHAR(5),
    is_carcinogen VARCHAR(5),
    is_pbt VARCHAR(5),
    is_pfas VARCHAR(5),
    air_lbs FLOAT,
    water_lbs FLOAT,
    underground_lbs FLOAT,
    land_lbs  FLOAT,
    offsite_lbs FLOAT,
    total_releases_lbs FLOAT,
    one_time_release FLOAT,
    production_ratio FLOAT
);


-- Table 2 : County-level aggregated releases + Census demographics (county_demographics)
create table county_demographics(
	state VARCHAR(5),
    county VARCHAR(100),
    total_releases_lbs FLOAT,
    total_facilities INT,
    carcinogen_lbs FLOAT,
    air_lbs  FLOAT,
    water_lbs  FLOAT,
    land_lbs FLOAT,
    years_reporting INT,
    releases_per_facility FLOAT,
    pct_carcinogen FLOAT,
    total_population FLOAT,
    median_household_income FLOAT,
    pct_minority FLOAT,
    pct_below_poverty  FLOAT,
    pop_black  FLOAT,
    pop_hispanic FLOAT,
    pop_asian FLOAT,
    pop_white  FLOAT,
    pop_below_poverty FLOAT,
    releases_per_capita FLOAT
);

-- Table 3: Chemical reference lookup
create table chemical_reference(
	chemical VARCHAR(200),
    cas_number VARCHAR(20),
    classification VARCHAR(50),
    is_metal VARCHAR(5),
    is_carcinogen VARCHAR(5),
    is_pbt VARCHAR(5),
    is_pfas VARCHAR(5)
);

show tables;


-- there are some issues when connecting the sql wiht python so made this changes
ALTER TABLE chemical_reference
MODIFY COLUMN chemical VARCHAR(500);

ALTER TABLE chemical_reference
MODIFY COLUMN chemical VARCHAR(1000);   -- did this because got error size of data when importing tabls

SET GLOBAL local_infile = 1;   -- allowing local_infile=True
SHOW GLOBAL VARIABLES LIKE 'local_infile'; 

SELECT COUNT(*) FROM tri_facilities;
SELECT COUNT(*) FROM county_demographics;
SELECT COUNT(*) FROM chemical_reference;
-- -----------------------------------------------------------------------------

--  Better first add the "indexes' because it will help to make the query faster

-- tri_facilities indexes (most joined columns)
alter table tri_facilities
	add index idx_state (state),
    add index idx_county (county),
    add index idx_year (year),
    add index idx_chemical (chemical(50)),
    add index idx_trifd (trifd),
    add index idx_sector (industry_sector(50)),
    add index idx_carc (is_carcinogen);
    
-- county_demographics indexes
alter table county_demographics
	add index idx_cd_state (state),
    add index idx_cd_county (county(50));

-- chemical_references indexes
alter table chemical_reference
	add index idx_cr_cas (cas_number),
    add index idx_cr_chem (chemical(50));
    
-- --------------------------------------------------------------------------------------------------------
--                                         QUERIES

-- 1.  Year-over-year trend with % change (window function)
-- for each year what were total releases and how did they change vs the prior year
with yearly_releases as (
	select year, sum(total_releases_lbs) as total_releases
    from tri_facilities
    group by year
),
yearly_comparision as(
	select year, total_releases, 
		lag(total_releases) over(order by year) as previous_year_releases
from yearly_releases
)
select year, total_releases, previous_year_releases,	
    round( (total_releases - previous_year_releases) / nullif(previous_year_releases,0) * 100,2 ) as change_pct 
from yearly_comparision
order by year;


-- 2. Top 10 facilities by total releases with their sector and county
-- which facilities released the most across all 5 years combined, and what sector and county are they in?
select facility_name, industry_sector, county, sum(total_releases_lbs) as total_releases
from tri_facilities
group by  facility_name, industry_sector, county
order by total_releases desc
limit 10;


-- 3. Carcinogen release share by industry sector 
-- for each sector with more than 1,000 total reports, what percentage of their releases were confirmed carcinogens? Show only sectors where carcinogen share exceeds 5%.
select tf.industry_sector, count(*) as total_reports, sum(tf.total_releases_lbs) as total_releases,
		sum(case 
			when cr.is_carcinogen='YES' 
            then tf.total_releases_lbs
            else 0
            end ) as carcinogen_releases,
		round(sum(case
			when cr.is_carcinogen='YES'
            then tf.total_releases_lbs
            else 0
            end
            ) / nullif(sum(tf.total_releases_lbs),0) *100,
            2
            ) as carcinogen_percentage
from tri_facilities tf
join chemical_reference cr
	on tf.cas_number = cr.cas_number
group by tf.industry_sector
having count(*) > 1000 and carcinogen_percentage > 5;


-- 4. County-level environmental justice ranking (JOIN with demographics)
-- list the top 20 counties by releases per capita, showing their minority percentage and median income alongside
with county_ranking as (
	select d.state, d.county, d.total_releases_lbs, d.total_population, d.releases_per_capita, d.pct_minority, d.median_household_income

from county_demographics d
inner join(
	select distinct state, county
    from tri_facilities )t
on d.state = t.state and d.county=t.county
where d.total_population >0
)
select state, county, total_releases_lbs, total_population, releases_per_capita, pct_minority, median_household_income,
		rank() over(order by releases_per_capita desc) as release_rank
from county_ranking
order by releases_per_capita desc
limit 20;

-- 5. Running cumulative releases by year (CTE + window function)
-- show cumulative total releases year by year from 2018 to 2022.  (CTE, SUM() OVER(ORDER BY year))

with yearly_releases as(
	select year, sum(total_releases_lbs) as total_releases
    from tri_facilities
    group by year
)
select year, total_releases, 
	sum(total_releases) over(order by year) as cumulative_releases
from yearly_releases
order by year;


-- 6. COVID impact by sector (pivot-style conditional aggregation)
-- for each sector, show total releases in 2019 (pre-COVID), 2020 (COVID year), and the % change — ordered by biggest drop.
with sector_releases as (
select industry_sector, 
		sum(case
			when year='2019' then total_releases_lbs
            else 0
            end 
        )as releases_2019,
        sum(
			case
				when year='2020' then total_releases_lbs
                else 0
                end
        ) as releases_2020
from tri_facilities
group by industry_sector
)
select industry_sector, releases_2019, releases_2020, 
	        round((releases_2020 - releases_2019) / nullif(releases_2019, 0) * 100,2 ) as percentage_change
from sector_releases
order by percentage_change asc
limit 20;

-- 7. Parent company rankings (most polluting corporations)
-- which parent companies are responsible for the most total releases across all their facilities and years? Show facility count alongside.
select parent_co_name_std, sum(total_releases_lbs) as total_releases, count(distinct trifd) as facility_count 
from tri_facilities
where parent_co_name_std is not null
group by parent_co_name_std
order by total_releases desc;

-- 8. PFAS and PBT chemical hotspots (multi-join signal query)
-- which counties have the highest releases of PFAS chemicals specifically, joined with their demographic profile — showing whether PFAS burden falls on higher or lower income communities.
select cd.state, cd.county, 
		sum(case
				when cr.is_pfas = 'YES' then tf.total_releases_lbs
                else 0
                end
            ) as pfas_releases,
		sum(case
				when cr.is_pbt = 'YES' then tf.total_releases_lbs
                else 0 
                end
        ) as pbt_releases,
        cd.median_household_income, cd.pct_minority, cd.pct_below_poverty, cd.total_population
            
from tri_facilities tf
join county_demographics cd
	on tf.state = cd.state and tf.county = cd.county
join chemical_reference cr
	on tf.cas_number = cr.cas_number
group by cd.state, cd.county, cd.median_household_income, cd.pct_minority, cd.pct_below_poverty, cd.total_population
having pfas_releases > 0
order by pfas_releases desc
limit 20;

