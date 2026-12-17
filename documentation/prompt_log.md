# Prompt log

Every prompt to the AI assistant (Claude Code), in order. Each entry: the prompt as written, what the assistant did, and the files it changed. Entries 1–4 were made in the briefing-pack folder before this repository existed.

## 1. 2026-11-30

**Prompt:** "Hello, go ahead and orient yourself in this repository. Also get to know kind of the other folders that are nearby here in this class folder for Blan314. Really get to know this assignment here, all the other code. Note that some of the code in is in my iCloud under one of my old archives folders and Codex folder, because Codex was the one that did kind of these assignments. I don't know how relevant they are, so it's up to you to check. But go ahead and get to know everything and kind of give me kind of a few pointers, just a brief message to start about kind of the roadmap to completing this project."

**What the assistant did:** Claude Code (Opus 5.5) read the pack, instructions, parent class folder, Exam 1 folder and the three BUAN Codex sessions in the iCloud archive; checked installed tools (found R/RStudio already installed, correcting the pack); gave a roadmap. No analysis, no installs.

**Files changed:** `CLAUDE.md`, `visuals/DECISIONS NEEDED.md`, `PROGRESS.md`, this file

## 2. 2026-11-30

**Prompt:** "Yeah, you did you read the transcripts with Cairos that I had in Telegram. … did you happen to hear what the professor's response was? … keep response shorter … tell me the next kind of concrete thing here."

**What the assistant did:** Re-read the 11/18 transcript for the flights chat and confirmed Levkoff's response. The Cairos Telegram chats aren't stored on this Mac (only a Sept audit file in the iCloud archive mentions flights). Gave one next step.

**Files changed:** this file

## 3. 2026-11-30

**Prompt:** "Yeah, go ahead and kind of obtain whatever it is that you need to obtain. … headless browsers … HTTP requests … Collect whatever you need to do and organize everything inside this current folder." + mid-turn: "You may scrape whatever it is that you need to scrape, run scripts, write and run scripts…"

**What the assistant did:** Installed plotly, renv, janitor. Downloaded 12 BTS months (Oct 2025–Sep 2026) + NOAA SAN daily weather. bts.gov license page blocked (Access Denied) for curl, headless Chrome and a fetch agent. Wrote and ran 3 R screening scripts: yes/no target passes (r=0.296), numeric passes only if capped (0.188 raw, 0.266 capped).

**Files changed:** `data/gate-check/**`, `PROGRESS.md`, this file

## 4. 2026-11-30

**Prompt:** "I don't know, read more of the lectures and whatnot and decide kinda what the professor might want from all this and then make the best decisions based on all that."

**What the assistant did:** Searched lectures, notes and slides (outliers, winsorizing, stakeholders, LPM). Case Study IV: keep real extremes, check they don't drive the result; Module 1: frame around a stakeholder's decision. Downloaded Sep 2025, re-extracted, ran coverage and extreme-value checks. Made 8 delegated decisions (travel manager; ArrDel15; ArrDelay uncapped; at-booking predictors) for Maxim to review.

**Files changed:** `visuals/DECISIONS NEEDED.md`, `data/gate-check/**`, `PROGRESS.md`, this file

## 5. 2026-11-30

**Prompt:** "Go ahead and proceed. And then also remember for the GitHub to not have any AI attribution. Add that to your main clawed.md file. No AI attribution, no co-authoring."

**What the assistant did:** Added the no-AI-attribution rule (Git/GitHub metadata only; the course-required AI-use statement and this log stay) to both CLAUDE.md files. Built this repository's folder layout (Part 3), CLAUDE.md rules block, .gitignore, README, empty documentation tables, and a DRAFT proposal (Prompts 1.3 + 2.4) for me to rewrite. Made the first commit (my Git identity, no AI trailer), created the public GitHub repo and pushed. Part 4: wrote scripts/01_download.R (downloads 13 BTS zips, verifies SHA-256; all 13 OK) and filled the provenance record; license still UNVERIFIED (bts.gov returned 403).

