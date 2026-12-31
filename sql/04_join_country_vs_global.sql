-- 04: Join country and global data
-- LEFT JOIN keeps every country row. global_rank is filled only when the title
-- was also in the global Top 10 in the same week.
-- Join key: week + type + show_title + season_title (rank differs by country).

CREATE OR REPLACE TABLE `avocado-499721.Netflix_top10.country_vs_global` AS
SELECT
  c.country_name,
  c.country_iso2,
  c.week,
  c.category,
  c.show_title,
  c.season_title,
  c.weekly_rank AS country_rank,
  c.cumulative_weeks_in_top_10 AS country_weeks_in_top10,
  g.weekly_rank AS global_rank,
  g.weekly_hours_viewed AS global_hours,
  g.is_english
FROM `avocado-499721.Netflix_top10.country_weekly` AS c
LEFT JOIN `avocado-499721.Netflix_top10.global_clean` AS g
  ON c.week = g.week
  AND c.category = g.type
  AND c.show_title = g.show_title
  AND c.season_title = g.season_title
-- Two different films titled "Inheritance" charted globally in the same week,
-- and country data can't tell them apart, so these 78 rows are excluded.
WHERE NOT (c.show_title = 'Inheritance' AND c.week = '2024-06-23');

-- Check: a LEFT JOIN should return the same number of rows as the left table.
-- Result: both are 532,582.
SELECT
  (SELECT COUNT(*)
   FROM `avocado-499721.Netflix_top10.country_weekly`
   WHERE NOT (show_title = 'Inheritance' AND week = '2024-06-23')) AS country_rows,
  (SELECT COUNT(*) FROM `avocado-499721.Netflix_top10.country_vs_global`) AS joined_rows;
