# MTH6134 – Statistical Modelling II
## Group Project: Midland Premier League 2023/24

### 1. Project Overview
This repository contains the collaborative work for our MTH6134 Statistical Modelling II group project at Queen Mary University of London. Working as statistical analysts for Meridian Analytics, our objective is to investigate player injuries, attacking performance and defensive performance using simulated data from the 2023/24 Midland Premier League season. The project involves exploratory data analysis, statistical modelling, model selection, diagnostic assessment, uncertainty quantification and interpretation of results.

**Submission deadline:** 6 January 2027, 23:59.

### 2. Research Questions and Task Allocation

| Question | Research Question | Initial Statistical Method | Group Members |
|---|---|---|---|
| Q1 | Which player characteristics are associated with the probability of sustaining an injury during the season? | Binomial logistic regression | Ned |
| Q2 | How are match location and opponent strength associated with the number of goals scored by Ashford United? | Poisson regression | Samira and Abel |
| Q3 | How are match location and opponent strength associated with the number of goals conceded by Ashford United? | Poisson regression | Mahi and Rohit |

All group members will contribute to the final report, interpretation of findings, conclusions and review of the completed analyses. Final model specifications will be determined following exploratory analysis, model comparison and diagnostic assessment.

### 3. Datasets

| Dataset | Description | Observations |
|---|---|---:|
| `league_players.csv` | Player characteristics and injury information across 24 clubs | 620 |
| `ashford_matches.csv` | Ashford United's league match results and opponent information | 46 |

All data are simulated, and the league, clubs and players are fictional.

The additional dataset, `ashford_matches_individual.csv`, is reserved for independently completed individual analyses.

### 4. Repository Structure

**01 - Data**
- Original group datasets.

**02 - Code**
- `Q1_Ned_injuries.R`
- `Q2_Samira_goals_scored.R`
- `Q2_Abel_goals_scored.R`
- `Q3_Mahi_goals_conceded.R`
- `Q3_Rohit_goals_conceded.R`
- `final_reproducibility.R`

**03 - Outputs**
- 01 - Descriptive Statistics
- 02 - Exploratory Graphs
- 03 - Model Comparisons
- 04 - Diagnostic Plots
- 05 - Final Figures and Tables

**04 - Notes**
- `who-did-what.md`
- `decision-notes.md`
- `meeting-minutes.md`

**05 - Reports**
- Group Report
- Group Contribution Summary
- Individual Reports

### 5. Statistical Analysis Requirements

Each research question will include:

1. Data preparation and exploratory analysis.
2. Descriptive statistics and relevant visualisations.
3. Statistical model choice and justification.
4. Comparison and selection of candidate models.
5. Goodness-of-fit assessment and residual diagnostics.
6. Appropriate confidence intervals and uncertainty quantification.
7. Interpretation of findings in context.
8. Discussion of relevant limitations.

All exploratory work, alternative models and unused outputs should be retained to demonstrate the development of the analysis.

### 6. Working with GitHub and RStudio

All group members should follow the same workflow:

1. Open the shared RStudio project.
2. Pull the latest changes from GitHub before starting work.
3. Complete analysis within the relevant R script.
4. Save generated outputs in the appropriate folders.
5. Update the contribution record and decision notes where relevant.
6. Save and stage the completed work.
7. Commit changes using a descriptive commit message.
8. Pull any additional changes, resolve conflicts if necessary, and push to GitHub.

Group members should avoid editing or overwriting another member's files without prior agreement.

### 7. File Naming and Reproducibility

To maintain consistency across the repository:

- Prefix analytical files with the relevant question number: `Q1`, `Q2` or `Q3`.
- Use descriptive filenames that clearly identify the contents.
- Save statistical tables as CSV files and graphs as PNG or PDF files.
- Use relative file paths within R scripts.
- Include clear comments explaining the purpose of each section of code.
- Retain previous analyses, rejected models and unused outputs.
- Ensure all reported results and figures can be reproduced using the submitted R code.

### 8. Documentation and Contributions

**Who-did-what**
A running record of individual contributions, including dates, completed tasks and supporting evidence.

**Decision-notes**

A record of analytical decisions, statistical justifications, alternatives considered and conclusions reached.

**Meeting-minutes**

A record of group discussions, agreed responsibilities, progress and deadlines.

All members are responsible for keeping the relevant documentation up to date throughout the project.

### 9. Final Submission

The group submission will consist of:

- A professional statistical report of no more than four pages of narrative.
- A complete and reproducible R code appendix.
- A link to the shared GitHub repository.
- A one-page Group Contribution Summary.

Each member will also independently complete an individual report consisting of:

- Individual statistical analysis: 500 words, one figure or table and an R code appendix.
- Reflection on feedback: 100 words.
- Reflection on AI use: 100 words.

### 10. Academic Integrity

This repository is intended for authorised group collaboration within MTH6134.

The group report will be produced collaboratively, while individual analyses and reports must be completed independently.

AI use is permitted and encouraged under the QMUL Green AI Traffic Light classification. All members remain responsible for verifying statistical results, understanding their code and critically evaluating their use of AI.
