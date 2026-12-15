# 07_explore.R  (Prompts 6.2 and 6.4: compute the answers to the exploration plan)
# One summary table per sub-question of documentation/eda_plan.md, plus the correlation matrix.
# Numbers only: no charts here (09_figures.R draws them) and no data are changed.
# Every share and average comes with the count of flights behind it; groups under 30 flights are flagged.
# Reads:  data/processed/san_flights_clean.rds
# Writes: output/tables/07_q01 ... 07_q12 (csv), output/tables/07_correlation_matrix.csv,
#         output/tables/07_correlation_pairs.csv, output/tables/07_key_numbers.csv
# Packages: tidyverse
suppressPackageStartupMessages(library(tidyverse))
source("scripts/00_style.R")
options(width = 200, pillar.sigfig = 4)

d   <- readRDS("data/processed/san_flights_clean.rds") %>%
  mutate(airline = factor(airline_labels[airline_group], levels = airline_labels))
arr <- d %>% filter(status == "Arrived")          # flights with an arrival delay
mod <- d %>% filter(model_row == 1)               # arrived and with a prior-month record
stopifnot(nrow(d) == 102287, nrow(arr) == 100627, nrow(mod) == 65812)

key <- tibble()                                   # headline numbers, collected for the reports
keep <- function(name, value, n, note = "") key <<- bind_rows(key, tibble(name = name, value = value, n = n, note = note))
out <- function(x, file) { write_csv(x, file.path("output/tables", file)); cat("\n==", file, "==\n"); print(x, n = 80); invisible(x) }
# Standard summary of a group of arrived flights
late_summary <- function(g) g %>%
  summarise(flights = n(), late_flights = sum(ArrDel15), late_share = mean(ArrDel15),
            median_delay_min = median(ArrDelay), mean_delay_min = mean(ArrDelay), .groups = "drop") %>%
  mutate(fewer_than_30 = flights < 30)

# ---- Q1. Distribution of the arrival delay ----
q1a <- arr %>% summarise(flights = n(), mean_min = mean(ArrDelay), sd_min = sd(ArrDelay), min_min = min(ArrDelay),
                         p25_min = quantile(ArrDelay, .25), median_min = median(ArrDelay), p75_min = quantile(ArrDelay, .75),
                         p90_min = quantile(ArrDelay, .90), p99_min = quantile(ArrDelay, .99), max_min = max(ArrDelay),
                         late_flights = sum(ArrDel15), late_share = mean(ArrDel15),
                         late30_flights = sum(arr_late30), late30_share = mean(arr_late30))
out(q1a, "07_q01_delay_summary.csv")
band_levels <- c("Early (before schedule)", "0 to 14 min late", "15 to 29 min late", "30 to 59 min late",
                 "60 to 119 min late", "120+ min late")
q1b <- arr %>%
  mutate(delay_band = factor(case_when(ArrDelay < 0 ~ band_levels[1], ArrDelay < 15 ~ band_levels[2], ArrDelay < 30 ~ band_levels[3],
                                       ArrDelay < 60 ~ band_levels[4], ArrDelay < 120 ~ band_levels[5], TRUE ~ band_levels[6]),
                             levels = band_levels)) %>%
  count(delay_band, name = "flights") %>% mutate(share = flights / sum(flights))
out(q1b, "07_q01_delay_bands.csv")
keep("arrived_flights", nrow(arr), nrow(arr)); keep("late_share_overall", q1a$late_share, nrow(arr))
keep("median_delay_min", q1a$median_min, nrow(arr)); keep("mean_delay_min", q1a$mean_min, nrow(arr))
keep("early_share", q1b$share[1], nrow(arr), "arrived before the scheduled time")

# ---- Q2. Late flights: how late, and the cause the airline reported ----
late <- arr %>% filter(ArrDel15 == 1)
stopifnot(!any(is.na(late$CarrierDelay)))
q2a <- late %>% summarise(late_flights = n(), median_delay_min = median(ArrDelay), mean_delay_min = mean(ArrDelay),
                          p75_min = quantile(ArrDelay, .75), p90_min = quantile(ArrDelay, .90),
                          share_60_plus = mean(ArrDelay >= 60), share_120_plus = mean(ArrDelay >= 120))
