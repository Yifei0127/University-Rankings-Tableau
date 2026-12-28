# Did staffing keep pace with enrollment at Northeastern?

As a Northeastern graduate, I wanted to see how my university compared with U.S. institutions that started at a similar size. Across the 2020–2026 Times Higher Education (THE) editions, Northeastern added **10,048 student FTE**. Only Georgia Tech grew faster in percentage terms among 31 peers.

[View the chart](https://yifei0127.github.io/#campus) · [Download Tableau workbook](https://github.com/Yifei0127/University-Rankings-Tableau/raw/main/Campus_Growth.twbx) · [Inspect the sensitivity results](sensitivity.csv) · [Original course dashboard](dashboard.png)

![Enrollment growth and international share change by edition](enrollment.svg)

*Static redraw of the first Tableau dashboard using its default data. The workbook also includes peer and staffing views.*

## What changed?

| Measure | Northeastern, 2020 → 2026 | Change | Median peer change |
|---|---:|---:|---:|
| Full-time equivalent students | 19,575 → 29,623 | +51.33% | +4.79% |
| Students per academic staff member | 13.9 → 15.8 | +1.9 | +0.1 |
| International student share | 35% → 40% | +5 pp | 0 pp |

If reporting coverage stayed consistent, academic staffing grew more slowly than enrollment. A rising ratio can coexist with staff growth. It cannot establish a shortage, larger classes or a decline in teaching quality.

**Check the break first.** The 2024 to 2025 editions alone account for 4,960 of the 10,048 additional FTE (49.4%). Even before that jump, Northeastern had grown 13.76% since the 2020 edition, versus 1.04% among the 30 matched peers reporting in 2024. A planning team should reconcile campus coverage, reference periods and student and staff FTE definitions across those editions before using the trend for staffing forecasts.

**University cross-check.** THE generally uses academic years 2021 and 2022 for these editions. Northeastern’s [fall 2021](https://facts.northeastern.edu/2021/) and [fall 2022](https://facts.northeastern.edu/2022/) tables show graduate headcount rising from 19,528 to 22,411 (+2,883), compared with +743 undergraduates. Within graduate enrollment, international headcount rose from 10,653 to 14,383 (+3,730), while other graduate headcount fell by 847. International graduate enrollment is a plausible contributor. The fall snapshots count people, whereas THE measures full-time equivalents. They cannot identify how much of the 4,960 FTE jump came from that group.

**Where did the growth show up?** Multiplying enrollment by the rounded international share gives about 4,998 additional international FTE (29,623 × 40% − 19,575 × 35%). This estimate includes continuing students and cannot measure new admissions.

## How sensitive is the comparison?

Of 37 other U.S. schools with 15,660–23,490 student FTE in the 2020 edition, 31 matched a 2026 record by trimmed name. Unmatched names may reflect reporting gaps or renaming. No missing observation was treated as zero. The cohort is fixed by its endpoints. Each intermediate median uses available members.

| Initial size tolerance | Peers | Median growth | Median ratio change |
|---|---:|---:|---:|
| ±15% | 21 | 4.29% | +0.1 |
| **±20%** | **31** | **4.79%** | **+0.1** |
| ±25% | 37 | 4.82% | +0.1 |
| ±30% | 46 | 4.81% | −0.3 |

Requiring all seven editions leaves 29 peers in the default band and moves median growth to 5.02%. The growth gap persists. The direction of the peer ratio change depends on the band. Size matching leaves differences in funding, programs and institutional mission.

Each peer gets one vote. Calculate growth as 100 × (end / start − 1) and subtract starting ratios and shares from ending values **within each school** before taking medians. The selected school is excluded from peer statistics and included in growth rank. Share changes use percentage points.

## Reproduce the analysis

Source: course copy of `THE World University Rankings 2016-2026.csv`. The analysis uses 1,227 U.S. institution-edition observations from 2020–2026. The original global CSV is required for a full rebuild and is not included. Edition labels can differ from the underlying academic years. See THE's [2024](https://www.timeshighereducation.com/world-university-rankings-2024-table-information) and [2025](https://www.timeshighereducation.com/world-university-rankings-2025-table-information) table notes.

With R 4.5 and Node.js 24, run from the repository root:

```sh
Rscript prepare.R "THE World University Rankings 2016-2026.csv"
node build.cjs
Rscript verify.R
```

1. R parses counts and percentages and checks uniqueness, missing values and ranges.
2. [SQLite](cohort.sql) matches endpoints and ranks institutions. The Node script computes medians and writes `campus.csv` and the 12 Northeastern scenarios in [sensitivity.csv](sensitivity.csv).
3. [Independent R checks](verify.R) reconstruct 72 combinations of six universities, three starting editions and four size bands. Each starting edition defines its own peer group.

### Tableau workbook

[Campus_Growth.twbx](Campus_Growth.twbx) contains the derived data and three dashboards covering enrollment, peer comparisons and staffing. The workbook was generated programmatically. Desktop 2026.3 testing preceded a final adjustment to two legend text colors. All three dashboards rendered. On **02 Peers**, switch the size band from 20 to 30 with Northeastern and 2020 selected. Median growth should change from 4.79% to 4.81% and the median ratio change from +0.10 to −0.30. Hover over marks for school names and values. To inspect the data without Tableau, unzip the package and open `Data/campus.csv`. Filter to one Focus, Base, Band and View before aggregating. Comparison has one row per school, Trend has one per series and edition, Summary compares two groups, and Mix splits estimated FTE change.

## Project history

For our four-person ALY6070 project I designed the [Diversity & Campus Profile dashboard](dashboard.png), including the country staffing box plots and enrollment bands. The archived image shows the 2020 view. This portfolio extension revisits the question with a new U.S. peer analysis, AI-assisted code and a new workbook. The archived dashboard predates these results.

Yifei Huang · [Portfolio](https://yifei0127.github.io/#campus)
