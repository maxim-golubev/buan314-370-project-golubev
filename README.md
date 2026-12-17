# Late Arrivals on Flights Departing San Diego (SAN), Oct 2025 – Sep 2026
**Maxim Golubev** · BUAN 314 Descriptive Analytics & Data Management · Dr. Steven Levkoff · University of San Diego, Fall 2026

**Interactive report:** https://maxim-golubev.github.io/buan314-370-project-golubev/

A research proposal and first-pass analysis for a corporate travel manager deciding which flights out of San Diego employees should book: how often and by how much flights arrive late, and two linear models that estimate lateness at the moment of booking. Data: U.S. Bureau of Transportation Statistics, Reporting Carrier On-Time Performance.

## Deliverables
| Deliverable | Where |
|---|---|
| Static report (PDF, typeset in LaTeX and compiled in Overleaf) | [`report/static_report.pdf`](report/static_report.pdf); LaTeX source in [`report/static/`](report/static/) |
| Interactive report (one HTML file) | https://maxim-golubev.github.io/buan314-370-project-golubev/ (GitHub Pages); source: [`docs/index.html`](docs/index.html) |
| Slides (PDF) | [`presentation/slides.pdf`](presentation/slides.pdf) |
| Recorded presentation | Not required: the instructor waived the recording (course announcement, December 9, 2026) |
| Replication package | This repository: see "How to reproduce" |
| Postmortem | [`documentation/postmortem.md`](documentation/postmortem.md) _(to be written)_; evidence tallied from the logs in [`documentation/postmortem_evidence.md`](documentation/postmortem_evidence.md) |

## The three problem statements
**Descriptive (what happened?).** A corporate travel manager at a San Diego company books flights for employees all year. The manager wants to know how often, and by how many minutes, flights departing San Diego International Airport (SAN) arrived late between October 2025 and September 2026, broken down by airline, scheduled departure hour, day of week, month and destination, to learn which kinds of flights to avoid for employee travel.

**Predictive (what could happen?).** When an employee's flight is booked, the travel manager knows only the airline, the scheduled departure hour, the month, the day of the week, the distance (miles), and the share of that same flight's trips last month that arrived 15 or more minutes late. From that information, the manager wants to predict:
1. *(Regression problem)* the flight's arrival delay, in minutes (a negative number means it arrived early);
2. *(Classification problem)* whether the flight will arrive 15 or more minutes late (yes or no).

**Prescriptive (what should be done?).** Based on these predictions, what booking rule (for example, "allow only flights scheduled to leave before 6 PM," or "allow only flights with less than a 20% predicted chance of arriving 15 or more minutes late") should the company adopt for employee trips to time-critical meetings, in order to minimize the expected employee-hours lost each year to late arrivals without pushing airfare over the travel budget? At least one flight must remain allowed on every route and day.

The project answers the first two. The viability scorecard and the decisions behind the statements are in [`documentation/proposal.md`](documentation/proposal.md).

## Data
- **Source:** U.S. Department of Transportation, Bureau of Transportation Statistics (BTS), *Reporting Carrier On-Time Performance (1987-present)*, monthly files, September 2025 to September 2026. One row is one scheduled domestic flight by a reporting carrier.
- **License:** U.S. federal statistical data, free to download without registration.
- **How to obtain:** the 13 files (about 30 MB each) are not stored here. `scripts/01_download.R` downloads them from `https://transtats.bts.gov/PREZIP/` and stops if any SHA-256 checksum differs from the one recorded on 2026-11-30 (`data/raw/bts/SHA256SUMS.txt`). Full record: [`documentation/data_provenance.md`](documentation/data_provenance.md).
- **Scope:** 102,287 flights scheduled to depart SAN from October 1, 2025 to September 30, 2026. The processed data are in `data/processed/`.

## How to reproduce
You need R (version 4.6.1 was used) and an internet connection for the first run.
1. Download or clone this repository and open a terminal in its folder.
2. Run `Rscript install_packages.R`. It installs the package versions listed in `documentation/software_versions.csv` (`tidyverse`, `digest`, `jsonlite`, `scales`).
3. Run `Rscript run_all.R`.

The master script runs the thirteen numbered scripts in order, each in a fresh R session, and prints each step as it finishes. It rebuilds the processed data, every table and figure, the generated documents, the tables and numbers of the LaTeX report, the data inside the interactive report and the numbers on the slides. **Run time:** about one minute on a laptop once the BTS files are there; the first run also downloads about 390 MB, which took 8 more minutes in the fresh-copy test. Versions used: [`documentation/software_versions.txt`](documentation/software_versions.txt). Result of a run on a fresh copy of the repository: [`documentation/fresh_copy_test.md`](documentation/fresh_copy_test.md).

## Folders
| Folder | What is in it |
|---|---|
| `data/raw/` | Checksums of the BTS files and the BTS airline-name lookup. The BTS files themselves are downloaded here and never edited |
| `data/processed/` | The SAN extract and the analysis file (`san_flights_clean.csv` and `.rds`) |
| `scripts/` | The numbered scripts |
| `output/tables/`, `output/figures/` | Every table (CSV) and figure (PNG and PDF) the scripts produce |
| `report/static/` | LaTeX source of the static report; `generated/` holds the tables and numbers the scripts write |
| `docs/` | The interactive report, one HTML file |
| `presentation/` | Slides: the source, the filled-in HTML and the PDF |
| `documentation/` | Proposal, provenance, audit, codebook, wrangling log, exploration plan, model plan, results and interpretation, interactive plan, audits of both reports, software versions, prompt log, postmortem |
| `scratch/` | Run logs and trials; not kept in the repository |

