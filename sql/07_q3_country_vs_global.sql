-- 07: Q3. How closely does each country's Top 10 follow the global Top 10?
-- Two methods, so we can see how much timing affects the result.
-- Overall: 66.5% same week, 83.0% any week.

-- Method A: same week (title was a global hit in the same week)
SELECT
  country_name,
  COUNT(*) AS total_rows,
  COUNTIF(global_rank IS NOT NULL) AS also_in_global,
  ROUND(COUNTIF(global_rank IS NOT NULL) * 100 / COUNT(*), 1) AS pct_same_week
FROM `avocado-499721.Netflix_top10.country_vs_global`
GROUP BY country_name
ORDER BY pct_same_week;

-- Method B: title only (title was a global hit at any point)
-- DISTINCT keeps one row per title, so the join doesn't copy country rows.
WITH global_titles AS (
  SELECT DISTINCT type, show_title, season_title
  FROM `avocado-499721.Netflix_top10.global_clean`
)
SELECT
  c.country_name,
  COUNT(*) AS total_rows,
  COUNTIF(gt.show_title IS NOT NULL) AS ever_in_global,
  ROUND(COUNTIF(gt.show_title IS NOT NULL) * 100 / COUNT(*), 1) AS pct_title_match
FROM `avocado-499721.Netflix_top10.country_weekly` AS c
LEFT JOIN global_titles AS gt
  ON c.category = gt.type
  AND c.show_title = gt.show_title
  AND c.season_title = gt.season_title
WHERE NOT (c.show_title = 'Inheritance' AND c.week = '2024-06-23')
GROUP BY c.country_name
ORDER BY pct_title_match DESC;
