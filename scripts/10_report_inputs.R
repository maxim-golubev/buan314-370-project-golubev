# 10_report_inputs.R  (Prompts 10.1 and 10.2: tables and numbers for the reports, built from the output files)
# Builds everything the static report takes from the analysis, so that no number is typed by hand:
#   1. a register of every number the two reports quote: its key, its value as printed, and the file and cell it comes from
#   2. the LaTeX tables, built from the files in output/tables
#   3. copies of the figures the report uses
# Reads:  output/tables/*.csv, data/processed/san_flights_clean.rds (three counts only), output/figures/*
# Writes: output/tables/10_report_numbers.csv, report/static/generated/numbers.tex, report/static/generated/tab_*.tex,
#         report/static/figures/*, documentation/number_audit.md, report/overleaf_upload.zip (not kept in the repository)
# Packages: tidyverse
# It changes no data.
source("scripts/00_style.R")
rd <- function(f) read_csv(file.path("output/tables", f), show_col_types = FALSE)
dir.create("report/static/generated", showWarnings = FALSE, recursive = TRUE)
dir.create("report/static/figures", showWarnings = FALSE, recursive = TRUE)

# ---- formatting ----
p1 <- function(x) paste0(formatC(100 * x, format = "f", digits = 1), "%")
p0 <- function(x) paste0(formatC(100 * x, format = "f", digits = 0), "%")
n0 <- function(x) formatC(round(x), big.mark = ",", format = "d")
f0 <- function(x) formatC(x, format = "f", digits = 0)
f1 <- function(x) formatC(x, format = "f", digits = 1)
f2 <- function(x) formatC(x, format = "f", digits = 2)
f3 <- function(x) formatC(x, format = "f", digits = 3)
sg <- function(x, d = 1) paste0(ifelse(x < 0, "-", "+"), formatC(abs(x), format = "f", digits = d))   # signed
slug <- function(x) tolower(gsub("[^A-Za-z0-9]", "", sub(" 20", "", sub(" \\(.*$", "", x))))            # "Nov 2025" -> nov25; "Other (..)" -> other

# ---- the register of numbers ----
reg <- list()
add <- function(key, value, file, cell) {
  stopifnot(length(value) == 1, !is.na(value), grepl("^[A-Za-z0-9.]+$", key), !key %in% names(reg))
  reg[[key]] <<- tibble(key = key, value = as.character(value), source_file = file, source_cell = cell)
}
# adds one key per row of a table: key = prefix.<slug of the row's label>.<suffix>
add_rows <- function(tab, file, label_col, prefix, cols) {
  for (i in seq_len(nrow(tab))) for (suffix in names(cols)) {
    col <- cols[[suffix]]$col; fmt <- cols[[suffix]]$fmt
    add(paste(prefix, slug(tab[[label_col]][i]), suffix, sep = "."), fmt(tab[[col]][i]), file,
        paste0("row ", label_col, " = ", tab[[label_col]][i], ", column ", col))
  }
}
C <- function(col, fmt) list(col = col, fmt = fmt)
std <- list(share = C("late_share", p1), n = C("flights", n0), late = C("late_flights", n0),
            median = C("median_delay_min", f0), mean = C("mean_delay_min", f1))

# -- rows and scope
steps <- rd("04_clean_steps.csv"); ext <- rd("02_extract_counts.csv"); key <- rd("07_key_numbers.csv")
kn <- function(name) key$value[key$name == name]
add("n.us13",  n0(steps$rows_before[1]), "04_clean_steps.csv", "step 1, rows_before")
add("n.san13", n0(steps$rows_after[1]),  "04_clean_steps.csv", "step 1, rows_after")
add("n.sep25", n0(steps$rows_before[2] - steps$rows_after[2]), "04_clean_steps.csv", "step 2, rows_before minus rows_after")
add("n.files", nrow(ext), "02_extract_counts.csv", "number of rows (one per monthly file)")
add("n.sched", n0(kn("scheduled_flights")), "07_key_numbers.csv", "scheduled_flights")
add("n.arrived", n0(kn("arrived_flights")), "07_key_numbers.csv", "arrived_flights")
add("n.cancelled", n0(kn("cancelled_flights")), "07_key_numbers.csv", "cancelled_flights")
add("n.diverted", n0(kn("diverted_flights")), "07_key_numbers.csv", "diverted_flights")
left <- rd("09_rows_left_out.csv")
add("n.norecord", n0(left$flights[1]), "09_rows_left_out.csv", "row 1, flights")
add("n.cancdiv", n0(left$flights[2]), "09_rows_left_out.csv", "row 2, flights")
wr <- rd("07_q12b_with_without_record.csv")
add("n.model", n0(wr$flights[1]), "07_q12b_with_without_record.csv", "row 'Has a record', flights")
add("share.model", p1(wr$flights[1] / sum(wr$flights)), "07_q12b_with_without_record.csv", "flights with a record / all arrived flights")
add("share.cancelled", p1(kn("cancelled_flights") / kn("scheduled_flights")), "07_key_numbers.csv", "cancelled_flights / scheduled_flights")
add("share.diverted", p1(kn("diverted_flights") / kn("scheduled_flights")), "07_key_numbers.csv", "diverted_flights / scheduled_flights")
cb <- rd("05_codebook.csv")
add("n.vars", nrow(cb), "05_codebook.csv", "number of rows")
add("n.vars.bts", sum(cb$source == "BTS readme.html"), "05_codebook.csv", "rows with source = BTS readme.html")
add("n.vars.derived", sum(cb$source != "BTS readme.html"), "05_codebook.csv", "rows with another source")
val <- rd("06_validation.csv")
stopifnot(all(val$pass))
add("n.tests", nrow(val), "06_validation.csv", "number of rows, all with pass = TRUE")
d <- readRDS("data/processed/san_flights_clean.rds")
add("n.airlines", n_distinct(d$Reporting_Airline), "data/processed/san_flights_clean.rds", "distinct values of Reporting_Airline")
add("n.dest", n_distinct(d$Dest), "data/processed/san_flights_clean.rds", "distinct values of Dest")
add("n.days", n_distinct(d$flight_date), "data/processed/san_flights_clean.rds", "distinct values of flight_date")

