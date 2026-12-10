# Validation record and scope — v05 (2026-12-10)

The local reference run (v02), neutral-name v04 run, and the post-cleanup v05 run were performed on **authorized, restricted AMIS research data**. Neither participant-level data nor a private source-to-neutral field mapping is included in this repository.

## Primary numerical verification

All nine predefined consistency checks passed for v05 (and previously for v02 and v04). The v04 report recorded the same observed values as v02; the user reported a successful v05 run and full output comparison against v04.

| Quantity | Observed value | Reference target | Pass |
|---|---:|---:|:---:|
| HPS sample size | 257 | 257 | Yes |
| HPS regression N | 241 | 241 | Yes |
| SDQ regression N | 230 | 230 | Yes |
| Model 1, female B | 4.812200422 | 4.81 | Yes |
| Model 2, maltreatment B | 2.692556069 | 2.69 | Yes |
| Model 3, maltreatment × female B | 3.641976202 | 3.64 | Yes |
| Outcome HPS linear B | 0.085391263 | 0.09 | Yes |
| Outcome HPS squared B | 0.002121002 | 0.002 | Yes |
| Outcome maltreatment B | 0.330730059 | 0.33 | Yes |

These are tolerance-based checks against published rounded coefficients, **not** exact equality to targets.

## Reported v05–v04 artifact comparison

The author executed `source("tools/compare_previous_outputs.R")` after the v05 pipeline and supplied the following successful comparison summary:

| Artifact | Files | Test | Outcome |
|---|---:|---|---|
| Tables 1–4 CSV | 4 | Byte-by-byte comparison | `BYTE_IDENTICAL` |
| Tables 1–4 DOCX + combined All_tables.docx | 5 | Word body XML comparison | `MATCH_DOCX_BODY` |
| Figures 1–2 PNG + TIFF | 4 | Byte-by-byte comparison | `BYTE_IDENTICAL` |

`OUTPUT COMPARISON PASSED (Word body XML, CSV and image bytes).`

This supports equivalence of the report-generating outputs despite v05 removal of redundant code. It does not imply that all possible intermediate objects or individual bootstrap draws were independently compared. DOCX packaging metadata may differ despite matching document bodies.

## Reproduction limits

External readers cannot recalculate AMIS study estimates without authorized access to the underlying data and the privately held neutral-schema adapter. This is transparent analysis code for **restricted-data reproducibility**, not open-data reproducibility.
