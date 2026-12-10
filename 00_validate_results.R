# Verification against the manuscript's previously reported numerical results.
# Uses aggregated model coefficients only. No person-level output is written.
# Warning: this is a lightweight consistency test, not full independent replication.
validation <- data.frame(
  quantity = c("HPS sample N", "HPS model N", "SDQ model N", "No-MAL Model 1 female B",
               "Model 2 maltreatment B", "Model 3 MAL x female B",
               "Outcome HPS linear B", "Outcome HPS squared B", "Outcome MAL B"),
  observed = c(nrow(hf), nrow(hf_model), nrow(hf_model_sdq),
               unname(coef(mod1)["genderFEMALE"]),
               unname(coef(mod2)["MALmaltreated"]),
               unname(coef(mod3)["MALmaltreated:genderFEMALE"]),
               unname(coef(outcome_model_quadratic_c)["hps_c"]),
               unname(coef(outcome_model_quadratic_c)["I(hps_c^2)"]),
               unname(coef(outcome_model_quadratic_c)["MALmaltreated"])),
  expected = c(257, 241, 230, 4.81, 2.69, 3.64, 0.09, 0.002, 0.33),
  tolerance = c(0, 0, 0, 0.06, 0.06, 0.06, 0.03, 0.002, 0.06)
)
validation$pass <- !is.na(validation$observed) &
                   abs(validation$observed - validation$expected) <= validation$tolerance
report_file <- file.path(project_dir, paste0("validation_report__", release_tag, ".txt"))
writeLines(c("Published-result consistency check (aggregated statistics only)",
             capture.output(print(validation, row.names = FALSE)),
             "Differences can arise if source data have changed. No adjustments were made to results."),
           report_file, useBytes = TRUE)
print(validation, row.names = FALSE)
if (!all(validation$pass)) {
  stop("RESULTS VERIFICATION FAILED; outputs were not exported. See: ", report_file)
}
message("Key published statistical results verified against expected rounded values.")
