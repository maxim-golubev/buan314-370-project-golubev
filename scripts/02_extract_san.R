# 02_extract_san.R
# Reads each monthly BTS file and keeps the flights departing San Diego (Origin == "SAN").
# Keeps 27 of the 110 columns: identifiers, schedule, outcomes, and delay causes (for checks only).
# Reads:  data/raw/bts/*.zip
# Writes: data/processed/02_san_extract.csv, output/tables/02_extract_counts.csv
# Packages: tidyverse
suppressPackageStartupMessages(library(tidyverse))

keep <- c("Year", "Month", "DayofMonth", "DayOfWeek", "FlightDate", "Reporting_Airline",
          "Flight_Number_Reporting_Airline", "Tail_Number", "Origin", "Dest", "DestState",
          "CRSDepTime", "DepTimeBlk", "CRSArrTime", "ArrTimeBlk", "CRSElapsedTime", "Distance",
          "DepDelay", "ArrDelay", "ArrDel15", "Cancelled", "Diverted",
          "CarrierDelay", "WeatherDelay", "NASDelay", "SecurityDelay", "LateAircraftDelay")

zips <- sort(list.files("data/raw/bts", pattern = "\\.zip$", full.names = TRUE))
stopifnot(length(zips) == 13)
tmp <- tempfile("bts"); dir.create(tmp)
counts <- tibble()
san <- map_dfr(zips, function(z) {
  csv <- grep("\\.csv$", unzip(z, list = TRUE)$Name, value = TRUE)
  stopifnot(length(csv) == 1)
  unzip(z, files = csv, exdir = tmp)
  d <- suppressMessages(read_csv(file.path(tmp, csv), col_select = all_of(keep), show_col_types = FALSE,
                                 col_types = cols(.default = col_character()), progress = FALSE))
  unlink(file.path(tmp, csv))
  s <- filter(d, Origin == "SAN")
  counts <<- bind_rows(counts, tibble(file = basename(z), all_us_rows = nrow(d), san_rows = nrow(s)))
  s
})
san <- san %>% mutate(across(c(Year, Month, DayofMonth, DayOfWeek, Flight_Number_Reporting_Airline,
                               CRSElapsedTime, Distance, DepDelay, ArrDelay, ArrDel15, Cancelled, Diverted,
                               CarrierDelay, WeatherDelay, NASDelay, SecurityDelay, LateAircraftDelay), as.numeric))
# Checks: every row is SAN, and the count matches the sum of the monthly counts
stopifnot(all(san$Origin == "SAN"), nrow(san) == sum(counts$san_rows))
dir.create("data/processed", showWarnings = FALSE)
write_csv(san, "data/processed/02_san_extract.csv")
write_csv(counts, "output/tables/02_extract_counts.csv")
print(counts, n = 20)
cat("All U.S. rows read:", sum(counts$all_us_rows), " SAN rows kept:", nrow(san), "\n")