# -- sub-question 1: the distribution
q1 <- rd("07_q01_delay_summary.csv"); f <- "07_q01_delay_summary.csv"
add("q1.late.share", p1(q1$late_share), f, "late_share"); add("q1.late.n", n0(q1$late_flights), f, "late_flights")
add("q1.late.oneinfour", f1(1 / q1$late_share), f, "1 / late_share")
add("q1.median", f0(q1$median_min), f, "median_min"); add("q1.median.abs", f0(abs(q1$median_min)), f, "median_min, without the sign")
add("q1.mean", f1(q1$mean_min), f, "mean_min"); add("q1.sd", f1(q1$sd_min), f, "sd_min")
add("q1.p75", f0(q1$p75_min), f, "p75_min"); add("q1.p90", f0(q1$p90_min), f, "p90_min"); add("q1.p99", f0(q1$p99_min), f, "p99_min")
add("q1.max", n0(q1$max_min), f, "max_min"); add("q1.max.hours", f0(q1$max_min / 60), f, "max_min / 60")
add("q1.min.abs", f0(abs(q1$min_min)), f, "min_min, without the sign")
add("q1.late30.share", p1(q1$late30_share), f, "late30_share"); add("q1.late30.n", n0(q1$late30_flights), f, "late30_flights")
add("q1.early.share", p1(kn("early_share")), "07_key_numbers.csv", "early_share")
bands <- rd("07_q01_delay_bands.csv")
for (i in seq_len(nrow(bands))) {
  add(paste0("q1.band", i, ".share"), p1(bands$share[i]), "07_q01_delay_bands.csv", paste0("row '", bands$delay_band[i], "', share"))
  add(paste0("q1.band", i, ".n"), n0(bands$flights[i]), "07_q01_delay_bands.csv", paste0("row '", bands$delay_band[i], "', flights"))
}

# -- sub-question 2: how long, and the reported cause
q2 <- rd("07_q02_late_flights_summary.csv"); f <- "07_q02_late_flights_summary.csv"
add("q2.median", f0(q2$median_delay_min), f, "median_delay_min"); add("q2.mean", f0(q2$mean_delay_min), f, "mean_delay_min")
add("q2.share60", p1(q2$share_60_plus), f, "share_60_plus"); add("q2.share120", p1(q2$share_120_plus), f, "share_120_plus")
cz <- rd("07_q02_causes_overall.csv") %>% mutate(k = c("lateaircraft", "carrier", "nas", "weather", "security")[match(cause, cause_labels)])
for (i in seq_len(nrow(cz))) add(paste0("q2.cause.", cz$k[i]), p1(cz$share_of_minutes[i]), "07_q02_causes_overall.csv", paste0("row '", cz$cause[i], "', share_of_minutes"))
cbk <- rd("07_q02_causes_by_block.csv") %>% filter(cause == "Late-arriving aircraft")
for (i in seq_len(nrow(cbk))) add(paste0("q2.la.", slug(cbk$dep_block[i])), p0(cbk$share_of_minutes[i]), "07_q02_causes_by_block.csv",
                                  paste0("rows dep_block = ", cbk$dep_block[i], ", cause = Late-arriving aircraft, share_of_minutes"))

# -- sub-question 3: hour
hr <- rd("07_q03_by_hour.csv"); f <- "07_q03_by_hour.csv"
for (i in seq_len(nrow(hr))) {
  add(paste0("hr.", hr$dep_hour[i], ".share"), p1(hr$late_share[i]), f, paste0("row dep_hour = ", hr$dep_hour[i], ", late_share"))
  add(paste0("hr.", hr$dep_hour[i], ".n"), n0(hr$flights[i]), f, paste0("row dep_hour = ", hr$dep_hour[i], ", flights"))
}
hr_main <- hr %>% filter(flights >= 1000)
pk <- hr_main %>% slice_max(late_share, n = 1); lo <- hr_main %>% slice_min(late_share, n = 1)
add("hr.peak.label", pk$hour_label, f, "hour_label of the highest late_share (hours with 1,000+ flights)")
add("hr.peak.share", p1(pk$late_share), f, "highest late_share (hours with 1,000+ flights)")
add("hr.low.label", lo$hour_label, f, "hour_label of the lowest late_share (hours with 1,000+ flights)")
add("hr.low.share", p1(lo$late_share), f, "lowest late_share (hours with 1,000+ flights)")
aft <- hr %>% filter(dep_hour >= 13, dep_hour <= 20)
add("hr.1to8.min", p0(floor(100 * min(aft$late_share)) / 100), f, "lowest late_share among hours 1 PM to 8 PM, rounded down")
add("hr.1to8.max", p0(ceiling(100 * max(aft$late_share)) / 100), f, "highest late_share among hours 1 PM to 8 PM, rounded up")
blk <- rd("07_q03_by_block.csv"); add_rows(blk, "07_q03_by_block.csv", "dep_block", "blk", std)
arr <- d %>% filter(status == "Arrived")
add("night.long.share", p0(mean(arr$Distance[arr$dep_hour >= 21] >= 2000)), "data/processed/san_flights_clean.rds", "arrived flights with dep_hour 21 or 22: share with Distance of 2,000 miles or more")
add("evening.long.share", p0(mean(arr$Distance[arr$dep_hour >= 18 & arr$dep_hour <= 20] >= 2000)), "data/processed/san_flights_clean.rds", "arrived flights with dep_hour 18 to 20: share with Distance of 2,000 miles or more")

# -- sub-question 4: airline
air <- rd("07_q04_by_airline.csv"); add_rows(air, "07_q04_by_airline.csv", "airline", "air", std)
add("air.gap.wn.dl", f1(100 * (air$late_share[air$airline == "Southwest"] - air$late_share[air$airline == "Delta"])),
    "07_q04_by_airline.csv", "late_share of Southwest minus Delta, in percentage points")
add("air.wn.flightshare", p0(air$flights[air$airline == "Southwest"] / sum(air$flights)), "07_q04_by_airline.csv", "Southwest flights / all flights")

# -- sub-question 5: month and day
mon <- rd("07_q05_by_month.csv"); add_rows(mon, "07_q05_by_month.csv", "month_label", "mon", std)
mb <- mon %>% slice_min(late_share, n = 1); mw <- mon %>% slice_max(late_share, n = 1)
mname <- function(x) format(as.Date(paste("1", x), format = "%d %b %Y"), "%B %Y")
add("mon.best.label", mname(mb$month_label), "07_q05_by_month.csv", "month with the lowest late_share")
add("mon.best.share", p1(mb$late_share), "07_q05_by_month.csv", "lowest late_share")
add("mon.worst.label", mname(mw$month_label), "07_q05_by_month.csv", "month with the highest late_share")
add("mon.worst.share", p1(mw$late_share), "07_q05_by_month.csv", "highest late_share")
dm <- rd("07_q05_daily_by_month.csv"); dy <- rd("07_q05_daily.csv")
add("q5.days40", sum(dm$days_over_40pct), "07_q05_daily_by_month.csv", "sum of days_over_40pct")
add("q5.days40.aug", dm$days_over_40pct[dm$month_label == "Aug 2026"], "07_q05_daily_by_month.csv", "row Aug 2026, days_over_40pct")
add("q5.days40.feb", dm$days_over_40pct[dm$month_label == "Feb 2026"], "07_q05_daily_by_month.csv", "row Feb 2026, days_over_40pct")
wd_ <- dy %>% slice_max(late_share, n = 1)
add("q5.worstday.date", gsub("  ", " ", format(wd_$flight_date, "%B %e, %Y")), "07_q05_daily.csv", "flight_date of the highest late_share")
add("q5.worstday.share", p1(wd_$late_share), "07_q05_daily.csv", "highest late_share")
add("q5.worstday.n", n0(wd_$flights), "07_q05_daily.csv", "flights on that day")
add("q5.day.median", p1(median(dy$late_share)), "07_q05_daily.csv", "median of late_share over the days")
add("q5.day.lowest", p1(min(dy$late_share)), "07_q05_daily.csv", "lowest late_share")