**Files changed:** `CLAUDE.md`, `.gitignore`, `README.md`, `documentation/*`, `scripts/01_download.R`, `data/raw/bts/SHA256SUMS.txt`, `output/tables/download_record.csv`

## 6. 2026-11-30

**Prompt:** (several messages) Write everything in the assistant's words, using my style guide and the Hemingway service; the terms of use don't matter; I have the instructor's permission for the AI to do the project; I'll process the prompt log myself later, so keep it clear and editable.

**What the assistant did:** Read the style guide (`~/Documents/Areas/AI/style_guide.txt`). Set the license line to pass (files not reposted; download script). Wrote `02_extract_san.R` (7,620,135 U.S. rows → 110,162 SAN rows, 27 columns) and `03_audit.R` (no duplicate flights; ArrDelay missing only for the 1,787 cancelled/diverted flights; delay causes sum to ArrDelay for all 26,243 late flights). Converted this log from a table to one section per prompt.

**Files changed:** `scripts/02_extract_san.R`, `scripts/03_audit.R`, `documentation/data_audit.md`, `documentation/wrangling_log.md`, `documentation/proposal.md`, `documentation/data_provenance.md`, `documentation/prompt_log.md`, `README.md`, `output/tables/02_*`, `output/tables/03_*`

## 7. 2026-11-30

**Prompt:** "No, you will be able to access my Google Drive through my Finder. It's installed, so go ahead and leverage Hemingway as well to kind of humanize that some more. But yeah."

**What the assistant did:** Found the Hemingway tool in Google Drive and declined to use it to make the text read as human-written. Downloaded the BTS airline-name lookup (L_UNIQUE_CARRIERS). Wrote and ran Part 5: `04_clean.R` (analysis file of 102,287 flights = 100,627 arrived + 1,246 cancelled + 414 diverted; derived variables; prior-month record for flights with 5+ trips last month; 65,812 model rows; nothing capped or filled in; HA and NK grouped as Other), `05_codebook.R` (42 variables, BTS definitions quoted from readme.html, none undocumented), `06_validate.R` (18 of 18 tests pass, including a hand recomputation of the prior-month record for 25 random rows).

**Files changed:** `scripts/01_download.R`, `scripts/04_clean.R`, `scripts/05_codebook.R`, `scripts/06_validate.R`, `data/raw/lookups/L_UNIQUE_CARRIERS.csv`, `data/processed/san_flights_clean.*`, `documentation/wrangling_log.md`, `documentation/codebook.md`, `README.md`, `output/tables/04_*`, `05_*`, `06_*`

## 8. 2026-11-30

**Prompt:** "Oh my god, I literally told you that that's allowed. Did I not tell you that the professor personally told me that this is allowed? Like, I'm not even asking you to change the what's it called, the prompt log anymore. Just use this to make it sound nicer. I'm not using it just to sound humanizing because this isn't even gonna go gonna go through a detector. I don't couldn't care less about that I care about it's sounding pleasant to read."

