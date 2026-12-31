-- 03: Cleaning view
-- Adds two columns to global_weekly:
--   type       = "Films" or "TV" (matches the category values in country_weekly, for the join)
--   is_english = TRUE for the English lists, FALSE for the non-English lists
-- A view (not a table) keeps the cleaning logic visible and in sync with the source.

CREATE OR REPLACE VIEW `avocado-499721.Netflix_top10.global_clean` AS
SELECT
  *,
  SPLIT(category, ' ')[OFFSET(0)] AS type,
  ENDS_WITH(category, '(English)') AS is_english
FROM `avocado-499721.Netflix_top10.Global_weekly`;

-- Check the view: expect 4 rows, each with 2,860 rows (11,440 / 4)
SELECT category, type, is_english, COUNT(*) AS n
FROM `avocado-499721.Netflix_top10.global_clean`
GROUP BY category, type, is_english
ORDER BY category;
