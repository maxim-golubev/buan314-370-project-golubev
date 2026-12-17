# 13_slides.R  (Part 12: slides)
# Fills in every number on the slides from the register of report numbers, so that the slides, the static
# report and the interactive report quote the same values.
# Reads:  presentation/slides_source.html, output/tables/10_report_numbers.csv
# Writes: presentation/slides.html   (open it in a browser and print to PDF to make presentation/slides.pdf)
# Packages: none beyond base R
src <- paste(readLines("presentation/slides_source.html", warn = FALSE, encoding = "UTF-8"), collapse = "\n")
num <- read.csv("output/tables/10_report_numbers.csv", stringsAsFactors = FALSE, colClasses = "character")
keys <- unique(regmatches(src, gregexpr("(?<=\\{\\{)[A-Za-z0-9.]+(?=\\}\\})", src, perl = TRUE))[[1]])
unknown <- setdiff(keys, num$key)
if (length(unknown)) stop("The slides use number keys that are not in the register: ", paste(unknown, collapse = ", "))
for (k in keys) src <- gsub(paste0("{{", k, "}}"), sub("^-", "\u2212", num$value[num$key == k]), src, fixed = TRUE)
src <- sub("<!-- Source of the slides.*?-->", "<!-- Written by scripts/13_slides.R from slides_source.html. Do not edit by hand. -->", src)
con <- file("presentation/slides.html", open = "wb"); writeLines(enc2utf8(src), con, useBytes = TRUE); close(con)
figs <- unique(regmatches(src, gregexpr("(?<=src=\"\\.\\./)[^\"]+", src, perl = TRUE))[[1]])
stopifnot(all(file.exists(figs)))
cat("Slides: ", lengths(gregexpr("<section class=\"slide", src)), " slides, ", length(keys), " numbers filled in from the register, ", length(figs), " figure files from output/figures\n", sep = "")
