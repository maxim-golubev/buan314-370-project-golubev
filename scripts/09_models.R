# 09_models.R  (Prompts 8.2 to 8.4: the two predictive models)
# Two ordinary linear regressions, fitted with lm() on all 65,812 model rows and judged on those same rows:
#   Model 1 (regression problem):      ArrDelay (minutes)            ~ the five predictors of documentation/model_plan.md
#   Model 2 (classification problem):  ArrDel15 (1 = 15+ min late)   ~ the same predictors: a linear probability model
# No other kind of model, no train/test split, no automatic choice of variables, nothing capped or rounded.
# Reads:  data/processed/san_flights_clean.rds
# Writes: output/tables/09_*.csv, output/figures/fig13 ... fig15, documentation/model_results.md
# Packages: tidyverse
suppressPackageStartupMessages(library(tidyverse))
source("scripts/00_style.R")
options(width = 200)

d   <- readRDS("data/processed/san_flights_clean.rds")
arr <- d %>% filter(status == "Arrived")
# Reference categories: Morning, Southwest (most flights), Oct 2025 (first month), Monday
mod <- d %>% filter(model_row == 1) %>%
  mutate(airline = fct_relevel(factor(airline_labels[airline_group], levels = airline_labels), "Southwest"))
stopifnot(nrow(mod) == 65812, !anyNA(mod[c("ArrDelay", "ArrDel15", "prev_late15_share", "dep_block", "airline", "month_label", "weekday")]),
          levels(mod$dep_block)[1] == "Morning (6-9 AM)", levels(mod$month_label)[1] == "Oct 2025", levels(mod$weekday)[1] == "Mon")
rows_out <- tibble(reason = c("Arrived, but no prior-month record (prev_late15_share is missing)", "Cancelled or diverted (no arrival delay exists)"),
                   flights = c(sum(arr$has_prev_record == 0), sum(d$status != "Arrived")))
write_csv(rows_out, "output/tables/09_rows_left_out.csv")

rhs <- "prev_late15_share + dep_block + airline + month_label + weekday"
m1 <- lm(as.formula(paste("ArrDelay ~", rhs)), data = mod)
m2 <- lm(as.formula(paste("ArrDel15 ~", rhs)), data = mod)

# ---- Table of estimates, with a plain label for every slope ----
term_info <- function(term) {
  grp <- c(dep_block = "Time of day (compared with Morning, 6-9 AM)", airline = "Airline (compared with Southwest)",
           month_label = "Month (compared with Oct 2025)", weekday = "Day of week (compared with Monday)")
  if (term == "(Intercept)") return(tibble(group = "Intercept", level = "Morning, Southwest, Oct 2025, Monday, late share last month = 0"))
  if (term == "prev_late15_share") return(tibble(group = "Same flight's late share last month (0 to 1)", level = "per 1.0 (per 0.10: divide by 10)"))
  v <- names(grp)[str_starts(term, names(grp))]
  tibble(group = grp[[v]], level = str_remove(term, paste0("^", v)))
}
est_table <- function(m) {
  s <- summary(m)$coefficients
  tibble(term = rownames(s), estimate = unname(s[, 1]), std_error = unname(s[, 2]), t_value = unname(s[, 3]), p_value = unname(s[, 4])) %>%
    bind_cols(map_dfr(.$term, term_info)) %>% select(term, group, level, everything())
}
e1 <- est_table(m1); e2 <- est_table(m2)
write_csv(e1, "output/tables/09_model1_estimates.csv"); write_csv(e2, "output/tables/09_model2_estimates.csv")
cat("== Model 1: ArrDelay (minutes) ==\n"); print(e1 %>% select(group, level, estimate, std_error, p_value), n = 40)
cat("\n== Model 2: ArrDel15 (linear probability model) ==\n"); print(e2 %>% select(group, level, estimate, std_error, p_value), n = 40)

# ---- Fit ----
mod <- mod %>% mutate(pred_delay = unname(fitted(m1)), err_delay = ArrDelay - pred_delay, pred_prob = unname(fitted(m2)),
                      pred_late = as.integer(pred_prob >= 0.5))
rmse <- function(e) sqrt(mean(e^2))
fit1 <- tibble(model = "Model 1: ArrDelay (minutes)", flights = nrow(mod), r_squared = summary(m1)$r.squared,
               rmse_min = rmse(mod$err_delay), sd_of_target_min = sd(mod$ArrDelay), mean_target_min = mean(mod$ArrDelay),
               mean_abs_error_min = mean(abs(mod$err_delay)), smallest_prediction_min = min(mod$pred_delay), largest_prediction_min = max(mod$pred_delay))
