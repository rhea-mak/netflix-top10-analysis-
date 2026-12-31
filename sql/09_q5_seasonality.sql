-- 09: Q5. Are some months stronger for Top 10 viewing?
-- Average weekly hours viewed per Top 10 title, by calendar month (all years combined).
-- Hours viewed is used because weekly_views only starts in June 2023.
-- Result: films peak in December (12.6M), TV peaks in January (31.4M).

SELECT
  EXTRACT(MONTH FROM week) AS month_num,
  FORMAT_DATE('%B', week) AS month,
  type,
  ROUND(AVG(weekly_hours_viewed) / 1000000, 1) AS avg_hours_m
FROM `avocado-499721.Netflix_top10.global_clean`
GROUP BY month_num, month, type
ORDER BY month_num, type;
