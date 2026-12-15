# 08_figures.R  (Prompt 7.2: the prototyped figures for the report and the slides)
# Draws every exploration figure from the summary tables written by 07_explore.R (and, for the
# histogram, from the processed data). Each figure is numbered after its sub-question in
# documentation/eda_plan.md and saved as PNG and PDF, 6.5 inches wide, in the project style.
# Reads:  data/processed/san_flights_clean.rds, output/tables/07_*.csv
# Writes: output/figures/fig01 ... fig12 (.png and .pdf)
# Packages: tidyverse
suppressPackageStartupMessages(library(tidyverse))
source("scripts/00_style.R")
tbl <- function(f) read_csv(file.path("output/tables", f), show_col_types = FALSE)

arr <- readRDS("data/processed/san_flights_clean.rds") %>% filter(status == "Arrived")
n_arr <- nrow(arr); overall <- mean(arr$ArrDel15)
pct_axis <- function(...) scale_y_continuous(labels = function(x) paste0(round(100 * x), "%"), expand = expansion(mult = c(0, 0.08)), ...)
ref_line <- function(horizontal = TRUE) {
  if (horizontal) geom_hline(yintercept = overall, linetype = "22", linewidth = 0.45, colour = col_ink2)
  else geom_vline(xintercept = overall, linetype = "22", linewidth = 0.45, colour = col_ink2)
}
overall_txt <- paste0("Dashed line: all flights, ", pct(overall), ".")
ttl <- function(s) str_wrap(s, 76)                     # titles and subtitles never run off the 6.5-inch page
sub <- function(s) str_wrap(s, 96)
value_label <- function(...) geom_label(..., fill = "white", colour = col_ink, linewidth = 0, label.padding = unit(1.2, "pt"), size = 3.1)

# ---- Figure 1 (Q1): distribution of the arrival delay. Histogram; x = delay, fill = late or not ----
lo <- -60; hi <- 180
shown <- arr %>% filter(ArrDelay >= lo, ArrDelay < hi)
q1 <- tbl("07_q01_delay_summary.csv")
f1 <- ggplot(shown, aes(ArrDelay, fill = ArrDelay >= 15)) +
  geom_histogram(binwidth = 5, boundary = 0, closed = "left", colour = "white", linewidth = 0.2) +
  geom_vline(xintercept = 15, linetype = "22", linewidth = 0.45, colour = col_ink2) +
  annotate("text", x = 19, y = Inf, vjust = 1.4, hjust = 0, size = 3, colour = col_ink2,
           label = "15 minutes: from here a flight counts as late") +
  scale_fill_manual(values = c(`FALSE` = col_ontime, `TRUE` = col_late),
                    labels = c(paste0("Early or under 15 min late (", pct(1 - q1$late_share), ")"),
                               paste0("15+ min late (", pct(q1$late_share), ")")), name = NULL) +
  scale_x_continuous(breaks = seq(-60, 180, 30)) +
  scale_y_continuous(labels = scales::comma, expand = expansion(mult = c(0, 0.05))) +
  labs(title = ttl("Most flights arrived early; one in four arrived 15 or more minutes late"),
       subtitle = paste0("Arrival delay in 5-minute bins. Median ", q1$median_min, " min, mean ", round(q1$mean_min, 1), " min."),
       x = "Arrival delay (minutes; negative = early)", y = "Flights",
       caption = str_wrap(src_caption(n_arr, extra = paste0("Shown: the ", num(nrow(shown)), " flights between ", lo, " and ", hi,
         " minutes; ", num(sum(arr$ArrDelay < lo)), " earlier and ", num(sum(arr$ArrDelay >= hi)), " later flights (up to ",
         num(max(arr$ArrDelay)), " min) are off the scale.")), 118)) +
  theme_project() + theme(panel.grid.major.x = element_blank())
save_fig(f1, "fig01_delay_distribution", 3.9)

# ---- Figure 2 (Q2): reported cause of delay by time of day. Stacked bar; y = time block, fill = cause ----
q2 <- tbl("07_q02_causes_by_block.csv") %>%
  mutate(dep_block = factor(dep_block, levels = rev(unique(dep_block))), cause = factor(cause, levels = names(cause_colors)))