conf <- mod %>% count(actual = if_else(ArrDel15 == 1, "Actually late", "Actually not late"),
                      predicted = if_else(pred_late == 1, "Predicted late (0.5 or more)", "Predicted not late (under 0.5)"), name = "flights") %>%
  complete(actual, predicted, fill = list(flights = 0L))
majority <- max(mean(mod$ArrDel15), 1 - mean(mod$ArrDel15))
fit2 <- tibble(model = "Model 2: ArrDel15 (linear probability model)", flights = nrow(mod), r_squared = summary(m2)$r.squared,
               share_late_actual = mean(mod$ArrDel15), mean_predicted_probability = mean(mod$pred_prob),
               smallest_prediction = min(mod$pred_prob), largest_prediction = max(mod$pred_prob),
               predictions_below_0 = sum(mod$pred_prob < 0), predictions_above_1 = sum(mod$pred_prob > 1),
               share_outside_0_1 = mean(mod$pred_prob < 0 | mod$pred_prob > 1),
               share_classified_correctly = mean(mod$pred_late == mod$ArrDel15), share_always_guess_not_late = majority,
               late_flights_caught = sum(mod$pred_late == 1 & mod$ArrDel15 == 1), late_flights = sum(mod$ArrDel15),
               predicted_late = sum(mod$pred_late))
write_csv(fit1, "output/tables/09_model1_fit.csv"); write_csv(fit2, "output/tables/09_model2_fit.csv")
write_csv(conf, "output/tables/09_model2_confusion.csv")
cat("\n== Fit ==\n"); print(as.data.frame(fit1)); print(as.data.frame(fit2)); print(conf)
stopifnot(isTRUE(all.equal(fit2$share_late_actual, fit2$mean_predicted_probability)))   # must be equal in a linear regression
# How the predicted probability lines up with what happened, in bands (a check on the straight-line assumption)
calib <- mod %>% mutate(band = cut(pred_prob, c(-Inf, 0, .1, .2, .3, .4, .5, .6, Inf), right = FALSE,
                                   labels = c("Below 0", "0 to 0.1", "0.1 to 0.2", "0.2 to 0.3", "0.3 to 0.4", "0.4 to 0.5", "0.5 to 0.6", "0.6 or more"))) %>%
  group_by(predicted_probability = band) %>%
  summarise(flights = n(), mean_predicted = mean(pred_prob), share_actually_late = mean(ArrDel15), .groups = "drop") %>%
  mutate(fewer_than_30 = flights < 30)
write_csv(calib, "output/tables/09_model2_predicted_vs_actual_bands.csv"); cat("\n"); print(calib)

# ---- Worked examples (Verify of Prompt 8.2): three rows, prediction built step by step from the estimates ----
set.seed(314)
ex <- mod %>% slice_sample(n = 3)
co <- function(e, term) { v <- e$estimate[e$term == term]; if (length(v)) v else 0 }   # reference category adds 0
worked <- pmap_dfr(list(seq_len(3), ex$prev_late15_share, as.character(ex$dep_block), as.character(ex$airline),
                        as.character(ex$month_label), as.character(ex$weekday)), function(i, p, b, a, m, w) {
  parts <- function(e) c(intercept = co(e, "(Intercept)"), prev = co(e, "prev_late15_share") * p, block = co(e, paste0("dep_block", b)),
                         airline = co(e, paste0("airline", a)), month = co(e, paste0("month_label", m)), weekday = co(e, paste0("weekday", w)))
  p1 <- parts(e1); p2 <- parts(e2)
  tibble(example = i, flight = paste0(ex$Reporting_Airline[i], " ", ex$Flight_Number_Reporting_Airline[i], " to ", ex$Dest[i], ", ", ex$flight_date[i]),
         late_share_last_month = p, time_of_day = b, airline = a, month = m, weekday = w,
         model = c("Model 1 (minutes)", "Model 2 (probability)"),
         intercept = c(p1[["intercept"]], p2[["intercept"]]), from_last_month = c(p1[["prev"]], p2[["prev"]]),
         from_time_of_day = c(p1[["block"]], p2[["block"]]), from_airline = c(p1[["airline"]], p2[["airline"]]),
         from_month = c(p1[["month"]], p2[["month"]]), from_weekday = c(p1[["weekday"]], p2[["weekday"]]),
         prediction_by_hand = c(sum(p1), sum(p2)), prediction_by_script = c(ex$pred_delay[i], ex$pred_prob[i]),
         actual = c(ex$ArrDelay[i], ex$ArrDel15[i]))
})
stopifnot(isTRUE(all.equal(worked$prediction_by_hand, worked$prediction_by_script)))
write_csv(worked, "output/tables/09_worked_examples.csv"); cat("\n== Worked examples ==\n"); print(as.data.frame(worked))

