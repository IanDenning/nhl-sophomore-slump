# ============================================================
# Robustness Check — Is the goalie drop just the league trend?
#
# League-wide SV% has fallen every season since its 2015-16 peak
# (figures/league_svpct_by_season_2008_2024.png). If save
# percentages are falling everywhere, a sophomore goalie could
# "decline" without getting any worse relative to his peers.
#
# Fix: measure each goalie against the league average in each
# season, then test the change in that relative SV%:
#   adj_diff = (SV%_Y2 - league_Y2) - (SV%_Y1 - league_Y1)
#
# Also runs a Wilcoxon signed-rank test, since the full-sample
# differences fail the Shapiro-Wilk normality check (p ≈ 0.02).
#
# Coverage: MoneyPuck data runs 2008-09 to 2024-25, so goalies
# whose rookie season was before 2008-09 or whose sophomore
# season is after 2024-25 are dropped (n = 29 of 34).
#
# Inputs: data/raw/moneypuck_goalies_2008_2024.csv
#         data/processed/sophomore_slumps_goalies.csv
# ============================================================

library(tidyverse)

goalies <- read_csv("data/processed/sophomore_slumps_goalies.csv")
mp      <- read_csv("data/raw/moneypuck_goalies_2008_2024.csv")


# ── 1. League SV% by season (all situations) ─────────────────
# MoneyPuck "season" = the year the season starts (2008 = 2008-09)
league_sv <- mp |>
  filter(situation == "all") |>
  group_by(season) |>
  summarise(league_sv = 1 - sum(goals) / sum(ongoal))


# ── 2. Attach league average for rookie and sophomore season ─
goalies_adj <- goalies |>
  mutate(season_y1 = as.integer(substr(Year, 1, 4)),
         season_y2 = season_y1 + 1) |>
  left_join(league_sv, by = c("season_y1" = "season")) |>
  rename(league_sv_y1 = league_sv) |>
  left_join(league_sv, by = c("season_y2" = "season")) |>
  rename(league_sv_y2 = league_sv) |>
  filter(!is.na(league_sv_y1), !is.na(league_sv_y2)) |>
  mutate(raw_diff = SV_pct_Y2 - SV_pct_Y1,
         adj_diff = (SV_pct_Y2 - league_sv_y2) - (SV_pct_Y1 - league_sv_y1))

cat("Goalies with league data for both seasons:", nrow(goalies_adj), "\n")
cat("Mean raw SV% change:           ", round(mean(goalies_adj$raw_diff), 4), "\n")
cat("Mean league-adjusted SV% change:", round(mean(goalies_adj$adj_diff), 4), "\n")


# ── 3. Test: is the league-adjusted change different from 0? ─
t.test(goalies_adj$adj_diff)
wilcox.test(goalies_adj$adj_diff, exact = FALSE)


# ── 4. Non-parametric check on the full raw sample ───────────
wilcox.test(goalies$SV_pct_Y2, goalies$SV_pct_Y1, paired = TRUE, exact = FALSE)
