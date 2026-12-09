# Open Text

Analysis of the answers to the open-text question "When, in your opinion, is the described 'Stratospheric Aerosol Injection' technology morally right?" (N = 579; section "Open Text" of the article, Fig. 5, Appendix C).

- `analyses_openText.Rmd` / `.html`: R Markdown script and rendered report (open `Open Text.Rproj` first). It covers descriptive statistics, sentiment scores, inter-rater reliability (Fleiss' kappa) and the network representation of co-assigned ethical arguments.
- `data/`: cleaned questionnaire data (from [Prepare Data](../Prepare%20Data)) and the category systems of the first and second coding process (`all EAs.xlsx`, `all EAs_second.xlsx`)
- `create word documents/`: `toword.R` creates one Word document per participant for coding in [QCAmap](https://www.qcamap.org). `docx files/` holds all 579 documents, `docx files subset - first coding process/` the 5% subset used in the first coding step, and `docx files - second coding process/` the documents sorted by rater.
- `codingProcess_first/`, `codingProcess_second/`: QCAmap exports (coding guideline, document statistics, marked passages) per rater for the first (5% subset) and second (complete data) coding process
- `sentiment analysis/`: `sentimentAnalysis.ipynb` (Python, VADER) and its input and output
- `create word clouds/`: word clouds of the answers (R Markdown)
- `outputs/`: kappa tables, frequencies of ethical arguments and the network representation (Fig. 5)
- `questionnaire_withEAs.dta` / `.sav`: questionnaire including the assigned ethical arguments (Stata and SPSS format).

Participant IDs are pseudonymized (see [Prepare Data](../Prepare%20Data/readme.md)).
