# 04_clean.R  (Prompt 5.3: carry out the approved cleaning plan)
# Builds the analysis file: SAN departures Oct 2025 - Sep 2026, with derived variables.
# No row is deleted except the Sep 2025 rows, which serve only as October's prior-month record.
# No value is capped, filled in or recoded away. Cancelled and diverted flights stay in the file.
# Reads:  data/processed/02_san_extract.csv, data/raw/lookups/L_UNIQUE_CARRIERS.csv,
#         output/tables/02_extract_counts.csv
# Writes: data/processed/san_flights_clean.csv, data/processed/san_flights_clean.rds,
#         output/tables/04_clean_steps.csv, documentation/wrangling_log.md
# Packages: tidyverse
suppressPackageStartupMessages(library(tidyverse))

raw <- read_csv("data/processed/02_san_extract.csv", show_col_types = FALSE,
                col_types = cols(.default = col_character(), Year = "d", Month = "d", DayofMonth = "d",
                                 DayOfWeek = "d", Flight_Number_Reporting_Airline = "d", CRSElapsedTime = "d",
                                 Distance = "d", DepDelay = "d", ArrDelay = "d", ArrDel15 = "d", Cancelled = "d",
                                 Diverted = "d", CarrierDelay = "d", WeatherDelay = "d", NASDelay = "d",
                                 SecurityDelay = "d", LateAircraftDelay = "d"))
carriers <- read_csv("data/raw/lookups/L_UNIQUE_CARRIERS.csv", show_col_types = FALSE)
steps <- tibble()
log_step <- function(what, why, before, after) {
  steps <<- bind_rows(steps, tibble(what = what, why = why, rows_before = before, rows_after = after))
}

# Step 2: prior-month record of each flight, built from every month including Sep 2025.
# A "flight" = airline + flight number + destination. Record = share of that flight's trips
# last month that arrived 15+ minutes late, their mean arrival delay, and the number of trips.
# Requires at least 5 trips with an arrival recorded (roughly weekly service or more).
MIN_TRIPS <- 5
record <- raw %>%
  filter(!is.na(ArrDelay)) %>%
  mutate(ym = Year * 12 + Month) %>%
  group_by(Reporting_Airline, Flight_Number_Reporting_Airline, Dest, ym) %>%
  summarise(prev_trips = n(), prev_late15_share = mean(ArrDel15), prev_mean_delay = mean(ArrDelay),
            .groups = "drop") %>%
  filter(prev_trips >= MIN_TRIPS) %>%
  mutate(ym = ym + 1)

# Step 3: keep the analysis window (Oct 2025 - Sep 2026)
n0 <- nrow(raw)
d <- raw %>% filter(!(Year == 2025 & Month == 9))
log_step("Removed the Sep 2025 flights from the analysis file",
         "They are outside the study period; they were downloaded only to give October 2025 flights a prior-month record (step 4)",
         n0, nrow(d))

# Step 4: derived variables (no rows change)
block_levels <- c("Morning (6-9 AM)", "Midday (10 AM-1 PM)", "Afternoon (2-5 PM)", "Evening (6-8 PM)", "Night (9-10 PM)")
month_levels <- format(seq(as.Date("2025-10-01"), as.Date("2026-09-01"), by = "month"), "%b %Y")
weekday_levels <- c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
n_by_airline <- count(d, Reporting_Airline)
small <- n_by_airline %>% filter(n < 1000) %>% pull(Reporting_Airline)
n1 <- nrow(d)
d <- d %>%
  mutate(ym = Year * 12 + Month) %>%
  left_join(record, by = c("Reporting_Airline", "Flight_Number_Reporting_Airline", "Dest", "ym")) %>%
  left_join(rename(carriers, Reporting_Airline = Code, airline_name = Description), by = "Reporting_Airline") %>%
  mutate(
    flight_date = as.Date(FlightDate),
    dep_hour = as.integer(substr(CRSDepTime, 1, 2)),
    dep_block = factor(case_when(dep_hour <= 9 ~ block_levels[1], dep_hour <= 13 ~ block_levels[2],
                                 dep_hour <= 17 ~ block_levels[3], dep_hour <= 20 ~ block_levels[4],
                                 TRUE ~ block_levels[5]), levels = block_levels),
    weekday = factor(weekday_levels[DayOfWeek], levels = weekday_levels),
    weekend = as.integer(DayOfWeek %in% c(6, 7)),
    month_label = factor(format(flight_date, "%b %Y"), levels = month_levels),
    airline_group = if_else(Reporting_Airline %in% small, "Other", Reporting_Airline),
    status = factor(case_when(Cancelled == 1 ~ "Cancelled", Diverted == 1 ~ "Diverted", TRUE ~ "Arrived"),
                    levels = c("Arrived", "Cancelled", "Diverted")),
    arr_late30 = if_else(is.na(ArrDelay), NA_integer_, as.integer(ArrDelay >= 30)),
    has_prev_record = as.integer(!is.na(prev_late15_share)),
    model_row = as.integer(status == "Arrived" & has_prev_record == 1)
  ) %>%
  select(-ym)
