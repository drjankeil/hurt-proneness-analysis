## ---- Publication output directory -----------------------------------

publication_dir <- file.path(analysis_root, "Tables")

dir.create(
  publication_dir,
  recursive = TRUE,
  showWarnings = FALSE
)


## ---- Table 1: Sample characteristics --------------------------------

# Table 1 describes the full HPS-eligible sample
table1_sample <- hf

table1_nonmaltreated <- table1_sample %>%
  filter(MAL == "non-maltreated")

table1_maltreated <- table1_sample %>%
  filter(MAL == "maltreated")

stopifnot(
  nrow(table1_sample) == 257,
  nrow(table1_nonmaltreated) == 126,
  nrow(table1_maltreated) == 131
)


## ---- Table 1 formatting functions -----------------------------------

format_mean_sd <- function(data, variable, digits = 1) {
  
  values <- data[[variable]]
  
  sprintf(
    paste0(
      "%.", digits, "f ",
      "(%.", digits, "f)"
    ),
    mean(values, na.rm = TRUE),
    sd(values, na.rm = TRUE)
  )
}


format_n_percent <- function(condition, digits = 1) {
  
  valid <- !is.na(condition)
  denominator <- sum(valid)
  frequency <- sum(condition[valid])
  
  sprintf(
    paste0(
      "%d ",
      "(%.", digits, "f)"
    ),
    frequency,
    100 * frequency / denominator
  )
}


format_t_result <- function(test) {
  
  sprintf(
    "t(%.2f) = %.2f",
    unname(test$parameter),
    unname(test$statistic)
  )
}


blank_table1_row <- function(label, row_type) {
  
  data.frame(
    row_type = row_type,
    Characteristic = label,
    Overall = "",
    Non_maltreated = "",
    Maltreated = "",
    Test_statistic = "",
    p = "",
    stringsAsFactors = FALSE
  )
}


continuous_table1_row <- function(
    label,
    variable,
    row_type = "data",
    unit = NULL
) {
  
  test <- t.test(
    reformulate("MAL", response = variable),
    data = table1_sample
  )
  
  suffix <- if (!is.null(unit)) {
    paste0(unit, ", M, SD")
  } else {
    "M, SD"
  }
  
  data.frame(
    row_type = row_type,
    Characteristic = paste0(label, " (", suffix, ")"),
    Overall = format_mean_sd(table1_sample, variable),
    Non_maltreated = format_mean_sd(table1_nonmaltreated, variable),
    Maltreated = format_mean_sd(table1_maltreated, variable),
    Test_statistic = format_t_result(test),
    p = format_p(test$p.value),
    stringsAsFactors = FALSE
  )
}


## ---- Table 1 demographic tests --------------------------------------

# Gender
gender_test <- chisq.test(
  table(
    table1_sample$MAL,
    table1_sample$gender
  )
)

gender_row <- data.frame(
  row_type = "data",
  Characteristic = "Female (n, %)",
  Overall = format_n_percent(
    table1_sample$gender == "FEMALE"
  ),
  Non_maltreated = format_n_percent(
    table1_nonmaltreated$gender == "FEMALE"
  ),
  Maltreated = format_n_percent(
    table1_maltreated$gender == "FEMALE"
  ),
  Test_statistic = sprintf(
    "\u03c7\u00b2(%d) = %.2f",
    unname(gender_test$parameter),
    unname(gender_test$statistic)
  ),
  p = format_p(gender_test$p.value),
  stringsAsFactors = FALSE
)


# Household net income
income_median_labels <- c(
  "7" = "€3,000–3,500",
  "8" = "€3,500–4,000",
  "9" = "€4,000–4,500"
)

format_income_median <- function(data) {
  
  median_code <- as.character(
    median(
      data$household_income_code,
      na.rm = TRUE
    )
  )
  
  stopifnot(
    median_code %in% names(income_median_labels)
  )
  
  unname(
    income_median_labels[median_code]
  )
}


income_wilcox <- wilcox.test(
  household_income_code ~ MAL,
  data = table1_sample,
  exact = FALSE
)

income_exact <- coin::wilcox_test(
  household_income_code ~ MAL,
  data = table1_sample,
  distribution = "exact"
)

income_U <- unname(income_wilcox$statistic)

income_z <- as.numeric(
  coin::statistic(
    income_exact,
    type = "standardized"
  )
)

income_p <- as.numeric(
  coin::pvalue(income_exact)
)

income_row <- data.frame(
  row_type = "data",
  Characteristic = "Household net income (Mdn)",
  Overall = format_income_median(
    table1_sample
  ),
  Non_maltreated = format_income_median(
    table1_nonmaltreated
  ),
  Maltreated = format_income_median(
    table1_maltreated
  ),
  Test_statistic = sprintf(
    "U = %.0f, z = %.2f",
    income_U,
    income_z
  ),
  p = format_p(income_p),
  stringsAsFactors = FALSE
)


# Original ordinal caregiver education variable
education_labels <- c(
  "0" = "No school-leaving\nqualification",
  "1" = "Special-school\nqualification",
  "2" = "Lower secondary-school\nqualification",
  "3" = "Intermediate secondary-school\nqualification",
  "4" = "Higher education entrance\nqualification"
)

# Return the median education category as a text label
format_education_median <- function(x) {
  
  median_value <- median(
    x,
    na.rm = TRUE
  )
  
  unname(
    education_labels[
      as.character(median_value)
    ]
  )
}

# Complete cases for the education group comparison
education_test_data <- table1_sample %>%
  filter(
    !is.na(caregiver_education_code),
    !is.na(MAL)
  )

# Mann–Whitney U statistic
education_wilcox <- wilcox.test(
  caregiver_education_code ~ MAL,
  data = education_test_data,
  exact = FALSE,
  correct = FALSE
)

# Exact Wilcoxon test and standardized z statistic
education_wilcox_exact <- coin::wilcox_test(
  caregiver_education_code ~ MAL,
  data = education_test_data,
  distribution = "exact"
)

education_row <- data.frame(
  row_type = "data",
  Characteristic = "Caregiver education (Mdn)",
  
  Overall = format_education_median(
    table1_sample$caregiver_education_code
  ),
  
  Non_maltreated = format_education_median(
    table1_nonmaltreated$caregiver_education_code
  ),
  
  Maltreated = format_education_median(
    table1_maltreated$caregiver_education_code
  ),
  
  Test_statistic = sprintf(
    "U = %.0f, z = %.2f",
    unname(education_wilcox$statistic),
    unname(
      coin::statistic(
        education_wilcox_exact,
        type = "standardized"
      )
    )
  ),
  
  p = format_p(
    coin::pvalue(education_wilcox_exact)
  ),
  
  stringsAsFactors = FALSE
)

## ---- Assemble Table 1 -----------------------------------------------

