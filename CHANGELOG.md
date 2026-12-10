# Change log

## v05 validation and repository metadata update (2026-12-10)
- The authorized v05 full run passed all 9 aggregate consistency checks.
- The v05-to-v04 output comparison passed: 4 CSV files byte-identical; 5 DOCX document bodies matched; and 4 PNG/TIFF files byte-identical.
- Updated validation, README and release checklist to reflect this result; added MIT license and a software-only `CITATION.cff` (paper citation will be added after publication).
- No `.R` analysis file changed in this documentation update.


## v05 — documentation and conservative code cleanup (2026-12-10)
- Corrected outdated README, validation, software and checklist statements now that the restricted-data v04 run has passed all 9 aggregate checks.
- Added `DATA_DICTIONARY.md`, `ANALYSIS_DECISIONS.md`, a package-version manifest, a data-access note, release governance decisions, syntax check, citation generator and versioned-output comparison helper.
- In `01_data_preparation.R`: removed one duplicate ID-coverage diagnostic block, three repeated *identical* SDQ function redefinitions, one duplicate repeated first-caregiver SDQ scoring block, and three repeated `library()` calls. Retained all 19 previously loaded package names. These are cleanup changes and must be retested with data.
- In `03_tables_and_figures.R`: changed English-language comments only; no plot aesthetics, coordinates, data mapping or export statements were changed.
- `00_check_environment.R`: removed an unreachable `if (FALSE)` check, removed an unnecessary drive-letter assumption from an error message, and updated the default run tag from v04 to v05.
- **No deliberate changes** to models, scores, thresholds, analytic sample definitions, seeds or publication output values.
- This is a **candidate** until verified by an authorized v05 rerun; v04 remains the previously validated numerical comparator.

## v04 — original-schema names neutralized (2026-12-10)
- Moved source-to-neutral field correspondence outside the public directory into a private, local configuration; raw data values and core models unchanged.
- Full restricted-data run subsequently passed the nine selected consistency checks.

## v03 — early public candidate
- Added basic software and validation records, but public source still reflected original schema identifiers.
