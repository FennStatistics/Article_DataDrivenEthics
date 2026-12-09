# Prepare Data

Reads and cleans the raw data of the pre-study (Cognitive-Affective Maps, N = 58) and the main study (survey incl. open-text question, N = 579). The data were originally collected and cleaned for Fenn et al. (2023, https://doi.org/10.1371/journal.pclm.0000207, OSF: https://osf.io/zn7vy/); this script is only slightly adjusted.

- `analyses_PrepareData.Rmd` / `.html`: R Markdown script and rendered report (open `Prepare Data.Rproj` first)
- `data/`: raw JATOS exports (pre-study 1 and 2, main study), Prolific exports (socio-demographic data) and `CAM_IDs.xlsx`
- `functions/`: self-written helper functions
- `LCA IER/`: Mplus input and output files of the latent class analysis used to identify insufficient effort responding (IER). Set `runMplus <- FALSE` if Mplus (with the mixture add-on) is not installed.
- `outputs/`: cleaned data (`questionnaire.rds` / `.xlsx`, `questionnaire_CAM.xlsx`), the open-text answers (`openQuestion_morallyRight.xlsx`) and paradata. The other analysis folders use these files.

**Pseudonymization:** All Prolific participant IDs (`PROLIFIC_PID`, `Participant id`, `participantCAM`, `creator`) were replaced by pseudonyms (`P0001`, …) and Prolific submission IDs by `S0001`, …. The replacement is consistent across all files and folders of this repository, so every script still runs and joins data correctly.
