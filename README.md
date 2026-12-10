# Hurt proneness: reproducible analysis scripts

**Status: v05 release candidate (2026-12-10).** Public-code-only package, pending an authorized v05 rerun, final code/data-governance approval and choice of software license/attribution. **Do not post publicly until these steps have been completed.**

This repository documents the data processing, measurement scoring, descriptive analyses, regressions, exploratory indirect-association bootstrap analyses, and creation of Tables 1–4 and Figures 1–2 for a study of hurt proneness, childhood maltreatment, and psychiatric symptoms in adolescence and young adulthood.

## Transparency and limits

The manuscript-associated code was previously executed successfully on **restricted original data** (local v02). A separate **neutral-name v04** run was also completed: all 9 published-result consistency checks passed with the same observed coefficients as v02. The v04 Table 1–4 output was supplied and inspected. **v05 contains documentation and carefully scoped cleanup changes but has not yet been rerun with the restricted data.** The nine automatic checks cover selected values, not every bootstrap draw or plotting detail.

This repository **does not contain** raw or derived participant-level data, identifying participant values, original internal field names, original spreadsheet filenames, a secret source-to-neutral mapping, or restricted network paths. A public visitor can inspect the complete analytic methodology, but cannot independently regenerate the reported numbers without authorized data and the associated schema adapter. This is **code transparency with restricted-data reproducibility**, not unrestricted computational reproducibility.

## Repository structure

| File | Purpose |
|---|---|
| `00_check_syntax.R` | Data-free R syntax check for all distributed `.R` scripts. |
| `00_check_repository_safety.R` | Heuristic pre-publication scan. A clean result is **not** a privacy certification. |
| `00_check_environment.R` | Check required packages, authorized inputs and safe/versioned output paths. |
| `00_run_all.R` | Run entire pipeline in sequence. |
| `00_validate_results.R` | Check 9 reference summary measures/model coefficients with explicit tolerances. |
| `01_data_preparation.R` | Import, schema normalization, group classification, scale scoring and sample definition. |
| `02_statistical_analyses.R` | Descriptive tests, correlation, regression, robustness and bootstrap analyses. |
| `03_tables_and_figures.R` | Export Tables 1–4 and Figures 1–2. |
| `config_local.R.example` | **Non-sensitive template** only; never commit a filled-in private config. |
| `DATA_DICTIONARY.md`, `ANALYSIS_DECISIONS.md` | Public neutral data schema and exact analysis rules. |
| `SOFTWARE_ENVIRONMENT.md` | R and 19 package versions from the validated reference session. |
| `VALIDATION_SUMMARY.md` | Scope and limitations of the completed v02/v04 checks and required v05 checks. |
| `DATA_ACCESS.md`, `RELEASE_CHECKLIST.md` | Restrictions, limitations and steps before public release. |
| `tools/generate_software_citations.R` | Generate complete recommended package references on authorized R installation. |
| `tools/compare_previous_outputs.R` | Compare selected v05 outputs with a local v04 run without uploading protected materials. |
| `CITATION.cff.example`, `LICENSE_DECISION.md` | **Templates/decisions** pending approval; not a final license or metadata. |

## Restricted input schema

Seven `.xlsx` workbooks are expected: one main study file, and six status-source files. The **public** names and encodings appear in `DATA_DICTIONARY.md`. The original restricted Excel exports use different internal names; an approved private `config_local.R` supplies `data_dir`, `input_files` and (if needed) `column_rename_map`. This private mapping is deliberately absent from the repository. The adapter only renames columns *in memory*: it does not change participants, response values, scores or model formulas. **Do not upload an actual configuration file**; it might contain source paths and original column names.

## Reproduction on authorized data

Open a new R session, set the working directory to the directory containing `00_run_all.R`, then:

```r
Sys.setenv(HURT_CONFIG_FILE = "ABSOLUTE/PATH/TO/PRIVATE/config_local.R")
source("00_check_syntax.R")
source("00_check_repository_safety.R")
source("00_check_environment.R")
source("00_run_all.R")
```

`00_run_all.R` itself repeats the preflight check, stops before export if the aggregate validation fails, and runs all scripts in the intended order. Outputs appear under the repository's ignored `output/Tables/` and `output/Figures/`. File names receive `__githubsafe_20261210_v05` and **must not overwrite** existing outputs; if running a second time, set a new run tag before sourcing:

```r
Sys.setenv(HURT_RELEASE_TAG = "githubsafe_20261210_v06")
source("00_run_all.R")
```

The full run may compute thousands of bootstrap resamples. On an authorized machine, after a v05 run, compare outputs to v04 with `source("tools/compare_previous_outputs.R")`, using `HURT_V04_DIR` if your v04 directory has been moved.

## Software, citation and licensing

See `SOFTWARE_ENVIRONMENT.md` for the tested R / package versions. To make `SOFTWARE_CITATIONS.md` with the package authors' recommended citations, run `source("tools/generate_software_citations.R")`. Keep package citations in the repository so the manuscript need not carry a complete list; follow any journal requirements regarding direct citation of important methods/packages. Do not promise formal software reuse rights until the rights holders agree to a license: see `LICENSE_DECISION.md`. Fill in and rename `CITATION.cff.example` to `CITATION.cff` only after approval and any blind-review restrictions have been resolved.

## Publication and review caution

Keep the local v02, all private configs, original exports, previous run data and any internal audit archive on a **restricted institutional drive**, **outside this Git repository**. Begin with a **new empty Git repository**, not a clone containing an old commit history of private files. `.gitignore` helps but does not erase previously committed data. For anonymous peer review, also inspect account and commit author metadata. When institutionally approved, consider a tagged release and an archive DOI from a research repository. The code is not yet a formal public release.