# ---- Scenario predictions (Prompt 8.4) ----
scen <- tribble(
  ~case, ~airline, ~dep_block, ~month_label, ~weekday, ~prev_late15_share,
  "A. The careful booking", "Delta", "Morning (6-9 AM)", "Feb 2026", "Tue", 0.10,
  "B. The convenient after-work flight in summer", "Southwest", "Evening (6-8 PM)", "Jul 2026", "Fri", 0.50,
  "C. An ordinary midweek trip", "United", "Afternoon (2-5 PM)", "Mar 2026", "Wed", 0.25)
scen_x <- scen %>% mutate(airline = factor(airline, levels = levels(mod$airline)), dep_block = factor(dep_block, levels = levels(mod$dep_block)),
                          month_label = factor(month_label, levels = levels(mod$month_label)), weekday = factor(weekday, levels = levels(mod$weekday)))
stopifnot(!anyNA(scen_x))
cells <- mod %>% count(airline, dep_block, month_label, weekday, name = "flights_like_this_in_the_data")
scen_out <- scen_x %>% mutate(predicted_delay_min = unname(predict(m1, scen_x)), predicted_probability_late = unname(predict(m2, scen_x)),
                              late_share_in_range = prev_late15_share >= min(mod$prev_late15_share) & prev_late15_share <= max(mod$prev_late15_share)) %>%
  left_join(cells, by = c("airline", "dep_block", "month_label", "weekday")) %>%
  mutate(flights_like_this_in_the_data = replace_na(flights_like_this_in_the_data, 0L),
         reaches_beyond_the_data = !late_share_in_range)   # every category exists in the data by construction (stopifnot above)
write_csv(scen_out, "output/tables/09_scenarios.csv"); cat("\n== Scenarios ==\n"); print(as.data.frame(scen_out))

# ---- Sensitivity checks promised in the proposal ----
p99 <- quantile(arr$ArrDelay, .99)
m1s <- lm(as.formula(paste("ArrDelay ~", rhs)), data = filter(mod, ArrDelay < p99))
m2s <- lm(as.formula(paste("arr_late30 ~", rhs)), data = mod)
sens <- tibble(model = c("Model 1 as fitted (all model rows)", paste0("Model 1 without the top 1% of delays (", p99, " min or more)"),
                         "Model 2 as fitted (15-minute cutoff)", "Model 2 with a 30-minute cutoff (arr_late30)"),
               flights = c(nobs(m1), nobs(m1s), nobs(m2), nobs(m2s)),
               r_squared = c(summary(m1)$r.squared, summary(m1s)$r.squared, summary(m2)$r.squared, summary(m2s)$r.squared),
               slope_late_share_last_month = c(coef(m1)[["prev_late15_share"]], coef(m1s)[["prev_late15_share"]],
                                               coef(m2)[["prev_late15_share"]], coef(m2s)[["prev_late15_share"]]),
               rmse = c(rmse(resid(m1)), rmse(resid(m1s)), rmse(resid(m2)), rmse(resid(m2s))))
signs_same <- mean(sign(coef(m1)[-1]) == sign(coef(m1s)[-1]))
sens_slopes <- e1 %>% filter(term != "(Intercept)") %>% select(term, group, level, slope_all_rows_min = estimate) %>%
  mutate(slope_without_top1pct_min = unname(coef(m1s)[term]), sign_changes = sign(slope_all_rows_min) != sign(slope_without_top1pct_min))
write_csv(sens_slopes, "output/tables/09_sensitivity_model1_slopes.csv")
cat("\nModel 1 slopes that change sign without the top 1%:\n"); print(as.data.frame(filter(sens_slopes, sign_changes) %>% select(-term)))
write_csv(sens, "output/tables/09_sensitivity.csv"); cat("\n== Sensitivity ==\n"); print(as.data.frame(sens))
cat("Share of Model 1 slopes with the same sign without the top 1%:", round(signs_same, 3), "\n")