# -- sub-question 6: weekday
wk <- rd("07_q06_by_weekday.csv"); add_rows(wk, "07_q06_by_weekday.csv", "weekday", "wd", std)
add("wd.gap", f1(100 * (max(wk$late_share) - min(wk$late_share))), "07_q06_by_weekday.csv", "highest minus lowest late_share, in percentage points")

# -- sub-question 7: destination
ds <- rd("07_q07_top15_destinations.csv"); add_rows(ds, "07_q07_top15_destinations.csv", "Dest", "dest", std[c("share", "n", "median")])
add("q7.top15.flightshare", p1(sum(ds$flights) / kn("arrived_flights")), "07_q07_top15_destinations.csv", "sum of flights / arrived_flights (07_key_numbers.csv)")
ds2 <- ds %>% arrange(desc(late_share))
add("q7.second.share", p1(ds2$late_share[2]), "07_q07_top15_destinations.csv", "second-highest late_share")
add("q7.lowest.share", p1(min(ds$late_share)), "07_q07_top15_destinations.csv", "lowest late_share")

# -- sub-question 8: distance
q8 <- rd("07_q08_distance_correlation.csv")
add("q8.r.delay", f2(q8$correlation[1]), "07_q08_distance_correlation.csv", "row 1, correlation")
add("q8.r.late", f2(q8$correlation[2]), "07_q08_distance_correlation.csv", "row 2, correlation")

# -- sub-question 9: the same flight last month
pv <- rd("07_q09_by_prev_record.csv")
for (i in seq_len(nrow(pv))) {
  add(paste0("prev.b", i, ".share"), p1(pv$late_share[i]), "07_q09_by_prev_record.csv", paste0("row '", pv$late_share_last_month[i], "', late_share"))
  add(paste0("prev.b", i, ".n"), n0(pv$flights[i]), "07_q09_by_prev_record.csv", paste0("row '", pv$late_share_last_month[i], "', flights"))
}
hi <- pv[4:6, ]; lw <- pv[1:3, ]; stopifnot(grepl("^30", pv$late_share_last_month[4]))
add("prev.30plus.share", p1(sum(hi$late_flights) / sum(hi$flights)), "07_q09_by_prev_record.csv", "rows '30 to 40%' and above: sum of late_flights / sum of flights")
add("prev.30plus.n", n0(sum(hi$flights)), "07_q09_by_prev_record.csv", "rows '30 to 40%' and above: sum of flights")
add("prev.under30.share", p1(sum(lw$late_flights) / sum(lw$flights)), "07_q09_by_prev_record.csv", "rows below 30%: sum of late_flights / sum of flights")
add("q9.r.late", f2(kn("cor_ArrDel15_prev_share")), "07_key_numbers.csv", "cor_ArrDel15_prev_share")
add("q9.r.delay", f2(kn("cor_ArrDelay_prev_share")), "07_key_numbers.csv", "cor_ArrDelay_prev_share")
add("q9.fm.n", n0(kn("flight_months_5plus")), "07_key_numbers.csv", "flight_months_5plus")
add("q9.fm.r", f2(kn("flight_months_correlation")), "07_key_numbers.csv", "flight_months_correlation")
add("q9.fm.slope", f2(kn("flight_months_slope")), "07_key_numbers.csv", "flight_months_slope")
add("q9.fm.slope10", f1(10 * kn("flight_months_slope")), "07_key_numbers.csv", "10 x flight_months_slope")

# -- sub-question 10: hour within airline
ba <- rd("07_q10_airline_before_after_noon.csv"); f <- "07_q10_airline_before_after_noon.csv"
for (i in seq_len(nrow(ba))) {
  a <- slug(ba$airline[i])
  add(paste0("ba.", a, ".before"), p1(ba[["late_share_Before noon"]][i]), f, paste0("row ", ba$airline[i], ", late_share_Before noon"))
  add(paste0("ba.", a, ".after"), p1(ba[["late_share_Noon or later"]][i]), f, paste0("row ", ba$airline[i], ", late_share_Noon or later"))
  add(paste0("ba.", a, ".gap"), f1(abs(ba$gap_points[i])), f, paste0("row ", ba$airline[i], ", gap_points (without the sign)"))
}
mid <- ba %>% filter(airline %in% c("SkyWest", "Alaska", "United", "Delta", "American"))
add("ba.others.gap.min", f0(floor(min(mid$gap_points))), f, "smallest gap_points among SkyWest, Alaska, United, Delta, American, rounded down")
add("ba.others.gap.max", f0(ceiling(max(mid$gap_points))), f, "largest gap_points among the same five, rounded up")
ha <- rd("07_q10_hour_by_airline.csv")
add("q10.delta.max", p1(max(ha$late_share[ha$airline == "Delta" & !ha$fewer_than_30])), "07_q10_hour_by_airline.csv", "highest late_share for Delta (hours with 30+ flights)")
wn_pm <- ha %>% filter(airline == "Southwest", dep_hour >= 13, dep_hour <= 20)
add("q10.wn.1to8.min", p0(floor(100 * min(wn_pm$late_share)) / 100), "07_q10_hour_by_airline.csv", "lowest late_share for Southwest, 1 PM to 8 PM, rounded down")

# -- sub-question 11: hour within month
bm <- rd("07_q11_block_by_month.csv")
for (i in seq_len(nrow(bm))) add(paste("bm", slug(bm$month_label[i]), slug(bm$dep_block[i]), sep = "."), p1(bm$late_share[i]), "07_q11_block_by_month.csv",
                                 paste0("row month_label = ", bm$month_label[i], ", dep_block = ", bm$dep_block[i], ", late_share"))
hm <- rd("07_q11_hour_by_month.csv")
add("q11.cells", nrow(hm), "07_q11_hour_by_month.csv", "number of rows (month x hour cells)")
add("q11.mincell", n0(min(hm$flights)), "07_q11_hour_by_month.csv", "smallest value of flights")
bmw <- bm %>% filter(dep_block %in% c("Morning (6-9 AM)", "Evening (6-8 PM)")) %>% select(month_label, dep_block, late_share) %>%
  pivot_wider(names_from = dep_block, values_from = late_share) %>% mutate(gap = `Evening (6-8 PM)` - `Morning (6-9 AM)`)
