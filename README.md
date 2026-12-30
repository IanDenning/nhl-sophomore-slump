# Is the NHL Sophomore Slump Real?

Testing one of hockey's oldest narratives with 20 seasons of Calder Trophy candidates (2005-06 to 2025-26), using paired t-tests.

**[Read the full paper (PDF)](reports/sophomore_slumps_paper.pdf)**

**Ian Denning** · Built in R

---

## The Question

Every year, broadcasters warn that last season's breakout rookie is due for a "sophomore slump." Is that a real, measurable drop in performance, or a story we tell after the fact?

## Key Findings

| Group | Sample | Rookie | Sophomore | Change | Paired t-test |
|---|---|---|---|---|---|
| **Skaters** (points per game) | 99 | 0.696 | 0.698 | +0.002 | p = 0.94 — **no slump** |
| **Goalies** (save %) | 29 | .914 | .908 | −.007 | p < 0.001 — **real drop** |

- **Skaters do not slump.** Top Calder vote-getters produce almost exactly the same points per game in their second season.
- **Goalies do.** Save percentage falls by about 7 points (.007) on average (primary analysis: goalies with 30+ GP in both seasons, t = −3.99, df = 28). The drop holds in the full sample (n = 34) and when Alex Nedeljkovic (15 sophomore GP) is removed (n = 33).
- **It matters on the scoreboard.** For a goalie facing an average workload (~1,360 shots on goal, among goalies with 30+ GP), a .007 drop is about **9 extra goals allowed per season**. Across the 2025-26 standings, goal differential explains 86% of the variance in wins (R² = 0.856).

![League-wide save percentage by season](figures/league_svpct_by_season_2005_2026.png)

### Robustness: is it just the league trend?

League-wide save percentage has fallen every season since its 2015-16 peak (chart above), so a goalie could "decline" without getting worse relative to his peers. To check this, each goalie's save percentage was measured against the league average in each season. The drop barely changes (−.0068 raw vs. −.0068 league-adjusted, p < 0.001, n = 29). Because the full-sample goalie differences are not normally distributed (Shapiro-Wilk p = 0.02), a Wilcoxon signed-rank test was also run, and it agrees (p < 0.001).

## Data

| File | Description | Source |
|---|---|---|
| `data/processed/sophomore_slumps_skaters.csv` | Top 5 Calder vote-getters (skaters) per season, rookie and sophomore stats | Hockey-Reference Calder voting; season stats entered by hand |
| `data/processed/sophomore_slumps_goalies.csv` | All goalies receiving Calder votes, rookie and sophomore SV% | Hockey-Reference Calder voting; season stats entered by hand |
| `data/raw/nhl_goalie_seasons_2005_2026.csv` | Goalie-season shots, saves and goals against, 2005-06 to 2025-26 | NHL.com |
| `data/raw/nhl_standings_2025_26.csv` | Final 2025-26 regular-season standings | NHL.com |

**Sample rules**
- **Seasons:** 2005-06 onward, the first season under the hard salary cap.
- **Skaters:** the top 5 skaters by Calder votes each season (goalies are removed first, so every season contributes exactly 5). Players needed 40+ GP in both seasons, matching the CBA's accrued-season definition. Olli Määttä (2013-14, 20 sophomore GP) was removed, leaving 99. Gabriel Landeskog (36 sophomore GP) was kept as a noted exception.
- **Goalies:** every goalie who received at least one Calder vote, since so few appear on the ballot (34). Mike Smith, Robin Lehner and Jacob Markström were excluded for too few games. The primary analysis uses goalies with 30+ GP in both seasons (n = 29), the CBA's goalie threshold and the only goalie sample that passes the normality check.

## Methods

1. **Paired t-tests** compare each player's sophomore season with his own rookie season, so differences in talent between players cancel out.
2. **Normality checks** (histograms, QQ plots, Shapiro-Wilk) on the paired differences. See `figures/`.
3. **Sensitivity analysis** for goalies: full sample, excluding Nedeljkovic, and 30+ GP in both seasons.
4. **Practical significance:** the save-percentage drop is converted into goals allowed using average shots on goal faced.
5. **Robustness:** league-adjusted save percentage and a Wilcoxon signed-rank test.

## How to Run

1. Clone the repo and open `nhl-sophomore-slump.Rproj` in RStudio. This sets the working directory automatically.
2. Install packages: `install.packages("tidyverse")`
3. Run the scripts in order:

| Script | What it does |
|---|---|
| `scripts/01_clean_calder_data.R` | Builds the data-entry templates from the raw Calder ballots* |
| `scripts/02_skaters_paired_ttest.R` | Skater analysis |
| `scripts/03_goalies_paired_ttest.R` | Goalie analysis (all three samples) |
| `scripts/04_goalie_goals_allowed.R` | Save % → goals allowed, and wins vs. goal differential |
| `scripts/05_goalie_league_adjusted.R` | League-adjusted robustness check |

\*Script 01 needs the raw Calder voting tables (`data/raw/calder_voting_skaters.csv` and `calder_voting_goalies.csv`), which are not included. Scripts 02–05 run from the included data.

## Repository Structure

```
nhl-sophomore-slump/
├── data/
│   ├── raw/          # NHL.com source files
│   └── processed/    # Final analysis datasets
├── scripts/          # Numbered R scripts, run in order
├── figures/          # Charts and diagnostic plots
└── reports/          # Final paper
```

## Corrections (December 2026)

The paper PDF still shows the original numbers. No conclusion changes.

- **Extra goals allowed: about 9, not 13.** The first version used a shot total that also counted missed shots (~1,905 per season). Save percentage is based on shots on goal (~1,362).
- **Brad Boyes, 2006-07:** corrected to his full season (81 GP, 46 points). Only his games before a mid-season trade had been entered. The skater p-value moves from 0.944 to 0.935.
- **Data source:** league save percentage and shot volume now come from NHL.com and cover all 34 goalies.

## Limitations

- Goalie samples are small (29–34), so the size of the drop is less certain than its direction.
- Points per game undervalues defensemen and ignores changes in ice time and deployment, though each player is only compared with himself.
- Three shortened seasons (2012-13, 2019-20, 2020-21) are kept as observed, not scaled to 82 games.
- See Section 5 of the paper for the full discussion.

---

*Data from [Hockey-Reference](https://www.hockey-reference.com) and NHL.com.*
