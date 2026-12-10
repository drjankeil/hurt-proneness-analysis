# Compare v05 output files to the previously successful v04, on the user's own computer.
# Does not require loading source data. Does not upload or change files.
root <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
v04_dir <- Sys.getenv("HURT_V04_DIR", unset = file.path(dirname(root),
  "Hurt_Proneness_GITHUB_NEUTRAL_NAMES_CANDIDATE_2026-12-10_v04"))
if (!dir.exists(v04_dir)) stop("v04 directory not found. Set HURT_V04_DIR explicitly.")
v04_tag <- "githubsafe_20261210_v04"
v05_tag <- "githubsafe_20261210_v05"
files <- data.frame(
  folder = c(rep("Tables", 9), rep("Figures", 4)),
  filename = c("Table_1_sample_characteristics.docx", "Table_1_sample_characteristics.csv",
    "Table_2_descriptives_correlations.docx", "Table_2_descriptives_correlations.csv",
    "Table_3_hps_regression_models.docx", "Table_3_hps_regression_models.csv",
    "Table_4_mediation_results.docx", "Table_4_mediation_results.csv", "All_tables.docx",
    "Figure_1_hurt_proneness_by_age_gender_maltreatment.png",
    "Figure_1_hurt_proneness_by_age_gender_maltreatment.tiff",
    "Figure_2_hps_sdq_by_maltreatment.png",
    "Figure_2_hps_sdq_by_maltreatment.tiff"),
  stringsAsFactors = FALSE)
add_tag <- function(filename, tag) {
  ext <- tools::file_ext(filename)
  paste0(tools::file_path_sans_ext(filename), "__", tag, ".", ext)
}
xml_document <- function(file) {
  tmp <- tempfile("unz_"); dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE))
  target <- utils::unzip(file, files = "word/document.xml", exdir = tmp)
  if (!length(target) || !file.exists(target)) stop("Cannot extract Word body XML: ", file)
  readBin(target, what = "raw", n = file.info(target)$size)
}
results <- vector("list", nrow(files))
for (i in seq_len(nrow(files))) {
  filename <- files$filename[[i]]
  old <- file.path(v04_dir, "output", files$folder[[i]], add_tag(filename, v04_tag))
  new <- file.path(root, "output", files$folder[[i]], add_tag(filename, v05_tag))
  if (!file.exists(old) || !file.exists(new)) {
    status <- "MISSING"
  } else if (endsWith(filename, ".docx")) {
    status <- if (identical(xml_document(old), xml_document(new))) "MATCH_DOCX_BODY" else "DIFFERENT_DOCX_BODY"
  } else {
    status <- if (identical(unname(tools::md5sum(old)), unname(tools::md5sum(new)))) "BYTE_IDENTICAL" else "DIFFERENT_BYTES"
  }
  results[[i]] <- data.frame(file = filename, result = status)
}
report <- do.call(rbind, results)
print(report, row.names = FALSE)
if (any(report$result %in% c("MISSING", "DIFFERENT_DOCX_BODY", "DIFFERENT_BYTES"))) {
  warning("Output differences or missing files found. Check metadata, R/graphics device and code/analysis differences before release.")
} else message("OUTPUT COMPARISON PASSED (Word body XML, CSV and image bytes).")
