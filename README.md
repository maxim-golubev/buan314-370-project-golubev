# Late Arrivals on Flights Departing San Diego (SAN), Oct 2025 – Sep 2026
**Maxim Golubev** · BUAN 314 Descriptive Analytics & Data Management · Dr. Steven Levkoff · University of San Diego, Fall 2026

A research proposal and first-pass analysis for a corporate travel manager deciding which flights out of San Diego employees should book: how often and by how much flights arrive late, and two linear models that estimate lateness at the moment of booking. Data: U.S. Bureau of Transportation Statistics, Reporting Carrier On-Time Performance.

## Deliverables
| Deliverable | Link |
|---|---|
| Static report (PDF, LaTeX/Overleaf) | _to come_ (`report/static/`) |
| Interactive report (GitHub Pages) | _to come_ (`docs/index.html`) |
| Recorded presentation | _to come_ |
| Slides (PDF) | _to come_ (`presentation/`) |
| Postmortem | _to come_ (`documentation/postmortem.md`) |

## Problem statements
See `documentation/proposal.md` (draft; final wording to come).

## How to reproduce
_To come (Part 9): one master script regenerates every number and figure from the raw data. The raw BTS files are not stored here (about 30 MB each); `scripts/01_download.R` downloads them and checks their SHA-256 checksums._

## Scripts
| # | Script | What it does | Reads | Writes |
|---|---|---|---|---|
| 1 | `scripts/01_download.R` | Downloads the 13 monthly BTS files and checks their SHA-256 checksums; downloads the BTS airline-name lookup | `data/raw/bts/SHA256SUMS.txt` | `data/raw/bts/*.zip`, `data/raw/lookups/L_UNIQUE_CARRIERS.csv`, `output/tables/download_record.csv` |
| 2 | `scripts/02_extract_san.R` | Keeps the flights departing SAN and 27 of the 110 columns | `data/raw/bts/*.zip` | `data/processed/02_san_extract.csv`, `output/tables/02_extract_counts.csv` |
| 3 | `scripts/03_audit.R` | Describes every column and runs consistency checks before cleaning; changes nothing | `data/processed/02_san_extract.csv` | `documentation/data_audit.md`, `output/tables/03_audit_*.csv` |
| 4 | `scripts/04_clean.R` | Keeps Oct 2025 – Sep 2026, adds derived variables and each flight's prior-month record, flags the model rows; writes the wrangling log | `02_san_extract.csv`, `data/raw/lookups/L_UNIQUE_CARRIERS.csv` | `data/processed/san_flights_clean.csv` / `.rds`, `documentation/wrangling_log.md` |
| 5 | `scripts/05_codebook.R` | Writes the codebook, quoting BTS's own field definitions | `san_flights_clean.rds`, `readme.html` in the BTS zip | `documentation/codebook.md`, `output/tables/05_codebook.csv` |
| 6 | `scripts/06_validate.R` | 18 tests that guard the analysis file; stops if any fails | `san_flights_clean.rds`, `02_san_extract.csv` | `output/tables/06_validation.csv` |

## Documentation
`documentation/`: proposal, data provenance, data audit, codebook, wrangling log, prompt log, postmortem.

## AI use
_To come: which assistant(s) were used, for what, and how the work was checked. The full record is `documentation/prompt_log.md`._
