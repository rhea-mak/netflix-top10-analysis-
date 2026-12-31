# Netflix Top 10: What Makes a Hit, and Does the World Watch the Same?

An analysis of Netflix's official weekly Top 10 data (July 2021 to December 2026) using **BigQuery SQL** and **Tableau Public**. 

**Interactive dashboard:** [Netflix Top 10 Analysis on Tableau Public](https://public.tableau.com/views/NetflixAnalysis_17983055391000/Doestheworldwatchthesame?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

![Dashboard preview](<img width="872" height="632" alt="image" src="https://github.com/user-attachments/assets/f387097f-a916-4835-a53c-3f0f26aa4d69" />
)

---

## Key findings

1. **Most titles are short-lived, but TV lasts longer.** The median title stays in the global Top 10 for just 2 weeks. TV seasons average 3.09 weeks against 2.46 for films, and 28% of TV seasons last 4+ weeks compared with 17% of films. The longest run of all is a film: *KPop Demon Hunters* (69 weeks).
2. **Non-English titles take 38% of global Top 10 viewing hours.** They are a major part of what the world watches, led by series such as *Squid Game*, whose 3 seasons make up about half of all non-English TV views on Netflix's all-time list.
3. **Countries watch the same hits, but not at the same time.** On average, 66.5% of a country's Top 10 matches the global Top 10 in the same week, rising to 83.0% when timing is removed as a parameter. Japan and South Korea follow the global chart least; India, Pakistan and Bangladesh watch mostly global hits, just in different weeks.

## Recommendations

1. **Time big releases around the viewing peaks.** Films get the most hours per title in December and TV in January, with the lowest months in September (films) and August (TV). Holding major launches for late in the year gives them the strongest window.
2. **Plan regional marketing around timing, not just content.** South Asian markets pick up global hits later (52–57% same-week vs 84–88% any-week match), so promotion there could run longer. Japan and South Korea have the least overlap with the global chart and are the strongest case for a local content strategy.
3. **Keep investing in non-English content, especially films.** Non-English titles already take 38% of hours, and non-English TV nearly matches English TV on the all-time list (1.19B vs 1.36B views). Non-English films lag further behind English films (0.84B vs 1.79B views), which suggests room to grow.

---

## Data

Official data from [Netflix Top 10](https://www.netflix.com/tudum/top10) (Downloads → Lists), converted to CSV and loaded into BigQuery.

| Table | Rows | What it contains |
|---|---|---|
| `global_weekly` | 11,440 | Global Top 10 each week, split into Films (English), Films (Non-English), TV (English), TV (Non-English), with hours viewed, views and runtime |
| `country_weekly` | 532,660 | Top 10 Films and TV for 94 countries each week (ranks only, no viewing figures) |
| `global_alltime` | 40 | Netflix's most popular titles ever, measured by views in their first 91 days |

**Period:** 4 July 2021 to 20 December 2026 (286 weeks).

## Tools

- **BigQuery** (free sandbox): data checks, cleaning view, join and analysis queries
- **Tableau Public**: charts and dashboard
- **Google Docs**: a step-by-step log of every query, result and decision ([methodology log](docs/methodology.pdf))

---

## Method

### 1. Data quality checks
- **Nulls:** `weekly_views` and `runtime` are empty in the same 4,080 rows (36%), all before 18 June 2023, when Netflix started publishing views. Long-term analysis therefore uses `weekly_hours_viewed`, which is complete.
- **Duplicates:** each table grouped by its unique key (`week + category + weekly_rank`, plus `country_iso2` for countries). No duplicates.

### 2. Cleaning view
The global table uses categories like "Films (English)", while the country table only has "Films" or "TV". A view, `global_clean`, adds a `type` column (Films / TV) and an `is_english` flag so the two tables can be joined and language can be analysed.

### 3. Joining country and global data
`country_weekly` was LEFT JOINed to `global_clean` on `week + type + show_title + season_title` and saved as the table `country_vs_global`.

**Issue found:** the join returned 78 more rows than the country table. Two different films called *Inheritance* (one English, one non-English) were in the global Top 10 in the same week (2024-06-23), and the country table can't tell them apart. These 78 rows were excluded, and the row count then matched exactly (532,582).

**Lesson:** unique rows don't guarantee a safe join. Check that the join key is unique, and always compare row counts before and after a join.

### 4. Checking results
Every Tableau chart was checked against its SQL result (e.g. status bar totals and averages matching the query output).

---

## Analysis

### Q1. Which titles stay in the global Top 10 the longest?

| Type | Titles | Average weeks | Median weeks | Longest run | Lasted 1 week | Lasted 4+ weeks |
|---|---|---|---|---|---|---|
| Films | 2,320 | 2.46 | 2 | 69 (*KPop Demon Hunters*) | 37.1% | 16.8% |
| TV | 1,849 | 3.09 | 2 | 32 (*Squid Game: Season 1*) | 31.8% | 28.2% |

- A Tableau LOD expression (`{ FIXED [Type], [Title] : MAX([Cumulative Weeks In Top 10]) }`) turns weekly rows into one value per title.
- A country version with a dropdown shows the longest runs in each country. In the UK, *KPop Demon Hunters* leads (45 weeks), followed by *Ms. Rachel: Season 1* (43 weeks), and several Christmas films build up weeks by returning every December.
- A KPI tile on the dashboard ("Films drop out faster") shows the share of titles gone after 1 week: **Films 37.1%** vs **TV 31.8%**. It uses the calculated field `COUNTD(IF [weeks per title] = 1 THEN [Title] END) / COUNTD([Title])`, which counts titles whose whole run was 1 week and divides by all titles, and it updates with the dashboard's Date range filter.

![Longest runs](images/q1_longest_runs.png)
![Films vs TV](images/q1_films_vs_tv.png)

### Q2. What share of viewing goes to English vs non-English titles?

| Language | Hours viewed | Share |
|---|---|---|
| English | 124.3B | 62% |
| Non-English | 76.2B | 38% |

Uses a window function, `SUM(SUM(weekly_hours_viewed)) OVER ()`, to get each group's share of the grand total.

![English vs non-English](images/q2_english_share.png)

### Q3. How closely does each country's Top 10 follow the global Top 10?

Two matching methods were compared:
- **Same week:** was the title in the global Top 10 in the same week?
- **Any week:** was the title ever in the global Top 10?

| Country | Same week | Any week | Difference |
|---|---|---|---|
| Japan | 27.1% | 46.0% | +18.9 |
| South Korea | 35.7% | 56.8% | +21.1 |
| India | 51.9% | 84.2% | +32.3 |
| United Kingdom | 58.8% | 76.1% | +17.3 |
| Portugal | 80.7% | 93.1% | +12.4 |
| **All countries** | **66.5%** | **83.0%** | **+16.5** |

- Timing matters: about 1 in 6 country Top 10 rows is a global hit that charted at a different time.
- Films spread between countries more slowly than TV (+20.1 vs +12.8 points).
- The data shows where a title charted, not where it was made, so this does not measure "local" titles.

![Same week map](images/q3_same_week_map.png)
![Any week map](images/q3_any_week_map.png)

### Q4. Which titles got the most views in their first 91 days?

| Category | Total views | Average per title |
|---|---|---|
| Films (English) | 1,789.9M | 179.0M |
| Films (Non-English) | 842.4M | 84.2M |
| TV (English) | 1,357.0M | 135.7M |
| TV (Non-English) | 1,194.2M | 119.4M |

- *KPop Demon Hunters* is the most-viewed title of all (325.1M views), ahead of *Squid Game: Season 1* (265.2M) and *Wednesday: Season 1* (252.1M).
- Films and TV reach similar audiences overall (2.63B vs 2.55B views).

![All-time films](images/q4_alltime_films.png)
![All-time TV](images/q4_alltime_tv.png)

### Q5. Are some months stronger for Top 10 viewing?

Average weekly hours viewed per Top 10 title, all years combined:

| | Peak month | Lowest month |
|---|---|---|
| Films | December (12.6M) | September (9.1M) |
| TV | January (31.4M) | August (20.1M) |

TV collects more hours than films every month because seasons are longer, so the shape of each line matters more than the gap between them.

![Seasonality](images/q5_seasonality.png)

---

## Limitations

- **Views start in June 2023:** trends from 2021 use hours viewed, which favours longer titles.
- **Where a title charted, not where it was made:** the data has no country of origin or original language for country charts.
- **Excluded rows:** 78 *Inheritance* rows (2024-06-23). Russia has only 35 weeks of data.
- **Uneven months:** the data starts in July 2021 and ends on 20 December 2026, so January to June have one year less data and December 2026 is incomplete.
- **All-time list:** only 40 titles, some released before the weekly data starts. These figures are never combined with weekly figures.

## Next steps

- **Decay analysis:** how quickly viewing falls after a title's debut week (needs window functions such as `FIRST_VALUE`).
- **What drives the December peak:** check which titles are behind it, e.g. holiday films vs big new releases.
- **UK spotlight:** compare the UK with the US, India and South Korea in more detail.

---

## Repository structure

```
netflix-top10-analysis/
├── README.md
├── sql/
│   ├── 01_null_checks.sql
│   ├── 02_duplicates_check.sql
│   ├── 03_create_global_clean_view.sql
│   ├── 04_join_country_vs_global.sql
│   ├── 05_q1_longest_runs.sql
│   ├── 06_q2_english_share.sql
│   ├── 07_q3_country_vs_global.sql
│   ├── 08_q4_alltime_views.sql
│   └── 09_q5_seasonality.sql
├── images/
│   └── (dashboard and chart screenshots)
└── docs/
    └── methodology.pdf   (full step-by-step log)
```

## About me

I'm moving from Customer Success (SaaS) into data analytics. This project combines SQL, data validation and dashboard design with the business framing I used every day with clients: turning data into decisions.

[LinkedIn](ADD-LINKEDIN-LINK-HERE)
