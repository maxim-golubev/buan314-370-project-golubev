# 11_page_data.R  (Prompts 11.1 and 11.2: the data the interactive report needs, written into the page)
# Builds, from the processed data and the output tables, exactly the data each view of docs/index.html needs,
# and writes them into the marked block inside that file. The page holds no number that this script did not write.
# Reads:  data/processed/san_flights_clean.rds, output/tables/*.csv, output/tables/00_palette.json, docs/index.html
# Writes: docs/index.html (only the block between the DATA markers), output/tables/11_page_data_views.csv,
#         output/tables/11_page_data_checks.csv, output/tables/11_explorer.csv, output/tables/11_page_expected_values.csv,
#         documentation/wrangling_log.md (adds the section on the page data)
# Packages: tidyverse, jsonlite
# It changes no data. Rounding and sampling done here are listed in the wrangling log.
source("scripts/00_style.R")
set.seed(314)
rd <- function(f) read_csv(file.path("output/tables", f), show_col_types = FALSE)
r4 <- function(x) round(x, 4); r1 <- function(x) round(x, 1)

d <- readRDS("data/processed/san_flights_clean.rds")
arr <- d %>% filter(status == "Arrived") %>% mutate(airline = unname(airline_labels[airline_group]))
mod <- arr %>% filter(model_row == 1)
months <- levels(d$month_label); blocks <- levels(d$dep_block); weekdays <- levels(d$weekday)
airlines <- unname(airline_labels)
stopifnot(length(months) == 12, length(blocks) == 5, length(weekdays) == 7, !anyNA(arr$airline))
views <- list(); checks <- list()
view <- function(name, records, note = "") views[[name]] <<- tibble(view = name, records = records, note = note)
check <- function(view, what, in_page, in_tables, table) {
  stopifnot(isTRUE(all.equal(in_page, in_tables, tolerance = 1e-6)))
  checks[[length(checks) + 1]] <<- tibble(view = view, what = what, value_in_page_data = in_page, value_in_output_tables = in_tables, table = table)
}

# ---- numbers quoted in the page's text: the same register the static report uses ----
numbers <- rd("10_report_numbers.csv")
num_list <- as.list(setNames(sub("^-", "\u2212", numbers$value), numbers$key))

# ---- Figure 1: distribution of the arrival delay (5-minute bins from -60 to 180, as in the prototype) ----
lo <- -60; hi <- 180
bins <- arr %>% filter(ArrDelay >= lo, ArrDelay < hi) %>% mutate(from = floor(ArrDelay / 5) * 5) %>% count(from, name = "flights") %>%
  complete(from = seq(lo, hi - 5, 5), fill = list(flights = 0))
q1 <- rd("07_q01_delay_summary.csv")
fig1 <- list(from = bins$from, flights = bins$flights, below = sum(arr$ArrDelay < lo), above = sum(arr$ArrDelay >= hi),
             max = max(arr$ArrDelay), late_share = r4(q1$late_share), median = q1$median_min, mean = r1(q1$mean_min), n = nrow(arr))
view("Figure 1: distribution", nrow(bins), "5-minute bins; flights below -60 and at or above 180 minutes are two counts")
check("Figure 1", "flights in all bins plus the two off-scale counts", sum(bins$flights) + fig1$below + fig1$above, q1$flights, "07_q01_delay_summary.csv")
check("Figure 1", "flights in bins at 15 minutes or more, plus those off the scale above", sum(bins$flights[bins$from >= 15]) + fig1$above, q1$late_flights, "07_q01_delay_summary.csv")

# ---- Figure 2: reported cause by time of day ----
cz <- rd("07_q02_causes_by_block.csv")
fig2 <- list(blocks = blocks, causes = names(cause_colors),
             share = lapply(blocks, function(b) sapply(names(cause_colors), function(cc) r4(cz$share_of_minutes[cz$dep_block == b & cz$cause == cc]), USE.NAMES = FALSE)),
             minutes = lapply(blocks, function(b) sapply(names(cause_colors), function(cc) cz$delay_minutes[cz$dep_block == b & cz$cause == cc], USE.NAMES = FALSE)),
             late_flights = sapply(blocks, function(b) cz$late_flights[cz$dep_block == b][1], USE.NAMES = FALSE))