table1_body_internal <- bind_rows(
  
  blank_table1_row(
    "Child characteristics",
    "section"
  ),
  
  continuous_table1_row(
    "Age",
    "age",unit = "years"
  ),
  
  gender_row,
  
  blank_table1_row(
    "Caregiver demographics",
    "section"
  ),
  
  income_row,
  
  education_row,
  
  blank_table1_row(
    "Psychiatric symptom characteristics",
    "section"
  ),
  
  blank_table1_row(
    "Emotional symptoms",
    "subsection"
  ),
  
  continuous_table1_row(
    "Youth",
    "semotion",
    row_type = "detail"
  ),
  
  continuous_table1_row(
    "First caregiver",
    "pemotion",
    row_type = "detail"
  ),
  
  blank_table1_row(
    "Conduct problems",
    "subsection"
  ),
  
  continuous_table1_row(
    "Youth",
    "sconduct",
    row_type = "detail"
  ),
  
  continuous_table1_row(
    "First caregiver",
    "pconduct",
    row_type = "detail"
  ),
  
  blank_table1_row(
    "Hyperactivity",
    "subsection"
  ),
  
  continuous_table1_row(
    "Youth",
    "shyper",
    row_type = "detail"
  ),
  
  continuous_table1_row(
    "First caregiver",
    "phyper",
    row_type = "detail"
  ),
  
  blank_table1_row(
    "Peer problems",
    "subsection"
  ),
  
  continuous_table1_row(
    "Youth",
    "speer",
    row_type = "detail"
  ),
  
  continuous_table1_row(
    "First caregiver",
    "ppeer",
    row_type = "detail"
  )
)


# Save row positions for subsequent APA formatting
table1_section_rows <- which(
  table1_body_internal$row_type == "section"
)

table1_subsection_rows <- which(
  table1_body_internal$row_type == "subsection"
)

table1_detail_rows <- which(
  table1_body_internal$row_type == "detail"
)


# Remove internal formatting variable from the publication table
table1_body <- table1_body_internal %>%
  dplyr::select(-row_type)

table1_body

## ---- Format and export Table 1 --------------------------------------

# Check expected table structure
stopifnot(
  all(
    c(
      "Characteristic",
      "Overall",
      "Non_maltreated",
      "Maltreated",
      "Test_statistic",
      "p"
    ) %in% names(table1_body)
  )
)

# Create flextable
table1_ft <- flextable::flextable(
  table1_body
)

# Column headings
table1_ft <- table1_ft %>%
  flextable::set_header_labels(
    Characteristic = "Characteristic",
    Overall = "Overall\nsample\n(N = 257)",
    Non_maltreated = "Non-maltreated\nyouth\n(n = 126)",
    Maltreated = "Maltreated\nyouth\n(n = 131)",
    Test_statistic = "Test statistic",
    p = "p"
  )

# Basic APA-style formatting
table1_ft <- table1_ft %>%
  flextable::font(
    fontname = "Times New Roman",
    part = "all"
  ) %>%
  flextable::fontsize(
    size = 11,
    part = "all"
  ) %>%
  flextable::line_spacing(
    space = 1,
    part = "all"
  ) %>%
  flextable::bold(
    part = "header"
  ) %>%
  flextable::italic(
    j = "p",
    part = "header",
  ) %>%
  flextable::align(
    j = "Characteristic",
    align = "left",
    part = "all"
  ) %>%
  flextable::align(
    j = c(
      "Overall",
      "Non_maltreated",
      "Maltreated",
      "Test_statistic"
    ),
    align = "center",
    part = "all"
  ) %>%
  flextable::align(
    j = "p",
    align = "center",
    part = "header"
  ) %>%
  flextable::align(
    j = "p",
    align = "right",
    part = "body"
  ) %>%
  flextable::valign(
    valign = "center",
    part = "all"
  ) %>%
  flextable::padding(
    padding.top = 0,
    padding.bottom = 0,
    padding.left = 0,
    padding.right = 0,
    part = "all"
  ) %>%
  flextable::border_remove()

# Merge each major section heading across all columns
for (row_i in table1_section_rows) {
  
  table1_ft <- table1_ft %>%
    flextable::merge_at(
      i = row_i,
      j = seq_along(table1_body),
      part = "body"
    ) %>%
    flextable::bold(
      i = row_i,
      part = "body"
    ) %>%
    flextable::padding(
      i = row_i,
      padding.top = 0,
      padding.bottom = 0,
      part = "body"
    )
}

# Symbols to italicize in Test_statistic (APA: Latin, not Greek chi-square)
italic_symbols <- c("t", "U", "z", "F", "r", "W", "p", "M", "SD", "SE", "n", "N")

make_stat_chunks <- function(text, symbols = italic_symbols) {
  if (is.na(text) || !nzchar(text)) {
    return(flextable::as_paragraph(flextable::as_chunk("")))
  }
  
  # Symbol nur kursivieren, wenn direkt gefolgt von "(", "=" oder Leerzeichen+diese
  pattern <- paste0(
    "(?<![A-Za-z\\u03B1-\\u03C9])(",
    paste(symbols, collapse = "|"),
    ")(?=\\s*[=(])"
  )
  
  matches <- stringr::str_locate_all(text, stringr::regex(pattern))[[1]]
  
  if (nrow(matches) == 0) {
    return(flextable::as_paragraph(flextable::as_chunk(text)))
  }
  
  chunks <- list()
  pos <- 1
  for (i in seq_len(nrow(matches))) {
    start <- matches[i, "start"]
    end   <- matches[i, "end"]
    if (start > pos) {
      chunks <- c(chunks, list(flextable::as_chunk(substr(text, pos, start - 1))))
    }
    chunks <- c(
      chunks,
      list(
        flextable::as_chunk(
          substr(text, start, end),
          props = officer::fp_text(
            italic = TRUE,
            font.family = "Times New Roman"
          )
        )
      )
    )
    pos <- end + 1
  }
  if (pos <= nchar(text)) {
    chunks <- c(chunks, list(flextable::as_chunk(substr(text, pos, nchar(text)))))
  }
  
  do.call(flextable::as_paragraph, chunks)
}

# Anwenden — Section-Header-Zeilen (gemergte Zeilen) auslassen
for (row_i in seq_len(nrow(table1_body))) {
  if (row_i %in% table1_section_rows) next
  
  val <- table1_body$Test_statistic[row_i]
  if (!is.na(val) && nzchar(val)) {
    table1_ft <- table1_ft %>%
      flextable::compose(
        i = row_i,
        j = "Test_statistic",
        value = make_stat_chunks(val),
        part = "body"
      )
  }
}

label_italic_symbols <- c("Mdn", "SD", "M", "n")

make_label_chunks <- function(text, symbols = label_italic_symbols) {
  if (is.na(text) || !nzchar(text)) {
    return(flextable::as_paragraph(flextable::as_chunk(text)))
  }
  
  pattern <- paste0(
    "(?<![A-Za-z\\u03B1-\\u03C9])(",
    paste(symbols, collapse = "|"),
    ")(?=[,)])"
  )
  
  matches <- stringr::str_locate_all(text, stringr::regex(pattern))[[1]]
  
  if (nrow(matches) == 0) {
    return(flextable::as_paragraph(flextable::as_chunk(text)))
  }
  
  chunks <- list()
  pos <- 1
  for (i in seq_len(nrow(matches))) {
    start <- matches[i, "start"]
    end   <- matches[i, "end"]
    if (start > pos) {
      chunks <- c(chunks, list(flextable::as_chunk(substr(text, pos, start - 1))))
    }
    chunks <- c(
      chunks,
      list(
        flextable::as_chunk(
          substr(text, start, end),
          props = officer::fp_text(italic = TRUE, font.family = "Times New Roman")
        )
      )
    )
    pos <- end + 1
  }
  if (pos <= nchar(text)) {
    chunks <- c(chunks, list(flextable::as_chunk(substr(text, pos, nchar(text)))))
  }
  
  do.call(flextable::as_paragraph, chunks)
}

# Nur data/detail-Zeilen (Section- und Subsection-Header auslassen)
table1_label_rows <- setdiff(
  seq_len(nrow(table1_body)),
  c(table1_section_rows, table1_subsection_rows)
)

