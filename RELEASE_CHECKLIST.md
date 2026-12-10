# Release checklist — v05 (validated code; repository remains private)

## Completed

- [x] Local v02 reference run completed and its tables/figures compared with prior outputs.
- [x] Neutral-column v04 run completed; nine numerical checks passed.
- [x] v05 full run completed on restricted data; nine numerical checks passed.
- [x] v05 compared with v04: 4 CSV byte-identical, 5 DOCX bodies equivalent, 4 images byte-identical.
- [x] Public scripts use neutral column names; the private config and source mapping remain outside the repository.
- [x] MIT software license added and software citation metadata prepared.

## Before public release or reviewer sharing

- [ ] Review `git ls-files` and the full Git history for inadvertently tracked private configuration, internal names, source data or outputs. A clean `.gitignore` is not a history audit.
- [ ] Run `source("00_check_repository_safety.R")` on the final public repository and inspect its findings manually; automated scans are heuristic only.
- [ ] Confirm `SOFTWARE_CITATIONS.md` is present and references have been reviewed.
- [ ] Verify `CITATION.cff` authorship and add finalized article bibliographic metadata only when the paper is published or accepted and details are known.
- [ ] Resolve journal anonymous-review requirements before sharing a GitHub URL (repository owner, commit metadata, copyright notice and CFF identify the author).
- [ ] Decide timing of public visibility and optional Zenodo DOI archive; do not make public merely to provide access for anonymous reviewers.
- [ ] Once public, publish a versioned immutable release and retain the corresponding code/archive DOI in the paper.
