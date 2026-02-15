--Create the table games_df1

create table games_df1 (
  "Title" text,
  "Release Date" date,
  "Team"  text,
  "Rating" float,
  "Times Listed" bigint,
  "Number of Reviews" bigint,
  "Genres" text,
  "Summary" text,
  "Reviews" text,
  "Plays" bigint,
  "Playing" bigint,
  "Backlogs" bigint,
  "Wishlist" bigint,
  "Release Year" integer
);

select count(*) from games_df1


--Queries

--Top Rated games by user reviews 
select "Title","Rating", "Number of Reviews"
from games_df1
order by "Rating" desc, "Number of Reviews" desc
limit 10; 


--Developers with highest average rating (min 5 games)
select
  "Team",
  count(*) as games,
  round(avg("Rating")::numeric, 2) as avg_rating
from games_df1
group by "Team"
having count(*) >= 5
order by avg_rating desc, games desc
limit 10;


--Most common genres
select
  "Genres",
  count(*) as games
from games_df1
group by "Genres"
order by games desc;

--Backlog vs Wishlist (games people want but haven’t played)
select
  "Title",
  "Backlogs",
  "Wishlist",
  coalesce("Backlogs", 0) - coalesce("Wishlist", 0) as backlog_minus_wishlist
from games_df1
order by backlog_minus_wishlist desc;

--Release trend (games per year)
select
  "Release Year" as release_year,
  count(*) as games_released
from games_df1
where "Release Year" is not null
group by "Release Year"
order by "Release Year";


--Rating distribution (bucketed)
select
  rating_bucket,
  count(*) as games
from (
  select
    case
      when "Rating" >= 4.5 then '4.5-5.0'
      when "Rating" >= 4.0 then '4.0-4.49'
      when "Rating" >= 3.5 then '3.5-3.99'
      when "Rating" >= 3.0 then '3.0-3.49'
      else '<3.0'
    end as rating_bucket
  from games_df1
  where "Rating" is not null
) t
group by rating_bucket
order by
  case rating_bucket
    when '4.5-5.0' then 1
    when '4.0-4.49' then 2
    when '3.5-3.99' then 3
    when '3.0-3.49' then 4
    when '<3.0' then 5
    else 6
  end;


--the top 10 most wishlisted games
select
  "Title", "Wishlist", "Backlogs", "Plays", "Rating"
from games_df1
order by "Wishlist" desc
limit 10;


--Avg plays per genre
select
  "Genres",
  round(avg("Plays")::numeric, 2) as avg_plays,
  count(*) as games
from games_df1
where "Genres" is not null
  and "Genres" <> ''
  and "Plays" is not null
group by "Genres"
order by avg_plays desc
limit 15;

--the most productive and impactful developers
select
  "Team" as studio,
  count(*) as games_released
from games_df1
where "Team" is not null
  and "Team" <> ''
  and "Team" <> 'Unknown'
group by "Team"
order by games_released desc
limit 15;