stopifnot(nrow(d) == n1, !any(is.na(d$airline_name)), !any(is.na(d$dep_block)), !any(is.na(d$month_label)))
log_step(paste0("Added derived columns: flight_date, dep_hour, dep_block, weekday, weekend, month_label, airline_name ",
                "(BTS lookup), airline_group (", paste(small, collapse = ", "), " grouped as Other: fewer than 1,000 flights each), ",
                "status, arr_late30"),
         "Readable categories for charts and models; airline groups with very few flights would give unstable model estimates",
         n1, nrow(d))
log_step(paste0("Added the prior-month record: prev_late15_share, prev_mean_delay, prev_trips (flights with at least ",
                MIN_TRIPS, " trips with an arrival recorded last month); has_prev_record"),
         "The main predictor known at booking. Missing (not filled in) when the flight had fewer than 5 trips last month",
         nrow(d), nrow(d))
log_step("Added model_row = 1 when the flight arrived (not cancelled or diverted) and has a prior-month record",
         "Marks the rows the two models use; no rows are removed from the file. Cancelled and diverted flights have no arrival delay",
         nrow(d), nrow(d))

dir.create("data/processed", showWarnings = FALSE)
write_csv(d, "data/processed/san_flights_clean.csv")
saveRDS(d, "data/processed/san_flights_clean.rds")

# Wrangling log, regenerated from the counts (step 1 comes from 02_extract_san.R)
ex <- read_csv("output/tables/02_extract_counts.csv", show_col_types = FALSE)
all_steps <- bind_rows(
  tibble(what = "Kept flights departing San Diego (Origin = SAN) from the 13 monthly files; kept 27 of 110 columns",
         why = "Scope of the project. The other columns are not needed (actual gate and wheel times, other airports' codes, diverted-leg detail)",
         rows_before = sum(ex$all_us_rows), rows_after = sum(ex$san_rows), script = "02_extract_san.R"),
  mutate(steps, script = "04_clean.R")) %>%
  mutate(step = row_number(), .before = 1)
write_csv(all_steps, "output/tables/04_clean_steps.csv")
fmt <- function(x) formatC(x, big.mark = ",", format = "d")
writeLines(c("# Wrangling log",
  "_Generated by `scripts/04_clean.R` from the counts each script records. Do not edit by hand._", "",
  "| Step | What changed | Why | Rows before | Rows after | Script |", "|---|---|---|---|---|---|",
  with(all_steps, paste0("| ", step, " | ", what, " | ", why, " | ", fmt(rows_before), " | ", fmt(rows_after), " | `", script, "` |")),
  "", "## Row accounting",
  paste0("- U.S. flights in the 13 files: ", fmt(sum(ex$all_us_rows)), "; departing SAN: ", fmt(sum(ex$san_rows)), "."),
  paste0("- Analysis file (Oct 2025 - Sep 2026): ", fmt(nrow(d)), " flights = ", fmt(sum(d$status == "Arrived")), " arrived + ",
         fmt(sum(d$status == "Cancelled")), " cancelled + ", fmt(sum(d$status == "Diverted")), " diverted."),
  paste0("- Arrived flights with a prior-month record (model rows): ", fmt(sum(d$model_row)), " (",
         round(100 * sum(d$model_row) / sum(d$status == "Arrived"), 1), "% of arrived flights). Arrived without a record: ",
         fmt(sum(d$status == "Arrived" & d$has_prev_record == 0)), ".")),
  "documentation/wrangling_log.md")

cat("Analysis file rows:", nrow(d), " columns:", ncol(d), "\n")
print(count(d, status)); print(count(d, airline_group, sort = TRUE)); print(count(d, dep_block))
cat("Model rows:", sum(d$model_row), "\n")