add("q11.months.evening.higher", sum(bmw$gap > 0), "07_q11_block_by_month.csv", "months in which the Evening late_share is above the Morning one")
add("q11.gap.min.label", mname(bmw$month_label[which.min(bmw$gap)]), "07_q11_block_by_month.csv", "month with the smallest Evening minus Morning gap")
add("q11.gap.min", f1(100 * min(bmw$gap)), "07_q11_block_by_month.csv", "smallest Evening minus Morning gap, percentage points")
add("q11.gap.max.label", mname(bmw$month_label[which.max(bmw$gap)]), "07_q11_block_by_month.csv", "month with the largest gap")
add("q11.gap.max", f1(100 * max(bmw$gap)), "07_q11_block_by_month.csv", "largest Evening minus Morning gap, percentage points")

# -- sub-question 12: missing and unusual values
sm <- rd("07_q12a_status_by_month.csv") %>% arrange(desc(cancelled_share))
add("q12.canc.top1.label", mname(sm$month_label[1]), "07_q12a_status_by_month.csv", "month with the highest cancelled_share")
add("q12.canc.top1.share", p1(sm$cancelled_share[1]), "07_q12a_status_by_month.csv", "highest cancelled_share")
add("q12.canc.top2.label", mname(sm$month_label[2]), "07_q12a_status_by_month.csv", "month with the second-highest cancelled_share")
add("q12.canc.top2.share", p1(sm$cancelled_share[2]), "07_q12a_status_by_month.csv", "second-highest cancelled_share")
add("q12.rec.share", p1(wr$late_share[1]), "07_q12b_with_without_record.csv", "row 'Has a record', late_share")
add("q12.norec.share", p1(wr$late_share[2]), "07_q12b_with_without_record.csv", "row 'No record', late_share")
cv <- rd("07_q12b_record_coverage_by_airline.csv")
for (i in seq_len(nrow(cv))) add(paste0("cov.", slug(cv$airline[i])), p0(cv$share_with_record[i]), "07_q12b_record_coverage_by_airline.csv", paste0("row ", cv$airline[i], ", share_with_record"))
oth <- cv %>% filter(!airline %in% c("Southwest"))
add("cov.others.min", p0(min(oth$share_with_record)), "07_q12b_record_coverage_by_airline.csv", "lowest share_with_record among the other airlines")
add("cov.others.max", p0(max(oth$share_with_record)), "07_q12b_record_coverage_by_airline.csv", "highest share_with_record among the other airlines")
cm <- rd("07_q12b_record_coverage_by_month.csv"); f <- "07_q12b_record_coverage_by_month.csv"
add("cov.wn.months.under20", sum(cm$southwest_share_with_record < 0.20), f, "months with southwest_share_with_record below 0.20")
add("cov.wn.aug.n", n0(cm$southwest_with_record[cm$month_label == "Aug 2026"]), f, "row Aug 2026, southwest_with_record")
add("cov.wn.aug.all", n0(cm$southwest_flights[cm$month_label == "Aug 2026"]), f, "row Aug 2026, southwest_flights")
add("cov.others.month.min", p0(min(cm$other_airlines_share_with_record)), f, "lowest other_airlines_share_with_record")
add("cov.others.month.max", p0(max(cm$other_airlines_share_with_record)), f, "highest other_airlines_share_with_record")
t1 <- rd("07_q12c_top1pct.csv"); f <- "07_q12c_top1pct.csv"
add("top1.cutoff", f0(t1$cutoff_min), f, "cutoff_min"); add("top1.n", n0(t1$flights_at_or_above), f, "flights_at_or_above")
add("top1.minutes.share", p0(t1$share_of_late_minutes), f, "share_of_late_minutes")
add("top1.mean.without", f1(t1$mean_delay_without_them), f, "mean_delay_without_them")
cs <- rd("07_q12c_correlation_sensitivity.csv")
add("top1.r.delay.without", f2(cs$cor_prev_share_ArrDelay[2]), "07_q12c_correlation_sensitivity.csv", "row 2, cor_prev_share_ArrDelay")

# -- correlation matrix
cp <- rd("07_correlation_pairs.csv")
cpair <- function(a, b) cp$correlation[(cp$var1 == a & cp$var2 == b) | (cp$var1 == b & cp$var2 == a)]
pairs_wanted <- list(c("cor.dist.time", "Distance", "CRSElapsedTime"), c("cor.delay.dep", "ArrDelay", "DepDelay"),
                     c("cor.prev.prevmean", "prev_late15_share", "prev_mean_delay"), c("cor.late.prev", "ArrDel15", "prev_late15_share"),
                     c("cor.delay.prev", "ArrDelay", "prev_late15_share"), c("cor.late.hour", "ArrDel15", "dep_hour"),
                     c("cor.delay.hour", "ArrDelay", "dep_hour"), c("cor.late.dist", "ArrDel15", "Distance"),
                     c("cor.late.weekend", "ArrDel15", "weekend"), c("cor.late.delay", "ArrDel15", "ArrDelay"))
for (p in pairs_wanted) { v <- cpair(p[2], p[3]); stopifnot(length(v) == 1); add(p[1], f2(v), "07_correlation_pairs.csv", paste0("pair ", p[2], " and ", p[3])) }

