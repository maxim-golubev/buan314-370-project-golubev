# 12_versions.R  (Prompt 9.2: record the software versions)
# Writes the version of R and of every package the scripts load, as plain text and as a table that
# install_packages.R can read to reinstall the same versions.
# Reads:  the scripts themselves (to find which packages they load)
# Writes: documentation/software_versions.txt, documentation/software_versions.csv
# Packages: none beyond base R (it reads the versions of the packages the other scripts use)
files <- c(list.files("scripts", pattern = "\\.R$", full.names = TRUE), "run_all.R")
code <- unlist(lapply(files, function(f) sub("#.*$", "", readLines(f, warn = FALSE))))
loaded <- unique(c(regmatches(code, regexpr("(?<=library\\()[A-Za-z0-9.]+", code, perl = TRUE)),
                   unlist(regmatches(code, gregexpr("[A-Za-z][A-Za-z0-9.]*(?=::)", code, perl = TRUE)))))
loaded <- setdiff(loaded, c("utils", "stats", "base", "graphics", "grDevices", "methods", "tools"))   # these come with R itself
core <- c("ggplot2", "dplyr", "tidyr", "readr", "purrr", "tibble", "stringr", "forcats", "lubridate")   # attached by library(tidyverse)
pk <- sort(unique(c(loaded, if ("tidyverse" %in% loaded) core)))
missing <- pk[!vapply(pk, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Packages the scripts load but that are not installed: ", paste(missing, collapse = ", "))
ver <- data.frame(package = pk, version = vapply(pk, function(p) as.character(packageVersion(p)), character(1)),
                  loaded_by = ifelse(pk %in% loaded, "a script", "library(tidyverse)"), row.names = NULL)
write.csv(ver, "documentation/software_versions.csv", row.names = FALSE)
writeLines(c("Software versions used for this project",
             "Written by scripts/12_versions.R. To reinstall these versions: Rscript install_packages.R",
             "", paste("R version:", paste(R.version$major, R.version$minor, sep = ".")), paste("Platform: ", R.version$platform), "",
             sprintf("%-12s %-10s %s", "package", "version", "loaded by"), sprintf("%-12s %-10s %s", ver$package, ver$version, ver$loaded_by)),
           "documentation/software_versions.txt")
cat("R ", paste(R.version$major, R.version$minor, sep = "."), "; ", nrow(ver), " packages recorded in documentation/software_versions.txt\n", sep = "")
cat("Packages the scripts load:", paste(sort(loaded), collapse = ", "), "\n")
cat("Loaded by a script but missing from the record:", if (length(setdiff(loaded, ver$package))) paste(setdiff(loaded, ver$package), collapse = ", ") else "none", "\n")