q2n <- q2 %>% distinct(dep_block, late_flights)
f2 <- ggplot(q2, aes(share_of_minutes, dep_block, fill = cause)) +
  geom_col(position = position_stack(reverse = TRUE), width = 0.62, colour = "white", linewidth = 0.7) +
  geom_text(aes(label = if_else(share_of_minutes >= 0.07, paste0(round(100 * share_of_minutes), "%"), ""),
                colour = cause == "Weather"), position = position_stack(vjust = 0.5, reverse = TRUE), size = 3, show.legend = FALSE) +
  scale_colour_manual(values = c(`TRUE` = "#0b0b0b", `FALSE` = "white")) +
  scale_fill_manual(values = cause_colors, name = NULL) +
  scale_x_continuous(labels = function(x) paste0(round(100 * x), "%"), expand = expansion(mult = c(0, 0.02))) +
  scale_y_discrete(labels = function(b) paste0(b, "\n", num(q2n$late_flights[match(b, q2n$dep_block)]), " late flights")) +
  labs(title = ttl("In the afternoon and evening, most late minutes come from an aircraft that arrived late"),
       subtitle = sub("Share of the delay minutes of late flights, by scheduled departure time and the cause the airline reported"),
       x = "Share of delay minutes", y = NULL,
       caption = str_wrap(src_caption(sum(q2n$late_flights), "flights that arrived 15+ minutes late"), 118)) +
  theme_project() + theme(panel.grid.major.y = element_blank(), legend.text = element_text(size = 8.5), legend.location = "plot") +
  guides(fill = guide_legend(nrow = 1))
save_fig(f2, "fig02_causes_by_time_of_day", 3.9)

# ---- Figure 3 (Q3): late share by scheduled departure hour. Line; x = hour, y = late share ----
q3 <- tbl("07_q03_by_hour.csv")
lab3 <- q3 %>% filter(dep_hour %in% c(6, 13, 19, 22)) %>% mutate(v = c(1.9, -1.1, -1.1, 1.9))
f3 <- ggplot(q3, aes(dep_hour, late_share)) +
  ref_line() + annotate("text", x = 6, y = overall, label = paste0("All flights: ", pct(overall)), vjust = -0.6, hjust = 0, size = 3, colour = col_ink2) +
  geom_line(colour = col_main, linewidth = 0.9) + geom_point(colour = col_main, size = 2.2) +
  geom_text(data = lab3, aes(label = pct(late_share), vjust = v), size = 3.1, colour = col_ink) +
  scale_x_continuous(breaks = seq(6, 22, 2), labels = hour_label) + pct_axis(limits = c(0, 0.42)) +
  labs(title = ttl("Late 9% of the time at 6 AM, about a third of the time from 1 PM to 8 PM"),
       subtitle = sub("Share of flights arriving 15+ minutes late, by scheduled departure hour. The last flights of the night (10 PM) were late about as rarely as the first."),
       x = "Scheduled departure hour (local time)", y = "Share arriving 15+ min late",
       caption = str_wrap(src_caption(n_arr, extra = paste0("Each hour has between ", num(min(q3$flights)), " and ", num(max(q3$flights)), " flights.")), 118)) +
  theme_project() + theme(panel.grid.major.x = element_blank())
save_fig(f3, "fig03_late_share_by_hour", 3.8)

# ---- Figure 4 (Q4): late share by airline. Bar; y = airline (ordered), x = late share ----
q4 <- tbl("07_q04_by_airline.csv") %>%
  mutate(lab = paste0(airline, "  (", num(flights), ")"), lab = fct_reorder(lab, late_share),
         lab = fct_relevel(lab, as.character(lab[airline_group == "Other"])))   # the small "Other" group goes last, whatever its value
f4 <- ggplot(q4, aes(late_share, lab)) +
  geom_col(fill = col_main, width = 0.6) + ref_line(FALSE) +
  value_label(aes(label = pct(late_share)), hjust = -0.12) +
  scale_x_continuous(labels = function(x) paste0(round(100 * x), "%"), limits = c(0, 0.36), expand = expansion(mult = c(0, 0))) +
  labs(title = ttl("Southwest and Frontier flights were late twice as often as Delta flights"),
       subtitle = sub(paste("Share of flights arriving 15+ minutes late, by operating airline (number of flights).", overall_txt)),
       x = "Share arriving 15+ min late", y = NULL, caption = str_wrap(src_caption(n_arr), 118)) +
  theme_project() + theme(panel.grid.major.y = element_blank(), axis.text.y = element_text(colour = col_ink))
