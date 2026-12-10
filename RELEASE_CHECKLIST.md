# Release checklist — v05 (NOT publicly approved)

## Automated and computational checks

- [x] v04 full run completed on protected data; all 9 aggregate checks passed.
- [x] v02 and v04 nine-check reports have equal observed numbers.
- [x] v05 assembled from v04 with archived diffs/checksums.
- [ ] On a fresh R session, run `source("00_check_syntax.R")` (no data required).
- [ ] Run `source("00_check_repository_safety.R")`, then inspect its output and review all text files manually.
- [ ] Run v05 on authorized restricted data and confirm 9/9 results.
- [ ] Compare all generated v05 tables/figures with the v04 reference and investigate all discrepancies.
- [ ] Generate/review `SOFTWARE_CITATIONS.md` from `tools/generate_software_citations.R`.

## Data protection and publication governance

- [ ] Obtain study custodian / institutional approval for the public code, neutral schema and contextual metadata.
- [ ] Decide software license; confirm rights of all contributors/owners. A software license is **not yet granted**.
- [ ] Decide whether author identities may be disclosed during peer review. Configure GitHub username, commit authors, `CITATION.cff` and DOI accordingly.
- [ ] Start a **new empty repository**; stage **only this public directory**; inspect `git status --short`, `git diff --cached --name-only` and the commit history.
- [ ] Ensure original participant-level data, private configs and historical internal source exports are excluded from **all** commits, not just ignored in the working tree.
- [ ] Create an immutable versioned release; archive a DOI copy (e.g. Zenodo) after approval. Update manuscript with confirmed DOI.
