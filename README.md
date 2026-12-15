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

## Where the project stands (2026-12-14)
Parts 1 to 8 of the course instructions are done: proposal, data collection and provenance, cleaning and codebook, exploration, prototyped figures, and the two linear models. Still to come: the static report, the interactive report, the slides, the fresh-copy test and the postmortem.

| What | Where |
|---|---|
| Exploration plan: 12 sub-questions, what I expected, what I found | `documentation/eda_plan.md` |
| Summary tables behind every finding | `output/tables/07_*.csv` |
| Correlation matrix (table and heat map) | `output/tables/07_correlation_matrix.csv`, `output/figures/fig12_correlation_heatmap.png` |
| 14 figures (PNG and PDF) | `output/figures/` |
| Model plan, results and my reading of them | `documentation/model_plan.md`, `documentation/model_results.md`, `documentation/model_interpretation.md` |
| Plan for the interactive report | `documentation/interactive_plan.md` |

## How to reproduce
1. Install R (4.6 was used) and the packages `tidyverse`, `digest` and `jsonlite`.
2. Download or clone this repository and open a terminal in its folder.
3. Run `Rscript run_all.R`.

The master script runs the nine numbered scripts in order, each in a fresh R session. The raw BTS files are not stored here (about 30 MB each, 13 files); the first script downloads them and stops if any SHA-256 checksum differs from the one recorded on 2026-11-30. With the files already downloaded the whole run takes about one minute on a laptop. It rebuilds the processed data, every table and figure, and the generated documents (audit, wrangling log, codebook, model results). _Still to come (Part 9): a record of package versions and the fresh-copy test._

## Scripts
| # | Script | What it does | Reads | Writes |
|---|---|---|---|---|
| 1 | `scripts/01_download.R` | Downloads the 13 monthly BTS files and checks their SHA-256 checksums; downloads the BTS airline-name lookup | `data/raw/bts/SHA256SUMS.txt` | `data/raw/bts/*.zip`, `data/raw/lookups/L_UNIQUE_CARRIERS.csv`, `output/tables/download_record.csv` |
| 2 | `scripts/02_extract_san.R` | Keeps the flights departing SAN and 27 of the 110 columns | `data/raw/bts/*.zip` | `data/processed/02_san_extract.csv`, `output/tables/02_extract_counts.csv` |
| 3 | `scripts/03_audit.R` | Describes every column and runs consistency checks before cleaning; changes nothing | `data/processed/02_san_extract.csv` | `documentation/data_audit.md`, `output/tables/03_audit_*.csv` |
| 4 | `scripts/04_clean.R` | Keeps Oct 2025 – Sep 2026, adds derived variables and each flight's prior-month record, flags the model rows; writes the wrangling log | `02_san_extract.csv`, `data/raw/lookups/L_UNIQUE_CARRIERS.csv` | `data/processed/san_flights_clean.csv` / `.rds`, `documentation/wrangling_log.md` |
| 5 | `scripts/05_codebook.R` | Writes the codebook, quoting BTS's own field definitions | `san_flights_clean.rds`, `readme.html` in the BTS zip | `documentation/codebook.md`, `output/tables/05_codebook.csv` |
| 6 | `scripts/06_validate.R` | 18 tests that guard the analysis file; stops if any fails | `san_flights_clean.rds`, `02_san_extract.csv` | `output/tables/06_validation.csv` |
| 7 | `scripts/07_explore.R` | Computes one summary table per sub-question of the exploration plan, and the correlation matrix; numbers only | `san_flights_clean.rds` | `output/tables/07_*.csv` |
| 8 | `scripts/08_figures.R` | Draws the 11 exploration figures from those tables, in the project style | `san_flights_clean.rds`, `output/tables/07_*.csv` | `output/figures/fig01` to `fig12` (PNG and PDF) |
| 9 | `scripts/09_models.R` | Fits the two linear regressions (minutes; late yes/no as a linear probability model), with fit measures, worked examples, three scenario predictions and two sensitivity checks | `san_flights_clean.rds` | `output/tables/09_*.csv`, `output/figures/fig13` to `fig15`, `documentation/model_results.md` |
| - | `scripts/00_style.R` | Labels, colors and figure style shared by scripts 7 to 9 (loaded by them, not run on its own) | - | `output/tables/00_palette.json` |
| - | `run_all.R` | Master script: runs scripts 1 to 9 in order | - | run logs in `scratch/` |

Packages: scripts 1 uses `digest`; scripts 2 to 9 use `tidyverse`; `00_style.R` also uses `jsonlite`.

## Documentation
`documentation/`: proposal, data provenance, data audit, codebook, wrangling log, exploration plan, model plan, model results, model interpretation, interactive plan, prompt log, postmortem.

## AI use
_To come: which assistant(s) were used, for what, and how the work was checked. The full record is `documentation/prompt_log.md`._