view("Figure 2: causes by time of day", nrow(cz))
check("Figure 2", "late flights over the five time blocks", sum(fig2$late_flights), q1$late_flights, "07_q01_delay_summary.csv")

# ---- Figure 3: by hour ----
hr <- rd("07_q03_by_hour.csv")
fig3 <- list(hour = hr$dep_hour, label = hr$hour_label, flights = hr$flights, late_share = r4(hr$late_share), median = hr$median_delay_min,
             mean = r1(hr$mean_delay_min), overall_share = r4(q1$late_share), overall_median = q1$median_min, overall_mean = r1(q1$mean_min))
view("Figure 3: by hour", nrow(hr))
check("Figure 3", "flights over the hours", sum(fig3$flights), q1$flights, "07_q01_delay_summary.csv")

# ---- Figure 4: by airline ----
al <- rd("07_q04_by_airline.csv")
fig4 <- list(airline = al$airline, flights = al$flights, late_share = r4(al$late_share), median = al$median_delay_min, mean = r1(al$mean_delay_min),
             is_other = al$airline_group == "Other")
view("Figure 4: by airline", nrow(al))
check("Figure 4", "flights over the airlines", sum(fig4$flights), q1$flights, "07_q01_delay_summary.csv")

# ---- Figure 5: each day, by month ----
dy <- rd("07_q05_daily.csv") %>% mutate(wd = as.integer(format(flight_date, "%u")))
box <- dy %>% group_by(month_label) %>% summarise(s = list(boxplot.stats(late_share)$stats), over40 = sum(late_share > 0.40), days = n(), .groups = "drop") %>%
  mutate(month_label = factor(month_label, months)) %>% arrange(month_label)
fig5 <- list(months = months, date = format(dy$flight_date), month = match(dy$month_label, months) - 1, weekday = dy$wd - 1, flights = dy$flights,
             late_share = r4(dy$late_share), box = lapply(box$s, r4), over40 = box$over40, days = box$days, weekdays = weekdays)
view("Figure 5: each day", nrow(dy), "one record per day; box values (whiskers, quartiles, median) per month")
check("Figure 5", "days above 40% late", sum(fig5$late_share > 0.40), rd("07_key_numbers.csv") %>% filter(name == "days_over_40pct_late") %>% pull(value), "07_key_numbers.csv")
check("Figure 5", "flights over the days", sum(fig5$flights), q1$flights, "07_q01_delay_summary.csv")

# ---- Figure 6: destinations ----
ds <- rd("07_q07_top15_destinations.csv")
fig6 <- list(dest = ds$Dest, state = ds$DestState, flights = ds$flights, late_share = r4(ds$late_share), median = ds$median_delay_min)
view("Figure 6: 15 busiest destinations", nrow(ds))
check("Figure 6", "San Francisco late share", fig6$late_share[fig6$dest == "SFO"], r4(ds$late_share[ds$Dest == "SFO"]), "07_q07_top15_destinations.csv")

# ---- Figure 7: last month against this month, one record per flight-month ----
fm <- rd("07_q09_flight_months.csv") %>% filter(trips_this_month >= 5)
kn <- rd("07_key_numbers.csv"); k <- function(nm) kn$value[kn$name == nm]
fig7 <- list(airlines = airlines, months = months, a = match(fm$airline, airlines) - 1, num = fm$Flight_Number_Reporting_Airline, dest = fm$Dest,
             m = match(fm$month_label, months) - 1, trips = fm$trips_this_month, last = r4(fm$late_share_last_month), this = r4(fm$late_share_this_month),
             slope = r4(k("flight_months_slope")), intercept = r4(k("flight_months_intercept")), r = r4(k("flight_months_correlation")))
stopifnot(!anyNA(fig7$a), !anyNA(fig7$m))
view("Figure 7: last month against this month", nrow(fm), "one record per flight (airline + flight number + destination) and month, 5+ trips in both months")
check("Figure 7", "flight-months", nrow(fm), k("flight_months_5plus"), "07_key_numbers.csv")
check("Figure 7", "correlation computed from the rounded page data", round(cor(fig7$last, fig7$this), 3), round(k("flight_months_correlation"), 3), "07_key_numbers.csv")

