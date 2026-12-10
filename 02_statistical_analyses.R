# ------------------------------------------------------------------------
# ---------------- ANALYSES ----------------------------------------------
# ------------------------------------------------------------------------
## ---- Sociodemographics: Maltreatment Status ---------------------

### Sample size by maltreatment status
table(hf$MAL)
round(prop.table(table(hf$MAL)) * 100, 1)  # percentages

## ---- Sociodemographics: Age ------------------------------------------

# Overall age description
hf %>%
  summarise(
    n = sum(!is.na(age)),
    missing = sum(is.na(age)),
    mean_age = mean(age, na.rm = TRUE),
    sd_age = sd(age, na.rm = TRUE),
    min_age = min(age, na.rm = TRUE),
    max_age = max(age, na.rm = TRUE)
  )

# Age description by maltreatment status
hf %>%
  group_by(MAL) %>%
  summarise(
    n = sum(!is.na(age)),
    missing = sum(is.na(age)),
    mean_age = mean(age, na.rm = TRUE),
    sd_age = sd(age, na.rm = TRUE),
    min_age = min(age, na.rm = TRUE),
    max_age = max(age, na.rm = TRUE),
    .groups = "drop"
  )

# Compare mean age between maltreatment groups
t.test(
  age ~ MAL,
  data = hf
)

## ---- Sociodemographics: Gender -----------------------------------

# Frequency tables
table(hf$gender)
table(hf$gender[hf$MAL == "non-maltreated"])
table(hf$gender[hf$MAL == "maltreated"])

# Percentages
round(prop.table(table(hf$gender)) * 100, 1)
round(prop.table(table(hf$gender[hf$MAL == "non-maltreated"])) * 100, 1)
round(prop.table(table(hf$gender[hf$MAL == "maltreated"])) * 100, 1)

# Chi-square test for association between gender and maltreatment
chisq.test(hf$gender, hf$MAL)

## ---- Sociodemographics: Household net income --------------------

# Median household net income
median(hf$household_income_code, na.rm = TRUE)
median(hf$household_income_code[hf$MAL == "non-maltreated"], na.rm = TRUE)
median(hf$household_income_code[hf$MAL == "maltreated"], na.rm = TRUE)

# Wilcoxon rank-sum test
wilcox.test(household_income_code ~ MAL, data = hf)

# Exact Wilcoxon test (coin package)
coin::wilcox_test(as.numeric(household_income_code) ~ as.factor(MAL),
                  data = hf, distribution = "exact")

## ---- Sociodemographics: Education -----------------------------------

# Overall distribution, including missing values
table(
  hf$education,
  useNA = "ifany"
)

# Frequencies and percentages among participants with valid education data
education_overall <- table(hf$education)

cbind(
  n = education_overall,
  percent = round(
    100 * prop.table(education_overall),
    1
  )
)

# Education by maltreatment status
education_by_mal <- table(
  hf$MAL,
  hf$education
)

# Frequencies, including margins
addmargins(education_by_mal)

# Row percentages within maltreatment groups
round(
  100 * prop.table(
    education_by_mal,
    margin = 1
  ),
  1
)

# Compare education categories between maltreatment groups
fisher.test(education_by_mal)

# Missing education data by maltreatment status
table(
  hf$MAL,
  is.na(hf$education)
)

## ---- SDQ Subscales -----------------------------------------

sdq_vars <- list(
  Youth   = c("semotion", "sconduct", "shyper", "speer"),
  Caregiver1 = c("pemotion", "pconduct", "phyper", "ppeer")
)

sdq_labels <- c("Emotional", "Conduct", "Hyperactivity", "Peer")

# Loop through reporters and subscales
for(reporter in names(sdq_vars)) {
  cat("\n### Reporter:", reporter, "###\n")
  
  for(i in seq_along(sdq_labels)) {
    var <- sdq_vars[[reporter]][i]
    label <- sdq_labels[i]
    
    cat("\n####", label, "####\n")
    
    # Means
    cat("Mean (total):", round(mean(hf[[var]], na.rm = TRUE), 1), "\n")
    cat("Mean (non-maltreated):", round(mean(hf[[var]][hf$MAL=="non-maltreated"], na.rm=TRUE),1), "\n")
    cat("Mean (maltreated):", round(mean(hf[[var]][hf$MAL=="maltreated"], na.rm=TRUE),1), "\n")
    
    # SDs
    cat("SD (total):", round(sd(hf[[var]], na.rm = TRUE), 1), "\n")
    cat("SD (non-maltreated):", round(sd(hf[[var]][hf$MAL=="non-maltreated"], na.rm=TRUE),1), "\n")
    cat("SD (maltreated):", round(sd(hf[[var]][hf$MAL=="maltreated"], na.rm=TRUE),1), "\n")
    
    # t-test
    print(t.test(hf[[var]] ~ hf$MAL))
  }
}

