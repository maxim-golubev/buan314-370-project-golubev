# install_packages.R  (Prompt 9.2: restore the package versions used for this project)
# Run once from the project folder, before run_all.R:   Rscript install_packages.R
# It installs, from CRAN, the exact version of every package listed in documentation/software_versions.csv
# that is not already installed in that version. It needs an internet connection.
options(repos = c(CRAN = "https://cloud.r-project.org"))
want <- read.csv("documentation/software_versions.csv", stringsAsFactors = FALSE)
have <- function(p) if (requireNamespace(p, quietly = TRUE)) as.character(packageVersion(p)) else NA_character_
todo <- want[is.na(vapply(want$package, have, character(1))) | vapply(want$package, have, character(1)) != want$version, ]
if (!nrow(todo)) { cat("All", nrow(want), "packages are already installed in the recorded versions.\n"); quit(save = "no") }
cat("To install:", paste0(todo$package, " ", todo$version, collapse = ", "), "\n")
if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
for (i in seq_len(nrow(todo))) remotes::install_version(todo$package[i], version = todo$version[i], upgrade = "never")