# ---- Figures ----
n_txt <- src_caption(nrow(mod), "flights departing San Diego (SAN) that arrived and have a prior-month record")
ttl <- function(s) str_wrap(s, 76); sub <- function(s) str_wrap(s, 96)
f13 <- ggplot(mod, aes(pred_delay, ArrDelay)) +
  geom_point(colour = col_main, alpha = 0.10, size = 0.5, stroke = 0) +
  geom_abline(slope = 1, intercept = 0, linetype = "22", linewidth = 0.5, colour = col_ink) +
  annotate("label", x = max(mod$pred_delay), y = max(mod$pred_delay) + 55, label = "predicted = actual", hjust = 1, size = 3,
           colour = col_ink, fill = "white", linewidth = 0) +
  scale_y_continuous(labels = scales::comma) +
  labs(title = ttl(paste0("The minutes model predicts between ", round(min(mod$pred_delay)), " and ", round(max(mod$pred_delay)),
                          " minutes, while real delays reach ", num(max(mod$ArrDelay)))),
       subtitle = sub(paste0("Model 1: actual arrival delay against the delay the model predicts. R-squared ",
                             formatC(fit1$r_squared, format = "f", digits = 3), "; typical error (RMSE) ", round(fit1$rmse_min, 1), " minutes.")),
       x = "Predicted arrival delay (minutes)", y = "Actual arrival delay (minutes)", caption = str_wrap(n_txt, 118)) +
  theme_project()
save_fig(f13, "fig13_model1_predicted_vs_actual", 4.2)
f14 <- ggplot(mod, aes(pred_delay, err_delay)) +
  geom_point(colour = col_main, alpha = 0.10, size = 0.5, stroke = 0) +
  geom_hline(yintercept = 0, linetype = "22", linewidth = 0.5, colour = col_ink) +
  scale_y_continuous(labels = scales::comma) +
  labs(title = ttl("The model's errors are lopsided: it misses long delays by hundreds of minutes"),
       subtitle = sub("Model 1: prediction error (actual minus predicted) against the predicted delay. Points above the line arrived later than predicted."),
       x = "Predicted arrival delay (minutes)", y = "Prediction error (minutes)", caption = str_wrap(n_txt, 118)) +
  theme_project()
save_fig(f14, "fig14_model1_errors", 4.2)
grp_lab <- c(`0` = paste0("Actually not late (", num(sum(mod$ArrDel15 == 0)), " flights)"), `1` = paste0("Actually late (", num(sum(mod$ArrDel15 == 1)), " flights)"))
means15 <- mod %>% group_by(ArrDel15) %>% summarise(m = mean(pred_prob), .groups = "drop")
f15 <- ggplot(mod, aes(pred_prob, fill = factor(ArrDel15))) +
  geom_histogram(binwidth = 0.025, boundary = 0, colour = "white", linewidth = 0.2, show.legend = FALSE) +
  geom_vline(xintercept = 0.5, linetype = "22", linewidth = 0.45, colour = col_ink2) +
  geom_text(data = means15, aes(x = 0.98, y = Inf, label = paste0("mean predicted probability: ", formatC(m, format = "f", digits = 2))),
            inherit.aes = FALSE, hjust = 1, vjust = 1.6, size = 3, colour = col_ink) +
  facet_wrap(~ArrDel15, ncol = 1, scales = "free_y", labeller = as_labeller(grp_lab)) +
  scale_fill_manual(values = c(`0` = col_ontime, `1` = col_late)) +
  scale_x_continuous(breaks = seq(-0.2, 1, 0.1)) + scale_y_continuous(labels = scales::comma, expand = expansion(mult = c(0, 0.12))) +
  labs(title = ttl("Late flights get higher predicted probabilities, but the two groups overlap heavily"),
       subtitle = sub(paste0("Model 2: predicted probability of arriving 15+ minutes late. Dashed line: the 0.5 cutoff; only ",
                             num(fit2$predicted_late), " flights are predicted late.")),
       x = "Predicted probability of arriving 15+ minutes late", y = "Flights",
       caption = str_wrap(paste0(n_txt, " ", num(fit2$predictions_below_0), " predictions are below 0 and ", num(fit2$predictions_above_1), " are above 1."), 118)) +
  theme_project() + theme(panel.grid.major.x = element_blank())
save_fig(f15, "fig15_model2_predicted_probability", 4.6)

