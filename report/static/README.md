# Static report: LaTeX source

Compile `main.tex` in Overleaf (pdfLaTeX). To upload: run `Rscript scripts/10_report_inputs.R` from the project folder, then in Overleaf choose New project, Existing project (.zip), and drop in `report/overleaf_upload.zip`. Save the compiled PDF as `report/static_report.pdf`.

Last compiled 2026-12-17 in Overleaf: 0 errors, 0 warnings, 19 pages. The body (executive summary to next steps) ends on page 14; the references and the four appendices follow.

- `main.tex`: preamble, title page, and the order of the sections.
- `sections/`: one file per section. This is the text to edit.
- `generated/`: tables and `numbers.tex`, written by `scripts/10_report_inputs.R` from `output/tables`. Do not edit by hand; rerun the script.
- `figures/`: copies of the figures from `output/figures`.
- `references.bib`: the data citation and other references.

Every result in the text is written as `\val{key}`. The script fills in the value and records the file and cell it comes from in `documentation/number_audit.md`. A key that is not in the register stops both the script and the compile.

## Before submitting (for me)
The text in `sections/` was written by Claude Code at my request, in my voice from my style guide (prompt log, entries 10, 14 and 16). Still to do by hand:
- [ ] Read every section against the tables and put the interpretation, findings, recommendations and limitations into my own words.
- [ ] Confirm the three problem statements in `sections/01_problem.tex` are my final wording (they match `documentation/proposal.md`).
- [ ] Title page: the "Recording" line says the instructor waived the recording (announcement of Dec 9, 2026). Check that against Canvas.
- [ ] Appendix C (AI-use statement): make sure every sentence is true on the day I submit, and add how I checked the work myself.
- [ ] If the text changes: recompile and check that the body still ends by page 14.