out(q2a, "07_q02_late_flights_summary.csv")
cause_long <- late %>%
  select(dep_block, all_of(names(cause_labels))) %>%
  pivot_longer(-dep_block, names_to = "cause", values_to = "minutes") %>%
  mutate(cause = factor(cause_labels[cause], levels = cause_labels))
q2b <- cause_long %>% group_by(cause) %>%
  summarise(late_flights = n(), flights_with_this_cause = sum(minutes > 0), delay_minutes = sum(minutes), .groups = "drop") %>%
  mutate(share_of_minutes = delay_minutes / sum(delay_minutes))
out(q2b, "07_q02_causes_overall.csv")
q2c <- cause_long %>% group_by(dep_block, cause) %>%
  summarise(late_flights = n(), delay_minutes = sum(minutes), .groups = "drop_last") %>%
  mutate(share_of_minutes = delay_minutes / sum(delay_minutes)) %>% ungroup()
out(q2c, "07_q02_causes_by_block.csv")
keep("late_flights", nrow(late), nrow(late)); keep("late_median_delay_min", q2a$median_delay_min, nrow(late))
keep("late_mean_delay_min", q2a$mean_delay_min, nrow(late))
keep("cause_share_late_aircraft", q2b$share_of_minutes[q2b$cause == "Late-arriving aircraft"], nrow(late), "share of reported delay minutes")

# ---- Q3. Scheduled departure hour ----
q3 <- arr %>% group_by(dep_hour) %>% late_summary() %>% mutate(hour_label = hour_label(dep_hour), .after = dep_hour)
out(q3, "07_q03_by_hour.csv")
q3b <- arr %>% group_by(dep_block) %>% late_summary()
out(q3b, "07_q03_by_block.csv")

# ---- Q4. Airline ----
q4 <- arr %>% group_by(airline_group, airline) %>% late_summary() %>% arrange(desc(late_share))
out(q4, "07_q04_by_airline.csv")

# ---- Q5. Month, and day-to-day variation within a month ----
q5 <- arr %>% group_by(month_label) %>% late_summary()
out(q5, "07_q05_by_month.csv")
daily <- arr %>% group_by(flight_date, month_label) %>%
  summarise(flights = n(), late_flights = sum(ArrDel15), late_share = mean(ArrDel15), mean_delay_min = mean(ArrDelay), .groups = "drop")
write_csv(daily, "output/tables/07_q05_daily.csv")
q5b <- daily %>% group_by(month_label) %>%
  summarise(days = n(), lowest_daily_share = min(late_share), median_daily_share = median(late_share),
            highest_daily_share = max(late_share), days_over_40pct = sum(late_share > 0.40), .groups = "drop")
out(q5b, "07_q05_daily_by_month.csv")
cat("\nDays in the year:", nrow(daily), " days with more than 40% of flights late:", sum(daily$late_share > 0.40),
    " worst day:", format(daily$flight_date[which.max(daily$late_share)]), pct(max(daily$late_share)),
    "(", daily$flights[which.max(daily$late_share)], "flights )\n")
keep("days_over_40pct_late", sum(daily$late_share > 0.40), nrow(daily), "days of 365")

# ---- Q6. Day of the week ----
q6 <- arr %>% group_by(weekday) %>% late_summary()
out(q6, "07_q06_by_weekday.csv")

# ---- Q7. The 15 busiest destinations ----
q7 <- arr %>% group_by(Dest, DestState) %>% late_summary() %>% arrange(desc(flights)) %>% slice_head(n = 15) %>% arrange(desc(late_share))
out(q7, "07_q07_top15_destinations.csv")
cat("Flights to these 15 destinations:", sum(q7$flights), "of", nrow(arr), pct(sum(q7$flights) / nrow(arr)), "\n")