## ---- Descriptive HPS results by age, gender, and maltreatment -------

# Descriptive hurt-proneness scores by completed age,
# gender, and maltreatment status
hps_age_gender_descriptives <- hf %>%
  group_by(
    MAL,
    age_y,
    gender
  ) %>%
  summarise(
    n = sum(!is.na(hps_comb)),
    mean_hps = mean(hps_comb, na.rm = TRUE),
    sd_hps = sd(hps_comb, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(
    MAL,
    age_y,
    gender
  )

hps_age_gender_descriptives


## ---- Bivariate correlations ----------------------------------------

# Use the complete analysis sample for analyses involving the SDQ
hf_corr <- hf_model_sdq %>%
  transmute(
    hurt_proneness = hps_comb,
    psychopathology = sdq_ges,
    age = age,
    
    # Binary coding:
    # 0 = male, 1 = female
    female = if_else(
      gender == "FEMALE",
      1,
      0
    ),
    
    # 0 = non-maltreated, 1 = maltreated
    maltreated = if_else(
      MAL == "maltreated",
      1,
      0
    ),
    
    # 0 = higher education, 1 = below higher education
    below_higher_education = if_else(
      education == "below_higher",
      1,
      0
    )
  )

# Verify that the correlation sample is complete
stopifnot(
  nrow(hf_corr) == nrow(hf_model_sdq),
  all(complete.cases(hf_corr))
)

nrow(hf_corr)

# Descriptive statistics for variables in the correlation matrix
psych::describe(hf_corr)[
  ,
  c("n", "mean", "sd", "min", "max")
]

# Pearson correlations
# For continuous–binary associations, these correspond to
# point-biserial correlations; for two binary variables, to phi.
correlation_results <- Hmisc::rcorr(
  as.matrix(hf_corr),
  type = "pearson"
)

# Number of observations
correlation_results$n

# Correlation coefficients
round(
  correlation_results$r,
  2
)

# Corresponding p-values
round(
  correlation_results$P,
  3
)

## ---- STEP 3: HPS regression models ----------------------------------

# Explicit analysis sample for non-maltreated participants
hf_model_nonmal <- hf_model %>%
  filter(MAL == "non-maltreated")

# Primary models
mod1 <- lm(
  hps_comb ~ age_c + gender + education,
  data = hf_model_nonmal,
  na.action = na.fail
)

mod2 <- lm(
  hps_comb ~ MAL + age_c + gender + education,
  data = hf_model,
  na.action = na.fail
)

hps_models <- list(
  mod1_nonmaltreated = mod1,
  mod2_full_sample = mod2
)

stopifnot(
  nobs(mod1) == nrow(hf_model_nonmal),
  nobs(mod2) == nrow(hf_model)
)

## ---- Check functional form of age ----------------------------------

check_age_form <- function(model) {
  
  quadratic_model <- update(
    model,
    . ~ . + I(age_c^2)
  )
  
  comparison <- anova(model, quadratic_model)
  
  data.frame(
    n = nobs(model),
    quadratic_F = comparison$F[2],
    quadratic_p = comparison$`Pr(>F)`[2],
    AIC_linear = AIC(model),
    AIC_quadratic = AIC(quadratic_model),
    delta_AIC = AIC(quadratic_model) - AIC(model)
  )
}

age_form_results <- bind_rows(
  lapply(hps_models, check_age_form),
  .id = "model"
)

age_form_results %>%
  mutate(across(where(is.numeric), ~ round(.x, 3)))


## ---- Numerical model diagnostics -----------------------------------

diagnose_lm <- function(model) {
  
  n <- nobs(model)
  p <- length(coef(model))
  
  studentized <- rstudent(model)
  cooks <- cooks.distance(model)
  leverage <- hatvalues(model)
  residual_description <- psych::describe(residuals(model))
  
  data.frame(
    n = n,
    max_abs_studentized = max(abs(studentized)),
    n_abs_studentized_gt_3 = sum(abs(studentized) > 3),
    max_cooks_distance = max(cooks),
    n_cooks_gt_4_over_n = sum(cooks > 4 / n),
    max_leverage = max(leverage),
    n_leverage_gt_2p_over_n = sum(leverage > 2 * p / n),
    residual_skew = residual_description$skew,
    residual_kurtosis = residual_description$kurtosis
  )
}

diagnostic_results <- bind_rows(
  lapply(hps_models, diagnose_lm),
  .id = "model"
)

diagnostic_results %>%
  mutate(across(where(is.numeric), ~ round(.x, 3)))

# Homoscedasticity
lapply(hps_models, car::ncvTest)

# Multicollinearity
lapply(hps_models, car::vif)


## ---- Influence on individual coefficients ---------------------------

dfbeta_summary <- function(model) {
  
  threshold <- 2 / sqrt(nobs(model))
  values <- abs(dfbetas(model))
  
  data.frame(
    coefficient = colnames(values),
    max_abs_dfbeta = apply(values, 2, max, na.rm = TRUE),
    n_above_threshold = colSums(values > threshold, na.rm = TRUE),
    threshold = threshold,
    row.names = NULL
  )
}

dfbeta_results <- bind_rows(
  lapply(hps_models, dfbeta_summary),
  .id = "model"
)

dfbeta_results %>%
  mutate(across(where(is.numeric), ~ round(.x, 3)))


## ---- Regression results ---------------------------------------------

extract_lm_results <- function(model) {
  
  coefficient_table <- summary(model)$coefficients
  confidence_intervals <- confint(model)
  
  data.frame(
    term = rownames(coefficient_table),
    B = coefficient_table[, "Estimate"],
    SE = coefficient_table[, "Std. Error"],
    CI_low = confidence_intervals[, 1],
    CI_high = confidence_intervals[, 2],
    t = coefficient_table[, "t value"],
    p = coefficient_table[, "Pr(>|t|)"],
    row.names = NULL
  )
}

hps_regression_results <- bind_rows(
  lapply(hps_models, extract_lm_results),
  .id = "model"
)

# Formatted coefficient table
hps_regression_results %>%
  mutate(
    across(c(B, SE, CI_low, CI_high, t), ~ round(.x, 2)),
    p = ifelse(p < .001, "< .001", sprintf("%.3f", p))
  )

## ---- Exploratory moderation model -----------------------------------

# Check cell sizes
table(
  hf_model$MAL,
  hf_model$gender
)

# Check age overlap between groups
hf_model %>%
  group_by(MAL, gender) %>%
  summarise(
    n = n(),
    mean_age = mean(age),
    sd_age = sd(age),
    min_age = min(age),
    max_age = max(age),
    .groups = "drop"
  )

# Interaction model
mod3 <- lm(
  hps_comb ~ MAL * (age_c + gender) + education,
  data = hf_model,
  na.action = na.fail
)

stopifnot(nobs(mod3) == nobs(mod2))

# Joint test of both interaction terms
anova(mod2, mod3)

# Information-criterion comparison
AIC(mod2, mod3)

# Individual interaction estimates
summary(mod3)
confint(mod3)


# Dependent Variable: Psychiatric symptoms 
mod4 <- lm (sdq_ges ~ hps_comb + MAL + age_c + gender + education,
            data = hf_model_sdq,
            na.action = na.fail
)
summary (mod4)

## ---- Simple effects for interaction model ---------------------------

lm_contrast <- function(model, weights, label) {
  
  coefficients <- coef(model)
  covariance_matrix <- vcov(model)
  
  contrast <- setNames(
    rep(0, length(coefficients)),
    names(coefficients)
  )
  
  stopifnot(all(names(weights) %in% names(coefficients)))
  contrast[names(weights)] <- weights
  
  estimate <- sum(contrast * coefficients)
  SE <- sqrt(
    drop(t(contrast) %*% covariance_matrix %*% contrast)
  )
  
  df <- df.residual(model)
  t_value <- estimate / SE
  p_value <- 2 * pt(-abs(t_value), df = df)
  critical_value <- qt(.975, df = df)
  
  data.frame(
    effect = label,
    B = estimate,
    SE = SE,
    CI_low = estimate - critical_value * SE,
    CI_high = estimate + critical_value * SE,
    t = t_value,
    p = p_value
  )
}

simple_effects_mod3 <- bind_rows(
  
  lm_contrast(
    mod3,
    c(age_c = 1),
    "Age slope: non-maltreated"
  ),
  
  lm_contrast(
    mod3,
    c(
      age_c = 1,
      "MALmaltreated:age_c" = 1
    ),
    "Age slope: maltreated"
  ),
  
  lm_contrast(
    mod3,
    c(genderFEMALE = 1),
    "Female–male difference: non-maltreated"
  ),
  
  lm_contrast(
    mod3,
    c(
      genderFEMALE = 1,
      "MALmaltreated:genderFEMALE" = 1
    ),
    "Female–male difference: maltreated"
  ),
  
  lm_contrast(
    mod3,
    c(MALmaltreated = 1),
    "Maltreatment difference: males at age 18"
  ),
  
  lm_contrast(
    mod3,
    c(
      MALmaltreated = 1,
      "MALmaltreated:genderFEMALE" = 1
    ),
    "Maltreatment difference: females at age 18"
  )
)

simple_effects_mod3 %>%
  mutate(
    across(c(B, SE, CI_low, CI_high, t), ~ round(.x, 2)),
    p = format_p(p)
  )

## ---- Model fit -------------------------------------------------------

extract_model_fit <- function(model) {
  
  model_summary <- summary(model)
  f_statistic <- model_summary$fstatistic
  
  data.frame(
    n = nobs(model),
    R2 = model_summary$r.squared,
    adjusted_R2 = model_summary$adj.r.squared,
    F = unname(f_statistic["value"]),
    df1 = unname(f_statistic["numdf"]),
    df2 = unname(f_statistic["dendf"]),
    p = pf(
      f_statistic["value"],
      f_statistic["numdf"],
      f_statistic["dendf"],
      lower.tail = FALSE
    )
  )
}

hps_model_fit <- bind_rows(
  lapply(hps_models, extract_model_fit),
  .id = "model"
)

hps_model_fit %>%
  mutate(across(where(is.numeric), ~ round(.x, 3)))

## ---- Final psychopathology outcome models -------------------------------

# Center HPS at its mean in the SDQ analysis sample
hps_center <- mean(hf_model_sdq$hps_comb)

hf_model_sdq <- hf_model_sdq %>%
  mutate(
    hps_c = hps_comb - hps_center
  )

# Linear reference model
outcome_model_linear_c <- lm(
  sdq_ges ~ hps_c + MAL + age_c + gender + education,
  data = hf_model_sdq,
  na.action = na.fail
)

# Quadratic outcome model
outcome_model_quadratic_c <- lm(
  sdq_ges ~ hps_c + I(hps_c^2) +
    MAL + age_c + gender + education,
  data = hf_model_sdq,
  na.action = na.fail
)

anova(
  outcome_model_linear_c,
  outcome_model_quadratic_c
)

AIC(
  outcome_model_linear_c,
  outcome_model_quadratic_c
)
BIC (outcome_model_linear_c,
     outcome_model_quadratic_c
     )

summary(outcome_model_quadratic_c)
confint(outcome_model_quadratic_c)

# Determine whether the turning point lies within the observed HPS range
quadratic_coefficients <- coef(outcome_model_quadratic_c)

turning_point_c <- -quadratic_coefficients["hps_c"] /
  (2 * quadratic_coefficients["I(hps_c^2)"])

turning_point_original <- turning_point_c + hps_center

c(
  HPS_center = hps_center,
  turning_point = turning_point_original,
  observed_min = min(hf_model_sdq$hps_comb),
  observed_max = max(hf_model_sdq$hps_comb)
)

## ---- Does the nonlinear HPS–SDQ association differ by MAL? --------

outcome_model_quadratic_by_mal <- lm(
  sdq_ges ~ MAL * (hps_c + I(hps_c^2)) +
    age_c + gender + education,
  data = hf_model_sdq,
  na.action = na.fail
)

stopifnot(
  nobs(outcome_model_quadratic_c) ==
    nobs(outcome_model_quadratic_by_mal)
)

# Joint test of MAL × HPS and MAL × HPS²
anova(
  outcome_model_quadratic_c,
  outcome_model_quadratic_by_mal
)

AIC(
  outcome_model_quadratic_c,
  outcome_model_quadratic_by_mal
)

# Individual interaction coefficients
interaction_terms <- grep(
  ":",
  rownames(summary(outcome_model_quadratic_by_mal)$coefficients),
  value = TRUE
)

summary(outcome_model_quadratic_by_mal)$coefficients[
  interaction_terms,
  ,
  drop = FALSE
]

confint(outcome_model_quadratic_by_mal)[
  interaction_terms,
  ,
  drop = FALSE
]

## ---- Diagnostics: final quadratic outcome model -------------------

diagnose_lm(outcome_model_quadratic_c)

# Homoscedasticity
car::ncvTest(outcome_model_quadratic_c)

# Multicollinearity, including the centered polynomial terms
car::vif(outcome_model_quadratic_c)

# Influence on individual coefficients
dfbeta_summary(outcome_model_quadratic_c)


## ---- Robust inference for quadratic outcome model -----------------

quadratic_hc3 <- lmtest::coeftest(
  outcome_model_quadratic_c,
  vcov. = sandwich::vcovHC(
    outcome_model_quadratic_c,
    type = "HC3"
  )
)

quadratic_hc3[
  c(
    "hps_c",
    "I(hps_c^2)",
    "MALmaltreated"
  ),
  ,
  drop = FALSE
]

## ---- Leave-one-out stability of quadratic term --------------------

quadratic_term <- "I(hps_c^2)"

loo_quadratic <- t(
  vapply(
    seq_len(nrow(hf_model_sdq)),
    function(i) {
      
      model_i <- update(
        outcome_model_quadratic_c,
        data = hf_model_sdq[-i, , drop = FALSE]
      )
      
      coefficient_i <- summary(model_i)$coefficients[
        quadratic_term,
        ,
        drop = TRUE
      ]
      
      c(
        B = unname(coefficient_i["Estimate"]),
        p = unname(coefficient_i["Pr(>|t|)"])
      )
    },
    FUN.VALUE = c(B = 0, p = 0)
  )
)

data.frame(
  full_sample_B =
    unname(coef(outcome_model_quadratic_c)[quadratic_term]),
  
  minimum_leave_one_out_B =
    min(loo_quadratic[, "B"]),
  
  maximum_leave_one_out_B =
    max(loo_quadratic[, "B"]),
  
  all_estimates_positive =
    all(loo_quadratic[, "B"] > 0),
  
  significant_models =
    sum(loo_quadratic[, "p"] < .05),
  
  total_models =
    nrow(loo_quadratic),
  
  maximum_p =
    max(loo_quadratic[, "p"])
)



## ---- Nonlinear indirect association --------------------------------

# Additive mediator reference model
mediator_model_additive_c <- lm(
  hps_c ~ MAL + age_c + gender + education,
  data = hf_model_sdq,
  na.action = na.fail
)

# Final mediator model with moderation by age and gender
mediator_model_c <- lm(
  hps_c ~ MAL * (age_c + gender) + education,
  data = hf_model_sdq,
  na.action = na.fail
)

# Ensure that all final models use the same participants
stopifnot(
  nobs(mediator_model_additive_c) == nrow(hf_model_sdq),
  nobs(mediator_model_c) == nrow(hf_model_sdq),
  nobs(outcome_model_quadratic_c) == nrow(hf_model_sdq),
  
  identical(
    rownames(model.frame(mediator_model_c)),
    rownames(model.frame(outcome_model_quadratic_c))
  )
)

# Test whether the two interaction terms jointly improve the mediator model
anova(
  mediator_model_additive_c,
  mediator_model_c
)

AIC(
  mediator_model_additive_c,
  mediator_model_c
)

# Individual interaction coefficients
mediator_interaction_terms <- c(
  "MALmaltreated:age_c",
  "MALmaltreated:genderFEMALE"
)

summary(mediator_model_c)$coefficients[
  mediator_interaction_terms,
  ,
  drop = FALSE
]

confint(mediator_model_c)[
  mediator_interaction_terms,
  ,
  drop = FALSE
]

## ---- Diagnostics: interaction models -------------------------------

interaction_models <- list(
  moderation_model_full_sample = mod3,
  mediator_model_sdq_sample = mediator_model_c
)

# Residuals, outliers, Cook's distance, and leverage
interaction_diagnostics <- bind_rows(
  lapply(
    interaction_models,
    diagnose_lm
  ),
  .id = "model"
)

interaction_diagnostics %>%
  mutate(
    across(
      where(is.numeric),
      ~ round(.x, 3)
    )
  )

# Homoscedasticity
interaction_ncv_results <- lapply(
  interaction_models,
  car::ncvTest
)

interaction_ncv_results

# Multicollinearity for models containing interaction terms
interaction_vif_results <- lapply(
  interaction_models,
  function(model) {
    car::vif(
      model,
      type = "predictor"
    )
  }
)

interaction_vif_results

# Influence on individual coefficients
interaction_dfbeta_results <- bind_rows(
  lapply(
    interaction_models,
    dfbeta_summary
  ),
  .id = "model"
)

interaction_dfbeta_results %>%
  mutate(
    across(
      where(is.numeric),
      ~ round(.x, 3)
    )
  )

# HC3-robust sensitivity analysis
interaction_hc3_results <- lapply(
  interaction_models,
  function(model) {
    lmtest::coeftest(
      model,
      vcov. = sandwich::vcovHC(
        model,
        type = "HC3"
      )
    )
  }
)

# Display only the two maltreatment interaction terms
interaction_hc3_terms <- lapply(
  interaction_hc3_results,
  function(result) {
    result[
      grep(
        "MALmaltreated:",
        rownames(result),
        fixed = TRUE
      ),
      ,
      drop = FALSE
    ]
  }
)

interaction_hc3_terms

# Exploratory nonlinear indirect association
set.seed(20260824)

indirect_quadratic_average <- mediation::mediate(
  model.m = mediator_model_c,
  model.y = outcome_model_quadratic_c,
  treat = "MAL",
  mediator = "hps_c",
  control.value = "non-maltreated",
  treat.value = "maltreated",
  boot = TRUE,
  boot.ci.type = "perc",
  sims = 5000,
  dropobs = FALSE
)

summary(indirect_quadratic_average)

## ---- Moderation of nonlinear indirect association -----------------

# Gender difference in the indirect association
set.seed(20260825)

indirect_quadratic_gender_difference <-
  mediation::test.modmed(
    indirect_quadratic_average,
    covariates.1 = list(gender = "MALE"),
    covariates.2 = list(gender = "FEMALE"),
    sims = 5000
  )

indirect_quadratic_gender_difference


# Representative younger and older ages: 25th and 75th percentiles
age_points <- quantile(
  hf_model_sdq$age,
  probs = c(.25, .75),
  names = FALSE
)

names(age_points) <- c("younger", "older")

age_c_points <- age_points - 18

age_points
age_c_points


# Age difference in the indirect association
set.seed(20260826)

indirect_quadratic_age_difference <-
  mediation::test.modmed(
    indirect_quadratic_average,
    covariates.1 = list(
      age_c = unname(age_c_points["younger"])
    ),
    covariates.2 = list(
      age_c = unname(age_c_points["older"])
    ),
    sims = 5000
  )

indirect_quadratic_age_difference

## ---- Holm correction for moderated indirect associations ------------

extract_modmed_acme <- function(object, moderator_label) {
  
  acme_test <- object[[1]]
  
  # Verify that the first test concerns the indirect association
  stopifnot(
    inherits(acme_test, "htest"),
    grepl(
      "ACME",
      acme_test$method,
      fixed = TRUE
    )
  )
  
  data.frame(
    moderator = moderator_label,
    difference = unname(acme_test$statistic),
    CI_low = unname(acme_test$conf.int[1]),
    CI_high = unname(acme_test$conf.int[2]),
    p_raw = unname(acme_test$p.value),
    row.names = NULL
  )
}

moderated_indirect_results <- bind_rows(
  extract_modmed_acme(
    indirect_quadratic_gender_difference,
    "Gender: male minus female"
  ),
  extract_modmed_acme(
    indirect_quadratic_age_difference,
    "Age: 25th minus 75th percentile"
  )
) %>%
  mutate(
    p_holm = p.adjust(
      p_raw,
      method = "holm"
    )
  )

# Full-precision results used for publication tables
moderated_indirect_results

# Formatted display
moderated_indirect_results %>%
  mutate(
    across(
      c(difference, CI_low, CI_high),
      ~ round(.x, 3)
    ),
    p_raw = format_p(p_raw),
    p_holm = format_p(p_holm)
  )

## ---- Gender-specific indirect associations ------------------------

run_gender_indirect <- function(gender_value, seed) {
  
  set.seed(seed)
  
  mediation::mediate(
    model.m = mediator_model_c,
    model.y = outcome_model_quadratic_c,
    treat = "MAL",
    mediator = "hps_c",
    control.value = "non-maltreated",
    treat.value = "maltreated",
    covariates = list(
      gender = gender_value
    ),
    boot = TRUE,
    boot.ci.type = "perc",
    sims = 5000,
    dropobs = FALSE
  )
}

indirect_male <- run_gender_indirect(
  gender_value = "MALE",
  seed = 20260827
)

indirect_female <- run_gender_indirect(
  gender_value = "FEMALE",
  seed = 20260828
)

summary(indirect_male)
summary(indirect_female)


# ------------------------------------------------------------------------
# ---------------- PUBLICATION TABLES AND FIGURES -----------------------
# ------------------------------------------------------------------------

