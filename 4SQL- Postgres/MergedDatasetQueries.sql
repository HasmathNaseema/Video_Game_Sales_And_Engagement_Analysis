

---CREATE MERGED DATASET TABLE 

   create table merged_dataset as
select
  g."Title",
  g."Release Date",
  g."Team",
  g."Rating",
  g."Times Listed",
  g."Number of Reviews",
  g."Genres",
  g."Summary",
  g."Reviews",
  g."Plays",
  g."Playing",
  g."Backlogs",
  g."Wishlist",
  g."Release Year",
  
  s."Platform",
  s."Year",
  s."NA_Sales",
  s."EU_Sales",
  s."JP_Sales",
  s."Other_Sales",
  s."Global_Sales",
  s."Publisher",
  s."Genre" as "Sales Genre"
from games_df1 g
join sales_df1 s
  on g."Title" = s."Name";


select count(*) from merged_dataset;

select * from merged_dataset 
limit 10;



----Business Queries  (merged_dataset)

----Top 10 Best-Selling Games (Global)
select
  "Title",
  "Platform",
  "Global_Sales",
  "NA_Sales",
  "EU_Sales",
  "JP_Sales",
  "Other_Sales"
from merged_dataset
order by "Global_Sales" desc
limit 10;



--Genre Generates the Most Global Sales
select
  "Genres",
   round(sum("Global_Sales")::numeric, 3) as total_global_sales
from merged_dataset
group by "Genres"
order by total_global_sales desc
limit 10;


--Platform Generates the Most Global Sales
select
  "Platform",
  round(sum("Global_Sales")::numeric, 3) as total_global_sales,
  count(*) as game_count
from merged_dataset
group by "Platform"
order by total_global_sales desc
limit 10;


----Does Higher Rating Lead to Higher Sales? (Rating Buckets)
select
  case
    when "Rating" >= 4.5 then '4.5 - 5.0'
    when "Rating" >= 4.0 then '4.0 - 4.49'
    when "Rating" >= 3.5 then '3.5 - 3.99'
    when "Rating" >= 3.0 then '3.0 - 3.49'
    else '< 3.0'
  end as rating_bucket,
  count(*) as games,
  round(avg("Global_Sales")::numeric, 3) as avg_global_sales,
  round(sum("Global_Sales")::numeric, 3) as total_global_sales
from merged_dataset
group by 1
order by avg_global_sales desc;



--Regional Mix: Which Region Contributes Most?
select
  round(sum("NA_Sales")::numeric, 3) as NA_Total,
  round(sum("EU_Sales")::numeric, 3) as EU_Total,
  round(sum("JP_Sales")::numeric, 3) as JP_Total,
  round(sum("Other_Sales")::numeric, 3) as Other_Total
from merged_dataset;


--Genre + Platform Best Combos

select
  "Platform",
  "Genres",
  count(*) as games,
  round(sum("Global_Sales")::numeric, 3) as total_global_sales,
  round(avg("Rating")::numeric, 3) as avg_rating
from merged_dataset
group by "Platform", "Genres"
order by total_global_sales desc
limit 15;


--High-rated but low sales (Hidden Gems)
select
  "Title",
  "Platform",
  "Rating",
  round("Global_Sales"::numeric, 3) as global_sales,
  "Plays",
  "Wishlist"
from merged_dataset
where "Rating" >= 4.3
  and "Global_Sales" <= 1
order by "Rating" desc, "Plays" desc
limit 20;


---Regional sales heatmap base (Genre x Region totals)
select
  "Genres",
  round(sum("NA_Sales")::numeric, 3) as na_total,
  round(sum("EU_Sales")::numeric, 3) as eu_total,
  round(sum("JP_Sales")::numeric, 3) as jp_total,
  round(sum("Other_Sales")::numeric, 3) as other_total
from merged_dataset
group by "Genres"
order by (sum("NA_Sales") + sum("EU_Sales") + sum("JP_Sales") + sum("Other_Sales")) desc;

