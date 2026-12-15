# Model plan (Part 8, Prompt 8.1)

> Drafted 2026-12-14 with Claude Code at my request (prompt log, entry 10), including the choice of predictors and the "direction I expect" column. Written and committed before any model was fitted. Evidence comes from the exploration tables in `output/tables/` (`07_*`).

**Predictive statement.** When an employee's flight is booked, the travel manager knows only the airline, the scheduled departure hour, the month, the day of the week, the distance (miles), and the share of that same flight's trips last month that arrived 15 or more minutes late. From that information, the manager wants to predict (1) the flight's arrival delay in minutes and (2) whether the flight will arrive 15 or more minutes late.

**Moment of prediction:** at booking. **Numeric target:** `ArrDelay` (minutes; negative = early; not capped). **Yes-or-no target:** `ArrDel15`, coded 1 = arrived 15 or more minutes late, 0 = not (BTS coding, in the codebook).

**Rows.** Both models use the 65,812 model rows (`model_row` = 1): flights that arrived and have a prior-month record. Left out: 34,815 arrived flights with no prior-month record (the predictor `prev_late15_share` is missing) and 1,660 cancelled or diverted flights (no arrival delay exists).

## Candidate predictors and the evidence for each

Correlations are on the 65,812 model rows (`07_correlation_matrix.csv`). Group averages are on all 100,627 arrived flights (`07_q03` to `07_q08`).

| Candidate | Type | Evidence for the yes-or-no target (late share) | Evidence for the numeric target (mean delay) | Known at booking? | Flags |
|---|---|---|---|---|---|
| `prev_late15_share`: same flight's late share last month | numeric | r = 0.29. 12.7% late when it was under 10% (17,526 flights), 51.9% when 50% or more (6,987) | r = 0.18. Mean delay -2.4 min when under 10%, 27.6 min when 50% or more | Only if the booking is made after last month has ended and its record has been published (see "Limits") | Correlated 0.80 with `prev_mean_delay`: use one of the two |
| `prev_mean_delay`: same flight's mean delay last month | numeric | r = 0.23 | r = 0.16 | Same as above | Correlated 0.80 with `prev_late15_share` |
| `dep_block`: time of day of the scheduled departure, 5 groups | category | Morning 13.9% (30,248 flights), Afternoon 33.3% (21,352), Evening 34.9% (13,640), Night 20.0% (9,285) | Morning -1.0 min, Afternoon 13.9, Evening 13.8, Night 4.6 | Yes | None |
| `dep_hour`: scheduled departure hour | numeric | r = 0.12 | r = 0.07 | Yes | The relationship is not a straight line: the late share rises until 1 PM, stays flat, then falls after 8 PM. The grouped version fits that shape; the hour as a number does not. Same information as `dep_block`: use one |
| `airline_group`: operating airline, 9 groups | category | Delta 14.2% (9,458) to Southwest 30.7% (39,347) | Delta 1.3 min to Frontier 15.2 min (2,033) | Yes | "Other" (Hawaiian, Spirit) has only 240 flights |
| `month_label`: month of the flight, 12 groups | category | February 16.0% (6,921) to August 35.1% (9,242) | February -0.2 min to August 15.3 min | Yes | One year of data: a month's effect cannot be told apart from what happened in that particular month |
| `weekday`: day of the week, 7 groups | category | Saturday 17.1% (12,378) to Friday 30.7% (15,291) | Tuesday 0.0 min to Friday 13.0 min | Yes | None |
| `Distance`: miles | numeric | r = -0.06 | r = -0.03 | Yes | Correlated 0.99 with `CRSElapsedTime`. Late share by distance band does not fall in order |
| `CRSElapsedTime`: scheduled flight time | numeric | r = -0.06 | r = -0.03 | Yes | Correlated 0.99 with `Distance`: the same thing measured twice |
| `DepDelay`: departure delay | numeric | r = 0.53 | r = 0.96 | **No.** Known only after the flight leaves | Another version of the target. Never a predictor |

## Predictors I chose (the same five for both models)

