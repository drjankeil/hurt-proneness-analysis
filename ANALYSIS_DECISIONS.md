# Analysis choices implemented in source code

This document reports how the supplied R scripts actually calculate variables and fit models. It is not a substitute for the paper's complete Methods section. See the named scripts for exact implementations.

## Maltreatment classification

`source_1_maltreatment_status` through `source_6_maltreatment_status` are joined to the main participant file by matching ID fields. `MAL` is **maltreated** if any observed source flag equals 1; **non-maltreated** if at least one source is observed and none equals 1. If all six flags are missing, maltreatment status is missing and the record is excluded. Source statuses other than 1 are treated as non-positive by the present code; the real coding and validity of source status values must be confirmed by the authorized data custodian. The script asserts one row per retained ID after merging.

## Hurt-proneness composite

Seven `hurt_item_XX` variables and four `hurt_affect_item_XX` variables form the 11-item composite. Hurt items **03, 04, 06, 07** are reverse scored with `6 - response`. At least **9 of 11** valid responses are required. The composite is `rowMeans(valid responses) * 11`; thus scores are *prorated* rather than simply summed when 1–2 items are missing. See `01_data_preparation.R` and the study manuscript for scale provenance.

## SDQ composite

For each reporter, 25 item responses are regrouped into the four difficulty subscales (emotional, conduct, hyperactivity, peer) and prosocial behaviour. Reverse-coded item positions are **7, 11, 14, 21, 25** (SDQ item order), with `2 - response`. Each 5-item subscale requires **at least three valid items**; scoring uses `floor(rowMean(valid items) * 5 + 0.5)`. The model outcome `sdq_ges` is the unweighted *mean of eight subscale scores*: four youth and four first-caregiver difficulty subscales. All eight subscales must be observed (no missing subscale). The secondary-caregiver data are scored for descriptive checks but **not included** in the primary multi-informant outcome.

## Demographics and samples

- `age`: assessment date minus a birth date constructed as the **first day of the recorded birth month**, divided by 365.25 days. This is an age approximation, not an exact birth-day age.
- `age_c`: `age - 18`; `age_y`: completed age (floor).
- `gender`: original reported code 1 = male, 2 = female, otherwise missing. The analysis uses a *binary* measure, not a claim that gender has only two categories. Male is the regression reference.
- `education`: caregiver education code 4 = higher, 0–3 = below higher, otherwise missing. Higher is the reference.
- `hf`: all records with a valid `MAL` and a calculated 11-item composite; reference run **N=257**.
- `hf_model`: complete cases for HPS, maltreatment, age, gender and caregiver education; reference run **N=241**.
- `hf_model_sdq`: above plus complete SDQ outcome; reference run **N=230**.

## Models and inference

- Model 1: non-maltreated `hps_comb ~ age_c + gender + education`.
- Model 2: full sample `hps_comb ~ MAL + age_c + gender + education`.
- Exploratory model 3: `hps_comb ~ MAL * (age_c + gender) + education`.
- Outcome model 4: `sdq_ges ~ hps_c + I(hps_c^2) + MAL + age_c + gender + education` with `hps_c` centered at the SDQ analysis-sample mean.
- Additional diagnostics compare linear vs quadratic models, check the maltreatment interactions, robust standard errors, and leave-one-out stability.
- Exploratory bootstrap mediation/indirect-association analyses are cross-sectional for the relevant mediator/outcome observations and **must not be interpreted as establishing causal mediation**. The output may use established terminology (ACME/ADE) from the software; the scientific interpretation remains noncausal.

Fixed seeds are set in `02_statistical_analyses.R`; find them there for the exact bootstrap routines. The presentation includes Holm-adjusted contrasts. See the manuscript for preplanned vs exploratory distinctions and the limitations of selective missingness/cross-sectional assessment.
