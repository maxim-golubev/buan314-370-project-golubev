# The fresh-copy test (Prompt 9.3)

_Run 2026-12-17 by Claude Code at my request (prompt log, entry 14)._

**Result: the fresh copy ran from start to finish with no edits, and all 120 output files match the ones in my project.**

## What was done
1. The public repository was cloned from GitHub into a new temporary folder outside the project (commit `e253451`). Nothing was copied in from my working folder.
2. Following the README: `Rscript install_packages.R`, then `Rscript run_all.R`.
3. Every file the master script writes was compared with the same file in my project.

## The run
| Step | Seconds |
|---|---|
| `01_download.R` (downloaded all 13 BTS files, about 390 MB, and checked every checksum) | 492 |
| `02_extract_san.R` | 41 |
| `03_audit.R` to `13_slides.R` (eleven scripts) | 20 |
| **All 13 steps** | **552 (9.2 minutes)** |

All 13 checksums matched the ones recorded on 2026-11-30, so BTS had not changed the files. All 18 validation tests passed.

## The comparison
| Folder | Files written by the run | Match my project |
|---|---|---|
| `data/processed/` | 3 | 3 |
| `docs/` | 1 | 1 |
| `documentation/` | 7 | 7 |
| `output/figures/` | 28 | 28 |
| `output/tables/` | 59 | 59 |
| `presentation/` | 1 | 1 |
| `report/static/figures/` | 12 | 12 |
| `report/static/generated/` | 9 | 9 |
| **Total** | **120** | **120** |

Every one of these files has a modification time later than the start of the run, so each was rewritten by the run and not just left as it came from GitHub.

Two kinds of file cannot be identical byte for byte, and were compared like this:
- **PDF figures** (25 files) carry the time they were made. They were compared after removing the creation and modification dates, and match.
- **`output/tables/download_record.csv`** carries the time of the check and whether each file was downloaded or already present. The file names, sizes, checksums and check results were compared, and match.

Not compared, because the master script does not write them: the documents written by hand (proposal, provenance, exploration plan, model plan and interpretation, interactive plan, page audit, prompt log, postmortem files), `presentation/slides_source.html`, and `presentation/slides.pdf`, which is printed from `slides.html` in a browser.

## What this test does not show
- **The same computer was used.** R 4.6.1 and all 13 packages were already installed in the recorded versions, so `install_packages.R` had nothing to install. The test does not show that a computer without the packages ends up with the same versions, or that another operating system draws identical figures.
- **The LaTeX report was not compiled** as part of this test. The test covers the tables, numbers and figures that go into it.
- **A classmate has not tried the README.** The instructions' checkpoint asks for that.

The temporary folder has not been deleted. It is outside the project, in the assistant's scratch space.