# ---- Figure 8: hour within each airline (hours with 30+ flights) ----
ha <- rd("07_q10_hour_by_airline.csv") %>% filter(airline != "Other (Hawaiian, Spirit)", !fewer_than_30)
han <- ha %>% group_by(airline) %>% summarise(flights = sum(flights), .groups = "drop") %>% arrange(desc(flights))
fig8 <- list(airline = han$airline, flights = han$flights,
             series = lapply(han$airline, function(a) { x <- ha %>% filter(airline == a); list(hour = x$dep_hour, late_share = r4(x$late_share), flights = x$flights) }),
             all_hour = hr$dep_hour, all_share = r4(hr$late_share))
view("Figure 8: hour within airline", nrow(ha), "hours with fewer than 30 flights for an airline are left out, as in the prototype")
check("Figure 8", "highest hourly late share for Delta", max(fig8$series[[which(fig8$airline == "Delta")]]$late_share), r4(max(ha$late_share[ha$airline == "Delta"])), "07_q10_hour_by_airline.csv")

# ---- Figure 9: month by hour ----
hm <- rd("07_q11_hour_by_month.csv")
fig9 <- list(months = months, hours = sort(unique(hm$dep_hour)),
             share = lapply(months, function(m) { x <- hm %>% filter(month_label == m) %>% arrange(dep_hour); r4(x$late_share) }),
             flights = lapply(months, function(m) { x <- hm %>% filter(month_label == m) %>% arrange(dep_hour); x$flights }))
stopifnot(all(lengths(fig9$share) == length(fig9$hours)))
view("Figure 9: month by hour", nrow(hm))
check("Figure 9", "flights over the cells", sum(unlist(fig9$flights)), q1$flights, "07_q01_delay_summary.csv")

# ---- Figure 10: correlation matrix ----
cm <- rd("07_correlation_matrix.csv")
short <- c(ArrDelay = "Arrival delay (min)", ArrDel15 = "Late 15+ min (1 = yes)", arr_late30 = "Late 30+ min (1 = yes)",
           prev_late15_share = "Late share last month", prev_mean_delay = "Mean delay last month", prev_trips = "Trips last month",
           dep_hour = "Departure hour", Distance = "Distance (miles)", CRSElapsedTime = "Flight time (min)",
           weekend = "Weekend (1 = yes)", DepDelay = "Departure delay*")
fig10 <- list(short = unname(short[cm$variable]), label = cm$label, r = lapply(cm$variable, function(v) round(cm[[v]], 2)), n = nrow(mod))
view("Figure 10: correlation matrix", nrow(cm)^2)
check("Figure 10", "correlation of arriving late with the late share last month", fig10$r[[which(cm$variable == "prev_late15_share")]][which(cm$variable == "ArrDel15")],
      round(k("cor_ArrDel15_prev_share"), 2), "07_key_numbers.csv")

# ---- The two models: estimates, and predictions worked out from them for every model row ----
e1 <- rd("09_model1_estimates.csv"); e2 <- rd("09_model2_estimates.csv"); stopifnot(identical(e1$term, e2$term))
fit1 <- rd("09_model1_fit.csv"); fit2 <- rd("09_model2_fit.csv")
coef_of <- function(e, prefix, levels_) { v <- setNames(rep(0, length(levels_)), levels_); x <- e %>% filter(startsWith(term, prefix)); v[sub(prefix, "", x$term, fixed = TRUE)] <- x$estimate; v }
predict_from <- function(e) {
  e$estimate[e$term == "(Intercept)"] + e$estimate[e$term == "prev_late15_share"] * mod$prev_late15_share +
    coef_of(e, "dep_block", blocks)[as.character(mod$dep_block)] + coef_of(e, "airline", airlines)[mod$airline] +
    coef_of(e, "month_label", months)[as.character(mod$month_label)] + coef_of(e, "weekday", weekdays)[as.character(mod$weekday)]
}
p1 <- unname(predict_from(e1)); p2 <- unname(predict_from(e2))
stopifnot(!anyNA(p1), !anyNA(p2))
check("Models", "smallest Model 1 prediction, from the estimates", min(p1), fit1$smallest_prediction_min, "09_model1_fit.csv")
check("Models", "largest Model 1 prediction, from the estimates", max(p1), fit1$largest_prediction_min, "09_model1_fit.csv")
check("Models", "Model 2 predictions below 0", sum(p2 < 0), fit2$predictions_below_0, "09_model2_fit.csv")
check("Models", "flights Model 2 predicts late (0.5 or more)", sum(p2 >= 0.5), fit2$predicted_late, "09_model2_fit.csv")
model_block <- function(e, scale) list(intercept = e$estimate[1] * scale, prev = e$estimate[e$term == "prev_late15_share"] * scale,
  block = unname(coef_of(e, "dep_block", blocks)) * scale, airline = unname(coef_of(e, "airline", airlines)) * scale,
  month = unname(coef_of(e, "month_label", months)) * scale, weekday = unname(coef_of(e, "weekday", weekdays)) * scale)
