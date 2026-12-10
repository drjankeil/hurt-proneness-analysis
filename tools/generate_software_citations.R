# Generate all package authors' recommended citations using this R installation.
# No restricted study data are needed. Run from repository root.
packages <- c("psych", "dplyr", "ggplot2", "readxl", "car", "mediation",
              "Hmisc", "irr", "patchwork", "flextable", "officer", "broom",
              "tidyr", "stringr", "magrittr", "coin", "lm.beta", "lmtest", "sandwich")
missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install required packages first: ", paste(missing, collapse = ", "))
parts <- c("# Software and R package citations", "",
           "Generated on the authorized analysis computer using the package-specific `citation()` metadata.",
           "Please check each entry; some packages recommend more than one article/software citation.", "",
           "## R", "", capture.output(print(citation())), "")
for (pkg in packages) {
  parts <- c(parts, paste0("## ", pkg, " (", as.character(packageVersion(pkg)), ")"),
             "", capture.output(print(citation(pkg))), "")
}
path <- file.path(getwd(), "SOFTWARE_CITATIONS.md")
if (file.exists(path)) stop("REFUSING TO OVERWRITE: ", path)
writeLines(parts, con = path, useBytes = TRUE)
message("Wrote ", path, "; review it before committing.")