save_fig(f4, "fig04_late_share_by_airline", 3.7)

# ---- Figure 5 (Q5): daily late share within each month. Box plot; x = month, y = one value per day ----
daily <- tbl("07_q05_daily.csv") %>% mutate(month_label = factor(month_label, levels = unique(month_label)))
q5b <- tbl("07_q05_daily_by_month.csv")
f5 <- ggplot(daily, aes(month_label, late_share)) +
  geom_hline(yintercept = 0.40, linetype = "22", linewidth = 0.45, colour = col_ink2) +
  annotate("text", x = 0.5, y = 0.40, label = "40% of the day's flights late", vjust = -0.6, hjust = 0, size = 3, colour = col_ink2) +
  geom_point(position = position_jitter(width = 0.16, height = 0, seed = 314), size = 0.9, alpha = 0.45, colour = col_ontime) +   # seeded: same picture every run
  geom_boxplot(outlier.shape = NA, fill = NA, colour = col_main, width = 0.55, linewidth = 0.5) +
  scale_x_discrete(labels = function(m) str_replace(m, " ", "\n")) + pct_axis(limits = c(0, 0.72)) +
  labs(title = paste0("Summer was worst: in August, ", q5b$days_over_40pct[q5b$month_label == "Aug 2026"],
                      " of 31 days had over 40% of flights late"),
       subtitle = sub("Each dot is one day: the share of that day's flights that arrived 15+ minutes late. Boxes show the middle half of days."),
       x = NULL, y = "Share of the day's flights\narriving 15+ min late",
       caption = str_wrap(src_caption(n_arr, extra = paste0(nrow(daily), " days.")), 118)) +
  theme_project() + theme(panel.grid.major.x = element_blank())
save_fig(f5, "fig05_daily_late_share_by_month", 4.0)

# ---- Figure 6 (Q6): late share by day of the week. Bar; x = weekday (calendar order), y = late share ----
q6 <- tbl("07_q06_by_weekday.csv") %>% mutate(weekday = factor(weekday, levels = weekday))
f6 <- ggplot(q6, aes(weekday, late_share)) +
  geom_col(fill = col_main, width = 0.5) + ref_line() +
  value_label(aes(label = pct(late_share)), vjust = -0.35) + pct_axis(limits = c(0, 0.36)) +
  labs(title = ttl("Tuesday, Wednesday and Saturday flights were late far less often"),
       subtitle = sub(paste("Share of flights arriving 15+ minutes late, by day of the week.", overall_txt)),
       x = NULL, y = "Share arriving 15+ min late",
       caption = str_wrap(src_caption(n_arr, extra = paste0("Each day has between ", num(min(q6$flights)), " and ", num(max(q6$flights)), " flights.")), 118)) +
  theme_project() + theme(panel.grid.major.x = element_blank(), axis.text.x = element_text(colour = col_ink))
save_fig(f6, "fig06_late_share_by_weekday", 3.5)

# ---- Figure 7 (Q7): the 15 busiest destinations. Bar; y = destination (ordered), x = late share ----
q7 <- tbl("07_q07_top15_destinations.csv") %>% mutate(lab = paste0(Dest, ", ", DestState, "  (", num(flights), ")"), lab = fct_reorder(lab, late_share))
f7 <- ggplot(q7, aes(late_share, lab)) +
  geom_col(fill = col_main, width = 0.6) + ref_line(FALSE) +
  value_label(aes(label = pct(late_share)), hjust = -0.12) +
  scale_x_continuous(labels = function(x) paste0(round(100 * x), "%"), limits = c(0, 0.47), expand = expansion(mult = c(0, 0))) +
  labs(title = ttl("Flights to San Francisco were late 42% of the time, far more than to any other busy destination"),
       subtitle = sub(paste("Share of flights arriving 15+ minutes late, the 15 destinations with the most flights (number of flights).", overall_txt)),
       x = "Share arriving 15+ min late", y = "Destination airport",
       caption = str_wrap(src_caption(sum(q7$flights), extra = paste0("These 15 destinations take ", pct(sum(q7$flights) / n_arr), " of all flights.")), 118)) +
  theme_project() + theme(panel.grid.major.y = element_blank(), axis.text.y = element_text(colour = col_ink))
save_fig(f7, "fig07_late_share_by_destination", 4.6)