# ---- Q8. Distance ----
dist_levels <- c("Under 500 miles", "500 to 999", "1,000 to 1,499", "1,500 to 1,999", "2,000 miles or more")
q8 <- arr %>%
  mutate(distance_band = factor(case_when(Distance < 500 ~ dist_levels[1], Distance < 1000 ~ dist_levels[2], Distance < 1500 ~ dist_levels[3],
                                          Distance < 2000 ~ dist_levels[4], TRUE ~ dist_levels[5]), levels = dist_levels)) %>%
  group_by(distance_band) %>% late_summary()
out(q8, "07_q08_by_distance.csv")
q8b <- tibble(pair = c("Distance and ArrDelay", "Distance and ArrDel15"),
              correlation = c(cor(arr$Distance, arr$ArrDelay), cor(arr$Distance, arr$ArrDel15)), flights = nrow(arr))
out(q8b, "07_q08_distance_correlation.csv")

# ---- Q9. The same flight's record last month ----
prev_levels <- c("0 to 10%", "10 to 20%", "20 to 30%", "30 to 40%", "40 to 50%", "50% or more")
q9 <- mod %>%
  mutate(prev_band = factor(prev_levels[pmin(floor(prev_late15_share * 10) + 1, 6)], levels = prev_levels)) %>%
  group_by(prev_band) %>% late_summary() %>% rename(late_share_last_month = prev_band)
out(q9, "07_q09_by_prev_record.csv")
q9b <- tibble(pair = c("prev_late15_share and ArrDel15", "prev_late15_share and ArrDelay", "prev_mean_delay and ArrDelay"),
              correlation = c(cor(mod$prev_late15_share, mod$ArrDel15), cor(mod$prev_late15_share, mod$ArrDelay),
                              cor(mod$prev_mean_delay, mod$ArrDelay)), flights = nrow(mod))
out(q9b, "07_q09_prev_correlation.csv")
# One row per flight (airline + flight number + destination) per month: for the scatter plot
flight_months <- mod %>% group_by(airline, Flight_Number_Reporting_Airline, Dest, month_label) %>%
  summarise(trips_this_month = n(), late_share_this_month = mean(ArrDel15), mean_delay_this_month = mean(ArrDelay),
            late_share_last_month = first(prev_late15_share), trips_last_month = first(prev_trips), .groups = "drop")
write_csv(flight_months, "output/tables/07_q09_flight_months.csv")
fm5 <- flight_months %>% filter(trips_this_month >= 5)
fit9 <- lm(late_share_this_month ~ late_share_last_month, data = fm5)
cat("\nFlight-months:", nrow(flight_months), " with 5+ trips this month:", nrow(fm5),
    " correlation (5+ trips):", round(cor(fm5$late_share_this_month, fm5$late_share_last_month), 3),
    " fitted line: this month =", round(coef(fit9)[1], 3), "+", round(coef(fit9)[2], 3), "x last month\n")
keep("flight_months_5plus", nrow(fm5), nrow(fm5), "flight-months with 5+ trips in both months")
keep("flight_months_correlation", cor(fm5$late_share_this_month, fm5$late_share_last_month), nrow(fm5))
keep("flight_months_slope", coef(fit9)[[2]], nrow(fm5), "line fitted for the scatter plot only (not one of the two models)")
keep("flight_months_intercept", coef(fit9)[[1]], nrow(fm5))

# ---- Q10. Hour within each airline (three variables) ----
q10 <- arr %>% group_by(airline, dep_hour) %>% late_summary()
out(q10 %>% select(airline, dep_hour, flights, late_share, fewer_than_30), "07_q10_hour_by_airline.csv")
write_csv(q10, "output/tables/07_q10_hour_by_airline.csv")
q10b <- arr %>% mutate(part_of_day = if_else(dep_hour < 12, "Before noon", "Noon or later")) %>%
  group_by(airline, part_of_day) %>% summarise(flights = n(), late_share = mean(ArrDel15), .groups = "drop") %>%
  pivot_wider(names_from = part_of_day, values_from = c(flights, late_share)) %>%
  mutate(gap_points = 100 * (`late_share_Noon or later` - `late_share_Before noon`))
out(q10b, "07_q10_airline_before_after_noon.csv")