# -- the two models
e1 <- rd("09_model1_estimates.csv"); e2 <- rd("09_model2_estimates.csv"); stopifnot(identical(e1$term, e2$term))
fit1 <- rd("09_model1_fit.csv"); fit2 <- rd("09_model2_fit.csv")
term_key <- function(e) ifelse(e$term == "(Intercept)", "int", ifelse(e$term == "prev_late15_share", "prev", slug(e$level)))
e1$k <- term_key(e1); e2$k <- term_key(e2)
for (i in seq_len(nrow(e1))) {
  add(paste0("m1.s.", e1$k[i]), sg(e1$estimate[i], 1), "09_model1_estimates.csv", paste0("term ", e1$term[i], ", estimate (signed, minutes)"))
  add(paste0("m1.a.", e1$k[i]), f1(abs(e1$estimate[i])), "09_model1_estimates.csv", paste0("term ", e1$term[i], ", estimate (without the sign, minutes)"))
  add(paste0("m2.s.", e2$k[i]), sg(100 * e2$estimate[i], 1), "09_model2_estimates.csv", paste0("term ", e2$term[i], ", estimate x 100 (signed, percentage points)"))
  add(paste0("m2.a.", e2$k[i]), f1(abs(100 * e2$estimate[i])), "09_model2_estimates.csv", paste0("term ", e2$term[i], ", estimate x 100 (without the sign)"))
}
add("m1.prev10", f1(e1$estimate[e1$k == "prev"] / 10), "09_model1_estimates.csv", "term prev_late15_share, estimate / 10")
add("m2.prev10", f1(100 * e2$estimate[e2$k == "prev"] / 10), "09_model2_estimates.csv", "term prev_late15_share, estimate x 100 / 10")
add("m2.prev.raw", f3(e2$estimate[e2$k == "prev"]), "09_model2_estimates.csv", "term prev_late15_share, estimate")
add("m2.int.raw", f3(e2$estimate[e2$k == "int"]), "09_model2_estimates.csv", "term (Intercept), estimate")
add("n.slopes", nrow(e1) - 1, "09_model1_estimates.csv", "number of rows minus the intercept")
f <- "09_model1_fit.csv"
add("m1.r2", f3(fit1$r_squared), f, "r_squared"); add("m1.r2.pct", p0(fit1$r_squared), f, "r_squared as a percentage")
add("m1.rmse", f1(fit1$rmse_min), f, "rmse_min"); add("m1.sd", f1(fit1$sd_of_target_min), f, "sd_of_target_min")
add("m1.mean", f1(fit1$mean_target_min), f, "mean_target_min"); add("m1.mae", f1(fit1$mean_abs_error_min), f, "mean_abs_error_min")
add("m1.pred.min", f1(fit1$smallest_prediction_min), f, "smallest_prediction_min"); add("m1.pred.max", f1(fit1$largest_prediction_min), f, "largest_prediction_min")
f <- "09_model2_fit.csv"
add("m2.r2", f3(fit2$r_squared), f, "r_squared"); add("m2.r2.pct", p0(fit2$r_squared), f, "r_squared as a percentage")
add("m2.acc", p1(fit2$share_classified_correctly), f, "share_classified_correctly")
add("m2.base", p1(fit2$share_always_guess_not_late), f, "share_always_guess_not_late")
add("m2.gain", f1(100 * (fit2$share_classified_correctly - fit2$share_always_guess_not_late)), f, "share_classified_correctly minus share_always_guess_not_late, percentage points")
add("m2.share.late", p1(fit2$share_late_actual), f, "share_late_actual")
add("m2.flagged", n0(fit2$predicted_late), f, "predicted_late"); add("m2.caught", n0(fit2$late_flights_caught), f, "late_flights_caught")
add("m2.late", n0(fit2$late_flights), f, "late_flights")
add("m2.caught.share", p1(fit2$late_flights_caught / fit2$late_flights), f, "late_flights_caught / late_flights")
add("m2.precision", p1(fit2$late_flights_caught / fit2$predicted_late), f, "late_flights_caught / predicted_late")
add("m2.below0", n0(fit2$predictions_below_0), f, "predictions_below_0"); add("m2.above1", n0(fit2$predictions_above_1), f, "predictions_above_1")
add("m2.outside.share", p1(fit2$share_outside_0_1), f, "share_outside_0_1")
add("m2.pred.min", f3(fit2$smallest_prediction), f, "smallest_prediction"); add("m2.pred.max", f3(fit2$largest_prediction), f, "largest_prediction")
cf <- rd("09_model2_confusion.csv"); f <- "09_model2_confusion.csv"
cfv <- function(a, p) cf$flights[grepl(a, cf$actual) & grepl(p, cf$predicted)]
add("m2.tp", n0(cfv("^Actually late", "^Predicted late")), f, "actually late, predicted late")
add("m2.fn", n0(cfv("^Actually late", "^Predicted not late")), f, "actually late, predicted not late")
add("m2.fp", n0(cfv("^Actually not late", "^Predicted late")), f, "actually not late, predicted late")
add("m2.tn", n0(cfv("^Actually not late", "^Predicted not late")), f, "actually not late, predicted not late")
bd <- rd("09_model2_predicted_vs_actual_bands.csv"); f <- "09_model2_predicted_vs_actual_bands.csv"
for (i in seq_len(nrow(bd))) {
  add(paste0("band", i, ".n"), n0(bd$flights[i]), f, paste0("row '", bd$predicted_probability[i], "', flights"))
  add(paste0("band", i, ".pred"), f2(bd$mean_predicted[i]), f, paste0("row '", bd$predicted_probability[i], "', mean_predicted"))
  add(paste0("band", i, ".actual"), p1(bd$share_actually_late[i]), f, paste0("row '", bd$predicted_probability[i], "', share_actually_late"))
}
mid_b <- bd %>% filter(mean_predicted >= 0.1, mean_predicted < 0.5)
add("band.mid.maxgap", f0(ceiling(max(abs(100 * (mid_b$mean_predicted - mid_b$share_actually_late))))), f, "bands from 0.1 to 0.5: largest gap between mean_predicted and share_actually_late, in points, rounded up")
sc <- rd("09_scenarios.csv"); f <- "09_scenarios.csv"
for (i in seq_len(nrow(sc))) {
  k <- paste0("sc.", c("a", "b", "c")[i])
  add(paste0(k, ".delay"), f1(sc$predicted_delay_min[i]), f, paste0("case ", LETTERS[i], ", predicted_delay_min"))
  add(paste0(k, ".delay.abs"), f0(abs(sc$predicted_delay_min[i])), f, paste0("case ", LETTERS[i], ", predicted_delay_min (rounded, without the sign)"))
  add(paste0(k, ".prob"), f2(sc$predicted_probability_late[i]), f, paste0("case ", LETTERS[i], ", predicted_probability_late"))
  add(paste0(k, ".prob.pct"), p0(sc$predicted_probability_late[i]), f, paste0("case ", LETTERS[i], ", predicted_probability_late as a percentage"))
  add(paste0(k, ".n"), n0(sc$flights_like_this_in_the_data[i]), f, paste0("case ", LETTERS[i], ", flights_like_this_in_the_data"))
  add(paste0(k, ".prev"), p0(sc$prev_late15_share[i]), f, paste0("case ", LETTERS[i], ", prev_late15_share"))
}
sn <- rd("09_sensitivity.csv"); f <- "09_sensitivity.csv"
add("sens.m1.r2", f3(sn$r_squared[2]), f, "row 2, r_squared"); add("sens.m1.slope", f1(sn$slope_late_share_last_month[2]), f, "row 2, slope")
add("sens.m1.rmse", f1(sn$rmse[2]), f, "row 2, rmse"); add("sens.m1.n", n0(sn$flights[2]), f, "row 2, flights")
add("sens.m2.r2", f3(sn$r_squared[4]), f, "row 4, r_squared"); add("sens.m2.slope", f3(sn$slope_late_share_last_month[4]), f, "row 4, slope")
ss <- rd("09_sensitivity_model1_slopes.csv"); f <- "09_sensitivity_model1_slopes.csv"
add("sens.flips", sum(ss$sign_changes), f, "rows with sign_changes = TRUE")
add("sens.same.share", p0(mean(!ss$sign_changes)), f, "share of rows with sign_changes = FALSE")
ss$k <- ifelse(ss$term == "prev_late15_share", "prev", slug(ss$level))
for (i in which(ss$sign_changes)) add(paste0("sens.s.", ss$k[i]), sg(ss$slope_without_top1pct_min[i], 1), f, paste0("term ", ss$term[i], ", slope_without_top1pct_min"))
flipped_airlines <- ss %>% filter(sign_changes, grepl("^Airline", group))
add("sens.flips.airlines", nrow(flipped_airlines), f, "airline rows with sign_changes = TRUE")
add("sens.airlines.negative", sum(ss$slope_without_top1pct_min[grepl("^Airline", ss$group)] < 0), f, "airline rows with a negative slope_without_top1pct_min")
add("n.airline.slopes", sum(grepl("^Airline", ss$group)), f, "airline rows")