sc <- rd("09_scenarios.csv")
models <- list(blocks = blocks, airlines = airlines, months = months, weekdays = weekdays,
               m1 = lapply(model_block(e1, 1), round, 4), m2 = lapply(model_block(e2, 1), round, 5),
               se1 = round(e1$std_error, 2), se2 = round(100 * e2$std_error, 2),
               terms = ifelse(e1$group == "Intercept", "Intercept", ifelse(e1$term == "prev_late15_share", "Same flight's late share last month, per 1.0", e1$level)),
               groups = e1$group, est1 = round(e1$estimate, 2), est2 = round(100 * e2$estimate, 2),
               r2 = c(round(fit1$r_squared, 3), round(fit2$r_squared, 3)), n = fit1$flights,
               cases = lapply(seq_len(nrow(sc)), function(i) list(name = sc$case[i], airline = match(sc$airline[i], airlines) - 1, block = match(sc$dep_block[i], blocks) - 1,
                                                                month = match(sc$month_label[i], months) - 1, weekday = match(sc$weekday[i], weekdays) - 1,
                                                                prev = sc$prev_late15_share[i], delay = round(sc$predicted_delay_min[i], 1), prob = round(sc$predicted_probability_late[i], 2))))
stopifnot(!anyNA(unlist(models$cases)))
view("Calculator: the two models", 2 * nrow(e1), "intercept and slopes of both models, rounded to 4 and 5 decimals")
check("Calculator", "case B, probability from the rounded estimates", round(with(models$m2, intercept + prev * 0.5 + block[4] + airline[1] + month[10] + weekday[5]), 2),
      round(sc$predicted_probability_late[2], 2), "09_scenarios.csv")

# ---- Figure 11: Model 1, predicted against actual. A sample: 4,000 flights at random plus the 50 longest delays ----
idx <- union(sample(nrow(mod), 4000), order(-mod$ArrDelay)[1:50])
fig11 <- list(pred = r1(p1[idx]), actual = mod$ArrDelay[idx], n_shown = length(idx), n = nrow(mod), pred_min = r1(min(p1)), pred_max = r1(max(p1)),
              actual_max = max(mod$ArrDelay), actual_min = min(mod$ArrDelay))
view("Figure 11: Model 1 predicted against actual", length(idx), "SAMPLE: 4,000 model rows drawn at random (seed 314) plus the 50 longest delays, of 65,812")

# ---- Figure 12: Model 2, predicted probability by what happened (bins 0.025 wide) ----
pb <- tibble(p = p2, late = mod$ArrDel15) %>% mutate(from = floor(p / 0.025) * 0.025) %>% count(late, from, name = "flights")
grid <- round(seq(min(pb$from), max(pb$from), 0.025), 3)
fig12 <- list(from = grid, not_late = sapply(grid, function(g) sum(pb$flights[pb$late == 0 & abs(pb$from - g) < 1e-9])),
              late = sapply(grid, function(g) sum(pb$flights[pb$late == 1 & abs(pb$from - g) < 1e-9])),
              mean_not_late = round(mean(p2[mod$ArrDel15 == 0]), 2), mean_late = round(mean(p2[mod$ArrDel15 == 1]), 2))
view("Figure 12: Model 2 predicted probability", 2 * length(grid), "bins 0.025 wide, for late and not-late flights")
check("Figure 12", "late flights over the bins", sum(fig12$late), fit2$late_flights, "09_model2_fit.csv")
check("Figure 12", "all flights over the bins", sum(fig12$late) + sum(fig12$not_late), fit2$flights, "09_model2_fit.csv")
bands <- rd("09_model2_predicted_vs_actual_bands.csv"); conf <- rd("09_model2_confusion.csv")
tables <- list(bands = list(label = bands$predicted_probability, flights = bands$flights, pred = round(bands$mean_predicted, 2), actual = r4(bands$share_actually_late)))

