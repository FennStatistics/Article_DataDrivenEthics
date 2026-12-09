# Online Study Files

The data analysed in this article were collected in a previous two-step online study (Step I: Cognitive-Affective Maps, N = 58; Step II: survey incl. open-text question, N = 579):

> Fenn, J., Helm, J. F., Höfele, P., Kulbe, L., Ernst, A., & Kiesel, A. (2023). Identifying key-psychological factors influencing the acceptance of yet emerging technologies – A multi-method-approach to inform climate policy. *PLOS Climate, 2*(6), e0000207. https://doi.org/10.1371/journal.pclm.0000207

This folder contains the study files of **Step II** (online survey, "SAI Main Study", approx. 30 min). The survey was programmed in [lab.js](https://lab.js.org), hosted on [JATOS](https://www.jatos.org) and run with participants recruited via [Prolific](https://www.prolific.com). The open-text answers analysed in this article come from the generic ethics question in this survey (see *Study flow*).

Step I (CAMs) was not run with these files: the CAMs were drawn with our [Cognitive-Affective Map Tools](https://drawyourminds.de). The full questionnaire, data and original analyses of the study are also available on OSF: https://osf.io/zn7vy/


## Study flow
Order of the `study` sequence in [`src/js/study.js`](src/js/study.js):
1. **Introduction:** greetings (`Greetings_htmlForm`), informed consent (`InformCon_htmlForm`, see below), exclusion criteria, setup
2. **Affective imagery:** instruction, free associations with SAI, affective rating of the associations
3. **Scenario:** prior knowledge of SAI, scenario text on climate change and on SAI (see [Materials/Scenario Text SAI](../Materials/Scenario%20Text%20SAI))
4. **Generic ethics question** (`GenericEthicQuestion_htmlForm`): open-text question on ethical concerns about SAI; it can be left only after one minute. **These answers are the data of the article.**
5. **Scales**, in random order (`SCALES_sequence`): acceptability, risks/benefits, PANAS, trust, ESTA loop (ethical theories), HEXACO, climate change concern, tampering with nature, moral hazard
6. **Ending:** certainty about SAI, socio-demographics, feedback, end screen

## Informed consent
Consent is obtained in the component `InformCon_htmlForm` (`src/js/study.js`). Its text is `textObj.informCon` in `src/js/globalVar_Text.js`. Participants were told that participation is voluntary and can be ended at any time without giving reasons, that the data are stored anonymously and used for scientific publications, and whom to contact. They had to choose between agreeing and not agreeing (`dummy_informedconsent`). If they did not agree, the study ended (`InformConsentNO_htmlForm`).

## Running the study
- **Locally:** open `index.html` in a browser (screen of at least 1200×700 px). Without JATOS the study runs directly, and no data are saved.
- **JATOS/Prolific:** import the folder as a JATOS component. The study expects the URL parameter `PROLIFIC_PID`; without it, the study aborts. The Prolific ID is stored with the data; in the data shared in this repository (`Analyses/Prepare Data/data/`) it has been replaced by pseudonymous codes (e.g. `P0196`).