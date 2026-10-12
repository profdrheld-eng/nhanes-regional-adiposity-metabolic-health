# Manuscript revision mapping, 12 October 2026

This update accompanies the reviewed Word manuscript and Additional file 1. The editorial DOCX files and reviewer comments remain outside this public code repository. The manuscript author order is Isenmann, Matzka, Micke, Held; software authorship in CITATION.cff is a separate attribution.

| Manuscript object | Code and inputs | Public result | Interpretation |
|---|---|---|---|
| Supplement Table S12 | `03_analysis/code/11_revision_sensitivity.R`; regenerated harmonized data from stage 01 | `04_outputs/results/medication_audit.csv` | Unweighted counts, weighted percentages; full primary-domain denominator. Medication positivity (353) is not exclusively medication-induced case classification. 30 primary cases become single-count noncases; six are unclassifiable. |
| Supplement Table S13 | Same stage; cubic log ratio by sex, original covariates, common pooled standardization, 121 full-design JKn refits | `04_outputs/results/absolute_standardized_contrasts.csv` | Post hoc, descriptive contrasts, not causal effects or evidence of equivalence. Multiply estimate/CI columns by 100 for percentage/percentage-point presentation. Calculate contrasts before rounding. |
| Revised Figure 1 | `03_analysis/code/12_revision_figure.R`; stage 02 prediction curve and stage 08 weighted exposure-support quantiles | `04_outputs/figures/figure1_revision_supported_range.png` | Original log-linear model at the reference profile. Solid lines and shaded intervals show each sex's 5th–95th percentile exposure range; dashed tails indicate sparser support. This is not the cubic-logistic absolute sensitivity model. |

Absolute changes: men −14.0 percentage points, women −12.5; women-minus-men 1.5 (95% CI −7.1 to 10.1). Model uncertainty and design limitations remain as described in the paper. The original primary analysis and its handling of diastolic zero values are unchanged by this revision.

## Reproduction and version boundaries

The main runner executes stages 11–12 automatically after the historical reporting stages. Their input paths are relative to the isolated work copy. Detailed cross-classifications are generated under `02_data/derived`; the fitted RDS and session diagnostics under `03_analysis/models`. Those directories remain ignored and local. Only two aggregate CSVs and the revised figure are added to the public results.

`05_manuscript/source/manuscript.md`, existing reporting checklists, and stages 06/09 document builders predate the editorial revision. They are retained as historical scaffolds for the original pipeline. They do not reproduce the current tracked Word documents. Use this mapping for the revision additions, not the historical checklist as a fresh compliance certificate.

The frozen tag v1.0.0 does not contain these additions. Cite the full commit SHA containing this update alongside the repository URL. Before submission, update the Word code-availability sentence from “supplied in the accompanying revision package” to a verified reference to the public revision commit. This repository update does not silently alter or accept Word revisions.

AI assistance is disclosed in the README as support for code, documentation and checks; analytical decisions and responsibility remain with the authors.