# ---- Explorer: airline x time of day x month ----
summ <- function(x, ...) x %>% group_by(...) %>% summarise(flights = n(), late = sum(ArrDel15), median = median(ArrDelay), .groups = "drop")
ex <- bind_rows(
  summ(arr, airline, dep_block, month_label), summ(arr, airline, dep_block) %>% mutate(month_label = "Year"),
  summ(arr, airline, month_label) %>% mutate(dep_block = "All day"), summ(arr, airline) %>% mutate(dep_block = "All day", month_label = "Year"),
  summ(arr, dep_block, month_label) %>% mutate(airline = "All airlines"), summ(arr, dep_block) %>% mutate(airline = "All airlines", month_label = "Year"),
  summ(arr, month_label) %>% mutate(airline = "All airlines", dep_block = "All day"), summ(arr) %>% mutate(airline = "All airlines", dep_block = "All day", month_label = "Year")) %>%
  mutate(across(c(airline, dep_block, month_label), as.character))
ex_air <- c("All airlines", airlines); ex_blk <- c("All day", blocks); ex_mon <- c(months, "Year")
full <- expand_grid(airline = ex_air, dep_block = ex_blk, month_label = ex_mon) %>% left_join(ex, by = c("airline", "dep_block", "month_label")) %>%
  mutate(flights = replace_na(flights, 0L), late = replace_na(late, 0L))
write_csv(full %>% mutate(late_share = if_else(flights > 0, late / flights, NA_real_)), "output/tables/11_explorer.csv")
cube <- function(col) lapply(ex_air, function(a) lapply(ex_blk, function(b) { x <- full %>% filter(airline == a, dep_block == b); x[[col]][match(ex_mon, x$month_label)] }))
explorer <- list(airlines = ex_air, blocks = ex_blk, months = ex_mon, flights = cube("flights"), late = cube("late"), median = cube("median"))
view("Explorer: airline by time of day by month", nrow(full), "flights, late flights and median delay for every combination; medians computed here, not by the page")
check("Explorer", "all airlines, all day, whole year: flights", explorer$flights[[1]][[1]][13], q1$flights, "07_q01_delay_summary.csv")
check("Explorer", "all airlines, all day, whole year: late flights", explorer$late[[1]][[1]][13], q1$late_flights, "07_q01_delay_summary.csv")
check("Explorer", "Southwest, whole year: flights", explorer$flights[[2]][[1]][13], al$flights[al$airline == "Southwest"], "07_q04_by_airline.csv")
bk <- rd("07_q03_by_block.csv")
check("Explorer", "all airlines, evening, whole year: late flights", explorer$late[[1]][[5]][13], bk$late_flights[bk$dep_block == "Evening (6-8 PM)"], "07_q03_by_block.csv")

# ---- values a reader should see after using each control (Prompts 11.3 and 11.4) ----
# Computed here from the processed data, not from the page data above, so that the page can be checked against them.
ev <- list(); expect <- function(view, setting, what, value) ev[[length(ev) + 1]] <<- tibble(view = view, setting = setting, what = what, expected = as.character(value))
mnus <- function(x, d = 0) paste0(ifelse(x < 0, "\u2212", ""), formatC(abs(x), format = "f", digits = d))
medf <- function(x) mnus(x, ifelse(x %% 1 == 0, 0, 1))   # a median of an even count can end in .5; it is shown with one decimal, never rounded
h <- function(hh) arr %>% filter(dep_hour == hh)
expect("Figure 3", "measure = Share late, 7 PM", "share late", pct(mean(h(19)$ArrDel15)))
expect("Figure 3", "measure = Median delay, 6 AM", "median delay", paste(medf(median(h(6)$ArrDelay)), "min"))
expect("Figure 3", "measure = Mean delay, 1 PM", "mean delay", paste(mnus(mean(h(13)$ArrDelay), 1), "min"))
days <- arr %>% group_by(flight_date) %>% summarise(n = n(), s = mean(ArrDel15), .groups = "drop")
expect("Figure 5", "highlight = Friday", "days highlighted", sum(format(days$flight_date, "%u") == "5"))
expect("Figure 5", "highlight = Tuesday", "days highlighted", sum(format(days$flight_date, "%u") == "2"))
expect("Figure 5", "dot for 2025-11-09", "share late and flights", paste0(pct(days$s[days$flight_date == as.Date("2025-11-09")]), " of ", num(days$n[days$flight_date == as.Date("2025-11-09")])))
fm2 <- arr %>% filter(has_prev_record == 1) %>% group_by(airline, Flight_Number_Reporting_Airline, Dest, month_label) %>%
  summarise(trips = n(), this = mean(ArrDel15), last = first(prev_late15_share), .groups = "drop") %>% filter(trips >= 5)
