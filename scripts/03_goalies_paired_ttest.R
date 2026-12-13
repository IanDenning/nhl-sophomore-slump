# ============================================================
# Sophomore Slump Study — Goalies
# Paired t-test: save percentage, rookie season vs. sophomore season
# Input: data/processed/sophomore_slumps_goalies.csv
#
# Three samples, matching the figures in figures/:
#   1. Full sample
#   2. Excluding Alex Nedeljkovic (15 GP in his sophomore season)
#   3. Goalies with 30+ GP in both seasons
# ============================================================

library(tidyverse)

goalies <- read_csv("data/processed/sophomore_slumps_goalies.csv") |>
  mutate(Diff = SV_pct_Y2 - SV_pct_Y1)

goalies_no_ned <- goalies |> filter(Player != "Alex Nedeljkovic")
goalies_gp30   <- goalies |> filter(Year1_GP >= 30, Year2_GP >= 30)


# ── Hypotheses ───────────────────────────────────────────────
# H0: μ_d = 0  (no difference in SV% between rookie and sophomore year)
# HA: μ_d ≠ 0  (there is a difference — two-sided)


# ── Helper: normality check + paired t-test for one sample ──
run_goalie_test <- function(df, label) {
  cat("\n==============================================\n")
  cat(label, "— n =", nrow(df), "\n")
  cat("==============================================\n")

  hist(df$Diff,
       main = paste0("Distribution of SV% Differences - ", label, " (Y2 - Y1)"),
       xlab = "SV% Difference (Sophomore Season - Rookie Season)",
       col = "dodgerblue")
  qqnorm(df$Diff, main = paste0("QQ Plot of SV% Differences - ", label))
  qqline(df$Diff, col = "red")

  print(shapiro.test(df$Diff))
  print(t.test(df$SV_pct_Y2, df$SV_pct_Y1, paired = TRUE))

  cat("Mean rookie SV%:   ", round(mean(df$SV_pct_Y1), 4), "\n")
  cat("Mean sophomore SV%:", round(mean(df$SV_pct_Y2), 4), "\n")
  cat("Mean difference:   ", round(mean(df$Diff), 4), "\n")
  cat("SD of differences: ", round(sd(df$Diff), 4), "\n")
}

run_goalie_test(goalies,        "Full Sample")
run_goalie_test(goalies_no_ned, "Excluding Nedeljkovic")
run_goalie_test(goalies_gp30,   "30+ GP Both Seasons")