# ---- documentation/model_results.md: every number below is written by this script ----
f2 <- function(x, d = 2) formatC(x, format = "f", digits = d)
sgn <- function(x, d = 2) paste0(ifelse(x < 0, "- ", "+ "), f2(abs(x), d))
eq <- function(e, d) {
  g <- function(prefix) paste(map_chr(which(str_starts(e$term, prefix)), ~ paste0(sgn(e$estimate[.x], d), " [", e$level[.x], "]")), collapse = " ")
  c(paste0("    ", f2(e$estimate[1], d), " ", sgn(e$estimate[2], d), " x (same flight's late share last month)"),
    paste0("    ", g("dep_block")), paste0("    ", g("airline")), paste0("    ", g("month_label")), paste0("    ", g("weekday")))
}
slope_rows <- function(e, unit, scale = 1, d = 1) e %>% filter(term != "(Intercept)") %>%
  mutate(txt = paste0("| ", group, " | ", level, " | ", ifelse(estimate >= 0, "+", "-"), f2(abs(estimate) * scale, d), " ", unit, " | ",
                      f2(std_error * scale, d), " |")) %>% pull(txt)
scen_rows <- with(scen_out, paste0("| ", case, " | ", airline, ", ", dep_block, ", ", weekday, ", ", month_label, ", late share last month ", pct(prev_late15_share, 0),
                                   " | ", f2(predicted_delay_min, 1), " min | ", f2(predicted_probability_late, 2), " | ", flights_like_this_in_the_data, " | ",
                                   ifelse(reaches_beyond_the_data, "yes", "no"), " |"))
wk <- function(mdl, d) worked %>% filter(model == mdl) %>%
  mutate(txt = paste0("| ", flight, " (", airline, ", ", time_of_day, ", ", weekday, ", ", month, ", late share last month ", f2(late_share_last_month, 3), ") | ",
                      f2(intercept, d), " ", sgn(from_last_month, d), " ", sgn(from_time_of_day, d), " ", sgn(from_airline, d), " ", sgn(from_month, d), " ",
                      sgn(from_weekday, d), " = **", f2(prediction_by_hand, d), "** | ", f2(prediction_by_script, d), " | ", actual, " |")) %>% pull(txt)