| Predictor | Why I expect it to matter | Direction I expect |
|---|---|---|
| `prev_late15_share` (numeric, 0 to 1) | A flight number flies the same route at the same time with the same airline every day, so whatever made it late last month (a tight turnaround, a congested destination) is mostly still there | Positive in both models. Smaller than the 0.65 seen per flight per month, because the other four predictors explain part of the same thing: about 0.3 to 0.5 in the yes-or-no model (10 points more last month goes with 3 to 5 points more this month), and about 30 to 40 minutes per 1.0 in the minutes model |
| `dep_block` (category; compared with Morning) | Delays build up during the day as late aircraft make later flights late (figure 2) | Midday, Afternoon and Evening positive, Evening the largest. Night positive but small |
| `airline_group` (category; compared with Southwest, the airline with the most flights) | Airlines differ in how tightly they schedule aircraft and in which routes they fly | Every airline negative compared with Southwest, Delta the most negative; Frontier close to zero. Gaps smaller than the raw ones, because Southwest's afternoon problem is partly carried by `dep_block` and by last month's record |
| `month_label` (category; compared with October 2025) | Summer travel volume and weather elsewhere in the country | June to September positive; January and February negative; the rest close to zero. Smaller than the raw gaps, because last month's record already carries part of the season |
| `weekday` (category; compared with Monday) | Busy travel days leave less slack | Tuesday, Wednesday and Saturday negative; Thursday, Friday and Sunday close to zero |

**Left out, and why.** `prev_mean_delay` and `dep_hour`: each duplicates a chosen predictor (flags above). `Distance` and `CRSElapsedTime`: no relationship with either target (|r| of 0.06 or less). `DepDelay` and everything else recorded after departure: not known at booking. The destination: 68 categories, too many for a first model; the same flight's record last month already reflects its route.

**The mix.** One numeric predictor and four categorical predictors in each model, 30 slopes in all (1 + 4 + 8 + 11 + 6). The course asks for at least two predictors per model and at least one numeric and one categorical across the two.

## Three cases the travel manager would ask about (Prompt 8.4)

| Case | Airline | Time of day | Month | Day | Same flight's late share last month |
|---|---|---|---|---|---|
| A. The careful booking | Delta | Morning (6-9 AM) | Feb 2026 | Tuesday | 10% |
| B. The convenient after-work flight in summer | Southwest | Evening (6-8 PM) | Jul 2026 | Friday | 50% |
| C. An ordinary midweek trip | United | Afternoon (2-5 PM) | Mar 2026 | Wednesday | 25% |

All values lie inside the range seen in the data (to be confirmed by the script).

_Changed after the first run of the script:_ case B was first set in August 2026. The script showed that no Southwest Friday-evening flight in August has a prior-month record (see "Coverage" below), so the case was moved to July 2026, where 113 model rows match it. Nothing else in this plan was changed after fitting.

## Sensitivity checks promised in the proposal
1. The minutes model refitted without the top 1% of delays (175 minutes or more), to see whether a few extreme flights drive it. The main model keeps them.
2. The yes-or-no model refitted with a 30-minute cutoff (`arr_late30`) in place of 15 minutes.

## Limits I already know about
- **Timing of the main predictor.** `prev_late15_share` is the record of the calendar month before the flight. A ticket bought several weeks ahead is bought before that month is over, and BTS publishes each month about two months later. So for early bookings the manager would have to use an older month's record. The model as fitted answers "how much does last month's record tell us"; how much an older record tells us is a next step.
- **Coverage.** Only 65,812 of 100,627 arrived flights (65.4%) have a prior-month record, and only 42% of Southwest's. The models say nothing about the rest. _Added after fitting:_ the gap is uneven across months (`output/tables/07_q12b_record_coverage_by_month.csv`). In seven of the twelve months fewer than 20% of Southwest's flights have a record (for example 241 of 3,707 in August 2026), while the other airlines together have between 72% and 97% in every month. A "flight" here is airline + flight number + destination, so the likely reason is that Southwest's flight numbers changed between those months; I have not checked that against Southwest's schedules. The month and airline slopes should be read with this in mind.
- **Fit is judged on the same rows the models were fitted to.** No rows are held back (course rule), so the fit measures are optimistic for new flights.
