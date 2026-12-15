# 00_style.R  (Prompt 7.1: one style and one palette)
# Labels, colors and the figure style shared by scripts 07 onward. It is loaded by those scripts
# with source("scripts/00_style.R"); it reads no data and changes no data.
# Writes: output/tables/00_palette.json (the same colors, for the HTML report)
# Packages: tidyverse (ggplot2), jsonlite
suppressPackageStartupMessages(library(tidyverse))
if (!interactive()) pdf(NULL)   # text measuring must not leave a stray Rplots.pdf in the project folder

# ---- Plain-English labels (display only; the codebook holds the definitions) ----
airline_labels <- c(WN = "Southwest", OO = "SkyWest", AS = "Alaska", UA = "United", DL = "Delta",
                    AA = "American", F9 = "Frontier", B6 = "JetBlue", Other = "Other (Hawaiian, Spirit)")
var_labels <- c(
  ArrDelay = "Arrival delay (min)", ArrDel15 = "Arrived 15+ min late (1 = yes)",
  arr_late30 = "Arrived 30+ min late (1 = yes)", prev_late15_share = "Same flight's late share last month",
  prev_mean_delay = "Same flight's mean delay last month (min)", prev_trips = "Same flight's trips last month",
  dep_hour = "Scheduled departure hour", Distance = "Distance (miles)",
  CRSElapsedTime = "Scheduled flight time (min)", weekend = "Weekend flight (1 = yes)",
  DepDelay = "Departure delay (min), known only after departure")
cause_labels <- c(LateAircraftDelay = "Late-arriving aircraft", CarrierDelay = "Airline (carrier)",
                  NASDelay = "Air traffic system (NAS)", WeatherDelay = "Weather", SecurityDelay = "Security")
hour_label <- function(h) paste0(ifelse(h %% 12 == 0, 12, h %% 12), ifelse(h < 12, " AM", " PM"))
pct <- function(x, digits = 1) paste0(formatC(100 * x, format = "f", digits = digits), "%")
num <- function(x) formatC(x, big.mark = ",", format = "d")

# ---- Colors: one meaning each, the same in every figure and in the HTML report ----
# Categorical hues in a fixed order. Checked for red-green color-vision deficiency (protanopia and
# deuteranopia simulation, neighbouring colors at least 11.8 apart in OKLab x100) with a palette validator.
col_main    <- "#257de0"   # the one series when a chart has only one (blue)
col_late    <- "#f47230"   # late flights (orange)
col_ontime  <- "#9c9c9c"   # on-time flights / context (gray)
col_ink     <- "#191919"; col_ink2 <- "#666666"; col_grid <- "#e7e7e7"; col_axis <- "#c2c2c2"
cause_colors <- c("Late-arriving aircraft" = "#257de0", "Airline (carrier)" = "#f47230",
                  "Air traffic system (NAS)" = "#00b894", "Weather" = "#f2a600", "Security" = "#ee7fac")
airline_colors <- c(Southwest = "#257de0", SkyWest = "#f47230", Alaska = "#00b894", United = "#f2a600",
                    Delta = "#ee7fac", American = "#008a17", Frontier = "#6a4ce2", JetBlue = "#ec4647",
                    "Other (Hawaiian, Spirit)" = "#9c9c9c")
seq_blue <- c("#eef5fe", "#cce3fd", "#9dc8f7", "#6aabf1", "#338ced", "#2370cd", "#1757ac", "#0e3d7e")  # light = low
div_low <- "#257de0"; div_mid <- "#efefef"; div_high <- "#dc3c3d"                                  # negative / zero / positive

# ---- Figure style ----
theme_project <- function(base_size = 10) {
  theme_minimal(base_size = base_size) +
    theme(text = element_text(colour = col_ink),
          plot.title = element_text(face = "bold", size = rel(1.15), margin = margin(b = 4)),
          plot.title.position = "plot",
          plot.subtitle = element_text(colour = col_ink2, size = rel(0.95), margin = margin(b = 8)),
          plot.caption = element_text(colour = col_ink2, size = rel(0.8), hjust = 0, margin = margin(t = 8)),
          plot.caption.position = "plot",
          axis.title = element_text(colour = col_ink2, size = rel(0.95)),
          axis.text = element_text(colour = col_ink2),
          panel.grid.major = element_line(colour = col_grid, linewidth = 0.3),
          panel.grid.minor = element_blank(),
          axis.line.x = element_line(colour = col_axis, linewidth = 0.4),
          legend.position = "top", legend.justification = "left", legend.title = element_text(colour = col_ink2),
          legend.key.size = unit(10, "pt"), legend.margin = margin(0, 0, 0, 0),
          strip.text = element_text(face = "bold", hjust = 0, colour = col_ink),
          plot.background = element_rect(fill = "white", colour = NA),
          plot.margin = margin(10, 12, 8, 10))
}
src_caption <- function(n, what = "flights departing San Diego (SAN)", extra = NULL) {
  paste0("Source: U.S. Bureau of Transportation Statistics, Reporting Carrier On-Time Performance. ",
         num(n), " ", what, ", Oct 2025 - Sep 2026.", if (!is.null(extra)) paste0(" ", extra) else "")
}
# Saves a figure as PNG and PDF, 6.5 inches wide (the text width of the report)
save_fig <- function(plot, name, height = 4) {
  dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)
  ggsave(file.path("output/figures", paste0(name, ".png")), plot, width = 6.5, height = height, dpi = 300, bg = "white")
  ggsave(file.path("output/figures", paste0(name, ".pdf")), plot, width = 6.5, height = height)
  cat("Saved output/figures/", name, ".png and .pdf\n", sep = "")
}

# ---- The same colors for the HTML report ----
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
jsonlite::write_json(list(main = col_main, late = col_late, ontime = col_ontime, ink = col_ink, ink2 = col_ink2,
                          grid = col_grid, axis = col_axis, causes = as.list(cause_colors),
                          airlines = as.list(airline_colors), sequential = seq_blue,
                          diverging = list(low = div_low, mid = div_mid, high = div_high)),
                     "output/tables/00_palette.json", pretty = TRUE, auto_unbox = TRUE)