## Every file
| File | Rewritten by the run | Result |
|---|---|---|
| `data/processed/02_san_extract.csv` | yes | match |
| `data/processed/san_flights_clean.csv` | yes | match |
| `data/processed/san_flights_clean.rds` | yes | match |
| `docs/index.html` | yes | match |
| `documentation/codebook.md` | yes | match |
| `documentation/data_audit.md` | yes | match |
| `documentation/model_results.md` | yes | match |
| `documentation/number_audit.md` | yes | match |
| `documentation/software_versions.csv` | yes | match |
| `documentation/software_versions.txt` | yes | match |
| `documentation/wrangling_log.md` | yes | match |
| `output/figures/fig01_delay_distribution.pdf` | yes | match |
| `output/figures/fig01_delay_distribution.png` | yes | match |
| `output/figures/fig02_causes_by_time_of_day.pdf` | yes | match |
| `output/figures/fig02_causes_by_time_of_day.png` | yes | match |
| `output/figures/fig03_late_share_by_hour.pdf` | yes | match |
| `output/figures/fig03_late_share_by_hour.png` | yes | match |
| `output/figures/fig04_late_share_by_airline.pdf` | yes | match |
| `output/figures/fig04_late_share_by_airline.png` | yes | match |
| `output/figures/fig05_daily_late_share_by_month.pdf` | yes | match |
| `output/figures/fig05_daily_late_share_by_month.png` | yes | match |
| `output/figures/fig06_late_share_by_weekday.pdf` | yes | match |
| `output/figures/fig06_late_share_by_weekday.png` | yes | match |
| `output/figures/fig07_late_share_by_destination.pdf` | yes | match |
| `output/figures/fig07_late_share_by_destination.png` | yes | match |
| `output/figures/fig09_last_month_vs_this_month.pdf` | yes | match |
| `output/figures/fig09_last_month_vs_this_month.png` | yes | match |
| `output/figures/fig10_hour_within_airline.pdf` | yes | match |
| `output/figures/fig10_hour_within_airline.png` | yes | match |
| `output/figures/fig11_late_share_month_by_hour.pdf` | yes | match |
| `output/figures/fig11_late_share_month_by_hour.png` | yes | match |
| `output/figures/fig12_correlation_heatmap.pdf` | yes | match |
| `output/figures/fig12_correlation_heatmap.png` | yes | match |
| `output/figures/fig13_model1_predicted_vs_actual.pdf` | yes | match |
| `output/figures/fig13_model1_predicted_vs_actual.png` | yes | match |
| `output/figures/fig14_model1_errors.pdf` | yes | match |
| `output/figures/fig14_model1_errors.png` | yes | match |
| `output/figures/fig15_model2_predicted_probability.pdf` | yes | match |
| `output/figures/fig15_model2_predicted_probability.png` | yes | match |
| `output/tables/00_palette.json` | yes | match |
| `output/tables/02_extract_counts.csv` | yes | match |
| `output/tables/03_audit_checks.csv` | yes | match |
| `output/tables/03_audit_columns.csv` | yes | match |
| `output/tables/04_clean_steps.csv` | yes | match |
| `output/tables/05_codebook.csv` | yes | match |
| `output/tables/06_validation.csv` | yes | match |
| `output/tables/07_correlation_matrix.csv` | yes | match |
| `output/tables/07_correlation_pairs.csv` | yes | match |
| `output/tables/07_key_numbers.csv` | yes | match |
| `output/tables/07_q01_delay_bands.csv` | yes | match |
| `output/tables/07_q01_delay_summary.csv` | yes | match |
| `output/tables/07_q02_causes_by_block.csv` | yes | match |
| `output/tables/07_q02_causes_overall.csv` | yes | match |
| `output/tables/07_q02_late_flights_summary.csv` | yes | match |
| `output/tables/07_q03_by_block.csv` | yes | match |
| `output/tables/07_q03_by_hour.csv` | yes | match |
| `output/tables/07_q04_by_airline.csv` | yes | match |
| `output/tables/07_q05_by_month.csv` | yes | match |
| `output/tables/07_q05_daily.csv` | yes | match |
| `output/tables/07_q05_daily_by_month.csv` | yes | match |
| `output/tables/07_q06_by_weekday.csv` | yes | match |
| `output/tables/07_q07_top15_destinations.csv` | yes | match |
| `output/tables/07_q08_by_distance.csv` | yes | match |
| `output/tables/07_q08_distance_correlation.csv` | yes | match |
| `output/tables/07_q09_by_prev_record.csv` | yes | match |
| `output/tables/07_q09_flight_months.csv` | yes | match |
| `output/tables/07_q09_prev_correlation.csv` | yes | match |
| `output/tables/07_q10_airline_before_after_noon.csv` | yes | match |
| `output/tables/07_q10_hour_by_airline.csv` | yes | match |
| `output/tables/07_q11_block_by_month.csv` | yes | match |
| `output/tables/07_q11_block_by_month_wide.csv` | yes | match |
| `output/tables/07_q11_hour_by_month.csv` | yes | match |
| `output/tables/07_q12a_status_by_airline.csv` | yes | match |
| `output/tables/07_q12a_status_by_month.csv` | yes | match |
| `output/tables/07_q12b_record_coverage_by_airline.csv` | yes | match |
| `output/tables/07_q12b_record_coverage_by_month.csv` | yes | match |
| `output/tables/07_q12b_with_without_record.csv` | yes | match |
| `output/tables/07_q12c_airline_with_without_top1pct.csv` | yes | match |
| `output/tables/07_q12c_correlation_sensitivity.csv` | yes | match |
| `output/tables/07_q12c_hour_with_without_top1pct.csv` | yes | match |
| `output/tables/07_q12c_top1pct.csv` | yes | match |
| `output/tables/09_model1_estimates.csv` | yes | match |
| `output/tables/09_model1_fit.csv` | yes | match |
| `output/tables/09_model2_confusion.csv` | yes | match |
| `output/tables/09_model2_estimates.csv` | yes | match |
| `output/tables/09_model2_fit.csv` | yes | match |
| `output/tables/09_model2_predicted_vs_actual_bands.csv` | yes | match |
| `output/tables/09_rows_left_out.csv` | yes | match |
| `output/tables/09_scenarios.csv` | yes | match |
| `output/tables/09_sensitivity.csv` | yes | match |
| `output/tables/09_sensitivity_model1_slopes.csv` | yes | match |
| `output/tables/09_worked_examples.csv` | yes | match |
| `output/tables/10_report_numbers.csv` | yes | match |
| `output/tables/11_explorer.csv` | yes | match |
| `output/tables/11_page_data_checks.csv` | yes | match |
| `output/tables/11_page_data_views.csv` | yes | match |
| `output/tables/11_page_expected_values.csv` | yes | match |
| `output/tables/download_record.csv` | yes | match |
| `presentation/slides.html` | yes | match |
| `report/static/figures/fig01_delay_distribution.pdf` | yes | match |
| `report/static/figures/fig02_causes_by_time_of_day.pdf` | yes | match |
| `report/static/figures/fig03_late_share_by_hour.pdf` | yes | match |
| `report/static/figures/fig04_late_share_by_airline.pdf` | yes | match |
| `report/static/figures/fig05_daily_late_share_by_month.pdf` | yes | match |
| `report/static/figures/fig07_late_share_by_destination.pdf` | yes | match |
| `report/static/figures/fig09_last_month_vs_this_month.pdf` | yes | match |
| `report/static/figures/fig10_hour_within_airline.pdf` | yes | match |
| `report/static/figures/fig11_late_share_month_by_hour.pdf` | yes | match |
| `report/static/figures/fig12_correlation_heatmap.pdf` | yes | match |
| `report/static/figures/fig13_model1_predicted_vs_actual.png` | yes | match |
| `report/static/figures/fig15_model2_predicted_probability.pdf` | yes | match |
| `report/static/generated/numbers.tex` | yes | match |
| `report/static/generated/tab_bands.tex` | yes | match |
| `report/static/generated/tab_codebook.tex` | yes | match |
| `report/static/generated/tab_confusion.tex` | yes | match |
| `report/static/generated/tab_correlation.tex` | yes | match |
| `report/static/generated/tab_models.tex` | yes | match |
| `report/static/generated/tab_scenarios.tex` | yes | match |
| `report/static/generated/tab_variables.tex` | yes | match |
| `report/static/generated/tab_wrangling.tex` | yes | match |
