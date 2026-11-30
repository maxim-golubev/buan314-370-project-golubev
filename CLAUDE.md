# Project rules
This is a course project in exploratory data analysis. I am the analyst and decision-maker. You write and run the code. I am not a programmer, so explain what you did in plain English.
## Tools
- Language: R for all data work, analysis, models and figures. Do not switch languages.
- Visualizations are prototyped with any plotting library in that language. The finished versions are saved by the numbered scripts, and those files are the ones used in the LaTeX report and in the slides. Quick trials go in the scratch folder.
- The HTML report shows the same visualizations, rebuilt in its own CSS and JavaScript. Do not paste image files into it.
- The static report is LaTeX, compiled in Overleaf.
- The interactive report is one hand-written HTML file with its CSS and JavaScript inside it. No page generators, no notebooks exported to HTML, no libraries loaded from the web.
- Use paths relative to the project folder. Set a seed wherever anything is random.
## Data
- Never change, rename or delete anything in data/raw.
- Every change to the data happens in a numbered script in scripts/, never by hand and never in a one-off command.
- Never drop rows, drop columns, fill in missing values or recode categories unless I have approved that specific step.
## Documentation (do this without being asked)
- After any step that changes rows or columns, add a row to documentation/wrangling_log.md: step number, what changed, why, rows before, rows after, script name.
- Whenever a variable is created, renamed or recoded, update documentation/codebook.md.
- After each prompt, add an entry to documentation/prompt_log.md: date, my prompt as I wrote it, a one-line summary of what you did, the files you changed.
- Take variable definitions from the source's data dictionary. If something is undocumented, write UNDOCUMENTED. Do not guess.
## Models
- Models are ordinary linear regressions only, fitted on all rows of the processed data. That includes the classification problem, which uses a linear probability model. Do not use any other kind of model. Do not split the data or choose variables automatically.
## Results
- Report numbers and where you saved them. Give the count behind every average and percentage.
- Do not interpret findings or write conclusions for me unless I ask.
## Git and safety
- Ask before installing software, deleting any file, or creating anything on GitHub.
- No passwords, keys or personal information in any file.
- When a step is finished and checked, commit with a message that says what changed and why, then push. Never rewrite history.
- No AI attribution in Git or on GitHub: no Co-Authored-By trailers, no "Generated with" lines, no AI author or committer in any commit, release or pull request. Commits use my own Git identity. (The AI-use statement in both reports and the prompt log stay; the course requires them.)

## This project (added after the gate check, 2026-11-30)
- Data: U.S. Bureau of Transportation Statistics (BTS), "Reporting Carrier On-Time Performance (1987-present)", monthly PREZIP files. Scope: flights departing San Diego International (Origin = SAN), Oct 2025 - Sep 2026. Sep 2025 is downloaded only to give October flights a prior-month record.
- One row = one scheduled SAN departure by a reporting carrier.
- Decision-maker: a corporate travel manager at a San Diego company who sets which flights employees may book. Moment of prediction: at booking.
- Targets: ArrDelay (minutes, numeric; NOT capped: real extremes are kept and reported, with a sensitivity check) and ArrDel15 (1 = arrived 15+ minutes late; BTS definition).
- Never use variables known only after departure (DepDelay, TaxiOut, the delay-cause columns, actual times) as predictors.
- Decisions and their reasons: documentation/proposal.md.
