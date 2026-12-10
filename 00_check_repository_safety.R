# Read-only safety check. Do not use as a guarantee of GDPR compliance.
root <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
stopifnot(file.exists(file.path(root, "01_data_preparation.R")))
fs <- list.files(root, all.files = TRUE, recursive = TRUE,
                 full.names = TRUE, include.dirs = FALSE)
rel <- substring(gsub("\\", "/", fs, fixed = TRUE), nchar(root) + 2)
# Skip local generated output; inspect tracked files independently before commit.
visible <- !grepl("^(\\.git|output)/", rel)
fs <- fs[visible]; rel <- rel[visible]
unsafe_files <- grepl("(^|/)(config_local\\.R|\\.Renviron|\\.env|data|Data|input|private|_PRIVATE[^/]*)($|/)", rel) |
  grepl("\\.(xlsx|xls|csv|tsv|sav|dta|parquet|rds|RDS|RData|rda|docx|pdf|zip|7z|log)$", rel, ignore.case = TRUE)
text_files <- grepl("\\.(R|md|example|txt|gitignore)$", rel, ignore.case = TRUE) |
  basename(rel) == ".gitignore"
# Detection is generic and includes this scanner, except that regexp-definition
# lines themselves are not treated as findings.
checks <- c(
  email = "[[:alnum:]._%+-]+@[[:alnum:].-]+\\.[[:alpha:]]{2,}",
  windows_path = "[A-Za-z]:[/\\\\](Users|Documents|Research|data)[/\\\\]",
  unc_path = paste0(strrep("\\", 4), "[[:alnum:]._-]+", strrep("\\", 2), "[[:alnum:]._-]+"),
  raw_column = "[A-Z][A-Z0-9_]{5,}_(?:PSEUDONYM|GESCHLECHT|DATUM|STATUS)",
  source_workbook_code = "[A-Z]{2,}[0-9]{4,}[A-Za-z0-9_]*"
)
findings <- character()
for (i in which(text_files)) {
  lines <- tryCatch(readLines(fs[[i]], warn = FALSE, encoding = "UTF-8"),
                    error = function(e) character())
  for (j in seq_along(lines)) {
    if (basename(rel[[i]]) == "00_check_repository_safety.R" &&
        grepl("^\\s*(email|windows_path|unc_path|raw_column|source_workbook_code)\\s*=", lines[[j]])) next
    for (pat in checks) {
      if (grepl(pat, lines[[j]], perl = TRUE))
        findings <- c(findings, sprintf("%s:%d", rel[[i]], j))
    }
  }
}
cat("Files scanned:", length(rel), "\n")
if (any(unsafe_files)) cat("Unexpected private/data files:\n", paste(rel[unsafe_files], collapse="\n"), "\n")
if (length(findings)) cat("Potential identifying content at:\n", paste(unique(findings), collapse="\n"), "\n")
if (any(unsafe_files) || length(findings)) stop("Repository safety check FAILED")
cat("PASS: no automated findings. Manual inspection and Git history review are still required.\n")
