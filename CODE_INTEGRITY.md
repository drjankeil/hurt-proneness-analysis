# Integrity and provenance

The validated v05 R scripts are derived from neutral-column v04. The v04-to-v05 source diffs are kept in a **private audit archive** outside this Git repository. The statistical analysis logic, model specifications, scoring rules and bootstrap seeds were not deliberately modified during v05 cleanup.

The author performed the full v05 run on restricted data, obtaining nine passed numerical checks; the output comparator subsequently reported byte-identical CSV and image files and matching DOCX body XML relative to v04. See `VALIDATION_SUMMARY.md`.

`SHA256SUMS.txt` lists SHA-256 digests for the published `.R` source files in this candidate baseline. The manifest intentionally excludes generated output files, sensitive configs, documentation and the optional `SOFTWARE_CITATIONS.md`, which may differ across systems. Update the manifest if any distributed `.R` source changes. The manifest alone does not establish that the GitHub history is free of sensitive files.