# ---- Q11. Hour within each month (three variables) ----
q11 <- arr %>% group_by(month_label, dep_hour) %>% late_summary()
write_csv(q11, "output/tables/07_q11_hour_by_month.csv")
cat("\n== 07_q11_hour_by_month.csv ==  cells:", nrow(q11), " cells with fewer than 30 flights:", sum(q11$fewer_than_30), "\n")
q11b <- arr %>% group_by(month_label, dep_block) %>% summarise(flights = n(), late_share = mean(ArrDel15), .groups = "drop")
out(q11b %>% select(-flights) %>% pivot_wider(names_from = dep_block, values_from = late_share), "07_q11_block_by_month_wide.csv")
write_csv(q11b, "output/tables/07_q11_block_by_month.csv")
cat("Smallest month-by-block cell:", min(q11b$flights), "flights\n")

# ---- Q12. Missing and unusual values ----
# (a) cancelled and diverted flights (all 102,287 scheduled flights)
q12a <- d %>% group_by(month_label) %>%
  summarise(scheduled_flights = n(), cancelled = sum(status == "Cancelled"), diverted = sum(status == "Diverted"),
            cancelled_share = mean(status == "Cancelled"), diverted_share = mean(status == "Diverted"), .groups = "drop")
out(q12a, "07_q12a_status_by_month.csv")
q12a2 <- d %>% group_by(airline) %>%
  summarise(scheduled_flights = n(), cancelled = sum(status == "Cancelled"), diverted = sum(status == "Diverted"),
            cancelled_share = mean(status == "Cancelled"), .groups = "drop") %>% mutate(fewer_than_30 = scheduled_flights < 30)
out(q12a2, "07_q12a_status_by_airline.csv")
keep("scheduled_flights", nrow(d), nrow(d)); keep("cancelled_flights", sum(d$status == "Cancelled"), nrow(d))
keep("diverted_flights", sum(d$status == "Diverted"), nrow(d))
# (b) flights with and without a prior-month record
q12b <- arr %>% mutate(prior_month_record = if_else(has_prev_record == 1, "Has a record (model rows)", "No record")) %>%
  group_by(prior_month_record) %>% late_summary()
out(q12b, "07_q12b_with_without_record.csv")
q12b2 <- arr %>% group_by(airline) %>% summarise(flights = n(), with_record = sum(has_prev_record), share_with_record = mean(has_prev_record), .groups = "drop")
out(q12b2, "07_q12b_record_coverage_by_airline.csv")
q12b3 <- arr %>% mutate(southwest = airline_group == "WN") %>% group_by(month_label) %>%
  summarise(flights = n(), with_record = sum(has_prev_record), share_with_record = mean(has_prev_record),
            southwest_flights = sum(southwest), southwest_with_record = sum(southwest & has_prev_record == 1),
            southwest_share_with_record = southwest_with_record / southwest_flights,
            other_airlines_share_with_record = sum(!southwest & has_prev_record == 1) / sum(!southwest), .groups = "drop")
out(q12b3, "07_q12b_record_coverage_by_month.csv")
# (c) the top 1% of arrival delays
p99 <- quantile(arr$ArrDelay, .99)
top <- arr %>% filter(ArrDelay >= p99)
q12c <- tibble(cutoff_min = p99, flights_at_or_above = nrow(top), share_of_flights = nrow(top) / nrow(arr),
               their_delay_minutes = sum(top$ArrDelay), all_late_flights_delay_minutes = sum(late$ArrDelay),
               share_of_late_minutes = sum(top$ArrDelay) / sum(late$ArrDelay),
               mean_delay_all = mean(arr$ArrDelay), mean_delay_without_them = mean(arr$ArrDelay[arr$ArrDelay < p99]))
