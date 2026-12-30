# ============================================================
# Robustness Check — Is the goalie drop just the league trend?
#
# League-wide SV% has fallen every season since its 2015-16 peak
# (figures/league_svpct_by_season_2005_2026.png). If save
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
# Coverage: NHL goalie seasons 2005-06 to 2025-26, so every goalie in
# the sample has a league average for both of his seasons.
#
# Inputs: data/raw/nhl_goalie_seasons_2005_2026.csv
#         data/processed/sophomore_slumps_goalies.csv
# ============================================================

library(tidyverse)

goalies <- read_csv("data/processed/sophomore_slumps_goalies.csv")
nhl     <- read_csv("data/raw/nhl_goalie_seasons_2005_2026.csv")


# ── 1. League SV% by season ──────────────────────────────────
# Total saves / total shots, so busy goalies count for more.
# season_start = the year the season starts (2008 = 2008-09)
league_sv <- nhl |>
  group_by(season = season_start) |>
  summarise(league_sv = sum(saves) / sum(shots_against))

league_plot <- ggplot(league_sv, aes(x = season, y = league_sv)) +
  geom_line(color = "dodgerblue", linewidth = 1) +
  geom_point(color = "dodgerblue", size = 2.5) +
  scale_y_continuous(labels = scales::label_number(accuracy = 0.001)) +
  labs(title = "League-Wide Save Percentage by Season",
       subtitle = "2005-06 to 2025-26, regular season",
       x = "Season start year", y = "Save percentage",
       caption = "Data: NHL.com | By Ian Denning (@ian.n.denning)") +
  theme_minimal(base_size = 13)
ggsave("figures/league_svpct_by_season_2005_2026.png", league_plot,
       width = 9, height = 5.5, dpi = 150, bg = "white")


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

# Same test on the primary sample (30+ GP in both seasons)
goalies_adj30 <- goalies_adj |> filter(Year1_GP >= 30, Year2_GP >= 30)
cat("30+ GP sample:", nrow(goalies_adj30), "\n")
t.test(goalies_adj30$raw_diff)
t.test(goalies_adj30$adj_diff)

wilcox.test(goalies_adj$adj_diff, exact = FALSE)


# ── 4. Non-parametric check on the full raw sample ───────────
wilcox.test(goalies$SV_pct_Y2, goalies$SV_pct_Y1, paired = TRUE, exact = FALSE)
