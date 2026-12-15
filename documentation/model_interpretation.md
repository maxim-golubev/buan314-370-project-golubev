# What the two models show (Part 8)

> Drafted 2026-12-14 with Claude Code at my request (prompt log, entry 10), for me to check against `documentation/model_results.md` and put into my own words before it goes into the reports. Every number below is copied from `model_results.md`, which the model script writes. The models describe associations in one year of flights from one airport; nothing here is a claim about cause.

Both models were fitted on 65,812 flights and their fit was measured on those same 65,812 flights. No flights were held back, so the fit would probably be somewhat worse on next year's flights.

## Model 1: arrival delay in minutes

**Slopes, each holding the other four predictors fixed.**
- **Last month's record.** A flight whose late share last month was 10 percentage points higher has a predicted arrival delay 4.0 minutes longer (slope 40.4 minutes per 1.0).
- **Time of day.** Compared with a morning flight (6-9 AM), a midday flight is predicted to arrive 3.7 minutes later, an afternoon flight 7.2 minutes later, an evening flight 5.8 minutes later, and a night flight 0.6 minutes later.
- **Airline.** Compared with Southwest, Alaska is predicted 3.7 minutes earlier, JetBlue 3.9, SkyWest 2.2 and Delta 1.6 minutes earlier; United 0.4 minutes later, American 4.3 and Frontier 6.6 minutes later. The Hawaiian and Spirit group is 11.4 minutes later, on very few flights.
- **Month.** Compared with October 2025, July (6.8 minutes) and August (7.1) are the latest and April (5.4 minutes earlier) the earliest.
- **Day of the week.** Compared with Monday, Tuesday is predicted 8.3 minutes earlier, Saturday 7.8 and Wednesday 5.3 minutes earlier; Friday is 3.7 minutes later; Thursday and Sunday are within about 1 minute of Monday.

**Fit.** R-squared is 0.049: the five predictors account for about 5% of the variation in arrival delay. The typical error (RMSE) is 50.4 minutes, hardly smaller than the 51.7-minute standard deviation of the delays themselves. The model's predictions run only from -23.6 to 52.1 minutes, while real delays reach 1,613 minutes (figures 13 and 14). So this model cannot tell the manager how many minutes late a given flight will be. What it does show is the direction and rough size of each pattern.

**Extreme delays.** Refitted without the top 1% of delays (175 minutes or more), R-squared rises to 0.118 and the slope on last month's record barely moves (40.4 to 38.2), but only 80% of the 30 slopes keep their sign. Six change: Night (+0.6 to -1.7 minutes), January (+3.9 to -0.8) and four airlines. United (+0.4 to -2.8), American (+4.3 to -3.3), Frontier (+6.6 to -0.2) and the Hawaiian and Spirit group (+11.4 to -1.5) all go from later than Southwest to earlier. So the airline comparison in the minutes model rests on a small number of very long delays; without them every airline is predicted to arrive earlier than Southwest, which is what Model 2 says too. The extreme delays are real and stay in the main model, but this is one more reason to rely on the yes-or-no model.

## Model 2: late or not (linear probability model)

**Slopes, in percentage points of probability, each holding the other four predictors fixed.**
- **Last month's record.** A flight whose late share last month was 10 percentage points higher has a predicted probability of arriving late that is 5.1 percentage points higher (slope 0.513).
- **Time of day.** Compared with a morning flight, the predicted probability is 5.4 points higher at midday, 8.7 points higher in the afternoon, 8.9 points higher in the evening and 1.8 points higher at night.
- **Airline.** Compared with Southwest, Delta is 6.1 points lower, JetBlue 4.8, Alaska 3.5, SkyWest 2.9, United 2.6 and American 2.0 points lower; Frontier is 1.9 points higher.
- **Month.** Compared with October 2025, August (7.0 points) and July (6.7) are highest and April (4.9 points lower) is lowest.
- **Day of the week.** Compared with Monday, Saturday (7.5 points), Tuesday (7.4) and Wednesday (5.3) are lower; Friday is 3.6 points higher and Thursday 1.7; Sunday is about the same as Monday.