out(q12c, "07_q12c_top1pct.csv")
rank_check <- function(g, name) {
  a <- arr %>% group_by({{ g }}) %>% summarise(flights = n(), mean_delay_all = mean(ArrDelay), .groups = "drop")
  b <- arr %>% filter(ArrDelay < p99) %>% group_by({{ g }}) %>% summarise(mean_delay_without_top1pct = mean(ArrDelay), .groups = "drop")
  x <- left_join(a, b, by = name) %>% mutate(rank_all = rank(-mean_delay_all), rank_without = rank(-mean_delay_without_top1pct))
  cat("\nRank correlation of mean delay with and without the top 1%, by", name, ":",
      round(cor(x$rank_all, x$rank_without, method = "spearman"), 3), "\n")
  x
}
out(rank_check(dep_hour, "dep_hour"), "07_q12c_hour_with_without_top1pct.csv")
out(rank_check(airline, "airline"), "07_q12c_airline_with_without_top1pct.csv")
mod_no_top <- mod %>% filter(ArrDelay < p99)
q12c2 <- tibble(rows = c("All model rows", "Model rows without the top 1% of delays"),
                flights = c(nrow(mod), nrow(mod_no_top)),
                cor_prev_share_ArrDelay = c(cor(mod$prev_late15_share, mod$ArrDelay), cor(mod_no_top$prev_late15_share, mod_no_top$ArrDelay)),
                cor_prev_share_ArrDel15 = c(cor(mod$prev_late15_share, mod$ArrDel15), cor(mod_no_top$prev_late15_share, mod_no_top$ArrDel15)))
out(q12c2, "07_q12c_correlation_sensitivity.csv")
keep("top1pct_cutoff_min", p99, nrow(arr)); keep("top1pct_flights", nrow(top), nrow(arr))
keep("top1pct_share_of_late_minutes", q12c$share_of_late_minutes, nrow(late))

# ---- Correlation matrix (Prompt 6.4): numeric variables and 0/1 variables, on the model rows ----
# 0/1 coding (recorded in the codebook): ArrDel15 and arr_late30 are 1 = late, weekend is 1 = Saturday or Sunday.
# Identifiers and calendar codes (flight number, year, month and day numbers) are left out.
# DepDelay is included only as a warning: it is known only after departure and is never a predictor.
cm_vars <- c("ArrDelay", "ArrDel15", "arr_late30", "prev_late15_share", "prev_mean_delay", "prev_trips",
             "dep_hour", "Distance", "CRSElapsedTime", "weekend", "DepDelay")
stopifnot(!anyNA(mod[cm_vars]))
cm <- cor(mod[cm_vars])
cm_tbl <- as_tibble(round(cm, 3), rownames = "variable") %>% mutate(label = var_labels[variable], .after = variable)
out(cm_tbl, "07_correlation_matrix.csv")
cat("Rows used for every cell of the matrix:", nrow(mod), "\n")
pairs <- as_tibble(cm, rownames = "var1") %>% pivot_longer(-var1, names_to = "var2", values_to = "correlation") %>%
  filter(match(var1, cm_vars) < match(var2, cm_vars)) %>%
  mutate(label1 = var_labels[var1], label2 = var_labels[var2], flights = nrow(mod)) %>%
  arrange(desc(abs(correlation)))
write_csv(pairs, "output/tables/07_correlation_pairs.csv")
cat("\n== Pairs with a correlation of 0.2 or more in size ==\n"); print(pairs %>% filter(abs(correlation) >= 0.2) %>% select(var1, var2, correlation), n = 40)
cat("\n== Each target against every variable known at booking ==\n")
print(pairs %>% filter(var1 %in% c("ArrDelay", "ArrDel15"), !var2 %in% c("ArrDelay", "ArrDel15", "arr_late30", "DepDelay")) %>%
        select(var1, var2, correlation) %>% arrange(var1, desc(abs(correlation))), n = 30)
keep("cor_ArrDel15_prev_share", cm["ArrDel15", "prev_late15_share"], nrow(mod))
keep("cor_ArrDelay_prev_share", cm["ArrDelay", "prev_late15_share"], nrow(mod))
keep("cor_ArrDelay_DepDelay", cm["ArrDelay", "DepDelay"], nrow(mod), "DepDelay is known only after departure")

write_csv(key, "output/tables/07_key_numbers.csv")
cat("\nWrote output/tables/07_key_numbers.csv (", nrow(key), "numbers )\n")