cf <- function(a, p) conf$flights[conf$actual == a & conf$predicted == p]
writeLines(c("# Model results (Part 8)",
  "_Generated by `scripts/09_models.R`. Every number here is written by the script from the fitted models; do not edit by hand. The plan, the reasons for the predictors and the directions I expected are in `documentation/model_plan.md`. My reading of these results is in `documentation/model_interpretation.md`._", "",
  paste0("Both models are ordinary linear regressions fitted on the same ", num(nrow(mod)), " flights and judged on those same flights. Left out: ",
         num(rows_out$flights[1]), " arrived flights with no prior-month record and ", num(rows_out$flights[2]), " cancelled or diverted flights."),
  "Each categorical predictor is compared with a base category: Morning (6-9 AM), Southwest, Oct 2025, Monday.", "",
  "## Model 1. Regression problem: arrival delay in minutes (`ArrDelay`)", "",
  "**Fitted equation.** Predicted arrival delay (minutes) = the intercept, plus the slope times last month's late share, plus one number from each bracketed list (0 for the base category):", "",
  "```", eq(e1, 2), "```", "",
  paste0("**Fit.** R-squared ", f2(fit1$r_squared, 4), ". Root mean squared error ", f2(fit1$rmse_min, 1), " minutes (the standard deviation of the arrival delay on these rows is ",
         f2(fit1$sd_of_target_min, 1), " minutes; its mean is ", f2(fit1$mean_target_min, 1), "). Mean absolute error ", f2(fit1$mean_abs_error_min, 1), " minutes. ", num(fit1$flights), " flights. ",
         "Predictions run from ", f2(fit1$smallest_prediction_min, 1), " to ", f2(fit1$largest_prediction_min, 1), " minutes."), "",
  "**Slopes** (change in predicted minutes, holding the other predictors fixed):", "",
  "| Predictor | Category or unit | Slope | Std. error |", "|---|---|---|---|", slope_rows(e1, "min"), "",
  "Figures: `output/figures/fig13_model1_predicted_vs_actual.png`, `output/figures/fig14_model1_errors.png`.", "",
  "## Model 2. Classification problem: arrived 15+ minutes late, yes or no (`ArrDel15`): a linear probability model", "",
  "**Fitted equation.** Predicted probability of arriving 15+ minutes late =", "",
  "```", eq(e2, 4), "```", "",
  paste0("**Fit.** R-squared ", f2(fit2$r_squared, 4), ". ", num(fit2$flights), " flights. Share actually late ", pct(fit2$share_late_actual, 2),
         "; mean predicted probability ", pct(fit2$mean_predicted_probability, 2), " (equal, as they must be in a linear regression)."),
  paste0("Predicted probabilities run from ", f2(fit2$smallest_prediction, 3), " to ", f2(fit2$largest_prediction, 3), ". ",
         num(fit2$predictions_below_0), " are below 0 and ", num(fit2$predictions_above_1), " are above 1: ", pct(fit2$share_outside_0_1, 2), " of the flights. They are reported as they are, not trimmed."), "",
  "**Classification table** (a predicted probability of 0.5 or more counts as \"late\"):", "",
  "| | Predicted not late (under 0.5) | Predicted late (0.5 or more) |", "|---|---|---|",
  paste0("| Actually not late | ", num(cf("Actually not late", "Predicted not late (under 0.5)")), " | ", num(cf("Actually not late", "Predicted late (0.5 or more)")), " |"),
  paste0("| Actually late | ", num(cf("Actually late", "Predicted not late (under 0.5)")), " | ", num(cf("Actually late", "Predicted late (0.5 or more)")), " |"), "",
  paste0("Share classified correctly: ", pct(fit2$share_classified_correctly, 2), ". Share correct by always guessing \"not late\" (the more common category): ",
         pct(fit2$share_always_guess_not_late, 2), ". The model flags ", num(fit2$predicted_late), " flights as late and catches ", num(fit2$late_flights_caught), " of the ",
         num(fit2$late_flights), " flights that were late (", pct(fit2$late_flights_caught / fit2$late_flights, 1), "). Of the flights it flags, ",
         pct(fit2$late_flights_caught / fit2$predicted_late, 1), " were late."), "",
  "**Predicted probability against what happened, in bands:**", "",
  "| Predicted probability | Flights | Mean predicted | Share actually late |", "|---|---|---|---|",
  with(calib, paste0("| ", predicted_probability, " | ", num(flights), ifelse(fewer_than_30, " (fewer than 30)", ""), " | ", f2(mean_predicted, 3), " | ", pct(share_actually_late, 1), " |")), "",
  "**Slopes** (change in the predicted probability, in percentage points, holding the other predictors fixed):", "",
  "| Predictor | Category or unit | Slope | Std. error |", "|---|---|---|---|", slope_rows(e2, "points", 100), "",
  "Figure: `output/figures/fig15_model2_predicted_probability.png`.", "",
  "## Predictions for the three cases (both models)", "",
  "| Case | Values | Predicted arrival delay | Predicted probability of 15+ min late | Model rows with this airline, time, month and day | A predictor value outside the range in the data? |", "|---|---|---|---|---|---|", scen_rows, "",
  "A predicted probability below 0 is possible in a linear probability model and is reported as it is.", "",
  "## Check: three flights worked out by hand from the equations", "",
  "Intercept + last month's share x slope + time of day + airline + month + day of week. The rows were drawn at random (seed 314).", "",
  "**Model 1 (minutes)**", "", "| Flight | Arithmetic | Script's prediction | Actual delay (min) |", "|---|---|---|---|", wk("Model 1 (minutes)", 2), "",
  "**Model 2 (probability)**", "", "| Flight | Arithmetic | Script's prediction | Actually late (1 = yes) |", "|---|---|---|---|", wk("Model 2 (probability)", 4), "",
  "## Sensitivity checks", "",
  "| Model | Flights | R-squared | Slope on last month's late share | RMSE |", "|---|---|---|---|---|",
  with(sens, paste0("| ", model, " | ", num(flights), " | ", f2(r_squared, 4), " | ", f2(slope_late_share_last_month, 3), " | ", f2(rmse, 3), " |")), "",
  paste0("Without the top 1% of delays, ", pct(signs_same, 0), " of Model 1's 30 slopes keep the same sign. The ones that change sign:"), "",
  "| Predictor | Category | Slope, all rows | Slope without the top 1% |", "|---|---|---|---|",
  with(filter(sens_slopes, sign_changes), paste0("| ", group, " | ", level, " | ", sgn(slope_all_rows_min, 1), " min | ", sgn(slope_without_top1pct_min, 1), " min |")), "",
  "All 30 slopes side by side: `output/tables/09_sensitivity_model1_slopes.csv`.", "",
  "Tables: `output/tables/09_*.csv`."),
  "documentation/model_results.md")
cat("\nWrote documentation/model_results.md\n")