**Fit.** R-squared is 0.109. With 0.5 as the cutoff, the model classifies 78.5% of flights correctly; always guessing "not late" would be right 76.7% of the time, so the gain is under 2 percentage points. The model flags only 3,473 flights as late and catches 2,319 of the 15,333 late flights (15.1%); of the flights it flags, 66.8% were late.

**Where it is useful.** As a risk score it sorts flights well. Flights with a predicted probability between 0.1 and 0.2 were late 14.8% of the time (20,633 flights); flights at 0.6 or more were late 74.5% of the time (1,353 flights). Between 0.1 and 0.5 the predicted and actual shares are within 3 points of each other. Above 0.5 the model understates the risk: flights it puts at 0.54 on average were late 61.8% of the time, and flights at 0.66 were late 74.5% of the time.

**Predictions outside 0 to 1.** 732 predicted probabilities (1.1% of flights) are below 0; none is above 1. The lowest is -0.095. They are left as they are. Of those 732 flights, 7.2% were late, so "below zero" means "very low", not "impossible". Models that cannot leave the 0-to-1 range are a topic of BUAN 381.

**The 30-minute version.** With a 30-minute cutoff in place of 15, R-squared is 0.085 and the slope on last month's record is 0.402. The pattern is the same, a little weaker.

## The three cases

| Case | Predicted arrival delay | Predicted probability of 15+ min late |
|---|---|---|
| A. Delta, morning, Tuesday in February, late share last month 10% | -13.9 min (early) | -0.01 |
| B. Southwest, evening, Friday in July, late share last month 50% | 30.2 min | 0.54 |
| C. United, afternoon, Wednesday in March, late share last month 25% | 11.5 min | 0.26 |

Case A lands just below zero: the model's way of saying "about as safe as a flight gets". Case B is the only one of the three that the 0.5 cutoff would call late.

## Expected and found (directions written in `model_plan.md` before fitting)

| Predictor | What I expected | What came out |
|---|---|---|
| Last month's record | Positive; 0.3 to 0.5 in Model 2; 30 to 40 minutes in Model 1 | Positive; 0.51 and 40.4, at or just above the top of what I expected |
| Time of day | All positive against Morning, Evening the largest, Night small | All positive, Night small. Evening is the largest in Model 2 (8.9 against 8.7 for Afternoon) but not in Model 1, where Afternoon is larger (7.2 against 5.8 minutes) |
| Airline | All negative against Southwest, Delta the most, Frontier near zero | True in Model 2 (Delta -6.1 points; Frontier +1.9). Not in Model 1: American (+4.3 minutes), Frontier (+6.6) and United (+0.4) are later than Southwest. Without the top 1% of delays all three turn negative (see "Extreme delays" above) |
| Month | June to September positive, January and February negative, the rest near zero, all smaller than the raw gaps | June to September positive and smaller than the raw gaps (August is 14 points above October in the raw data, 7.0 in Model 2). The rest are not near zero: April is 4.9 points lower; March, May, November and December are 2.6 to 3.3 points higher. In Model 1, January is positive (+3.9 minutes), not negative |
| Day of the week | Tuesday, Wednesday and Saturday negative; the others near zero | As expected; Friday is a little more than "near zero" (+3.6 points) |

## Limits
- Fit was measured on the rows used to fit. It says how well the models describe this year, not how well they would predict next year.
- 34,815 arrived flights with no prior-month record and 1,660 cancelled or diverted flights are not in the models. Southwest is under-represented (see `model_plan.md`, "Coverage"), so the airline and month slopes lean on the other airlines more than the flight counts suggest.
- The month slopes come from one year. They cannot be told apart from whatever happened in those particular months.
- Last month's record is fully known only for bookings made after that month is over and published (see `model_plan.md`, "Timing of the main predictor").
- A straight line through a yes-or-no target can go below 0 or above 1. Here it went below 0 for 732 flights.
