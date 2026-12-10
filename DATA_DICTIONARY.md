# Public neutral input schema and principal derived variables

This document specifies **only the names consumed by the public scripts**. It does **not** contain the source-to-neutral dictionary, internal export names or any participant-level observations. The analysis requires authorized access to seven workbooks; neutral names can be provided directly by the data steward or applied in memory using a private `column_rename_map` outside this repository.

## Input files

| Workbook role | Columns required (public names) | Role |
|---|---|---|
| Main (`main`) | `main_participant_id` and the demographic, SDQ and hurt-item fields listed below | Participant-level measures |
| Status 1 (`mi1`) | `source_1_participant_id`, `source_1_maltreatment_status` | Maltreatment source flag |
| Status 2 (`mi2`) | `source_2_participant_id`, `source_2_maltreatment_status` | Maltreatment source flag |
| Status 3 (`mi3`) | `source_3_participant_id`, `source_3_maltreatment_status` | Maltreatment source flag |
| Status 4 (`mc1`) | `source_4_participant_id`, `source_4_maltreatment_status` | Maltreatment source flag |
| Status 5 (`mc3`) | `source_5_participant_id`, `source_5_maltreatment_status` | Maltreatment source flag |
| Status 6 (`ci3`) | `source_6_participant_id`, `source_6_maltreatment_status` | Maltreatment source flag |

## Main file columns

| Neutral variable(s) | Expected coding / use |
|---|---|
| `main_participant_id` | Record linkage key, not distributed in this repository. Must agree with keys in source files; used to enforce uniqueness. **Do not publish individual IDs.** |
| `reported_gender_code` | 1 male, 2 female, all other codes treated as missing by this analysis. |
| `birth_year_month` | A year/month field parsed by `paste0(value, "01")` with the `"%Y%m%d"` format; approximate age only. |
| `assessment_date` | Date convertible via `as.Date()`. |
| `caregiver_education_code` | Code 4 = higher; codes 0,1,2,3 = below higher; other codes = missing. |
| `household_income_code` | Ordered source category used in sample descriptives and Wilcoxon comparisons; monetary category cut-points are not reconstructed from the public source alone. |
| `sdq_youth_01` … `sdq_youth_25` | Youth SDQ 25-item response set; item scoring assumes values 0–2 with missing values as `NA`. |
| `sdq_caregiver_01` … `sdq_caregiver_25` | First caregiver SDQ, same item order/scoring. |
| `sdq_second_caregiver_01` … `sdq_second_caregiver_25` | Second caregiver SDQ, scored for completeness/checks but excluded from `sdq_ges`. |
| `hurt_item_01` … `hurt_item_07` | Seven hurt-proneness items; indices 03/04/06/07 are reversed using `6 - response` (implies 1–5 coding). |
| `hurt_affect_item_01` … `hurt_affect_item_04` | Four hurt-affect items included untransformed in the composite. Confirm item response scale using the authorized questionnaire codebook. |

Each source-status value of **1** counts as positive. If no status source was observed for a participant, `MAL` remains missing. Do not infer the meaning of arbitrary non-1 source values beyond their treatment in this script.

## Important derived variables

| Variable | Definition |
|---|---|
| `participant_id` | Standardized linkage key, created in memory from seven source-specific ID columns; never exported as public data. |
| `MAL` | Factor: `non-maltreated` (reference) / `maltreated` (one or more positive source flags). |
| `gender` | Factor: `MALE` (reference), `FEMALE`. |
| `education` | Factor: `higher` (reference), `below_higher`. |
| `age` | Approximate years from recorded birth month and assessment date; days / 365.25. |
| `age_c` | Age centered at 18 years. |
| `hps_comb` | Prorated 11-item sum, at least nine nonmissing items. |
| `hps_n_valid` | Count of observed hurt-proneness items (of 11). |
| `semotion`, `sconduct`, `shyper`, `speer` | Four youth SDQ difficulty subscale scores, each 0–10. |
| `pemotion`, `pconduct`, `phyper`, `ppeer` | Corresponding first-caregiver subscale scores. |
| `sdq_ges` | Arithmetic mean of all eight difficulty subscales (youth + first caregiver), requiring all eight. |
| `hps_c` | Hurt-proneness score centered at its mean in SDQ model sample. |
| `hf`, `hf_model`, `hf_model_sdq` | Sequential analysis samples; reference run sample sizes: 257, 241, 230. |

## What the public schema cannot establish

The neutral names do not prove validity of the original raw-data codes. Only an authorized custodian can verify the specific original export schema, wave-level classification rules and questionnaire coding. The published code is not a substitute for the study's data management documentation or the underlying data-access approvals.