for (row_i in table1_label_rows) {
  table1_ft <- table1_ft %>%
    flextable::compose(
      i = row_i,
      j = "Characteristic",
      value = make_label_chunks(table1_body$Characteristic[row_i]),
      part = "body"
    )
}



# Format SDQ subsection headings
table1_ft <- table1_ft %>%
  flextable::italic(
    i = table1_subsection_rows,
    j = "Characteristic",
    part = "body"
  ) %>%
  flextable::padding(
    i = table1_subsection_rows,
    j = "Characteristic",
    padding.top = 0,
    padding.bottom = 0,
    part = "body"
  )

# Indent informant-specific rows
table1_ft <- table1_ft %>%
  flextable::padding(
    i = table1_detail_rows,
    j = "Characteristic",
    padding.left = 15,
    part = "body"
  )

# APA horizontal rules
apa_border <- officer::fp_border(
  color = "black",
  width = 1
)

table1_ft <- table1_ft %>%
  flextable::hline_top(
    border = apa_border,
    part = "header"
  ) %>%
  flextable::hline_bottom(
    border = apa_border,
    part = "header"
  ) %>%
  flextable::hline(
    i = nrow(table1_body),
    border = apa_border,
    part = "body"
  )

# Fixed column widths for landscape Word page
table1_ft <- table1_ft %>%
  flextable::width(
    j = "Characteristic",
    width = 2.60
  ) %>%
  flextable::width(
    j = "Overall",
    width = 1.30
  ) %>%
  flextable::width(
    j = "Non_maltreated",
    width = 1.45
  ) %>%
  flextable::width(
    j = "Maltreated",
    width = 1.35
  ) %>%
  flextable::width(
    j = "Test_statistic",
    width = 1.40
  ) %>%
  flextable::width(
    j = "p",
    width = 0.55
  ) %>%
  flextable::set_table_properties(
    layout = "fixed",
    width = 1,
    align = "left",
    opts_word = list(
      split = FALSE,
      keep_with_next = FALSE
    )
  )


# Preview in RStudio viewer
table1_ft

# Set Landscape for all tables Word 
# New Word: A4 im Querformat
new_landscape_doc <- function() {
  officer::read_docx() %>%
    officer::body_set_default_section(
      value = officer::prop_section(
        page_size = officer::page_size(
          width = 8.27,
          height = 11.69,
          orient = "landscape"
        ),
        page_margins = officer::page_mar(
          top = 0.6,
          bottom = 0.6,
          left = 0.6,
          right = 0.6
        )
      )
    )
}

# Gesamtdokument nur einmal initialisieren
all_tables_doc <- new_landscape_doc()


## ---- Export Table 1 to Word -----------------------------------------

table1_note <- paste0(
  "Percentages are based on available data; sample sizes may therefore ",
  "vary across characteristics. Household net income was available for ",
  "236 participants and caregiver education for 241 participants. ",
  "Group comparisons were conducted using Welch’s t tests for continuous ",
  "variables, a chi-square test for gender, and exact Wilcoxon ",
  "rank-sum tests for household net income and caregiver education. ",
  "All tests were two-sided."
)

add_table1 <- function(table1_doc) {
  
# First line: table number
table1_doc <- table1_doc %>%
  officer::body_add_fpar(
    officer::fpar(
      officer::ftext(
        "Table 1",
        officer::fp_text(
          font.family = "Times New Roman",
          font.size = 12,
          bold = TRUE
        )
      ),
      fp_p = officer::fp_par(
        text.align = "left",
        line_spacing = 2,
        padding.top = 0,
        padding.bottom = 0,
        keep_with_next = TRUE
      )
    )
  )

# Second line: italicized table title
table1_doc <- table1_doc %>%
  officer::body_add_fpar(
    officer::fpar(
      officer::ftext(
        paste0(
          "Comparison of demographic, psychiatric symptom and peer problem (Strengths and Difficulties Questionnaire (SDQ); Klasen, Woerner, Rothenberger, & Goodman, 2003) ",
          "characteristics of the overall (N=257), non-maltreated (n=126) and maltreated (n=131) (sub-)samples."
        ),
        officer::fp_text(
          font.family = "Times New Roman",
          font.size = 12,
          italic = TRUE
        )
      ),
      fp_p = officer::fp_par(
        text.align = "left",
        line_spacing = 2,
        padding.top = 0,
        padding.bottom = 0,
        keep_with_next = TRUE
      )
    )
  )


# Add table, aligned with table number and title
table1_doc <- table1_doc %>%
  flextable::body_add_flextable(
    value = table1_ft,
    align = "left"
  )

table1_total_width <- 8.65

note_ft <- flextable::flextable(
  data.frame(note = "", stringsAsFactors = FALSE)
) %>%
  flextable::delete_part(part = "header") %>%
  flextable::compose(
    j = "note",
    value = flextable::as_paragraph(
      flextable::as_chunk(
        "Note. ",
        props = officer::fp_text(font.family = "Times New Roman", font.size = 11, italic = TRUE)
      ),
      flextable::as_chunk(
        table1_note,
        props = officer::fp_text(font.family = "Times New Roman", font.size = 11)
      )
    )
  ) %>%
  flextable::line_spacing(space = 1, part = "all") %>%
  flextable::align(align = "left", part = "all") %>%
  flextable::padding(padding = 0, part = "all") %>%
  flextable::border_remove() %>%
  flextable::width(j = "note", width = table1_total_width) %>%
  flextable::set_table_properties(layout = "fixed", width = 1, align = "left")

table1_doc <- table1_doc %>%
  flextable::body_add_flextable(
    value = note_ft,
    align = "left"
  )

return(table1_doc)
}

# Option 1: Table 1 als eigene Word-Datei
table1_doc <- add_table1(new_landscape_doc())

print(
  table1_doc,
  target = publication_file(
    publication_dir,
    "Table_1_sample_characteristics.docx"
  )
)

# Option 2: Table 1 zusätzlich ins Gesamtdokument aufnehmen
all_tables_doc <- add_table1(all_tables_doc)

## ---- Export Table 1 data to CSV -------------------------------------

table1_csv <- table1_body %>%
  mutate(
    across(
      everything(),
      ~ gsub("\n", " ", .x, fixed = TRUE)
    )
  )

write.csv(
  table1_csv,
  file = publication_file(
    publication_dir,
    "Table_1_sample_characteristics.csv"
  ),
  row.names = FALSE,
  na = ""
)

## ---- Table 2: Descriptive statistics and correlations ----------------

# Variables included in the bivariate overview
table2_data <- hf_model_sdq %>%
  mutate(
    maltreatment = ifelse(MAL == "maltreated", 1, 0),
    female = ifelse(gender == "FEMALE", 1, 0),
    lower_education = ifelse(education == "below_higher", 1, 0)
  ) %>%
  dplyr::select(
    hps_comb,
    sdq_ges,
    maltreatment,
    age,
    female,
    lower_education
  )

table2_labels <- c(
  "Hurt proneness",
  "Psychiatric symptoms",
  "Maltreatment experiences",
  "Age",
  "Female gender",
  "Lower caregiver education"
)

names(table2_data) <- table2_labels

# Descriptive statistics
table2_descriptives <- data.frame(
  Variable = table2_labels,
  M = sapply(table2_data, mean, na.rm = TRUE),
  SD = sapply(table2_data, sd, na.rm = TRUE),
  stringsAsFactors = FALSE
)

# Pearson correlations with pairwise complete observations
table2_correlations <- Hmisc::rcorr(
  as.matrix(table2_data),
  type = "pearson"
)

