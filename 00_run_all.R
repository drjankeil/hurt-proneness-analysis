# Run from a fresh RStudio session with the working directory set to this folder.
# Quick test first: source("00_check_environment.R")
# Full run (including 5,000 bootstrap replications for indirect effects): source("00_run_all.R")
source("00_check_environment.R", local = FALSE)
# The public repository is self-contained regarding output locations.
# No restricted data are bundled; a private configuration is required.
dir.create(output_tables_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(output_figures_dir, recursive = TRUE, showWarnings = FALSE)

message("Starting publication analyses (documented release candidate v05)...")
source(file.path(project_dir, "01_data_preparation.R"), local = FALSE)
source(file.path(project_dir, "02_statistical_analyses.R"), local = FALSE)
# Compare key published results before export; stop on unexpected deviations.
source(file.path(project_dir, "00_validate_results.R"), local = FALSE)
source(file.path(project_dir, "03_tables_and_figures.R"), local = FALSE)
writeLines(capture.output(sessionInfo()),
           file.path(project_dir, paste0("sessionInfo__", release_tag, ".txt")),
           useBytes = TRUE)
message("FINISHED. Wrote new versioned tables to: ", output_tables_dir)
message("FINISHED. Wrote new versioned figures to: ", output_figures_dir)
message("IMPORTANT: inspect Figure 2 and the Word tables against the prior submitted outputs.")
