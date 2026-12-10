# Software environment and package dependencies

This version manifest comes from the **successful local v02 execution** on 10 December 2026. A second, separately completed run of the neutral-schema **v04** code passed the same nine numerical consistency checks; no new v04 `sessionInfo()` record was supplied.

- R: **4.3.3** (2024-02-29, UCRT, x86_64-w64-mingw32/x64).
- Operating system: **Windows 11 x64**.
- Locale: German UTF-8, numeric locale `C`.
- The 19 packages below were checked by `00_check_environment.R` at run time, with these versions reported by the v02 reference session.

| Package | Reference-run version | Package page |
|---|---|---|
| `psych` | `2.4.12` | https://cran.r-project.org/package=psych |
| `dplyr` | `1.1.4` | https://cran.r-project.org/package=dplyr |
| `ggplot2` | `4.0.3` | https://cran.r-project.org/package=ggplot2 |
| `readxl` | `1.4.3` | https://cran.r-project.org/package=readxl |
| `car` | `3.1-3` | https://cran.r-project.org/package=car |
| `mediation` | `4.5.0` | https://cran.r-project.org/package=mediation |
| `Hmisc` | `5.2-3` | https://cran.r-project.org/package=Hmisc |
| `irr` | `0.84.1` | https://cran.r-project.org/package=irr |
| `patchwork` | `1.3.0` | https://cran.r-project.org/package=patchwork |
| `flextable` | `0.9.7` | https://cran.r-project.org/package=flextable |
| `officer` | `0.6.8` | https://cran.r-project.org/package=officer |
| `broom` | `1.0.13` | https://cran.r-project.org/package=broom |
| `tidyr` | `1.3.1` | https://cran.r-project.org/package=tidyr |
| `stringr` | `1.6.0` | https://cran.r-project.org/package=stringr |
| `magrittr` | `2.0.3` | https://cran.r-project.org/package=magrittr |
| `coin` | `1.4-3` | https://cran.r-project.org/package=coin |
| `lm.beta` | `1.7-2` | https://cran.r-project.org/package=lm.beta |
| `lmtest` | `0.9-40` | https://cran.r-project.org/package=lmtest |
| `sandwich` | `3.1-1` | https://cran.r-project.org/package=sandwich |

The full `sessionInfo()` also lists transitive dependencies; the above table documents directly checked packages, **not all transitive package versions**. Exact binary re-creation has not been established. If needed, create and review an `renv.lock` on the authorized analysis machine rather than trying to generate it without R installed.

To generate the package authors' recommended bibliographic references on your actual machine, run:

```r
source("tools/generate_software_citations.R")
```

This produces `SOFTWARE_CITATIONS.md`. Review it for attribution and identifying details before committing.
