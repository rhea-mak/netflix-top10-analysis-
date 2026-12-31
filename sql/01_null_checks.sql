-- 01: Null checks
-- Count missing values in every column of both source tables.
-- Finding: weekly_views and runtime are null in the same 4,080 rows (36%),
-- all before 18 June 2023, when Netflix started publishing these figures.

-- 1. Nulls per column in global_weekly
SELECT
  COUNTIF(week IS NULL) AS week,
  COUNTIF(category IS NULL) AS category,
  COUNTIF(weekly_rank IS NULL) AS weekly_rank,
  COUNTIF(show_title IS NULL) AS show_title,
  COUNTIF(season_title IS NULL) AS season_title,
  COUNTIF(weekly_hours_viewed IS NULL) AS hours_viewed,
  COUNTIF(runtime IS NULL) AS runtime,
  COUNTIF(weekly_views IS NULL) AS weekly_views,
  COUNTIF(cumulative_weeks_in_top_10 IS NULL) AS cumulative
FROM `avocado-499721.Netflix_top10.Global_weekly`;

-- 2. Do the weekly_views and runtime nulls occur in the same rows?
SELECT
  COUNT(*) AS total_rows,
  COUNTIF(weekly_views IS NULL) AS weekly_views_null,
  COUNTIF(runtime IS NULL) AS runtime_null,
  COUNTIF(weekly_views IS NULL AND runtime IS NULL) AS both_null,
  COUNTIF(weekly_views IS NULL AND runtime IS NOT NULL) AS only_weekly_views_null,
  COUNTIF(weekly_views IS NOT NULL AND runtime IS NULL) AS only_runtime_null
FROM `avocado-499721.Netflix_top10.Global_weekly`;

-- 3. Are the nulls spread across all categories?
SELECT
  category,
  COUNT(*) AS total_rows,
  COUNTIF(weekly_views IS NULL) AS null_rows
FROM `avocado-499721.Netflix_top10.Global_weekly`
GROUP BY category
ORDER BY category;

-- 4. Do the nulls stop at a certain date?
SELECT
  EXTRACT(YEAR FROM week) AS year,
  COUNT(*) AS total_rows,
  COUNTIF(weekly_views IS NULL) AS null_rows,
  ROUND(COUNTIF(weekly_views IS NULL) / COUNT(*) * 100, 1) AS pct_null
FROM `avocado-499721.Netflix_top10.Global_weekly`
GROUP BY year
ORDER BY year;

-- 5. Nulls per column in country_weekly (result: none)
SELECT
  COUNTIF(country_name IS NULL) AS country_name,
  COUNTIF(country_iso2 IS NULL) AS country_iso2,
  COUNTIF(week IS NULL) AS week,
  COUNTIF(category IS NULL) AS category,
  COUNTIF(weekly_rank IS NULL) AS weekly_rank,
  COUNTIF(show_title IS NULL) AS show_title,
  COUNTIF(season_title IS NULL) AS season_title,
  COUNTIF(cumulative_weeks_in_top_10 IS NULL) AS cumulative
FROM `avocado-499721.Netflix_top10.country_weekly`;