# ---- Figure 9 (Q9): last month's record against this month's. Scatter; x, y = late shares, size = trips ----
fm <- tbl("07_q09_flight_months.csv") %>% filter(trips_this_month >= 5)
key <- tbl("07_key_numbers.csv"); k <- function(nm) key$value[key$name == nm]
stopifnot(nrow(fm) == k("flight_months_5plus"))
f9 <- ggplot(fm, aes(late_share_last_month, late_share_this_month)) +
  geom_abline(slope = 1, intercept = 0, linetype = "22", linewidth = 0.45, colour = col_ink2) +
  annotate("text", x = 0.93, y = 0.97, label = "same as last month", angle = 33, size = 2.9, colour = col_ink2, vjust = -0.3, hjust = 1) +
  geom_point(aes(size = trips_this_month), colour = col_main, alpha = 0.22, stroke = 0) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = col_ink, linewidth = 0.9) +
  annotate("label", x = 0.99, y = k("flight_months_intercept") + k("flight_months_slope") * 0.99 - 0.07, hjust = 1, size = 3, colour = col_ink,
           fill = "white", linewidth = 0, label = paste0("fitted line: slope ", formatC(k("flight_months_slope"), format = "f", digits = 2))) +
  scale_size_area(max_size = 3.2, breaks = c(5, 15, 30), name = "Trips this month") +
  scale_x_continuous(labels = function(x) paste0(round(100 * x), "%"), breaks = seq(0, 1, 0.2)) +
  scale_y_continuous(labels = function(x) paste0(round(100 * x), "%"), breaks = seq(0, 1, 0.2)) +
  coord_cartesian(xlim = c(0, 1), ylim = c(0, 1)) +
  labs(title = ttl("Flights that were often late last month were often late again this month"),
       subtitle = paste0("Each dot is one flight (airline + flight number + destination) in one month. Correlation ",
                         formatC(k("flight_months_correlation"), format = "f", digits = 2), "."),
       x = "Share of the flight's trips that arrived 15+ min late last month", y = "Share late this month",
       caption = str_wrap(paste0("Source: U.S. Bureau of Transportation Statistics, Reporting Carrier On-Time Performance. ", num(nrow(fm)),
         " flight-months with 5 or more trips in both months (", num(sum(fm$trips_this_month)), " flights departing San Diego), Oct 2025 - Sep 2026."), 118)) +
  theme_project()
save_fig(f9, "fig09_last_month_vs_this_month", 4.6)

# ---- Figure 10 (Q10): hour within each airline. Small multiples; x = hour, y = late share, panel = airline ----
q10 <- tbl("07_q10_hour_by_airline.csv") %>% filter(airline != "Other (Hawaiian, Spirit)", !fewer_than_30)
q10n <- q10 %>% group_by(airline) %>% summarise(flights = sum(flights)) %>% arrange(desc(flights))
q10 <- q10 %>% mutate(panel = factor(airline, levels = q10n$airline, labels = paste0(q10n$airline, " (", num(q10n$flights), ")"))) %>%
  complete(panel, dep_hour = 6:22)          # hours that are not drawn become gaps in the line, not bridges
all_hours <- tbl("07_q03_by_hour.csv") %>% select(dep_hour, late_share)
f10 <- ggplot(q10, aes(dep_hour, late_share)) +
  geom_line(data = all_hours, aes(colour = "All airlines"), linewidth = 0.7) +
  geom_line(aes(colour = "This airline"), linewidth = 0.9, na.rm = TRUE) + geom_point(aes(colour = "This airline"), size = 1, na.rm = TRUE) +
  facet_wrap(~panel, ncol = 4) +
  scale_colour_manual(values = c("This airline" = col_main, "All airlines" = col_axis), breaks = c("This airline", "All airlines"), name = NULL) +
  scale_x_continuous(breaks = c(6, 12, 18), labels = c("6 AM", "12 PM", "6 PM")) + pct_axis(limits = c(0, 0.68)) +
  labs(title = ttl("From 1 PM to 8 PM over 40% of Southwest flights were late; Delta never passed 21% at any hour"),
       subtitle = sub("Share of flights arriving 15+ minutes late, by scheduled departure hour, within each airline (number of flights)"),
       x = "Scheduled departure hour", y = "Share arriving 15+ min late",
       caption = str_wrap(src_caption(sum(q10$flights, na.rm = TRUE), extra = "Hours with fewer than 30 flights for an airline are not drawn; Hawaiian and Spirit (240 flights) are left out."), 118)) +
  theme_project(9) + theme(panel.grid.major.x = element_blank(), panel.spacing = unit(10, "pt"))
