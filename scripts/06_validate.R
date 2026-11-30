# 06_validate.R  (Prompt 5.5: tests that guard the data)
# Every test must pass; the script stops at the end if any fails.
# Reads:  data/processed/san_flights_clean.rds, data/processed/02_san_extract.csv
# Writes: output/tables/06_validation.csv
# Packages: tidyverse
suppressPackageStartupMessages(library(tidyverse))
d <- readRDS("data/processed/san_flights_clean.rds")
ex <- read_csv("data/processed/02_san_extract.csv", show_col_types = FALSE,
               col_types = cols(.default = col_character(), Year = "d", Month = "d",
                                Flight_Number_Reporting_Airline = "d", ArrDelay = "d", ArrDel15 = "d"))
results <- tibble()
test <- function(name, ok) {
  results <<- bind_rows(results, tibble(test = name, pass = isTRUE(ok)))
  cat(if (isTRUE(ok)) "PASS " else "FAIL ", name, "\n")
}

test("102,287 rows (SAN departures, Oct 2025 - Sep 2026)", nrow(d) == 102287)
test("Every row departs SAN", all(d$Origin == "SAN"))
test("All flight dates are between 2025-10-01 and 2026-09-30",
     all(d$flight_date >= as.Date("2025-10-01") & d$flight_date <= as.Date("2026-09-30")))
test("No duplicated flight (date + airline + flight number + destination)",
     !any(duplicated(select(d, FlightDate, Reporting_Airline, Flight_Number_Reporting_Airline, Dest))))
test("Status counts add up to the row count", sum(table(d$status)) == nrow(d))
test("ArrDelay is missing exactly for cancelled and diverted flights", all(is.na(d$ArrDelay) == (d$status != "Arrived")))
test("ArrDel15 equals (ArrDelay >= 15) wherever ArrDelay is present",
     with(filter(d, !is.na(ArrDelay)), all(ArrDel15 == as.numeric(ArrDelay >= 15))))
test("arr_late30 equals (ArrDelay >= 30) wherever ArrDelay is present",
     with(filter(d, !is.na(ArrDelay)), all(arr_late30 == as.integer(ArrDelay >= 30))))
test("ArrDelay was not capped (maximum is 1,613 minutes, as published)", max(d$ArrDelay, na.rm = TRUE) == 1613)
test("dep_hour is between 0 and 23 and matches CRSDepTime", all(d$dep_hour %in% 0:23) &&
       all(d$dep_hour == as.integer(substr(d$CRSDepTime, 1, 2))))
test("dep_block matches dep_hour", with(d, all(
  (dep_hour <= 9) == (dep_block == "Morning (6-9 AM)") & (dep_hour >= 21) == (dep_block == "Night (9-10 PM)"))))
test("12 months present, each with at least 6,500 flights", n_distinct(d$month_label) == 12 && min(table(d$month_label)) >= 6500)
test("Every airline code has a name from the BTS lookup", !any(is.na(d$airline_name)))
test("prev_late15_share is between 0 and 1 where present", with(filter(d, !is.na(prev_late15_share)), all(prev_late15_share >= 0 & prev_late15_share <= 1)))
test("prev_trips is at least 5 where present", with(filter(d, !is.na(prev_trips)), all(prev_trips >= 5)))
test("model_row = arrived and has a prior-month record", all(d$model_row == as.integer(d$status == "Arrived" & !is.na(d$prev_late15_share))))
test("65,812 model rows", sum(d$model_row) == 65812)

# The prior-month record uses only the previous calendar month: recompute it by hand for 25 random model rows
set.seed(314)
s <- d %>% filter(model_row == 1) %>% slice_sample(n = 25)
recomputed <- pmap_dbl(list(s$Reporting_Airline, s$Flight_Number_Reporting_Airline, s$Dest, s$Year, s$Month),
  function(a, f, de, y, m) {
    py <- if (m == 1) y - 1 else y; pm <- if (m == 1) 12 else m - 1
    prev <- ex %>% filter(Reporting_Airline == a, Flight_Number_Reporting_Airline == f, Dest == de,
                          Year == py, Month == pm, !is.na(ArrDelay))
    mean(prev$ArrDel15)
  })
test("Prior-month record matches a hand recomputation from the previous month (25 random rows)",
     isTRUE(all.equal(recomputed, s$prev_late15_share)))

write_csv(results, "output/tables/06_validation.csv")
cat("\n", sum(results$pass), "of", nrow(results), "tests passed\n")
if (!all(results$pass)) stop("Validation failed: see output/tables/06_validation.csv")
