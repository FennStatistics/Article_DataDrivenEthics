# Large Language Models

LLM-based synthesis of the coded CAM and open-text data (section "Testing Large Language Models for Summarizing Ethical Arguments", Table 2) using [meta-llama/Meta-Llama-3.1-70B-Instruct](https://huggingface.co/meta-llama/Meta-Llama-3.1-70B-Instruct) via the Hugging Face API.

1. `prepareData.Rmd` / `.html`: merges the marked text passages of the open-text coding (`data/MarkedPassages_second.xlsx`) and the CAM word list (`data/Cognitive-Affective Maps - complete wordlist.xlsx`) per ethical argument → `outputs/dat_forLMM_adj.xlsx`
2. `runLLM.ipynb`: prompt 1 summarizes laypersons' associations per ethical argument (`outputs/df_afterRun1.xlsx`). Prompt 2 compares them with the formal definitions of Table 1 (`outputs/df_afterRun2.xlsx`, adjusted version `df_afterRun2_adj.xlsx`).

To re-run the notebook, copy `src/API_key_template.py` to `src/API_key.py` and insert your own Hugging Face token. `API_key.py` is excluded by `.gitignore`.