## Scripts
| # | Script | What it does | Reads | Writes | Packages |
|---|---|---|---|---|---|
| 1 | `scripts/01_download.R` | Downloads the 13 monthly BTS files and checks their SHA-256 checksums; downloads the BTS airline-name lookup | `data/raw/bts/SHA256SUMS.txt` | `data/raw/bts/*.zip`, `data/raw/lookups/L_UNIQUE_CARRIERS.csv`, `output/tables/download_record.csv` | digest |
| 2 | `scripts/02_extract_san.R` | Keeps the flights departing SAN and 27 of the 110 columns | `data/raw/bts/*.zip` | `data/processed/02_san_extract.csv`, `output/tables/02_extract_counts.csv` | tidyverse |
| 3 | `scripts/03_audit.R` | Describes every column and runs consistency checks before cleaning; changes nothing | `data/processed/02_san_extract.csv` | `documentation/data_audit.md`, `output/tables/03_audit_*.csv` | tidyverse |
| 4 | `scripts/04_clean.R` | Keeps Oct 2025 – Sep 2026, adds derived variables and each flight's prior-month record, flags the model rows; writes the wrangling log | `02_san_extract.csv`, `data/raw/lookups/L_UNIQUE_CARRIERS.csv` | `data/processed/san_flights_clean.csv` / `.rds`, `documentation/wrangling_log.md`, `output/tables/04_clean_steps.csv` | tidyverse |
| 5 | `scripts/05_codebook.R` | Writes the codebook, quoting BTS's own field definitions | `san_flights_clean.rds`, `readme.html` in the BTS zip | `documentation/codebook.md`, `output/tables/05_codebook.csv` | tidyverse |
| 6 | `scripts/06_validate.R` | 18 tests that guard the analysis file; stops if any fails | `san_flights_clean.rds`, `02_san_extract.csv` | `output/tables/06_validation.csv` | tidyverse |
| 7 | `scripts/07_explore.R` | One summary table per sub-question of the exploration plan, and the correlation matrix; numbers only | `san_flights_clean.rds` | `output/tables/07_*.csv` | tidyverse, jsonlite |
| 8 | `scripts/08_figures.R` | Draws the 11 exploration figures from those tables, in the project style | `san_flights_clean.rds`, `output/tables/07_*.csv` | `output/figures/fig01` to `fig12` (PNG and PDF) | tidyverse, scales, jsonlite |
| 9 | `scripts/09_models.R` | Fits the two linear regressions (minutes; late yes/no as a linear probability model), with fit measures, worked examples, three scenario predictions and two sensitivity checks | `san_flights_clean.rds` | `output/tables/09_*.csv`, `output/figures/fig13` to `fig15`, `documentation/model_results.md` | tidyverse, scales, jsonlite |
| 10 | `scripts/10_report_inputs.R` | Builds the register of every number the two reports quote, the LaTeX tables, the copies of the figures and the zip for Overleaf; audits the numbers in the report text | `output/tables/*.csv`, `san_flights_clean.rds`, `report/static/` | `output/tables/10_report_numbers.csv`, `report/static/generated/`, `report/static/figures/`, `documentation/number_audit.md`, `report/overleaf_upload.zip` | tidyverse, jsonlite |
| 11 | `scripts/11_page_data.R` | Builds the data each view of the interactive report needs and writes them into the page; checks them against the output tables | `san_flights_clean.rds`, `output/tables/*.csv`, `docs/index.html` | the data block in `docs/index.html`, `output/tables/11_*.csv`, a section of `documentation/wrangling_log.md` | tidyverse, jsonlite |
| 12 | `scripts/12_versions.R` | Records the version of R and of every package the scripts load | the scripts | `documentation/software_versions.txt` and `.csv` | none |
| 13 | `scripts/13_slides.R` | Fills in the numbers on the slides from the same register of numbers | `presentation/slides_source.html`, `output/tables/10_report_numbers.csv` | `presentation/slides.html` (printed to `presentation/slides.pdf` from a browser) | none |
| - | `scripts/00_style.R` | Labels, colors and figure style shared by scripts 7 to 11 (loaded by them, not run on its own) | - | `output/tables/00_palette.json` | tidyverse, jsonlite |
| - | `run_all.R` | Master script: runs scripts 1 to 13 in order | - | run logs in `scratch/` | none |
| - | `install_packages.R` | Installs the recorded package versions | `documentation/software_versions.csv` | - | remotes (installed if missing) |

## AI use
My role: I directed the project, and the decisions about it were mine: what to work on and in what order, what to hand to the assistant, how the work had to be checked and written, and what was published. The analytic choices I handed over (the decision-maker and the two targets, keeping the extreme delays, the predictors, the recommendations) were made by the assistant with its reasons written down, and I kept them.

I used Claude Code (Anthropic), running the Claude Opus 5.5 and Claude Fable 5.2 models, throughout the project. I used the Hemmingway writing model once, to reword the three problem statements; its output contained factual errors and was corrected against the data.

Claude Code wrote and ran every script in this repository, built the figures, the LaTeX report, the interactive report and the slides, set up the repository and kept the logs. At my request it also made the analytic choices named above and wrote the text: the exploration plan with its expectations, the choice of predictors, the reading of the results, and the text of both reports, which it wrote in my voice from a style guide built on my own writing. Each of those documents says so.

How the work was checked: 18 automatic tests guard the data, including a recomputation by hand of the prior-month record for a random sample of flights; three predictions of each model were worked out by hand and matched the script; every number in both reports is filled in by a script from the output tables ([`documentation/number_audit.md`](documentation/number_audit.md)); the interactive report was checked against the processed data in a browser ([`documentation/page_audit.md`](documentation/page_audit.md)); and the whole analysis reruns from the raw files with one command. Every prompt, what the assistant did with it, and the mistakes these checks caught are in [`documentation/prompt_log.md`](documentation/prompt_log.md).
