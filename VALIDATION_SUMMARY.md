# Validation record and its scope

## Completed on restricted research data

- **Local v02:** Full run completed with previously reported figures and tables checked against earlier versions; 9 selected summary/model-parameter consistency checks passed.
- **Public neutral-schema v04:** Author ran the full pipeline using the private schema adapter. The supplied `validation_report__githubsafe_20261210_v04.txt` contains **nine PASS results**, matching the observed numerical v02 report exactly for those nine quantities. The resulting `All_tables__githubsafe_20261210_v04.docx` was supplied and contains Tables 1–4, including the reported indirect-effect table. This confirms core numerical equivalence *within the covered checks*.
- Neither full individual-bootstrap-draw identity nor all figure-file comparisons of v04 have been independently established by this nine-value report.

### Nine recorded v04 checks (aggregate values only)

| Quantity | Observed value | Reported reference target | Passed? |
|---|---:|---:|:---:|
| HPS sample size | 257 | 257 | Yes |
| HPS regression model N | 241 | 241 | Yes |
| SDQ regression model N | 230 | 230 | Yes |
| Non-maltreated Model 1, female B | 4.812200422 | 4.81 | Yes |
| Model 2, maltreatment B | 2.692556069 | 2.69 | Yes |
| Model 3, maltreatment × female B | 3.641976202 | 3.64 | Yes |
| Outcome HPS linear B | 0.085391263 | 0.09 | Yes |
| Outcome HPS squared B | 0.002121002 | 0.002 | Yes |
| Outcome maltreatment B | 0.330730059 | 0.33 | Yes |

The automated validation script uses predefined numeric **tolerances**, not exact equality to published rounded numbers. These checks do not prove full end-to-end equivalence.

## Not yet completed

- **v05 rerun:** v05 removes redundant setup/diagnostic code and changes explanatory comments plus output suffix. Model formulas, scaling expressions, missingness thresholds and random seeds are intended to remain unchanged; full equivalence **must be verified again** against v04 using authorized data.
- Compare versioned CSV tables, Word document contents, PNG/TIFF figures, and the nine-check validation report. See `tools/compare_previous_outputs.R` and `RELEASE_CHECKLIST.md`.
- Obtain institutional review and decide license and public attribution/anonymized-review strategy.
