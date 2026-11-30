# Data provenance

| Item | Record |
|---|---|
| Data set | Reporting Carrier On-Time Performance (1987-present), the "On-Time" database of the TranStats data library |
| Publisher | U.S. Department of Transportation, Bureau of Transportation Statistics (BTS) |
| Collected by / how | Reported to the U.S. Department of Transportation by the airlines themselves (the "reporting carriers"), flight by flight, and published monthly by BTS. The readme in each file says: "The data contained in the compressed file has been extracted from the Reporting Carrier On-Time Performance (1987-present) data table of the "On-Time" database from the TranStats data library." Which carriers must report, and under which rule: **UNVERIFIED** (BTS pages blocked automated access on 2026-11-30; to be quoted from bts.gov) |
| Address of the download | `https://transtats.bts.gov/PREZIP/On_Time_Reporting_Carrier_On_Time_Performance_1987_present_<YYYY>_<M>.zip`, one file per month. Example: `https://transtats.bts.gov/PREZIP/On_Time_Reporting_Carrier_On_Time_Performance_1987_present_2026_9.zip` |
| Files and checksums | 13 zip files, Sep 2025 – Sep 2026, 25.8–33.1 MB each. SHA-256 for every file in `data/raw/bts/SHA256SUMS.txt`; `scripts/01_download.R` re-downloads any missing file and stops if a checksum differs. Last check: `output/tables/download_record.csv` |
| Date downloaded | 2026-11-30 (Oct 2025 – Sep 2026 at about 23:16 UTC; Sep 2025 shortly after). Server "Last-Modified" dates range from 2025-12-12 (Sep 2025 file) to 2026-11-19 (Sep 2026 file) |
| Newest month available | Sep 2026. The Oct 2026 file returned HTTP 404 on 2026-11-30 |
| License / terms (quoted, with address) | **UNVERIFIED.** https://www.bts.gov/policies-and-notices returned HTTP 403 ("Access Denied") to curl, headless Chrome and a web-fetch agent on 2026-11-30. To be opened in a browser and quoted here. The raw files are not stored in this repository either way; the download script fetches them |
| Data dictionary | `readme.html` inside every zip: field names and definitions (for example, "ArrDel15 Arrival Delay Indicator, 15 Minutes or More (1=Yes)" and "ArrDelay Difference in minutes between scheduled and actual arrival time. Early arrivals show negative numbers.") |
| Period covered | Analysis: flights scheduled 2025-10-01 to 2026-09-30. The Sep 2025 file is used only to give October 2025 flights a prior-month record |
| What one row is | One scheduled domestic flight operated by a reporting carrier (110 columns in the file). This project keeps flights departing San Diego International Airport (Origin = "SAN") |
| Size (from the gate check) | 7,057,696 U.S. flights in the 12 analysis months; 102,287 departing SAN; 100,627 of those with an arrival delay recorded (1,246 cancelled, 414 diverted) |
| Known limitations | Only reporting carriers are included, not every airline. Times are local. The delay-cause columns are filled only for flights 15+ minutes late. Cancelled and diverted flights have no arrival delay |