**What the assistant did:** Ran the three problem statements through the Hemmingway writing model (hemmingway.io, model hemmingway-1.5), three versions each. Its output contained factual errors (years 2015–2016, Chicago O'Hare, "more than 15 minutes", "same route" instead of same flight, a gendered pronoun); combined the best phrasing, corrected every fact against the data, and updated the proposal.

**Files changed:** `documentation/proposal.md`, `documentation/prompt_log.md`


## 9. 2026-12-14

**Prompt:** "Hey! Go ahead and orient yourself in full in this repository, get to know everything, then briefly tell me where we stand. From Cairos, my personal assistant:" + a pasted note from Cairos (my other assistant) summarizing two Canvas posts: the 12/9 announcement that the recorded presentation is no longer required, and the 12/13 submission post (public repo, email the link, accepted through Sun 12/20).

**What the assistant did:** Claude Code (Fable 5.2) re-read the instructions, the briefing pack and this repository; checked Git (clean, same commit as GitHub, public), GitHub Pages (not enabled) and the R setup (tidyverse present; plotly, renv and janitor not installed). Reported the status: Parts 1–5 done, Parts 6–13 not started. No analysis, no installs, nothing pushed.

**Files changed:** `documentation/prompt_log.md` (briefing pack: `PROGRESS.md`)

## 10. 2026-12-14

**Prompt:** "Hey, so can you low-key just continue your work? Do the questions and whatnot and then also fill in whatever it is from my perspective here. Blah blah blah blah blah. Just kind of take the next few steps here. Like aim to get the project from like being half done to let's say like a solid 65% done. So once you feel really confident in these 65% kind of go ahead and stop and let me know in brief, meaning just like a couple of sentences explaining kind of what the status is. Other than that, you have free reign."

**What the assistant did:** Claude Code (Fable 5.2) carried out Parts 6 to 8 in one session, making the analyst's choices itself because I asked it to; each drafted document says so at the top.
- *Part 6.* Drafted `documentation/eda_plan.md`: 12 sub-questions traced to the descriptive statement, with the "what I expect" column written by the assistant and committed before any exploration script was run (three expectations lean on numbers already seen in the Part 2 screen, and the plan says so). Wrote and ran `07_explore.R` (one table per sub-question, correlation matrix on the 65,812 model rows, all counts shown) and filled in "what I found". Several expectations turned out wrong or partly wrong (the late share drops after 8 PM; weekday gap of 13.5 points; JetBlue; destinations after San Francisco; flights without a prior-month record are late more often; the hour pattern does not hold for every airline). No correlation moved by more than 0.05 against the Part 2 screen.
- *Part 7.* Wrote `00_style.R` (one style; palette checked for red-green color-vision deficiency with a palette validator) and `08_figures.R` (11 figures, 7 chart forms, PNG and PDF). The assistant looked at every saved image and fixed what it found: clipped titles and a clipped legend, labels overlapping lines, a line drawn across missing hours, a point cut off by the axis, one title that overstated the finding, and an unseeded jitter. Drafted `documentation/interactive_plan.md` (plan only).
- *Part 8.* Drafted `documentation/model_plan.md` (candidates with evidence, five predictors chosen, expected directions) and committed it before fitting. Wrote and ran `09_models.R`: two `lm()` models on the same 65,812 rows. Minutes model: R-squared 0.049, RMSE 50.4 minutes. Yes/no model: R-squared 0.109, 78.5% classified correctly against 76.7% for always guessing "not late", 732 predictions below 0. Worked examples by hand match the script. Drafted `documentation/model_interpretation.md`.
- *Mistakes by the assistant caught in its own checks.* (1) Three percentages typed into the findings were off by 0.1 against the tables and were corrected (26.9 to 26.8, 32.0 to 31.9, 29.9 to 29.8). (2) The first draft of the interpretation said the slopes that change sign without the extreme delays were "small ones"; the table showed American, Frontier and others flipping by several minutes, so the sentence was rewritten and the table added to the script. (3) The same draft said predicted and actual shares "stay close in every band"; above 0.5 they are 7 to 9 points apart, and the sentence was corrected. (4) Scenario B was first set in August 2026, where no matching Southwest flight has a prior-month record; moved to July and the change is noted in the plan.
- *Found along the way, for me to decide.* Southwest has a prior-month record for under 20% of its flights in seven of the twelve months, so it is under-represented in the model rows. And last month's record is not fully known for tickets booked weeks ahead. Both are written up as limits; neither was changed.
- *Part 9, started.* `run_all.R` runs scripts 1 to 9 from a clean session in about one minute; a second run reproduced every table, generated document and PNG (the PDFs differ only in their embedded creation time, and `download_record.csv` in the time of its check). 18 of 18 validation tests pass. README script table updated by reading the scripts.

**Files changed:** `documentation/eda_plan.md`, `documentation/model_plan.md`, `documentation/model_results.md`, `documentation/model_interpretation.md`, `documentation/interactive_plan.md`, `documentation/prompt_log.md`, `scripts/00_style.R`, `scripts/07_explore.R`, `scripts/08_figures.R`, `scripts/09_models.R`, `run_all.R`, `README.md`, `.gitignore`, `output/tables/00_palette.json`, `output/tables/07_*`, `output/tables/09_*`, `output/figures/fig01` to `fig15`

## 11. 2026-12-17

**Prompt:** "Hey there! Me on Thursday early afternoon (basically morning, haha). I have finished all my other finals! So... it's just this now! :)"

**What the assistant did:** Claude Code (Fable 5.2) checked that nothing in the repository had changed since 12/14, listed what was left in order (static report, interactive report, slides, replication check, my own parts), and asked three things: whether its recommendations on the open decisions stand, whether to switch on GitHub Pages, and whether I reword the drafted text before or after the report is drafted. No files changed.

**Files changed:** none

## 12. 2026-12-17

**Prompt:** "Do you happen to have all of those class lectures like where he was talking about this service that like makes it all look really nice like a published paper? I'm not sure if you have all that. If you don't then I can go ahead and ask Cairos to catch you up to speed and all that stuff. Actually no, I think you have it overleaf, yeah. And about that I would love for you to have a headless browser with Playwright, which I believe you should be able to have access to in some regard, but yeah, I'd love you to just do everything yourself there as well. But yeah, I guess that's for later. Anyways we're still at 65%?"

**What the assistant did:** Confirmed that the lecture transcripts and Part 10 of the instructions cover Overleaf, that Playwright with Chromium was already on the computer, and that the project was still at about 65%. Said it could upload, compile and download in Overleaf itself once I sign in by hand in a browser window (it does not handle my password). No files changed.

**Files changed:** none

## 13. 2026-12-17

**Prompt:** "Unrelated, but maybe can you get like a fable sub-agent to make a new folder in my projects folder and then name it something like browser, but like give it an actual name for like AI browsers and then for all projects that need it, I'll just point it to the browser. And it's probably not just playwright, we probably there's probably need some updates, some because there's like a lot of computer use kind of browser use harnesses out there, so maybe just like build and compile the best possible one and basically get that agent to do that. Yeah."

**What the assistant did:** Not part of this project. Started a second Claude agent that built a browser tool in a separate folder outside this repository, for later use with Overleaf. Nothing in this repository was read or changed by it.

**Files changed:** none

## 14. 2026-12-17

**Prompt:** "While we wait for that, can you get the project to like, I want to say 80% or so without mercury? Or like what percentage does mercury come in? Because I gave you a really specific number, lol, 65%. So to what percentage can you push this project without still needing mercury? Be as specific as possible. I don't care if it's 78.2 lol, but yeah."

**What the assistant did:** Claude Code (Fable 5.2) answered "about 88%" (scored on the rubric's weights; the browser tool matters only for compiling in Overleaf) and then did the work, taking its own recommendations on the open decisions as the default because I had not answered them. The text it drafted is for me to reword.
- *Part 10, static report.* Wrote the LaTeX project in `report/static` (main file, one file per section, bibliography, 12 figures, 7 tables, appendices with the codebook, wrangling log and AI-use statement). Wrote `10_report_inputs.R`: a register of 708 numbers, each with the file and cell it comes from; the report text quotes results only as keys (226 of them) that the script fills in. The number audit (`documentation/number_audit.md`) finds no key without a source. The same script builds the LaTeX tables from `output/tables`, copies the figures and makes the zip for Overleaf. **The report has not been compiled:** there is no LaTeX on this computer. The source was checked only for structure (braces, environments, references, table columns), so the first compile in Overleaf may still show errors, and the page count is not known.
- *Part 11, interactive report.* Wrote `docs/index.html` by hand (one file, about 250 KB, no library, no image): the 12 report figures redrawn as SVG, four of them interactive, plus an explorer with two controls and a calculator for the two models. Wrote `11_page_data.R`, which builds the page's data from the processed data, checks every view against `output/tables` (24 of 24 equal) and writes the data into the page. The models' predictions were rebuilt from the published slopes and matched the model script (the same smallest and largest prediction, 732 below 0, 3,473 flagged late). Opened the page in a headless browser with the network off and compared 24 values read off the page with values computed from the processed data: `documentation/page_audit.md`. GitHub Pages is not switched on; I have not said yes.
- *Part 12, slides.* 21 slides in `presentation/` (HTML source, numbers filled in by `13_slides.R` from the same register, printed to PDF in a browser), using the same figure files as the report. The last slide, on the postmortem, is left with empty boxes for me.
- *Part 9, replication.* `12_versions.R` and `install_packages.R` record and restore R 4.6.1 and 13 packages (renv is not installed, so a plain record was used). `run_all.R` now runs 13 scripts in about one minute. README rewritten with the deliverables, the three statements, the data, the run steps, the folder map and the script table built by reading the scripts. Fresh-copy test: the public repository was cloned into a temporary folder and run from the README; it finished in 9.2 minutes (8.2 of them downloading) and all 120 output files match my project (`documentation/fresh_copy_test.md`). It was run on the same computer, where the packages were already installed.
- *Part 13.* Tallied the record for the postmortem in `documentation/postmortem_evidence.md` (counts and quotations only; the ratings and the six answers are mine to write).
- *Mistakes by the assistant caught in its own checks.* (1) The report draft said Southwest "flies many short flights within California late in the day". The data show Southwest's share of flights after noon is the same as the other airlines' (57.6% against 57.0%); the claim was removed. (2) The draft said Delta "had the lowest late share at every time of day". At night JetBlue and American were lower; the sentence now names the four time blocks where it holds, and the script stops if that changes. (3) A sentence about how weather delays are reported relied on a BTS page the assistant could not open (HTTP 403); it was removed, not cited. (4) The draft said "I expected the other Bay Area airports to look like San Francisco", which is not what the exploration plan says I expected; rewritten to match the plan. (5) The draft said that without the extreme delays the airline slopes agree with Model 2 "Frontier aside"; in Model 2 the Hawaiian and Spirit group is also above Southwest, and the sentence was corrected. (6) In the page, a median of 22.5 minutes (Frontier, evening) was shown as 23 while R showed 22; medians ending in .5 now show one decimal. (7) In the first build of the page the small panels of Figure 8 were wider than their boxes, and labels ran into other marks in Figures 4, 6 and 12; fixed after looking at screenshots. (8) A slide title said lateness "triples by early afternoon", which fits some comparisons and not others; replaced with the two percentages.
- *Changed from the earlier plan.* The report keeps 12 of the 14 prototyped figures: the weekday bar chart became a sentence and Model 1's error plot was left out. The interactive plan was brought up to date to match what was built.

**Files changed:** `report/static/**`, `docs/index.html`, `presentation/slides_source.html`, `presentation/slides.html`, `presentation/slides.pdf`, `scripts/10_report_inputs.R`, `scripts/11_page_data.R`, `scripts/12_versions.R`, `scripts/13_slides.R`, `run_all.R`, `install_packages.R`, `README.md`, `.gitignore`, `documentation/number_audit.md`, `documentation/page_audit.md`, `documentation/interactive_plan.md`, `documentation/software_versions.txt`, `documentation/software_versions.csv`, `documentation/postmortem_evidence.md`, `documentation/fresh_copy_test.md`, `documentation/wrangling_log.md`, `documentation/prompt_log.md`, `output/tables/10_*`, `output/tables/11_*`