format_r <- function(r, p) {
  
  stars <- ifelse(
    p < .001, "***",
    ifelse(
      p < .01, "**",
      ifelse(p < .05, "*", "")
    )
  )
  
  paste0(
    sub("^0", "", sprintf("%.2f", r)),
    stars
  )
}

# Build lower-triangle correlation table
table2_body <- data.frame(
  Variable = paste0(
    "(",
    seq_along(table2_labels),
    ") ",
    table2_labels
  ),
  M = sprintf("%.2f", table2_descriptives$M),
  SD = sprintf("%.2f", table2_descriptives$SD),
  stringsAsFactors = FALSE
)

for (j in seq_along(table2_labels)) {
  table2_body[[paste0("var_", j)]] <- ""
}

for (i in seq_along(table2_labels)) {
  for (j in seq_along(table2_labels)) {
    
    if (i == j) {
      table2_body[i, paste0("var_", j)] <- "-"
    }
    
    if (i > j) {
      table2_body[i, paste0("var_", j)] <- format_r(
        table2_correlations$r[i, j],
        table2_correlations$P[i, j]
      )
    }
  }
}

names(table2_body)[4:ncol(table2_body)] <- paste0(
  "(",
  seq_along(table2_labels),
  ")"
)

table2_body

## ---- Format and export Table 2 --------------------------------------

# Check expected table structure
stopifnot(
  all(
    c(
      "Variable",
      "M",
      "SD",
      paste0("(", seq_along(table2_labels), ")")
    ) %in% names(table2_body)
  )
)

# Create flextable
table2_ft <- flextable::flextable(
  table2_body
)

# Basic APA-style formatting
table2_ft <- table2_ft %>%
  flextable::font(
    fontname = "Times New Roman",
    part = "all"
  ) %>%
  flextable::fontsize(
    size = 11,
    part = "all"
  ) %>%
  flextable::line_spacing(
    space = 1,
    part = "all"
  ) %>%
  flextable::bold(
    part = "header"
  ) %>%
  flextable::italic(
    j = c("M", "SD"),
    part = "header"
  ) %>%
  flextable::align(
    j = "Variable",
    align = "left",
    part = "all"
  ) %>%
  flextable::align(
    j = setdiff(names(table2_body), "Variable"),
    align = "center",
    part = "all"
  ) %>%
  flextable::valign(
    valign = "center",
    part = "all"
  ) %>%
  flextable::padding(
    padding.top = 0,
    padding.bottom = 0,
    padding.left = 0,
    padding.right = 0,
    part = "all"
  ) %>%
  flextable::border_remove()

# APA horizontal rules
table2_ft <- table2_ft %>%
  flextable::hline_top(
    border = apa_border,
    part = "header"
  ) %>%
  flextable::hline_bottom(
    border = apa_border,
    part = "header"
  ) %>%
  flextable::hline(
    i = nrow(table2_body),
    border = apa_border,
    part = "body"
  )

# Fixed column widths for landscape Word page
table2_ft <- table2_ft %>%
  flextable::width(
    j = "Variable",
    width = 2.55
  ) %>%
  flextable::width(
    j = c("M", "SD"),
    width = 0.65
  ) %>%
  flextable::width(
    j = paste0("(", seq_along(table2_labels), ")"),
    width = 0.70
  ) %>%
  flextable::set_table_properties(
    layout = "fixed",
    width = 1,
    align = "left",
    opts_word = list(
      split = FALSE,
      keep_with_next = FALSE
    )
  )

# Preview in RStudio viewer
table2_ft

## ---- Export Table 2 to Word -----------------------------------------

table2_note <- paste0(
  "Values for maltreatment experiences, female gender, and lower caregiver ",
  "education are based on binary variables coded 0 = no and 1 = yes; their ",
  "means therefore represent proportions. Pearson correlations are reported. ",
  "* p < .05. ** p < .01. *** p < .001."
)

add_table2 <- function(table2_doc) {
  
# First line: table number
table2_doc <- table2_doc %>%
  officer::body_add_fpar(
    officer::fpar(
      officer::ftext(
        "Table 2",
        officer::fp_text(
          font.family = "Times New Roman",
          font.size = 12,
          bold = TRUE
        )
      ),
      fp_p = officer::fp_par(
        text.align = "left",
        line_spacing = 2,
        padding.top = 0,
        padding.bottom = 0,
        keep_with_next = TRUE
      )
    )
  )

# Second line: italicized table title
table2_doc <- table2_doc %>%
  officer::body_add_fpar(
    officer::fpar(
      officer::ftext(
        paste0(
          "Pearson correlations between all study variables (i.e., hurt proneness, psychiatric symptoms, ",
          "presence of maltreatment experiences, age, gender, caregiver education)."
        ),
        officer::fp_text(
          font.family = "Times New Roman",
          font.size = 12,
          italic = TRUE
        )
      ),
      fp_p = officer::fp_par(
        text.align = "left",
        line_spacing = 2,
        padding.top = 0,
        padding.bottom = 0,
        keep_with_next = TRUE
      )
    )
  )

# Add table
table2_doc <- table2_doc %>%
  flextable::body_add_flextable(
    value = table2_ft,
    align = "left"
  )

# Add APA-style table note as one-cell flextable
table2_total_width <- 8.05

table2_note_ft <- flextable::flextable(
  data.frame(note = "", stringsAsFactors = FALSE)
) %>%
  flextable::delete_part(part = "header") %>%
  flextable::compose(
    j = "note",
    value = flextable::as_paragraph(
      flextable::as_chunk(
        "Note. ",
        props = officer::fp_text(
          font.family = "Times New Roman",
          font.size = 11,
          italic = TRUE
        )
      ),
      flextable::as_chunk(
        table2_note,
        props = officer::fp_text(
          font.family = "Times New Roman",
          font.size = 11
        )
      )
    )
  ) %>%
  flextable::line_spacing(
    space = 1,
    part = "all"
  ) %>%
  flextable::align(
    align = "left",
    part = "all"
  ) %>%
  flextable::padding(
    padding = 0,
    part = "all"
  ) %>%
  flextable::border_remove() %>%
  flextable::width(
    j = "note",
    width = table2_total_width
  ) %>%
  flextable::set_table_properties(
    layout = "fixed",
    width = 1,
    align = "left"
  )

table2_doc <- table2_doc %>%
  flextable::body_add_flextable(
    value = table2_note_ft,
    align = "left"
  )

return(table2_doc)
}
# Option 1: Table 2 als eigene Word-Datei im Querformat
table2_doc <- add_table2(new_landscape_doc())

print(
  table2_doc,
  target = publication_file(
    publication_dir,
    "Table_2_descriptives_correlations.docx"
  )
)

# Option 2: Table 2 auf einer neuen Seite ins Gesamtdokument aufnehmen
all_tables_doc <- all_tables_doc %>%
  officer::body_add_break() %>%
  add_table2()
## ---- Export Table 2 data to CSV -------------------------------------

table2_csv <- table2_body %>%
  mutate(
    across(
      everything(),
      ~ gsub("\n", " ", .x, fixed = TRUE)
    )
  )

write.csv(
  table2_csv,
  file = publication_file(
    publication_dir,
    "Table_2_descriptives_correlations.csv"
  ),
  row.names = FALSE,
  na = ""
)
## ---- Table 3: Multiple linear regression models ---------------------