stopifnot(nrow(fm2) == nrow(fm))
for (a in c("Southwest", "Delta", "Alaska")) { x <- fm2 %>% filter(airline == a)
  expect("Figure 7", paste("only", a), "flight-months and correlation", paste0(num(nrow(x)), " flight-months; correlation ", formatC(cor(x$last, x$this), format = "f", digits = 2))) }
ah <- function(a, hh) { x <- arr %>% filter(airline == a, dep_hour == hh); paste0(hour_label(hh), ": ", pct(mean(x$ArrDel15)), " of ", num(nrow(x))) }
expect("Figure 8", "hour = 7 PM, Southwest", "readout", ah("Southwest", 19)); expect("Figure 8", "hour = 6 AM, Delta", "readout", ah("Delta", 6)); expect("Figure 8", "hour = 1 PM, United", "readout", ah("United", 13))
mh <- function(m, hh) { x <- arr %>% filter(month_label == m, dep_hour == hh); paste0(pct(mean(x$ArrDel15)), " of ", num(nrow(x))) }
expect("Figure 9", "cell Aug 2026, 7 PM", "share late and flights", mh("Aug 2026", 19)); expect("Figure 9", "cell Feb 2026, 6 AM", "share late and flights", mh("Feb 2026", 6)); expect("Figure 9", "cell Nov 2025, 12 PM", "share late and flights", mh("Nov 2025", 12))
exx <- function(a, b) { x <- arr; if (a != "All airlines") x <- x %>% filter(airline == a); if (b != "All day") x <- x %>% filter(dep_block == b)
  if (!nrow(x)) return("no flights")
  paste0(num(nrow(x)), " flights; ", pct(mean(x$ArrDel15)), " late; median ", medf(median(x$ArrDelay)), " min; ",
         if (a == "All airlines" && b == "All day") "same" else paste0(ifelse(mean(x$ArrDel15) < mean(arr$ArrDel15), "\u2212", "+"), formatC(abs(100 * (mean(x$ArrDel15) - mean(arr$ArrDel15))), format = "f", digits = 1), " pts")) }
for (cmb in list(c("All airlines", "All day"), c("Southwest", "Afternoon (2-5 PM)"), c("Delta", "Morning (6-9 AM)"), c("JetBlue", "Night (9-10 PM)"), c("Frontier", "Evening (6-8 PM)")))
  expect("Explorer", paste(cmb, collapse = " + "), "flights; share late; median delay; against all flights", exx(cmb[1], cmb[2]))
empty <- full %>% filter(month_label == "Year", flights == 0)
if (nrow(empty)) expect("Explorer", paste(empty$airline[1], empty$dep_block[1], sep = " + "), "message", "no flights")
m1c <- lm(ArrDelay ~ prev_late15_share + dep_block + airline + month_label + weekday, data = mod %>% mutate(airline = factor(airline, airlines)))
m2c <- lm(ArrDel15 ~ prev_late15_share + dep_block + airline + month_label + weekday, data = mod %>% mutate(airline = factor(airline, airlines)))
for (i in seq_len(nrow(sc))) { nd <- tibble(prev_late15_share = sc$prev_late15_share[i], dep_block = factor(sc$dep_block[i], blocks), airline = factor(sc$airline[i], airlines),
                                             month_label = factor(sc$month_label[i], months), weekday = factor(sc$weekday[i], weekdays))
  v1 <- unname(predict(m1c, nd)); v2 <- unname(predict(m2c, nd))
  expect("Calculator", paste("case", LETTERS[i]), "predicted delay; predicted probability", paste0(formatC(abs(v1), format = "f", digits = 1), " min ", ifelse(v1 < 0, "early", "late"), "; ", mnus(v2, 2))) }
