# Preflight only: source("00_check_environment.R") before a full run.
# Use a clean RStudio session; setwd() to this folder before sourcing.
project_dir <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
required_script_files <- c("01_data_preparation.R", "02_statistical_analyses.R", "03_tables_and_figures.R")
if (!all(file.exists(file.path(project_dir, required_script_files)))) {
  stop("Not in the correct code folder. Set the working directory to the folder containing 00_run_all.R.")
}
analysis_root <- file.path(project_dir, "output")
output_tables_dir <- file.path(analysis_root, "Tables")
output_figures_dir <- file.path(analysis_root, "Figures")
release_tag <- Sys.getenv("HURT_RELEASE_TAG", unset = "githubsafe_20261210_v05")
if (!grepl("^[A-Za-z0-9_-]+$", release_tag)) stop("Invalid HURT_RELEASE_TAG. Use only a-z, A-Z, 0-9, _ and -.")
required_packages <- c("psych", "dplyr", "ggplot2", "readxl", "car", "mediation", "Hmisc", "irr", "patchwork", "flextable", "officer", "broom", "tidyr", "stringr", "magrittr", "coin", "lm.beta", "lmtest", "sandwich")
missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_packages)) {
  stop("Missing R packages: ", paste(missing_packages, collapse = ", "),
       "\nTo install (once), run:\ninstall.packages(c(",
       paste(sprintf('"%s"', missing_packages), collapse = ", "), "))")
}
config_file <- Sys.getenv("HURT_CONFIG_FILE", unset = file.path(project_dir, "config_local.R"))
if (!file.exists(config_file)) {
  stop("Restricted data configuration not found: ", config_file,
       "\nThe GitHub edition contains config_local.R.example only. Obtain authorized data and create a private config_local.R before running.")
}
source(config_file, local = FALSE)
required_input_names <- c("main", "mi1", "mi2", "mi3", "mc1", "mc3", "ci3")
if (!exists("data_dir") || !exists("input_files") || !is.character(input_files) ||
    !all(required_input_names %in% names(input_files))) {
  stop("config_local.R must define data_dir and a named character vector input_files with: ",
       paste(required_input_names, collapse = ", "))
}
if (!dir.exists(data_dir)) {
  stop("The restricted data directory is not accessible: ", data_dir,
       "\nCheck your authorized storage connection or edit the private config_local.R.")
}
source_paths <- file.path(data_dir, unname(input_files[required_input_names]))
missing_inputs <- source_paths[!file.exists(source_paths)]
if (length(missing_inputs)) {
  stop("Missing restricted source workbooks: ", paste(basename(missing_inputs), collapse = ", "),
       "\nUpdate config_local.R; the statistical pipeline has not started.")
}
publication_path <- function(directory, filename) {
  ext <- tools::file_ext(filename)
  if (!nzchar(ext)) stop("No file extension in output: ", filename)
  stem <- tools::file_path_sans_ext(filename)
  file.path(directory, paste0(stem, "__", release_tag, ".", ext))
}
publication_file <- function(directory, filename) {
  path <- publication_path(directory, filename)
  if (file.exists(path)) stop("REFUSING TO OVERWRITE FILE: ", path)
  path
}
expected_tables <- c(
 "Table_1_sample_characteristics.docx", "Table_1_sample_characteristics.csv",
 "Table_2_descriptives_correlations.docx", "Table_2_descriptives_correlations.csv",
 "Table_3_hps_regression_models.docx", "Table_3_hps_regression_models.csv",
 "Table_4_mediation_results.docx", "Table_4_mediation_results.csv", "All_tables.docx"
)
expected_figures <- c(
 "Figure_1_hurt_proneness_by_age_gender_maltreatment.png",
 "Figure_1_hurt_proneness_by_age_gender_maltreatment.tiff",
 "Figure_2_hps_sdq_by_maltreatment.png", "Figure_2_hps_sdq_by_maltreatment.tiff"
)
expected_outputs <- c(
 vapply(expected_tables, function(f) publication_path(output_tables_dir, f), ""),
 vapply(expected_figures, function(f) publication_path(output_figures_dir, f), ""),
 file.path(project_dir, paste0("sessionInfo__", release_tag, ".txt")),
 file.path(project_dir, paste0("validation_report__", release_tag, ".txt"))
)
existing_outputs <- expected_outputs[file.exists(expected_outputs)]
if (length(existing_outputs)) {
  stop("Run tag already used. No analyses started; these outputs exist:\n",
       paste(existing_outputs, collapse = "\n"),
       "\nSet a fresh tag with e.g. Sys.setenv(HURT_RELEASE_TAG='githubsafe_20261210_v06')")
}
message("Preflight PASSED. No models have been run.")
message("Data directory: ", data_dir)
message("Restricted inputs found: ", length(source_paths), " Excel files.")
message("Tables output folder: ", output_tables_dir)
message("Figures output folder: ", output_figures_dir)
message("Version suffix: __", release_tag)
