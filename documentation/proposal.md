# Proposal: problem statements and viability scorecard (Milestone 1)

> **Status: DRAFT written by the AI assistant (Prompt 1.3 and 2.4), 2026-11-30.** The three statements must be rewritten in my own words (Part 1: "The final wording is yours"), then checked with Prompt 1.4. Numbers come from the gate-check scripts, rerun in this repo in Parts 4–6.

## The question
When a company books an employee's flight out of San Diego, which flights are likely to arrive late, and by how much?

## Three problem statements (draft)

**Descriptive (what happened?)**
A San Diego company's corporate travel manager needs to see how often, and by how many minutes, scheduled flights departing San Diego International Airport (SAN) arrived late between October 2025 and September 2026, compared across airline, scheduled departure hour, day of week, month and destination, to learn which kinds of flights put employees' arrival times at risk.

**Predictive (what could happen?)**
At the moment an employee's flight is booked, the travel manager wants two estimates from what is known then (airline, scheduled departure hour, month, day of week, distance, and how often that same flight arrived late in the previous month):
- *Regression problem:* the flight's arrival delay, in minutes (negative = early).
- *Classification problem:* whether the flight will arrive 15 or more minutes late (yes or no).

**Prescriptive (what should be done?)**
Given those predictions, which booking rule should the company's travel policy set for trips to time-critical meetings (for example, the latest scheduled departure hour allowed, or the highest predicted chance of a late arrival allowed) to minimize the expected employee hours lost to late arrivals, while keeping the extra airfare within the travel budget and leaving at least one allowed flight on each route and day?

### The five parts, by version
| Part | Descriptive | Predictive | Prescriptive |
|---|---|---|---|
| Decision-maker | corporate travel manager, San Diego company | same | same |
| Decision or need | see which kinds of flights arrive late | estimate lateness at booking | set the booking rule in the travel policy |
| Outcome measure (units) | arrival delay (minutes); share arriving 15+ min late (%) | ArrDelay (minutes); ArrDel15 (1 = yes) | expected employee hours lost to late arrivals |
| Scope (one row; population, place, period) | one scheduled SAN departure; reporting carriers; Oct 2025 – Sep 2026 | same; moment = booking | same |
| Value | know which flights put arrivals at risk | flag risky flights before buying the ticket | fewer late arrivals for the same budget |
| Decision variable / constraint | — | — | booking rule (latest hour, max predicted risk) / airfare budget, at least one allowed flight per route-day |

**Variables needed.** Outcome: ArrDelay, ArrDel15. Drivers: Reporting_Airline, CRSDepTime (hour, hour block), Month, DayOfWeek, Distance, Dest, and the same flight's late share last month (built from the prior month's rows). Prescriptive decision variable: the booking rule; **fares are not in these data** (see "Room to grow").

## Data sources considered
| Source | Publisher | Address (opened) | Result |
|---|---|---|---|
| Reporting Carrier On-Time Performance (1987-present), monthly PREZIP files | U.S. Bureau of Transportation Statistics (BTS), TranStats | `https://transtats.bts.gov/PREZIP/On_Time_Reporting_Carrier_On_Time_Performance_1987_present_2026_9.zip` (and the other months) | **Chosen.** Downloaded 13 months 2026-11-30 |
| GHCN-Daily, San Diego International Airport (USW00023188) | NOAA National Centers for Environmental Information | `https://www.ncei.noaa.gov/access/services/data/v1?dataset=daily-summaries&stations=USW00023188&...` | Tested as a same-day weather join; dropped (|r| ≤ 0.085 with either target, and not known at booking) |
| Own trading-pipeline data (alternative idea, 11/18) | — (own records) | — | Not pursued: not a public, documented publisher |

## Viability scorecard (Prompt 2.4)
| Criterion | Score | Evidence | What would resolve a concern |
|---|---|---|---|
| Access | pass | Direct, free download, no login: 13 files fetched by curl on 2026-11-30 (checksums in `data/raw/bts/SHA256SUMS.txt`) | — |
| License | **concern** | Not yet quoted. bts.gov returned "Access Denied" to automated requests on 2026-11-30. U.S. federal agency data; the zips are kept out of the repo and re-downloaded by script either way (instructions: that is a pass) | Open https://www.bts.gov/policies-and-notices in a browser and quote the terms in `data_provenance.md` |
| Relevance | pass | Contains ArrDelay and ArrDel15 (both targets) and the drivers listed above | — |
| Granularity | pass | One row = one scheduled flight (BTS readme: data "extracted from the Reporting Carrier On-Time Performance (1987-present) data table") | — |
| Size | pass | 102,287 SAN departures Oct 2025 – Sep 2026; 100,627 with an arrival delay (7,057,696 US flights read) | — |
| Variable mix | pass | Numeric: ArrDelay, departure hour, Distance, CRSElapsedTime, prior-month late share. Categorical: airline, destination, day of week, month; ArrDel15 is already 0/1 | — |
| Correlation | pass (yes/no) / **concern** (numeric) | ArrDel15 vs. prior-month late share of the same flight: r = 0.293 (n = 65,812). ArrDelay vs. same: r = 0.184 (n = 65,812); 0.294 without the top 1% of delays, which are real (cause columns sum to ArrDelay in 1,018 of 1,018) and are kept | Ask the instructor (Wed 12/2) whether 0.18 counts as "about 0.2", given the sensitivity check |
| Documentation | pass | Field list in `readme.html` inside every zip (e.g. "ArrDel15 Arrival Delay Indicator, 15 Minutes or More (1=Yes)") | — |
| Provenance | pass | Federal statistical agency (BTS), original publisher, direct file | Quote BTS's description of which carriers report, in `data_provenance.md` |
| Privacy and ethics | pass | No people in the data. Tail_Number identifies an aircraft, not a person | — |
| Room to grow | **concern** | Lever present (which flights the policy allows). Fares, needed for the budget constraint, are absent | Join route-level average fares (BTS DB1B / Consumer Airfare Report) in a later project |

**Recommendation: go**, with the two concerns above resolved by the instructor's answer and the license quote.

## Decisions made so far (2026-11-30)
Made by the AI assistant at my request after reviewing the course materials; I review each before Milestone 1. Full reasons: briefing pack `visuals/DECISIONS NEEDED.md`.
1. Decision-maker: corporate travel manager (Module 1: frame the analysis around a stakeholder's decision).
2. Scope: SAN departures, Oct 2025 – Sep 2026.
3. Moment of prediction: booking. DepDelay (r = 0.96 with ArrDelay) and same-day weather are excluded.
4. Yes/no target: ArrDel15 (BTS's definition). 30-minute version kept as a sensitivity check.
5. Numeric target: ArrDelay, not capped (Case Study IV: a real extreme value is "Keep it, and say so; check that it does not drive the result").
6. Cancelled (1,246) and diverted (414) flights: described, left out of the models (no arrival delay exists).

## Loop record
- Pre-screen (Sept 2026 only): booking-time correlations ≤ 0.15 → widened to 12 months and built the prior-month late share → passes for the yes/no target.
- Weather join tried → dropped (no signal; San Diego weather barely varies).