table3_models <- list(
  "Model 1: Non-maltreated sample, dependent variable: Hurt Proneness" = mod1,
  "Model 2: Full sample, additive effects, dependent variable: Hurt Proneness" = mod2,
  "Model 3: Full sample, interaction effects, dependent variable: Hurt Proneness" = mod3,
  "Model 4: Quadratic model, dependent variable: Psychiatric Symptoms" =
    outcome_model_quadratic_c
)

table3_term_labels <- c(
  "(Intercept)" = "Intercept",
  "age_c" = "Age",
  "genderFEMALE" = "Female gender",
  "educationbelow_higher" = "Lower caregiver education",
  "MALmaltreated" = "Maltreatment",
  "MALmaltreated:age_c" = "Maltreatment x age",
  "MALmaltreated:genderFEMALE" = "Maltreatment x female gender",
  "hps_comb" = "Hurt-proneness",
  "hps_c" = "Hurt proneness (centered)",
  "I(hps_c^2)" = "Hurt proneness squared"
)
#Control for model 4
setdiff(names(coef(outcome_model_quadratic_c)), names(table3_term_labels))

format_beta <- function(x) {
  
  ifelse(
    is.na(x),
    "-",
    sub(
      "^(-?)0\\.",
      "\\1.",
      sprintf("%.2f", x)
    )
  )
}

format_ci <- function(low, high) {
  
  paste0(
    "[",
    sprintf("%.2f", low),
    ", ",
    sprintf("%.2f", high),
    "]"
  )
}

get_standardized_betas <- function(model) {
  
  betas <- tryCatch(
    lm.beta::lm.beta(model)$standardized.coefficients,
    error = function(e) {
      setNames(
        rep(NA_real_, length(coef(model))),
        names(coef(model))
      )
    }
  )
  
  betas[names(coef(model))]
}

extract_regression_rows <- function(model) {
  
  coefficient_table <- summary(model)$coefficients
  confidence_intervals <- confint(model)
  standardized_betas <- get_standardized_betas(model)
  
  data.frame(
    row_type = "data",
    Variable = unname(
      table3_term_labels[
        rownames(coefficient_table)
      ]
    ),
    B = sprintf(
      "%.2f",
      coefficient_table[, "Estimate"]
    ),
    SE = sprintf(
      "%.2f",
      coefficient_table[, "Std. Error"]
    ),
    beta = format_beta(
      standardized_betas
    ),
    CI = format_ci(
      confidence_intervals[, 1],
      confidence_intervals[, 2]
    ),
    t = sprintf(
      "%.2f",
      coefficient_table[, "t value"]
    ),
    p = format_p(
      coefficient_table[, "Pr(>|t|)"]
    ),
    stringsAsFactors = FALSE,
    row.names = NULL
  )
}

extract_fit_rows <- function(model) {
  
  model_summary <- summary(model)
  f_statistic <- model_summary$fstatistic
  
  data.frame(
    row_type = "fit",
    Variable = c("R2", "Adjusted R2", "F test"),
    B = c(
      sprintf("%.2f", model_summary$r.squared),
      sprintf("%.2f", model_summary$adj.r.squared),
      sprintf(
        "F(%d, %d) = %.2f",
        unname(f_statistic["numdf"]),
        unname(f_statistic["dendf"]),
        unname(f_statistic["value"])
      )
    ),
    SE = "",
    beta = "",
    CI = "",
    t = "",
    p = c(
      "",
      "",
      format_p(
        pf(
          f_statistic["value"],
          f_statistic["numdf"],
          f_statistic["dendf"],
          lower.tail = FALSE
        )
      )
    ),
    stringsAsFactors = FALSE
  )
}

table3_body_internal <- bind_rows(
  lapply(
    names(table3_models),
    function(model_name) {
      
      bind_rows(
        data.frame(
          row_type = "section",
          Variable = model_name,
          B = "",
          SE = "",
          beta = "",
          CI = "",
          t = "",
          p = "",
          stringsAsFactors = FALSE
        ),
        extract_regression_rows(
          table3_models[[model_name]]
        ),
        extract_fit_rows(
          table3_models[[model_name]]
        )
      )
    }
  )
)

table3_section_rows <- which(
  table3_body_internal$row_type == "section"
)

table3_fit_rows <- which(
  table3_body_internal$row_type == "fit"
)

table3_body <- table3_body_internal %>%
  dplyr::select(-row_type)

table3_body

i <- match("Hurt proneness squared", table3_body$Variable)

s <- summary(outcome_model_quadratic_c)$coefficients["I(hps_c^2)", ]
ci <- confint(outcome_model_quadratic_c)["I(hps_c^2)", ]

table3_body$B[i] <- sprintf("%.3f", s["Estimate"])
table3_body$SE[i] <- sprintf("%.3f", s["Std. Error"])
table3_body$CI[i] <- sprintf("[%.3f, %.3f]", ci[1], ci[2])


## ---- Format and export Table 3 --------------------------------------
# Create flextable
table3_ft <- flextable::flextable(table3_body)

# General APA-style formatting
table3_ft <- table3_ft %>%
  flextable::set_header_labels(
    Variable = "Variable",
    B = "B",
    SE = "SE",
    beta = "\u03b2",
    CI = "95% CI",
    t = "t",
    p = "p"
  ) %>%
  flextable::font(
    fontname = "Times New Roman",
    part = "all"
  ) %>%
  flextable::fontsize(
    size = 9,
    part = "all"
  ) %>%
  flextable::line_spacing(
    space = 1,
    part = "all"
  ) %>%
  flextable::bold(
    part = "header"
  ) %>%
  flextable::italic(
    j = c("B", "SE", "t", "p"),
    part = "header"
  ) %>%
  flextable::align(
    j = "Variable",
    align = "left",
    part = "all"
  ) %>%
  flextable::align(
    j = setdiff(names(table3_body), "Variable"),
    align = "center",
    part = "all"
  ) %>%
  flextable::valign(
    valign = "center",
    part = "all"
  ) %>%
  flextable::padding(
    padding.top = 0,
    padding.bottom = 0,
    padding.left = 0,
    padding.right = 0,
    part = "all"
  ) %>%
  flextable::border_remove()


# Model headings: merge cells, bold, and slightly enlarge
for (row_i in table3_section_rows) {
  
  table3_ft <- table3_ft %>%
    flextable::merge_at(
      i = row_i,
      j = seq_along(table3_body),
      part = "body"
    ) %>%
    flextable::bold(
      i = row_i,
      part = "body"
    ) %>%
    flextable::fontsize(
      i = row_i,
      size = 10,
      part = "body"
    )
}


# Thin horizontal lines between regression models
model_border <- officer::fp_border(
  color = "#666666",
  width = 0.5
)

table3_ft <- table3_ft %>%
  flextable::hline(
    i = table3_section_rows[-1] - 1,
    border = model_border,
    part = "body"
  ) %>%
  flextable::padding(
    i = table3_section_rows,
    padding.top = 5,
    padding.bottom = 4,
    part = "body"
  )


# APA-style table borders
apa_border <- officer::fp_border(
  color = "black",
  width = 1,
  style = "solid"
)

table3_ft <- table3_ft %>%
  flextable::italic(
    i = table3_fit_rows,
    j = "Variable",
    part = "body"
  ) %>%
  flextable::hline_top(
    border = apa_border,
    part = "header"
  ) %>%
  flextable::hline_bottom(
    border = apa_border,
    part = "header"
  ) %>%
  flextable::hline(
    i = nrow(table3_body),
    border = apa_border,
    part = "body"
  )


