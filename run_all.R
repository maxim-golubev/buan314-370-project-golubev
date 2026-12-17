# run_all.R  (Prompt 9.1: the master script)
# Runs every numbered script in order, each in a fresh R session, and reports each step as it finishes.
# Run it from the project folder:   Rscript run_all.R
# The first step downloads the 13 BTS files (about 390 MB in all) if they are not there yet and checks
# every checksum; the later steps rebuild every table, figure and generated document from those files,
# the tables and numbers of the LaTeX report, and the data inside the interactive report (docs/index.html).
# Packages needed by the scripts: tidyverse, digest, jsonlite.
steps <- c("scripts/01_download.R", "scripts/02_extract_san.R", "scripts/03_audit.R", "scripts/04_clean.R",
           "scripts/05_codebook.R", "scripts/06_validate.R", "scripts/07_explore.R", "scripts/08_figures.R",
           "scripts/09_models.R", "scripts/10_report_inputs.R", "scripts/11_page_data.R",
           "scripts/12_versions.R", "scripts/13_slides.R")
stopifnot(file.exists("run_all.R"), all(file.exists(steps)))   # must be run from the project folder
dir.create("scratch", showWarnings = FALSE)
t0 <- Sys.time()
for (s in steps) {
  t1 <- Sys.time()
  log <- file.path("scratch", paste0("run_", sub("\\.R$", "", basename(s)), ".log"))
  status <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(s)), stdout = log, stderr = log)
  secs <- round(as.numeric(difftime(Sys.time(), t1, units = "secs")))
  if (status != 0) {
    cat(readLines(log), sep = "\n")
    stop("Step failed: ", s, " (full output in ", log, ")")
  }
  cat(sprintf("done  %-26s %4d s   (output: %s)\n", s, secs, log))
}
cat(sprintf("\nAll %d steps finished in %.1f minutes.\n", length(steps), as.numeric(difftime(Sys.time(), t0, units = "mins"))))