save_fig(f10, "fig10_hour_within_airline", 4.6)

# ---- Figure 11 (Q11): hour within each month. Heat map; x = hour, y = month, fill = late share ----
q11 <- tbl("07_q11_hour_by_month.csv") %>% mutate(month_label = factor(month_label, levels = rev(unique(month_label))))
stopifnot(!any(q11$fewer_than_30))
f11 <- ggplot(q11, aes(dep_hour, month_label, fill = late_share)) +
  geom_tile(colour = "white", linewidth = 0.8) +
  scale_fill_gradientn(colours = seq_blue, limits = c(0, NA), labels = function(x) paste0(round(100 * x), "%"), name = "Share arriving\n15+ min late") +
  scale_x_continuous(breaks = seq(6, 22, 2), labels = hour_label, expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
  labs(title = ttl("Mornings stayed reliable all year; summer afternoons and evenings did not"),
       subtitle = sub("Share of flights arriving 15+ minutes late, by month and scheduled departure hour"),
       x = "Scheduled departure hour (local time)", y = NULL,
       caption = str_wrap(src_caption(n_arr, extra = paste0("Each cell has at least ", num(min(q11$flights)), " flights.")), 118)) +
  theme_project() + theme(panel.grid = element_blank(), axis.line.x = element_blank(), legend.position = "right",
                          legend.justification = "center", legend.key.height = unit(26, "pt"), legend.key.width = unit(9, "pt"),
                          axis.text.y = element_text(colour = col_ink))
save_fig(f11, "fig11_late_share_month_by_hour", 4.1)

# ---- Figure 12 (Prompt 6.4): correlation matrix. Heat map; fill = correlation, centered on zero ----
cm <- tbl("07_correlation_matrix.csv")
short <- c(ArrDelay = "Arrival delay (min)", ArrDel15 = "Late 15+ min (1 = yes)", arr_late30 = "Late 30+ min (1 = yes)",
           prev_late15_share = "Late share last month", prev_mean_delay = "Mean delay last month", prev_trips = "Trips last month",
           dep_hour = "Departure hour", Distance = "Distance (miles)", CRSElapsedTime = "Flight time (min)",
           weekend = "Weekend (1 = yes)", DepDelay = "Departure delay*")
cml <- cm %>% select(-label) %>% pivot_longer(-variable, names_to = "var2", values_to = "r") %>%
  mutate(v1 = factor(short[variable], levels = rev(short)), v2 = factor(short[var2], levels = short))
f12 <- ggplot(cml, aes(v2, v1, fill = r)) +
  geom_tile(colour = "white", linewidth = 0.8) +
  geom_text(aes(label = formatC(r, format = "f", digits = 2), colour = abs(r) > 0.55), size = 2.5, show.legend = FALSE) +
  scale_colour_manual(values = c(`TRUE` = "white", `FALSE` = col_ink)) +
  scale_fill_gradient2(low = div_low, mid = div_mid, high = div_high, midpoint = 0, limits = c(-1, 1), name = "Correlation") +
  scale_x_discrete(position = "top", expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
  labs(title = ttl("Nothing known at booking is strongly related to lateness; last month's record comes closest"),
       subtitle = sub("Correlation between each pair of numeric and yes/no variables"),
       x = NULL, y = NULL,
       caption = str_wrap(paste0("Source: U.S. Bureau of Transportation Statistics, Reporting Carrier On-Time Performance. ", num(65812),
         " flights departing San Diego that arrived and have a prior-month record, Oct 2025 - Sep 2026. ",
         "*Departure delay is known only after the flight leaves, so it cannot be used to predict at booking."), 118)) +
  theme_project(9) + theme(panel.grid = element_blank(), axis.line.x = element_blank(),
                           axis.text.x.top = element_text(angle = 35, hjust = 0, vjust = 0, colour = col_ink), axis.text.y = element_text(colour = col_ink),
                           legend.position = "right", legend.justification = "center", legend.key.height = unit(26, "pt"),
                           legend.key.width = unit(9, "pt"), plot.margin = margin(10, 26, 8, 10))
save_fig(f12, "fig12_correlation_heatmap", 5.4)
