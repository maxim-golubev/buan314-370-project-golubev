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

**What the assistant did:** (Part 6, step 1) Drafted `documentation/eda_plan.md`: 12 sub-questions traced to the descriptive statement, with the "what I expect" column written by the assistant at my request, before any exploration script was run. Three expectations (hour, airline, month) lean on numbers already seen in the Part 2 screen, and the plan says so. Committed before running the analysis so the expectations are dated ahead of the results. Later steps of this prompt are logged in entry 10 (continued) below.

**Files changed:** `documentation/eda_plan.md`, `documentation/prompt_log.md`
