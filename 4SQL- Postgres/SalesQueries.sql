--Create the table sales_clean

create table sales_df1 (
  "Rank" integer,
  "Name" varchar(255),
  "Platform" varchar(50),
  "Year" integer,
  "Genre" varchar(100) ,
  "Publisher" varchar(150),
  "NA_Sales" float,
  "EU_Sales" float,
  "JP_Sales" float,
  "Other_Sales" float,
  "Global_Sales" float
);

select count(*) from sales_df1

select * from sales_df1
limit 10;




--Queries

-- Which region generates the most game sales
select region, total_sales
from (
  select 'NA_Sales' as region, sum("NA_Sales") as total_sales from sales_df1
  union all
  select 'EU_Sales', sum("EU_Sales") from sales_df1
  union all
  select 'JP_Sales', sum("JP_Sales") from sales_df1
  union all
  select 'Other_Sales', sum("Other_Sales") from sales_df1
) t
order by total_sales desc;


--Best selling platform 
select
  "Platform",
  round(sum("Global_Sales")::numeric, 2) as total_global_sales
from sales_df1
where "Platform" is not null
group by "Platform"
order by total_global_sales desc;

--the trend of game releases and sales over years
with releases as (
  select "Release Year"::int as year, count(*) as games_released
  from games_df1
  where "Release Year" is not null
  group by "Release Year"::int
),
sales as (
  select "Year"::int as year, sum("Global_Sales") as total_global_sales
  from sales_df1
  where "Year" is not null
  group by "Year"::int
)
select
  coalesce(r.year, s.year) as year,
  coalesce(r.games_released, 0) as games_released,
  round(coalesce(s.total_global_sales, 0)::numeric, 2) as total_global_sales
from releases r
full join sales s using (year)
order by year;


-- the top publishers by sales
select
  "Publisher",
  round(sum("Global_Sales")::numeric, 2) as total_global_sales
from sales_df1
where "Publisher" is not null
  and "Publisher" <> ''
group by "Publisher"
order by total_global_sales desc
limit 10;


--the top 10 best-sellers globally by games
select
  "Name",
  round(sum("Global_Sales")::numeric, 2) as total_global_sales
from sales_df1
where "Name" is not null
group by "Name"
order by total_global_sales desc
limit 10;


--regional sales compare for specific platforms
select
  "Platform",
  round(sum("NA_Sales")::numeric, 2) as na_sales,
  round(sum("EU_Sales")::numeric, 2) as eu_sales,
  round(sum("JP_Sales")::numeric, 2) as jp_sales,
  round(sum("Other_Sales")::numeric, 2) as other_sales,
  round(sum("Global_Sales")::numeric, 2) as global_sales
from sales_df1
group by "Platform"
order by global_sales desc;

--the market evolved by platform over time
with top_platforms as (
  select "Platform"
  from sales_df1
  group by "Platform"
  order by sum("Global_Sales") desc
  limit 10
)
select
  "Year"::int as year,
  "Platform",
  round(sum("Global_Sales")::numeric, 2) as global_sales
from sales_df1
where "Year" is not null
  and "Platform" in (select "Platform" from top_platforms)
group by "Year"::int, "Platform"
order by year, "Platform" ;


-- the regional genre preferences?
select
  "Genre",
  round(sum("NA_Sales")::numeric, 2) as na_sales,
  round(sum("EU_Sales")::numeric, 2) as eu_sales,
  round(sum("JP_Sales")::numeric, 2) as jp_sales,
  round(sum("Other_Sales")::numeric, 2) as other_sales,
  round(sum("Global_Sales")::numeric, 2) as global_sales
from sales_df1
where "Genre" is not null and "Genre" <> ''
group by "Genre"
order by global_sales desc;


---the yearly sales change per region
with yearly as (
  select
    "Year"::int as year,
    sum("NA_Sales") as na_sales,
    sum("EU_Sales") as eu_sales,
    sum("JP_Sales") as jp_sales,
    sum("Other_Sales") as other_sales
  from sales_df1
  where "Year" is not null
  group by "Year"::int
)
select
  year,

  round(na_sales::numeric, 2) as na_sales,
  round((na_sales - lag(na_sales) over (order by year))::numeric, 2) as na_yoy_change,

  round(eu_sales::numeric, 2) as eu_sales,
  round((eu_sales - lag(eu_sales) over (order by year))::numeric, 2) as eu_yoy_change,

  round(jp_sales::numeric, 2) as jp_sales,
  round((jp_sales - lag(jp_sales) over (order by year))::numeric, 2) as jp_yoy_change,

  round(other_sales::numeric, 2) as other_sales,
  round((other_sales - lag(other_sales) over (order by year))::numeric, 2) as other_yoy_change

from yearly
order by year;


---the average sales per publisher
select
  "Publisher",
  round(avg("Global_Sales")::numeric, 2) as avg_global_sales,
  count(*) as games
from sales_df1
where "Publisher" is not null
  and "Publisher" <> ''
group by "Publisher"
order by avg_global_sales desc;


-- the top 5 best-selling games per platform
with game_sales as (
  select
    "Platform",
    "Name",
    sum("Global_Sales") as total_global_sales
  from sales_df1
  where "Platform" is not null and "Name" is not null
  group by "Platform", "Name"
),
ranked as (
  select
    "Platform",
    "Name",
    total_global_sales,
    dense_rank() over (
      partition by "Platform"
      order by total_global_sales desc
    ) as rnk
  from game_sales
)
select
  "Platform",
  "Name",
  round(total_global_sales::numeric, 2) as total_global_sales
from ranked
where rnk <= 5
order by "Platform", total_global_sales desc;