# Wider columns for landscape format
table3_ft <- table3_ft %>%
  flextable::width(j = "Variable", width = 3.30) %>%
  flextable::width(j = "B", width = 0.90) %>%
  flextable::width(j = "SE", width = 0.70) %>%
  flextable::width(j = "beta", width = 0.65) %>%
  flextable::width(j = "CI", width = 1.65) %>%
  flextable::width(j = "t", width = 0.70) %>%
  flextable::width(j = "p", width = 0.65) %>%
  flextable::set_table_properties(
    layout = "fixed",
    width = 1,
    align = "left",
    opts_word = list(
      split = FALSE,
      keep_with_next = FALSE
    )
  )

# Preview
table3_ft

## ---- Export Table 3 to Word -----------------------------------------

table3_note <- paste0(
  "Model 1: non-maltreated sample (n = ", nobs(mod1), "); ",
  "Models 2–3: HPS analysis sample (n = ", nobs(mod2), "); ",
  "Model 4: SDQ analysis sample (n = ", nobs(outcome_model_quadratic_c), "). ",
  "Model 4 includes linear and quadratic HPS terms; HPS was mean-centered. ",
  "Age was centered at 18 years. Male gender, non-maltreated status, ",
  "and higher caregiver education were reference categories. ",
  "B = unstandardized coefficient; SE = standard error; ",
  "CI = confidence interval."
)

add_table3 <- function(table3_doc) {

table3_doc <- table3_doc %>%
  officer::body_add_fpar(
    officer::fpar(
      officer::ftext(
        "Table 3",
        officer::fp_text(
          font.family = "Times New Roman",
          font.size = 12,
          bold = TRUE
        )
      ),
      fp_p = officer::fp_par(
        text.align = "left",
        line_spacing = 2,
        padding.top = 0,
        padding.bottom = 0,
        keep_with_next = TRUE
      )
    )
  ) %>%
  officer::body_add_fpar(
    officer::fpar(
      officer::ftext(
        paste0(
          "Results of Multiple Linear Regression Analyses Examining the ",
          "Effects of Age, Gender, Maltreatment Status, Caregiver Education on ",
          "Hurt Proneness and Psychiatric Symptoms."
        ),
        officer::fp_text(
          font.family = "Times New Roman",
          font.size = 12,
          italic = TRUE
        )
      ),
      fp_p = officer::fp_par(
        text.align = "left",
        line_spacing = 2,
        padding.top = 0,
        padding.bottom = 0,
        keep_with_next = TRUE
      )
    )
  ) %>%
  flextable::body_add_flextable(
    value = table3_ft,
    align = "left"
  )

table3_note_ft <- flextable::flextable(
  data.frame(note = "", stringsAsFactors = FALSE)
) %>%
  flextable::delete_part(part = "header") %>%
  flextable::compose(
    j = "note",
    value = flextable::as_paragraph(
      flextable::as_chunk(
        "Note. ",
        props = officer::fp_text(
          font.family = "Times New Roman",
          font.size = 11,
          italic = TRUE
        )
      ),
      flextable::as_chunk(
        table3_note,
        props = officer::fp_text(
          font.family = "Times New Roman",
          font.size = 11
        )
      )
    )
  ) %>%
  flextable::line_spacing(
    space = 1,
    part = "all"
  ) %>%
  flextable::align(
    align = "left",
    part = "all"
  ) %>%
  flextable::padding(
    padding = 0,
    part = "all"
  ) %>%
  flextable::border_remove() %>%
  flextable::width(
    j = "note",
    width = 7.75
  ) %>%
  flextable::set_table_properties(
    layout = "fixed",
    width = 1,
    align = "left"
  )

table3_doc <- table3_doc %>%
  flextable::body_add_flextable(
    value = table3_note_ft,
    align = "left"
  )

return(table3_doc)
}

# Option 1: Table 3 als eigene Word-Datei im Querformat
table3_doc <- add_table3(new_landscape_doc())

print(
  table3_doc,
  target = publication_file(
    publication_dir,
    "Table_3_hps_regression_models.docx"
  )
)

# Option 2: Table 3 auf einer neuen Seite ins Gesamtdokument aufnehmen
all_tables_doc <- all_tables_doc %>%
  officer::body_add_break() %>%
  add_table3()

## ---- Export Table 3 data to CSV -------------------------------------

write.csv(
  table3_body,
  file = publication_file(
    publication_dir,
    "Table_3_hps_regression_models.csv"
  ),
  row.names = FALSE,
  na = ""
)


## ---- Table 4: Mediation results -------------------------------------

extract_mediation_results <- function(mediation_object, sample_label) {
  
  mediation_summary <- summary(mediation_object)
  
  data.frame(
    Sample = sample_label,
    Effect = c(
      "Indirect effect (ACME)",
      "Direct effect (ADE)",
      "Total effect",
      "Proportion mediated"
    ),
    Estimate = c(
      mediation_summary$d.avg,
      mediation_summary$z.avg,
      mediation_summary$tau.coef,
      mediation_summary$n.avg
    ),
    CI_low = c(
      mediation_summary$d.avg.ci[1],
      mediation_summary$z.avg.ci[1],
      mediation_summary$tau.ci[1],
      mediation_summary$n.avg.ci[1]
    ),
    CI_high = c(
      mediation_summary$d.avg.ci[2],
      mediation_summary$z.avg.ci[2],
      mediation_summary$tau.ci[2],
      mediation_summary$n.avg.ci[2]
    ),
    p = c(
      mediation_summary$d.avg.p,
      mediation_summary$z.avg.p,
      mediation_summary$tau.p,
      mediation_summary$n.avg.p
    ),
    stringsAsFactors = FALSE
  )
}

table4_raw <- bind_rows(
  extract_mediation_results(
    indirect_quadratic_average,
    "Average"
  ),
  extract_mediation_results(
    indirect_male,
    "Male"
  ),
  extract_mediation_results(
    indirect_female,
    "Female"
  )
)

table4_raw <- dplyr::bind_rows(
  table4_raw,
  moderated_indirect_results %>%
    dplyr::transmute(
      Sample = ifelse(
        grepl("^Gender", moderator),
        "Gender contrast", "Age contrast"
      ),
      Effect = ifelse(
        grepl("^Gender", moderator),
        "ACME difference (male - female)",
        "ACME difference (younger - older)"
      ),
      Estimate = difference,
      CI_low = CI_low,
      CI_high = CI_high,
      p = p_holm
    )
)

table4_body <- table4_raw %>%
  mutate(
    Estimate = sprintf("%.2f", Estimate),
    CI = paste0(
      "[",
      sprintf("%.2f", CI_low),
      ", ",
      sprintf("%.2f", CI_high),
      "]"
    ),
    p = format_p(p)
  ) %>%
  dplyr::select(
    Sample,
    Effect,
    Estimate,
    CI,
    p
  )

table4_body
## ---- Format and export Table 4 --------------------------------------

table4_ft <- flextable::flextable(
  table4_body
)