# ---- statements the report makes in words, checked against the data (the script stops if one no longer holds) ----
ab <- arr %>% group_by(dep_block, airline_group) %>% summarise(n = n(), s = mean(ArrDel15), .groups = "drop") %>% filter(n >= 30) %>%
  group_by(dep_block) %>% slice_min(s, n = 1) %>% ungroup()
stopifnot(all(ab$airline_group[!grepl("^Night", ab$dep_block)] == "DL"))                               # Delta lowest from morning to evening
stopifnot(setequal(mon %>% slice_max(late_share, n = 4) %>% pull(month_label), c("Jun 2026", "Jul 2026", "Aug 2026", "Sep 2026")))   # the four worst months
stopifnot(setequal(wk %>% slice_min(late_share, n = 3) %>% pull(weekday), c("Sat", "Tue", "Wed")))     # the three best days
stopifnot(all(bd$share_actually_late == cummax(bd$share_actually_late)))                              # the risk bands are in order
stopifnot(ds2$Dest[1] == "SFO", ds2$Dest[2] == "AUS", ds$Dest[which.min(ds$late_share)] == "LAX")
stopifnot(all(diff(pv$late_share) > 0))                                                               # late share rises with last month's record
stopifnot(sc$predicted_probability_late[2] >= 0.5, all(sc$predicted_probability_late[c(1, 3)] < 0.5), sc$predicted_probability_late[1] < 0)
cat("Statements made in words: all hold.\n")

numbers <- bind_rows(reg)
write_csv(numbers, "output/tables/10_report_numbers.csv")
cat("Numbers registered:", nrow(numbers), "\n")

# ---- LaTeX helpers ----
tex <- function(x) {
  x <- as.character(x)
  x <- gsub("\\", "\001", x, fixed = TRUE)
  x <- gsub("([&%$#_{}])", "\\\\\\1", x)
  x <- gsub("~", "\\\\textasciitilde{}", x); x <- gsub("\\^", "\\\\textasciicircum{}", x)
  x <- gsub("\001", "\\\\textbackslash{}", x)
  x <- gsub('"([^"]*)"', "``\\1''", x)
  x <- gsub("\u2013", "--", x); x <- gsub("\u2014", "---", x); x <- gsub("\u2212", "$-$", x)
  x <- gsub("[\u2018\u2019]", "'", x); x <- gsub("\u201c", "``", x); x <- gsub("\u201d", "''", x)
  x <- gsub("\u2265", "$\\\\ge$", x); x <- gsub("\u2264", "$\\\\le$", x); x <- gsub("\u00d7", "$\\\\times$", x)
  x
}
minus <- function(x) sub("^-", "$-$", x)                       # a leading hyphen becomes a minus sign
write_tex <- function(lines, file) {
  bad <- grep("[^\001-\177]", lines, perl = TRUE)
  if (length(bad)) stop("Non-ASCII character in ", file, ": ", lines[bad[1]])
  writeLines(c("% Generated by scripts/10_report_inputs.R from the files in output/tables. Do not edit by hand.", lines), file.path("report/static/generated", file))
}

# numbers.tex
write_tex(paste0("\\setval{", numbers$key, "}{", minus(tex(numbers$value)), "}"), "numbers.tex")

# Table: key variables (definitions from the codebook)
kv <- c("ArrDelay", "ArrDel15", "prev_late15_share", "dep_block", "airline_group", "month_label", "weekday", "DepDelay")
kvt <- cb %>% filter(variable %in% kv) %>% mutate(variable = factor(variable, kv)) %>% arrange(variable)
stopifnot(nrow(kvt) == length(kv))
write_tex(c("\\begin{tabular}{@{}p{0.19\\textwidth}p{0.09\\textwidth}>{\\raggedright\\arraybackslash}p{0.43\\textwidth}>{\\raggedright\\arraybackslash}p{0.21\\textwidth}@{}}", "\\toprule",
            "Variable & Type & Definition & Role in this project \\\\", "\\midrule",
            paste0("\\texttt{", tex(kvt$variable), "} & ", tex(kvt$type), " & ", tex(sub("^BTS: ", "", kvt$definition)), " & ", tex(kvt$role), " \\\\"),
            "\\bottomrule", "\\end{tabular}"), "tab_variables.tex")

# Table: the correlation matrix (variables numbered, so that it fits the page)
cmx <- rd("07_correlation_matrix.csv"); vars <- cmx$variable
short <- c(ArrDelay = "Arrival delay (min)", ArrDel15 = "Late 15+ min (1 = yes)", arr_late30 = "Late 30+ min (1 = yes)",
           prev_late15_share = "Late share last month", prev_mean_delay = "Mean delay last month (min)", prev_trips = "Trips last month",
           dep_hour = "Departure hour", Distance = "Distance (miles)", CRSElapsedTime = "Scheduled flight time (min)",
           weekend = "Weekend (1 = yes)", DepDelay = "Departure delay (min)*")
stopifnot(all(vars %in% names(short)))
rows <- sapply(seq_along(vars), function(i) {
  cells <- sapply(seq_along(vars), function(j) if (j > i) "" else if (j == i) "1" else minus(f2(cmx[[vars[j]]][i])))
  paste0(i, ". ", tex(short[[vars[i]]]), " & ", paste(cells, collapse = " & "), " \\\\")
})
write_tex(c("\\setlength{\\tabcolsep}{3.5pt}", paste0("\\begin{tabular}{@{}l", strrep("r", length(vars)), "@{}}"), "\\toprule",
            paste0(" & ", paste0("(", seq_along(vars), ")", collapse = " & "), " \\\\"), "\\midrule", rows, "\\bottomrule", "\\end{tabular}"),
          "tab_correlation.tex")

