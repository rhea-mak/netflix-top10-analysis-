-- 08: Q4. Which titles got the most views in their first 91 days?
-- global_alltime has 40 rows: the top 10 titles in each of the 4 categories.
-- Views are shown in millions with 1 decimal place.

SELECT
  category,
  COUNT(*) AS titles,
  ROUND(SUM(views_first_91_days) / 1000000, 1) AS total_views_m,
  ROUND(AVG(views_first_91_days) / 1000000, 1) AS avg_views_m
FROM `avocado-499721.Netflix_top10.global_alltime`
GROUP BY category
ORDER BY category;
