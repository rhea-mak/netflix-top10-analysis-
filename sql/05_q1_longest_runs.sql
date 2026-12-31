-- 05: Q1. Which titles stay in the global Top 10 the longest?
-- Each title has one row per week; MAX(cumulative_weeks_in_top_10) is its total run.

-- Top 20 longest runs (global)
SELECT
  type,
  show_title,
  season_title,
  MAX(cumulative_weeks_in_top_10) AS weeks_in_top10,
  SUM(weekly_hours_viewed) AS total_hours
FROM `avocado-499721.Netflix_top10.global_clean`
GROUP BY type, show_title, season_title
ORDER BY weeks_in_top10 DESC
LIMIT 20;

-- Top 20 longest runs in one country (United Kingdom example)
SELECT
  category,
  IF(season_title = 'N/A', show_title, season_title) AS title,
  MAX(country_weeks_in_top10) AS weeks_in_top10
FROM `avocado-499721.Netflix_top10.country_vs_global`
WHERE country_name = 'United Kingdom'
GROUP BY category, title
ORDER BY weeks_in_top10 DESC
LIMIT 20;