# Table: slopes of both models
grp_short <- c("Intercept" = "Intercept", "Same flight's late share last month (0 to 1)" = "Same flight last month")
est <- e1 %>% transmute(group, level, m1 = estimate, se1 = std_error) %>% bind_cols(e2 %>% transmute(m2 = estimate, se2 = std_error))
est_rows <- character(0); last_group <- ""
for (i in seq_len(nrow(est))) {
  g <- est$group[i]
  if (g != last_group && !g %in% names(grp_short)) est_rows <- c(est_rows, paste0("\\addlinespace \\multicolumn{5}{@{}l}{\\textit{", tex(g), "}} \\\\"))
  lab <- if (g == "Intercept") "Intercept (base categories, late share last month 0)" else if (g %in% names(grp_short)) "Same flight's late share last month, per 1.0" else paste0("\\quad ", tex(est$level[i]))
  est_rows <- c(est_rows, paste0(lab, " & ", minus(sg(est$m1[i], 2)), " & ", f2(est$se1[i]), " & ", minus(sg(100 * est$m2[i], 2)), " & ", f2(100 * est$se2[i]), " \\\\"))
  last_group <- g
}
write_tex(c("\\begin{tabular}{@{}lrrrr@{}}", "\\toprule",
            " & \\multicolumn{2}{c}{Model 1: arrival delay} & \\multicolumn{2}{c}{Model 2: late, yes or no} \\\\",
            " & \\multicolumn{2}{c}{(minutes)} & \\multicolumn{2}{c}{(percentage points)} \\\\", "\\cmidrule(lr){2-3} \\cmidrule(l){4-5}",
            "Predictor & Slope & Std.\\ error & Slope & Std.\\ error \\\\", "\\midrule", est_rows, "\\midrule",
            paste0("Flights & \\multicolumn{2}{r}{", n0(fit1$flights), "} & \\multicolumn{2}{r}{", n0(fit2$flights), "} \\\\"),
            paste0("R-squared & \\multicolumn{2}{r}{", f3(fit1$r_squared), "} & \\multicolumn{2}{r}{", f3(fit2$r_squared), "} \\\\"),
            "\\bottomrule", "\\end{tabular}"), "tab_models.tex")

# The two fitted equations, written out in full
eq <- function(e, d, head) {
  grp <- function(prefix, name, base) { x <- e %>% filter(startsWith(term, prefix))
    paste0("\\quad + ", name, ": ", paste0(tex(sub(" \\(.*$", "", x$level)), " ", minus(sg(x$estimate, d)), collapse = ", "), " (", base, " 0)") }
  c("\\begin{quote}\\small\\raggedright", paste0(head, " = ", minus(formatC(e$estimate[1], format = "f", digits = d)), " + ",
      formatC(e$estimate[e$term == "prev_late15_share"], format = "f", digits = d), " $\\times$ (the same flight's late share last month, from 0 to 1)\\\\"),
    paste0(grp("dep_block", "time of day", "Morning"), "\\\\"), paste0(grp("airline", "airline", "Southwest"), "\\\\"),
    paste0(grp("month_label", "month", "Oct 2025"), "\\\\"), grp("weekday", "day of the week", "Mon"), "\\end{quote}")
}
write_tex(eq(e1, 2, "Predicted arrival delay (minutes)"), "eq_model1.tex")
write_tex(eq(e2, 4, "Predicted probability of arriving late"), "eq_model2.tex")

# Table: classification table
write_tex(c("\\setlength{\\tabcolsep}{4pt}", "\\begin{tabular}{@{}lrrr@{}}", "\\toprule", " & Predicted & Predicted & \\\\", " & not late & late & Total \\\\", "\\midrule",
            paste0("Actually not late & ", n0(cfv("^Actually not late", "^Predicted not late")), " & ", n0(cfv("^Actually not late", "^Predicted late")), " & ",
                   n0(cfv("^Actually not late", "^Predicted not late") + cfv("^Actually not late", "^Predicted late")), " \\\\"),
            paste0("Actually late & ", n0(cfv("^Actually late", "^Predicted not late")), " & ", n0(cfv("^Actually late", "^Predicted late")), " & ",
                   n0(cfv("^Actually late", "^Predicted not late") + cfv("^Actually late", "^Predicted late")), " \\\\"), "\\midrule",
            paste0("Total & ", n0(cfv("^Actually not late", "^Predicted not late") + cfv("^Actually late", "^Predicted not late")), " & ", n0(fit2$predicted_late), " & ", n0(fit2$flights), " \\\\"),
            "\\bottomrule", "\\end{tabular}"), "tab_confusion.tex")

# Table: predicted probability against what happened
write_tex(c("\\setlength{\\tabcolsep}{4pt}", "\\begin{tabular}{@{}lrrr@{}}", "\\toprule", "Predicted & Flights & Mean predicted & Actually late \\\\", "\\midrule",
            paste0(tex(bd$predicted_probability), " & ", n0(bd$flights), " & ", minus(f2(bd$mean_predicted)), " & ", tex(p1(bd$share_actually_late)), " \\\\"),
            "\\bottomrule", "\\end{tabular}"), "tab_bands.tex")

# Table: the three cases
write_tex(c("\\begin{tabular}{@{}p{0.44\\textwidth}rrr@{}}", "\\toprule",
            "Case & Predicted delay & Predicted & Flights like this \\\\", " & (minutes) & probability late & in the data \\\\", "\\midrule",
            paste0(tex(paste0(sub("\\..*$", "", sc$case), ". ", sc$airline, ", ", tolower(sub(" \\(.*$", "", sc$dep_block)), ", ", sc$weekday, ", ", sc$month_label,
                              ", late share last month ", p0(sc$prev_late15_share))),
                   " & ", minus(f1(sc$predicted_delay_min)), " & ", minus(f2(sc$predicted_probability_late)), " & ", n0(sc$flights_like_this_in_the_data), " \\\\"),
            "\\bottomrule", "\\end{tabular}"), "tab_scenarios.tex")

# Appendix A: the codebook
write_tex(c("\\begin{longtable}{@{}p{0.20\\textwidth}p{0.08\\textwidth}>{\\raggedright\\arraybackslash}p{0.36\\textwidth}>{\\raggedright\\arraybackslash}p{0.17\\textwidth}p{0.08\\textwidth}@{}}", "\\toprule",
            "Variable & Type & Definition & Values & Missing \\\\", "\\midrule", "\\endhead",
            paste0("\\texttt{", gsub("\\_", "\\_\\allowbreak ", tex(cb$variable), fixed = TRUE), "} & ", tex(cb$type), " & ", tex(cb$definition), " & ", tex(cb$values), " & ", n0(cb$missing_n), " \\\\"),
            "\\bottomrule", "\\end{longtable}"), "tab_codebook.tex")