expected <- bind_rows(ev); write_csv(expected, "output/tables/11_page_expected_values.csv")
cat("Values to read off the page after using each control: ", nrow(expected), " (output/tables/11_page_expected_values.csv)\n", sep = "")

# ---- write the data into the page ----
palette <- jsonlite::fromJSON("output/tables/00_palette.json", simplifyVector = FALSE)
palette$airline_order <- names(airline_colors); palette$cause_order <- names(cause_colors)
page_data <- list(numbers = num_list, palette = palette, fig1 = fig1, fig2 = fig2, fig3 = fig3, fig4 = fig4, fig5 = fig5, fig6 = fig6, fig7 = fig7, fig8 = fig8,
                  fig9 = fig9, fig10 = fig10, fig11 = fig11, fig12 = fig12, models = models, tables = tables, explorer = explorer,
                  source = "U.S. Bureau of Transportation Statistics, Reporting Carrier On-Time Performance")
json <- jsonlite::toJSON(page_data, auto_unbox = TRUE, digits = NA, na = "null")
json <- gsub("</", "<\\/", json, fixed = TRUE)
page <- "docs/index.html"
view_tbl <- bind_rows(views); check_tbl <- bind_rows(checks)
write_csv(view_tbl, "output/tables/11_page_data_views.csv"); write_csv(check_tbl, "output/tables/11_page_data_checks.csv")
if (file.exists(page)) {
  html <- paste(readLines(page, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  start <- "/*DATA-START (written by scripts/11_page_data.R; do not edit by hand)*/"; end <- "/*DATA-END*/"
  i <- regexpr(start, html, fixed = TRUE); j <- regexpr(end, html, fixed = TRUE)
  stopifnot(i > 0, j > i)
  page_keys <- unique(str_match_all(html, 'data-n="([^"]+)"')[[1]][, 2]); js_keys <- unique(str_match_all(html, "NUM\\['([^']+)'\\]")[[1]][, 2])
  unknown <- setdiff(c(page_keys, js_keys), numbers$key)
  if (length(unknown)) stop("The page uses number keys that are not in the register: ", paste(unknown, collapse = ", "))
  cat("Numbers quoted in the page's text: ", length(page_keys) + length(js_keys), " keys, all in the register (output/tables/10_report_numbers.csv)\n", sep = "")
  html <- paste0(substr(html, 1, i + nchar(start) - 1), "\nconst DATA = ", json, ";\n", substr(html, j, nchar(html)))
  con <- file(page, open = "wb"); writeLines(enc2utf8(html), con, useBytes = TRUE); close(con)
  cat("Wrote the data block into ", page, ": ", round(nchar(json, "bytes") / 1024), " KB of data; page ", round(file.size(page) / 1024), " KB\n", sep = "")
} else cat("docs/index.html does not exist yet; data not written into a page.\n")
print(as.data.frame(view_tbl[, 1:2])); cat("Checks against output/tables: ", nrow(check_tbl), " of ", nrow(check_tbl), " equal\n", sep = "")

# ---- record the summarizing, sampling and rounding in the wrangling log ----
log_file <- "documentation/wrangling_log.md"; log <- readLines(log_file)
cut <- grep("^## Data written into the interactive report", log)
if (length(cut)) log <- log[seq_len(cut[1] - 1)]
while (length(log) && log[length(log)] == "") log <- log[-length(log)]
writeLines(c(log, "", "## Data written into the interactive report", "_Added by `scripts/11_page_data.R`. These steps change no data file; they describe what the page holds._", "",
             "| View | Records in the page | How the data were summarized, sampled or rounded |", "|---|---|---|",
             paste0("| ", view_tbl$view, " | ", num(view_tbl$records), " | ", ifelse(view_tbl$note == "", "Copied from the summary table; shares rounded to 4 decimals", view_tbl$note), " |"), "",
             "Shares are rounded to 4 decimals, mean delays to 1 decimal and correlations to 2. No identifiers of people are in the page: the data have none.",
             "Each view was checked against the output tables when it was built: `output/tables/11_page_data_checks.csv`."), log_file)
