-- summary tables fro mysql

-- Table 1:  Dashboard 1 - yearly trend
create table tb_yearly as
select year, 
	count(distinct trifd) as facilities, sum(total_releases_lbs) as total_releases_lbs, sum(air_lbs) as air_lbs, sum(water_lbs) as water_lbs, 
    sum(land_lbs) as land_lbs, sum(offsite_lbs) as offsite_lbs, 
    sum(case
		when is_carcinogen='YES' then total_releases_lbs else 0 end
    ) as carcinogen_lbs
from tri_facilities
group by year;

-- Table 2 : Top Chemicals (Dashboard 1 & 4)
create table tb_chemical as
select chemical, cas_number, is_carcinogen, is_pbt, is_pfas,
	sum(total_releases_lbs) as total_releases_lbs, count(distinct trifd) as facility_count, count(distinct state) as states_affected
from tri_facilities
group by chemical, cas_number, is_carcinogen, is_pbt, is_pfas;

-- Table 3 : Sector Summary (Dashboard 2)
create table tb_sector as 
select industry_sector, year,  count(distinct trifd) as facilities, sum(total_releases_lbs)  as total_releases_lbs, 
	sum(case
		when is_carcinogen='YES' then total_releases_lbs else 0 end
    ) as carcinogen_lbs,
    round(sum(case
		when is_carcinogen='YES' then total_releases_lbs else 0 end )
         / nullif(sum(total_releases_lbs),0)* 100, 2 ) as pct_carcinogen
from tri_facilities
group by industry_sector, year;


-- Table 4 : Top facilities (Dashboard 2 and 5)
create table tb_facility as
select trifd, facility_name, state, county, industry_sector, parent_co_name_std, latitude, longitude, sum(total_releases_lbs)  as total_releases_lbs, 
		sum(air_lbs) as air_lbs, sum(land_lbs) as land_lbs,
		sum(case
			when is_carcinogen='YES' then total_releases_lbs else 0 end
		) as carcinogen_lbs,
        count(distinct year) as years_reporting
from tri_facilities
group by trifd, facility_name, state, county, industry_sector, parent_co_name_std, latitude, longitude;


-- Table 5 : Parent Company (Dashboard 5)
create table tb_parent as 
select parent_co_name_std, count(distinct trifd) as facilities, count(distinct state) as states_present, sum(total_releases_lbs) as total_releases_lbs,
		sum(case
			when is_carcinogen='YES' then total_releases_lbs else 0 end
		) as carcinogen_lbs
from tri_facilities
group by parent_co_name_std;

-- Table 6 : County EJ (Dashboard 3) already in county_demographics
-- better we'll rename it for clarity
create table tb_county_ej as
select * from county_demographics;

-- verification
select 'tb_yearly' , count(*) from tb_yearly
union all select 'tb_chemical', count(*) from tb_chemical
union all select 'tb_sector', count(*) from tb_sector
union all select 'tb_facility', count(*) from tb_facility
union all select 'tb_parent', count(*) from tb_parent
union all select 'tb_county_ej', count(*) from tb_county_ej;
