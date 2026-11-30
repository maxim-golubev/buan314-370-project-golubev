# 01_download.R
# Downloads the 13 monthly BTS on-time files (Sep 2025 - Sep 2026) into data/raw/bts/
# and checks each against the SHA-256 checksums recorded on 2026-11-30.
# Reads:  data/raw/bts/SHA256SUMS.txt
# Writes: data/raw/bts/*.zip (only if missing), output/tables/download_record.csv
# Packages: digest
# A file that is already present and matches its checksum is not downloaded again.

library(digest)

base_url <- "https://transtats.bts.gov/PREZIP/"
sums <- read.table("data/raw/bts/SHA256SUMS.txt", col.names = c("sha256", "file"), stringsAsFactors = FALSE)
cat("Files expected:", nrow(sums), "\n")
options(timeout = 1800)

record <- do.call(rbind, lapply(seq_len(nrow(sums)), function(i) {
  f <- sums$file[i]
  dest <- file.path("data/raw/bts", f)
  action <- "already present"
  if (!file.exists(dest) || digest(dest, algo = "sha256", file = TRUE) != sums$sha256[i]) {
    download.file(paste0(base_url, f), dest, mode = "wb", quiet = TRUE)
    action <- "downloaded"
  }
  got <- digest(dest, algo = "sha256", file = TRUE)
  ok <- identical(got, sums$sha256[i])
  cat(sprintf("%-75s %-16s bytes=%d checksum %s\n", f, action, file.size(dest), if (ok) "OK" else "MISMATCH"))
  data.frame(file = f, url = paste0(base_url, f), bytes = file.size(dest), sha256 = got,
             checksum_ok = ok, action = action, checked_utc = format(Sys.time(), tz = "UTC", usetz = TRUE))
}))

dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
write.csv(record, "output/tables/download_record.csv", row.names = FALSE)
if (!all(record$checksum_ok)) stop("Checksum mismatch: the publisher's file differs from the one recorded on 2026-11-30. See output/tables/download_record.csv.")
cat("All", nrow(record), "files present and verified.\n")

# BTS lookup table: airline codes -> airline names (L_UNIQUE_CARRIERS). Small; kept in the repository.
lookup_url  <- "https://www.transtats.bts.gov/Download_Lookup.asp?Y11x72=Y_haVdhR_PNeeVRef"
lookup_file <- "data/raw/lookups/L_UNIQUE_CARRIERS.csv"
if (!file.exists(lookup_file)) {
  dir.create(dirname(lookup_file), showWarnings = FALSE, recursive = TRUE)
  download.file(lookup_url, lookup_file, mode = "wb", quiet = TRUE)
  cat("Downloaded", lookup_file, "\n")
}
cat("Airline lookup:", lookup_file, " rows:", nrow(read.csv(lookup_file)), "\n")
