create table merged_dataset as
select 
   g.



   create view merged_vw as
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
  g."Release Year"
  
  s."Platform",
  s."Year" as "Sales Ye,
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