table4_ft <- table4_ft %>%
  flextable::set_header_labels(
    Sample = "Sample",
    Effect = "Effect",
    Estimate = "Estimate",
    CI = "95% CI",
    p = "p"
  ) %>%
  flextable::font(
    fontname = "Times New Roman",
    part = "all"
  ) %>%
  flextable::fontsize(
    size = 11,
    part = "all"
  ) %>%
  flextable::line_spacing(
    space = 1,
    part = "all"
  ) %>%
  flextable::bold(
    part = "header"
  ) %>%
  flextable::italic(
    j = "p",
    part = "header"
  ) %>%
  flextable::align(
    j = c("Sample", "Effect"),
    align = "left",
    part = "all"
  ) %>%
  flextable::align(
    j = c("Estimate", "CI", "p"),
    align = "center",
    part = "all"
  ) %>%
  flextable::valign(
    valign = "center",
    part = "all"
  ) %>%
  flextable::padding(
    padding.top = 1,
    padding.bottom = 1,
    padding.left = 1,
    padding.right = 1,
    part = "all"
  ) %>%
  flextable::border_remove() %>%
  flextable::hline_top(
    border = apa_border,
    part = "header"
  ) %>%
  flextable::hline_bottom(
    border = apa_border,
    part = "header"
  ) %>%
  flextable::hline(
    i = nrow(table4_body),
    border = apa_border,
    part = "body"
  ) %>%
  flextable::width(
    j = "Sample",
    width = 1.15
  ) %>%
  flextable::width(
    j = "Effect",
    width = 2.25
  ) %>%
  flextable::width(
    j = "Estimate",
    width = 1.00
  ) %>%
  flextable::width(
    j = "CI",
    width = 1.45
  ) %>%
  flextable::width(
    j = "p",
    width = 0.75
  ) %>%
  flextable::set_table_properties(
    layout = "fixed",
    width = 1,
    align = "left",
    opts_word = list(
      split = FALSE,
      keep_with_next = TRUE
    )
  )

table4_ft

## ---- Export Table 4 to Word -----------------------------------------

table4_note <- paste0(
  "ACME = average causal mediation effect; ADE = average direct effect; ",
  "CI = confidence interval. Estimates are based on nonparametric bootstrap ",
  "confidence intervals using 5,000 simulations. The mediator model included ",
  "maltreatment interactions with age and gender; the outcome model included ",
  "linear and quadratic hurt-proneness terms. Age was centered at 18 years.",
  " Gender and age contrasts report Holm-adjusted p-values."
)

add_table4 <- function(table4_doc) {

table4_doc <- table4_doc %>%
  officer::body_add_fpar(
    officer::fpar(
      officer::ftext(
        "Table 4",
        officer::fp_text(
          font.family = "Times New Roman",
          font.size = 12,
          bold = TRUE
        )
      ),
      fp_p = officer::fp_par(
        text.align = "left",
        line_spacing = 2,
        padding.top = 0,
        padding.bottom = 0,
        keep_with_next = TRUE
      )
    )
  ) %>%
  officer::body_add_fpar(
    officer::fpar(
      officer::ftext(
        paste0(
          "Mediation Analysis of Hurt-Proneness in the Association Between Maltreatment and General Psychiatric ",
          "Symptoms."
        ),
        officer::fp_text(
          font.family = "Times New Roman",
          font.size = 12,
          italic = TRUE
        )
      ),
      fp_p = officer::fp_par(
        text.align = "left",
        line_spacing = 2,
        padding.top = 0,
        padding.bottom = 0,
        keep_with_next = TRUE
      )
    )
  ) %>%
  flextable::body_add_flextable(
    value = table4_ft,
    align = "left"
  )

table4_note_ft <- flextable::flextable(
  data.frame(note = "", stringsAsFactors = FALSE)
) %>%
  flextable::delete_part(part = "header") %>%
  flextable::compose(
    j = "note",
    value = flextable::as_paragraph(
      flextable::as_chunk(
        "Note. ",
        props = officer::fp_text(
          font.family = "Times New Roman",
          font.size = 11,
          italic = TRUE
        )
      ),
      flextable::as_chunk(
        table4_note,
        props = officer::fp_text(
          font.family = "Times New Roman",
          font.size = 11
        )
      )
    )
  ) %>%
  flextable::line_spacing(
    space = 1,
    part = "all"
  ) %>%
  flextable::align(
    align = "left",
    part = "all"
  ) %>%
  flextable::padding(
    padding = 0,
    part = "all"
  ) %>%
  flextable::border_remove() %>%
  flextable::width(
    j = "note",
    width = 6.60
  ) %>%
  flextable::set_table_properties(
    layout = "fixed",
    width = 1,
    align = "left"
  )

table4_doc <- table4_doc %>%
  flextable::body_add_flextable(
    value = table4_note_ft,
    align = "left"
  )

return(table4_doc)
}

# Option 1: Table 4 als eigene Word-Datei im Querformat
table4_doc <- add_table4(new_landscape_doc())

print(
  table4_doc,
  target = publication_file(
    publication_dir,
    "Table_4_mediation_results.docx"
  )
)

# Option 2: Table 4 auf einer neuen Seite ins Gesamtdokument aufnehmen
all_tables_doc <- all_tables_doc %>%
  officer::body_add_break() %>%
  add_table4()

#CSV Export 
write.csv(
  table4_body,
  file = publication_file(
    publication_dir,
    "Table_4_mediation_results.csv"
  ),
  row.names = FALSE,
  na = ""
)

## ---- Export all tables to one Word document -------------------------

## ---- Build and export all tables -----------------------------------

all_tables_doc <- new_landscape_doc() %>%
  add_table1() %>%
  officer::body_add_break() %>%
  add_table2() %>%
  officer::body_add_break() %>%
  add_table3() %>%
  officer::body_add_break() %>%
  add_table4()

print(
  all_tables_doc,
  target = publication_file(
    publication_dir,
    "All_tables.docx"
  )
)
# ----------------  FIGURES ####################################

figure_dir <- file.path(analysis_root, "Figures")

