-- 02: Duplicate checks
-- Group each table by its unique key and look for groups with more than one row.
-- Result: both queries return no rows, so there are 0 duplicates.

-- global_weekly: one row per week + category + rank
SELECT week, category, weekly_rank, COUNT(*) AS n
FROM `avocado-499721.Netflix_top10.Global_weekly`
GROUP BY week, category, weekly_rank
HAVING n > 1;

-- country_weekly: one row per country + week + category + rank
SELECT country_iso2, week, category, weekly_rank, COUNT(*) AS n
FROM `avocado-499721.Netflix_top10.country_weekly`
GROUP BY country_iso2, week, category, weekly_rank
HAVING n > 1;
