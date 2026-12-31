-- 06: Q2. What share of viewing goes to English vs non-English titles?
-- SUM(SUM(...)) OVER () is a window function: it adds up the two group totals
-- to get the grand total and writes it next to each row, so we can get a percentage.
-- Result: English 62%, non-English 38%.

SELECT
  is_english,
  SUM(weekly_hours_viewed) AS total_hours,
  ROUND(SUM(weekly_hours_viewed) * 100 / SUM(SUM(weekly_hours_viewed)) OVER (), 1) AS pct_of_hours
FROM `avocado-499721.Netflix_top10.global_clean`
GROUP BY is_english;
