# Revision-code review, 12 October 2026

## Scope and conclusion

PASS for the bounded revision-code update: the medication audit, absolute sensitivity analysis and revised Figure 1 are implemented and locally reproduced. This is a targeted code/reproduction review, not a new complete study validation, journal acceptance assessment or independent peer review. Baseline: commit `7e35eb9`; the full update is identified by the Git commit containing this report and its release manifest. Existing v1.0.0 is preserved.

The reviewer-2 perspective examined the estimand, domain construction, medication denominators, model formula, standardization target, replicate refits, uncertainty, and distinction between the primary and sensitivity models. No new unsupported scientific claim is introduced. Primary definitions, original estimates, and existing AI-support disclosure are retained.

## Findings and resolutions

**REV-01, material reproducibility omission, confirmed.** The public pipeline lacked the revision analyses corresponding to Tables S12–S13. Added stage 11 and two reference CSVs. The main runner invokes this stage; its existing comparator now automatically includes both CSVs. Verification: a new work tree with no copied current reference estimates regenerated the public-data construction, original survey analysis and revision analysis. All 17 overlapping aggregate CSVs matched (see `revision-reproduction.json`). Counts were additionally checked exactly. Remaining limit: the unchanged Python ML and document stages were not rerun in this update.

**REV-02, local figure provenance gap, confirmed.** The supported-exposure-range Figure 1 was only available in the revision workspace. Added stage 12 and its figure, without replacing the original reference figures. The targeted test initially lacked stage 08's exposure-support input. It was then regenerated from freshly constructed participant data using the existing weighted-quantile algorithm and matched to the reference. Stage 12 ran successfully; visual inspection found the expected lines, shading, labels and dashed tails. The complete runner already executes stage 08 before stage 12. Numerical estimates are unchanged.

**REV-03, version/reader ambiguity, confirmed.** README previously described subsequent changes as publication-text-only. It now identifies the post hoc additions and the distinction between v1.0.0 and the revision commit. `REVISION_MAP.md` distinguishes the current editorial Word files from historical document builders and checklists. The README and revision mapping explicitly identify the source manuscript as historical. Remaining action outside this repository: update the Word code-availability sentence to reference the pushed revision commit before submission.

## Checks and boundaries

| Check | Status | Evidence and limit |
|---|---|---|
| Manuscript-to-code mapping | PASS | S12, S13 and revised Figure 1 mapped in `05_manuscript/REVISION_MAP.md`; current document-review findings considered. |
| Public inputs | PASS | All 69 locally cached public source files checked for size and frozen MD5 before copying. No original input was modified. No claim of 69 fresh network downloads. |
| Revision numerical reproduction | PASS | Fresh data construction: 39,156 rows, 3,971 primary participants and 1,643 cases. Stage 11 completed with all 121 replicate fits; 17 aggregate CSVs agree at preselected rtol=1e-9, atol=1e-11. Medication n/denominator columns match exactly. |
| Figure | PASS | Regenerated from the new primary curve and regenerated exposure support; visually inspected; pixels also match the embedded Figure 1 in the current tracked manuscript. |
| Regression checks | PASS | Eight Python tests, including detection of an altered absolute estimate, missing revision integration, and ignored local artifacts. R data-rule regression checks passed. |
| R runtime | PASS (existing library) | R 4.6.0; exact dependency-closure check passed using an existing local R library. No packages installed. |
| New empty R-library restore | BLOCKED / not performed | Available-library execution does not demonstrate fresh dependency restoration; this known boundary is unchanged. |
| Full Python/ML/document rerun | NOT PERFORMED | Unchanged stages retain earlier version-specific evidence. Available bundled Python lacks the full pinned analysis environment; used only for tests and CSV comparisons. No new full-pipeline success is claimed. |
| Publication payload | PASS within reviewed scope | Only code, analysis amendment, two aggregate CSVs, one figure, tests and explanatory/audit files added. No microdata, detailed cross-classification, fitted objects or Word reviews included. New text inspected for machine paths and credential patterns; no such payload identified. Scanner checks are not a guarantee. |
| AI statement | PASS | Existing support disclosure retained; no AI authorship or invented author-review certification. |

The sensitivity outputs are post hoc descriptions. They do not establish absence of sex heterogeneity, causality, clinical benefit or independent replication. A successful match to frozen results does not prove measurement validity. RDS objects include fitted data and must stay local; detailed cross-classification is intentionally not published. The repository remains rights-reserved under its existing LICENSE.

## Local verification commands

Use the existing exact-version R library and a Python environment with NumPy and pandas for targeted tests. No automatic package installation is performed.

```sh
python -B -m unittest discover -s tests -v
Rscript --vanilla tests/test_data_rules.R
Rscript --vanilla 03_analysis/environment/check_environment.R
python -B verify_release.py
```

Full reproduction remains the documented `run_reproduction.py --work-dir ... --data-dir ...` command with all pinned dependencies. The fresh targeted check executed stages 01, 02 and 11 in a separate work directory, recomputed stage 08's weighted exposure-support quantiles, then executed stage 12. Original reference results were used only for comparison, not as inputs to those models.