dir.create(
  figure_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

## ---- Figure theme and colors ----------------------------------------

figure_colors <- c(
  "MALE" = "#2F6B9A",
  "FEMALE" = "#C44E52"
)

figure_fills <- c(
  "MALE" = "#AFCBE3",
  "FEMALE" = "#E7A1A3"
)

figure_theme <- theme_classic(
  base_family = "Times New Roman",
  base_size = 12
) +
  theme(
    plot.title = element_text(
      face = "bold",
      hjust = 0.5,
      size = 13
    ),
    plot.subtitle = element_text(
      hjust = 0.5,
      size = 11
    ),
    axis.title = element_text(
      face = "bold"
    ),
    axis.text = element_text(
      color = "black"
    ),
    strip.background = element_blank(),
    strip.text = element_text(
      face = "bold",
      size = 12
    ),
    legend.title = element_blank(),
    legend.position = "top",
    panel.grid.major.y = element_line(
      color = "grey88",
      linewidth = 0.25
    )
  )


## ---- Figure 1: Hurt proneness by age, gender, and maltreatment -------

# Figure sample: same sample as the current HPS regression models
plot_data <- hf_model

plot_maltreated_data <- plot_data %>%
  filter(MAL == "maltreated")

plot_nonmaltreated_data <- plot_data %>%
  filter(MAL == "non-maltreated")

## Colors correspond to the gender factor levels
line_colors <- c(
  "MALE"   = "#4682B4",
  "FEMALE" = "#CD5C5C"
)

fill_colors <- c(
  "MALE"   = "#B0C4DE",
  "FEMALE" = "#F4A0A0"
)

y_limits <- c(10, 55)
y_breaks <- seq(10, 55, 5)

## ---- Plot maltreated youth ------------------------------------------

plot_maltreated <- ggplot(
  plot_maltreated_data,
  aes(
    x = age_y,
    y = hps_comb,
    color = gender
  )
) +
  geom_point(
    alpha = 0.3,
    size = 2
  ) +
  geom_smooth(
    aes(fill = gender),
    method = "lm",
    se = TRUE,
    linewidth = 0.8,
    alpha = 0.3
  ) +
  geom_smooth(
    method = "loess",
    se = FALSE,
    linetype = "dashed",
    linewidth = 1,
    span = 0.9
  ) +
  scale_color_manual(
    values = line_colors,
    labels = c(
      "MALE" = "Male",
      "FEMALE" = "Female"
    )
  ) +
  scale_fill_manual(
    values = fill_colors,
    labels = c(
      "MALE" = "Male",
      "FEMALE" = "Female"
    )
  ) +
  scale_x_continuous(
    breaks = 11:24,
    limits = c(11, 24)
  ) +
  scale_y_continuous(
    limits = y_limits,
    breaks = y_breaks
  ) +
  labs(
    x = "AGE (YEARS)",
    y = "HURT PRONENESS SCORE",
    title = "MALTREATED PARTICIPANTS"
  ) +
  theme_minimal(
    base_family = "Times New Roman",
    base_size = 14
  ) +
  theme(
    legend.position = c(0.15, 0.9),
    legend.title = element_blank(),
    panel.grid = element_blank(),
    legend.background = element_rect(
      fill = "white",
      color = "black"
    ),
    axis.line = element_line(
      color = "black"
    ),
    axis.ticks = element_line(
      color = "black"
    ),
    axis.text = element_text(
      color = "black"
    ),
    plot.title = element_text(
      hjust = 0.5,
      size = 16,
      face = "bold"
    )
  )

## ---- Plot non-maltreated youth --------------------------------------

plot_nonmaltreated <- ggplot(
  plot_nonmaltreated_data,
  aes(
    x = age_y,
    y = hps_comb,
    color = gender
  )
) +
  geom_point(
    alpha = 0.3,
    size = 2
  ) +
  geom_smooth(
    aes(fill = gender),
    method = "lm",
    se = TRUE,
    linewidth = 0.8,
    alpha = 0.3
  ) +
  geom_smooth(
    method = "loess",
    se = FALSE,
    linetype = "dashed",
    linewidth = 1,
    span = 0.9
  ) +
  scale_color_manual(
    values = line_colors,
    labels = c(
      "MALE" = "Male",
      "FEMALE" = "Female"
    )
  ) +
  scale_fill_manual(
    values = fill_colors,
    labels = c(
      "MALE" = "Male",
      "FEMALE" = "Female"
    )
  ) +
  scale_x_continuous(
    breaks = 11:24,
    limits = c(11, 24)
  ) +
  scale_y_continuous(
    limits = y_limits,
    breaks = y_breaks
  ) +
  labs(
    x = "AGE (YEARS)",
    y = "HURT PRONENESS SCORE",
    title = "NON-MALTREATED PARTICIPANTS"
  ) +
  theme_minimal(
    base_family = "Times New Roman",
    base_size = 14
  ) +
  theme(
    legend.position = c(0.15, 0.9),
    legend.title = element_blank(),
    panel.grid = element_blank(),
    legend.background = element_rect(
      fill = "white",
      color = "black"
    ),
    axis.line = element_line(
      color = "black"
    ),
    axis.ticks = element_line(
      color = "black"
    ),
    axis.text = element_text(
      color = "black"
    ),
    plot.title = element_text(
      hjust = 0.5,
      size = 16,
      face = "bold"
    )
  )

## ---- Combine and save -----------------------------------------------

combined_plot <- plot_maltreated +
  plot_nonmaltreated +
  patchwork::plot_layout(ncol = 2)

combined_plot

ggsave(
  filename = publication_file(
    figure_dir,
    "Figure_1_hurt_proneness_by_age_gender_maltreatment.png"
  ),
  plot = combined_plot,
  width = 16,
  height = 6,
  units = "in",
  dpi = 600
)

ggsave(
  filename = publication_file(
    figure_dir,
    "Figure_1_hurt_proneness_by_age_gender_maltreatment.tiff"
  ),
  plot = combined_plot,
  width = 16,
  height = 6,
  units = "in",
  dpi = 600,
  compression = "lzw"
)
## ---- Figure 2: adjusted HPS-SDQ curves by maltreatment ----------------
# Figure 2: adjusted model predictions with observed points and 95% confidence bands.
# Verified v04 outputs serve as the numerical/graphical reference for v05.
# Marginal standardization: average predicted outcome over the observed
# age, gender, and caregiver-education distribution in the SDQ analysis sample.
figure2_covariates <- hf_model_sdq[, c("age_c", "gender", "education")]
figure2_beta <- coef(outcome_model_quadratic_c)
figure2_vcov <- vcov(outcome_model_quadratic_c)
figure2_crit <- qt(.975, df.residual(outcome_model_quadratic_c))

figure2_data <- dplyr::bind_rows(lapply(levels(hf_model_sdq$MAL), function(group) {
  observed_hps <- hf_model_sdq$hps_comb[hf_model_sdq$MAL == group]
  hps_grid <- seq(min(observed_hps), max(observed_hps), length.out = 100)
  dplyr::bind_rows(lapply(hps_grid, function(hps_score) {
    newdata <- figure2_covariates
    newdata$MAL <- factor(group, levels = levels(hf_model_sdq$MAL))
    newdata$hps_c <- hps_score - hps_center
    X <- model.matrix(
      delete.response(terms(outcome_model_quadratic_c)),
      data = newdata,
      contrasts.arg = outcome_model_quadratic_c$contrasts,
      xlev = outcome_model_quadratic_c$xlevels
    )
    xbar <- colMeans(X[, names(figure2_beta), drop = FALSE])
    fit <- sum(xbar * figure2_beta)
    se <- sqrt(drop(t(xbar) %*% figure2_vcov %*% xbar))
    data.frame(
      MAL = group, hps_comb = hps_score,
      predicted = fit,
      lower = fit - figure2_crit * se,
      upper = fit + figure2_crit * se
    )
  }))
}))
figure2_data$MAL <- factor(figure2_data$MAL, levels = levels(hf_model_sdq$MAL))

figure2 <- ggplot2::ggplot() +
  ggplot2::geom_point(
    data = hf_model_sdq,
    ggplot2::aes(x = hps_comb, y = sdq_ges),
    color = "grey55", alpha = .25, size = 1.2
  ) +
  ggplot2::geom_ribbon(
    data = figure2_data,
    ggplot2::aes(x = hps_comb, ymin = lower, ymax = upper),
    fill = "grey65", alpha = .25
  ) +
  ggplot2::geom_line(
    data = figure2_data,
    ggplot2::aes(x = hps_comb, y = predicted),
    color = "#276A91", linewidth = 1
  ) +
  ggplot2::facet_wrap(~ MAL) +
  ggplot2::labs(
    x = "Hurt-proneness score",
    y = "Psychiatric symptoms"
  ) + figure_theme

# Files are versioned, and existing figures are never overwritten.
ggplot2::ggsave(
  filename = publication_file(
    figure_dir,
    "Figure_2_hps_sdq_by_maltreatment.png"
  ),
  plot = figure2,
  width = 7.2, height = 4.2, units = "in", dpi = 600
)

ggplot2::ggsave(
  filename = publication_file(
    figure_dir,
    "Figure_2_hps_sdq_by_maltreatment.tiff"
  ),
  plot = figure2,
  width = 7.2, height = 4.2, units = "in", dpi = 600,
  compression = "lzw"
)


anova(mod2, mod3)

anova(
  outcome_model_linear_c,
  outcome_model_quadratic_c
)

anova(
  outcome_model_quadratic_c,
  outcome_model_quadratic_by_mal
)


