# Data-free syntax check. Requires R, but does not source / execute analysis files.
root <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
files <- c("00_check_environment.R", "00_check_repository_safety.R",
           "00_run_all.R", "00_validate_results.R",
           "01_data_preparation.R", "02_statistical_analyses.R",
           "03_tables_and_figures.R",
           "tools/generate_software_citations.R", "tools/compare_previous_outputs.R")
missing <- files[!file.exists(file.path(root, files))]
if (length(missing)) stop("Missing required R files: ", paste(missing, collapse = ", "))
for (file in files) {
  parse(file = file.path(root, file), keep.source = TRUE)
  message("PARSE PASS: ", file)
}
message("SYNTAX CHECK PASSED (does not execute analyses or prove computational correctness).")