# Appendix B: the wrangling log
write_tex(c("\\begin{longtable}{@{}p{0.04\\textwidth}>{\\raggedright\\arraybackslash}p{0.35\\textwidth}>{\\raggedright\\arraybackslash}p{0.30\\textwidth}>{\\raggedright\\arraybackslash}p{0.09\\textwidth}>{\\raggedright\\arraybackslash}p{0.09\\textwidth}@{}}", "\\toprule",
            "Step & What changed & Why & Rows before & Rows after \\\\", "\\midrule", "\\endhead",
            paste0(steps$step, " & ", tex(steps$what), " & ", tex(steps$why), " & ", n0(steps$rows_before), " & ", n0(steps$rows_after), " \\\\"),
            "\\bottomrule", "\\end{longtable}"), "tab_wrangling.tex")

# ---- figures the report uses (copies; the originals stay in output/figures) ----
figs <- c("fig01_delay_distribution.pdf", "fig02_causes_by_time_of_day.pdf", "fig03_late_share_by_hour.pdf", "fig04_late_share_by_airline.pdf",
          "fig05_daily_late_share_by_month.pdf", "fig07_late_share_by_destination.pdf", "fig09_last_month_vs_this_month.pdf",
          "fig10_hour_within_airline.pdf", "fig11_late_share_month_by_hour.pdf", "fig12_correlation_heatmap.pdf",
          "fig13_model1_predicted_vs_actual.png", "fig15_model2_predicted_probability.pdf")   # fig13 as PNG: 65,812 points make the PDF slow to open
stopifnot(all(file.exists(file.path("output/figures", figs))))
old <- list.files("report/static/figures", full.names = TRUE)
ok <- file.copy(file.path("output/figures", figs), "report/static/figures", overwrite = TRUE); stopifnot(all(ok))
cat("Figures copied to report/static/figures:", length(figs), "\n")

# ---- the number audit (Prompt 10.2): every \val{key} in the report text against the register ----
tex_files <- c("report/static/main.tex", list.files("report/static/sections", pattern = "\\.tex$", full.names = TRUE))
tex_files <- tex_files[file.exists(tex_files)]
audit <- map_dfr(tex_files, function(f) {
  lines <- readLines(f, warn = FALSE)
  map_dfr(seq_along(lines), function(i) {
    keys <- str_match_all(gsub("(?<!\\\\)%.*$", "", lines[i], perl = TRUE), "\\\\val\\{([^}]*)\\}")[[1]][, 2]
    if (length(keys)) tibble(file = sub("report/static/", "", f), line = i, key = keys) else tibble()
  })
})
if (nrow(audit)) {
  audit <- audit %>% left_join(numbers, by = "key")
  missing <- audit %>% filter(is.na(value))
  # digits typed directly into the text (outside \val, labels, references and comments), listed for a reader to check
  typed <- map_dfr(tex_files, function(f) {
    lines <- readLines(f, warn = FALSE)
    clean <- gsub("(?<!\\\\)%.*$", "", lines, perl = TRUE)
    if (grepl("main.tex$", f)) clean[seq_len(grep("\\\\begin\\{document\\}", clean)[1])] <- ""
    clean <- gsub("\\\\fig\\{[^}]*\\}", "", clean); clean <- gsub("\\\\(vspace\\*?|hspace\\*?)\\{[^}]*\\}", "", clean); clean <- gsub("p\\{[0-9.]+\\\\textwidth\\}", "", clean)
    clean <- gsub("\\\\(val|ref|label|cite|input|includegraphics|url|href|autoref|pageref)(\\[[^]]*\\])?\\{[^}]*\\}", "", clean)
    clean <- gsub("\\\\(begin|end)\\{[^}]*\\}(\\[[^]]*\\])?(\\{[^}]*\\})?", "", clean)
    hit <- grepl("[0-9]", clean)
    tibble(file = sub("report/static/", "", f), line = which(hit), text = str_squish(clean[hit]))
  })
  md <- c("# Number audit of the static report (Prompt 10.2)",
          "_Generated by `scripts/10_report_inputs.R`. Every number the report quotes from the analysis is written as a key; the script fills in the value from the file and cell named here, so the text holds no typed result._", "",
          paste0("- Keys used in the report text: ", n_distinct(audit$key), " (", nrow(audit), " uses). Keys in the register: ", nrow(numbers), "."),
          paste0("- **Keys with no source: ", nrow(missing), "**", if (nrow(missing)) paste0(" (", paste(unique(missing$key), collapse = ", "), ")") else "", "."),
          "- Numbers that do not match their source: none are possible for keyed numbers, because each value is read from its source when the script runs.", "",
          "## Every keyed number, where it is used and where it comes from", "",
          "| File | Line | Key | Value printed | Source file | Source cell |", "|---|---|---|---|---|---|",
          with(audit, paste0("| `", file, "` | ", line, " | `", key, "` | ", ifelse(is.na(value), "**MISSING**", value), " | `", source_file, "` | ", source_cell, " |")), "",
          "## Digits typed directly into the text", "",
          "These lines contain a digit that is not a keyed number. They should be definitions, names, dates and labels (\"15 or more minutes\", \"October 2025\", \"BUAN 381\"), not results. Listed so that a reader can check.", "",
          "| File | Line | Text |", "|---|---|---|", with(typed, paste0("| `", file, "` | ", line, " | ", gsub("\\|", "/", str_trunc(text, 220)), " |")))
  writeLines(md, "documentation/number_audit.md")
  cat("Report text: ", n_distinct(audit$key), " keys used; ", nrow(missing), " without a source; ", nrow(typed), " lines with typed digits (documentation/number_audit.md)\n", sep = "")
  if (nrow(missing)) stop("The report uses number keys that are not in the register: ", paste(unique(missing$key), collapse = ", "))
} else cat("No report text found yet; the audit is written once report/static/main.tex exists.\n")

# ---- the zip for Overleaf (Prompt 10.3): only what Overleaf needs to compile, main.tex at the top level ----
if (file.exists("report/static/main.tex")) {
  zipfile <- file.path(getwd(), "report", "overleaf_upload.zip")
  if (file.exists(zipfile)) invisible(file.remove(zipfile))
  owd <- setwd("report/static")
  inc <- c("main.tex", "references.bib", list.files("sections", pattern = "\\.tex$", full.names = TRUE),
           list.files("generated", pattern = "\\.tex$", full.names = TRUE), file.path("figures", figs))
  status <- utils::zip(zipfile, inc, flags = "-q -X")
  setwd(owd); stopifnot(status == 0)
  cat("Overleaf zip: report/overleaf_upload.zip, ", length(inc), " files, ", round(file.size(zipfile) / 1e6, 2), " MB\n", sep = "")
}
