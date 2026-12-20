# Decision Notes

## Purpose

This document records the decisions made throughout the
group project, including statistical justifications,
alternatives considered and supporting evidence.

The document will be updated as the analysis progresses.

---
# General Project Decisions

## Decision 1.1 – Research Question Selection

**Date:** 09/12/26

**Contributors:** All group members

**Decision:** Investigate the following three research questions:

1. Which player characteristics are associated with the
   probability of sustaining an injury during the season?

2. How are match location and opponent strength associated
   with the number of goals scored by Ashford United?

3. How are match location and opponent strength associated
   with the number of goals conceded by Ashford United?

**Justification:** The three questions investigate distinct
but complementary aspects of football performance:
player availability, attacking performance and defensive
performance. Each question can be investigated using the
available datasets and statistical methods covered in
the module.

**Final decision:** Retain all three research questions.

---
## Decision 1.2 – Allocation of Responsibilities

**Date:** 09/12/26

**Contributors:** All group members

**Decision:** Allocate the research questions as follows:

- Question 1: Ned
- Question 2: Samira and Abel
- Question 3: Mahi and Rohit

All members will contribute to the preparation, review
and completion of the final group report.

**Justification:** This allocation allows members to
take responsibility for specific analyses while
collaborating on statistical interpretation and the
final report.

**Final decision:** Proceed with the agreed allocation.

---
## Decision 1.3 – Shared Workspace and Reproducibility

**Date:** 09/12/26

**Contributors:** All group members

**Decision:** Use GitHub as the shared workspace and
RStudio for statistical analysis.

Organise the repository into the following folders:

- 01 - Data
- 02 - Code
- 03 - Outputs
- 04 - Notes
- 05 - Reports

Each member will maintain their own R script, while
analytical outputs will be organised into shared folders
according to output type.

**Justification:** This structure supports collaboration,
version control, reproducibility and documentation of
individual contributions.

**Final decision:** Maintain one shared GitHub repository
throughout the project.

---
# Question 1 – Player Injuries

**Research question:** Which player characteristics are
associated with the probability of sustaining an injury
during the season?

**Contributors:** Ned

**Dataset:** league_players.csv

---
## Decision 2 – Q1: Initial Model Choice

**Date:** 09/12/26

**Contributors:** Ned

**Decision:** Investigate binomial logistic regression
as the initial modelling approach for player injuries.

**Justification:** The response variable, injured, is
binary, indicating whether a player sustained an injury
during the season. Logistic regression provides an
appropriate starting point for investigating associations
between player characteristics and injury probability.

**Potential explanatory variables:**

- Age
- Position
- Training load
- Previous injuries
- BMI
- Minutes played

**Alternative models:** Alternative model specifications,
including mixed-effects logistic regression to account
for clustering by club, may be considered if supported
by the analysis.

**Evaluation:** Pending exploratory analysis, model
fitting, model comparison and diagnostic assessment.

**Final decision:** To be confirmed following the analysis.

---
# Question 2 – Goals Scored

**Research question:** How are match location and opponent
strength associated with the number of goals scored by
Ashford United?

**Contributors:** Samira and Abel

**Dataset:** ashford_matches.csv

---
## Decision 3.1 – Q2: Initial Model Choice

**Date:** 09/12/26

**Contributors:** Samira and Abel

**Decision:** Investigate Poisson regression as the
initial modelling approach for goals scored.

**Justification:** Goals scored is a non-negative integer
count variable. Poisson regression provides an
appropriate starting point for investigating its
association with match location and opponent rank.

**Response variable:**

- goals_scored

**Explanatory variables:**

- home_away
- opponent_rank

**Alternative models:** Alternative count models will
be considered if the diagnostic assessment indicates
that the Poisson model is unsuitable.

**Evaluation:** Pending model fitting, model comparison
and diagnostic assessment.

**Final decision:** To be confirmed following the analysis.

---
## Decision 3.2 – Q2: Data Preparation and Variable Coding

**Date:** 09/12/2026

**Contributors:** Samira

**Decision:** Retain goals_scored as the count response,
convert home_away into a categorical factor with Away
as the reference category, and initially treat
opponent_rank as a numerical explanatory variable.

**Justification:** Using Away as the reference category
allows the home advantage association to be interpreted
relative to away matches. Treating opponent rank as
numerical provides a parsimonious modelling approach
given the limited sample size of 46 matches.

**Alternatives considered:** Using Home as the reference
category or treating opponent rank as a categorical
variable.

**Evaluation:** Variable types, missing values, valid
goal counts and opponent rankings were checked during
data preparation. The suitability of treating opponent
rank as numerical will be assessed during subsequent
analysis.

**Supporting evidence:** Q2_Samira_goals_scored.R

**Final decision:** Proceed with the proposed variable
coding for the initial exploratory analysis and
candidate models.

---
## Decision 3.3 – Q2: Exploratory Statistical Approach

**Date:** 09/12/2026

**Contributors:** Samira

**Decision:** Examine overall scoring performance,
descriptive statistics by match location, the frequency
distribution of goals scored and the preliminary
association between opponent rank and goals scored.

**Justification:** These summaries provide an initial
understanding of the response distribution, potential
home advantage and the association between opponent
strength and attacking performance before fitting
statistical models.

**Statistical approach:** Compare the overall mean and
variance of goals scored as a preliminary exploration
of dispersion. Use Spearman correlation to examine
the monotonic association between opponent rank and
goals scored.

**Evaluation:** Across 46 matches, Ashford United scored
an average of 1.304 goals per match, with a variance
of 1.994, suggesting potential overdispersion.

The average number of goals scored at home (1.739)
was twice that scored away (0.870), indicating a
potential home advantage.

Spearman correlation between opponent rank and goals
scored was 0.289, suggesting a weak positive
monotonic association.

One unusual observation of eight goals scored was
identified. This observation will be retained at
this stage and investigated during model diagnostics.

**Supporting evidence:**

- Q2_overall_summary.csv
- Q2_home_away_summary.csv
- Q2_goal_frequency.csv
- Q2_opponent_rank_summary.csv

**Final decision:** Proceed with exploratory
visualisations and retain both match location and
opponent rank as candidate explanatory variables.
Assess overdispersion and the influence of the
eight-goal observation after model fitting.

---
## Decision 3.4 – Q2: Exploratory Visualisations

**Date:** 09/12/2026

**Contributors:** Samira

**Decision:** Produce four exploratory visualisations
to investigate the distribution of goals scored,
differences between home and away matches, the
association with opponent rank and the potential
interaction between both explanatory variables.

**Justification:** Visual exploration complements
descriptive statistics and helps identify patterns,
variability, unusual observations and potential
relationships that may inform model specification.

**Statistical approach:** Use a frequency plot,
a boxplot with individual observations and
scatterplots with exploratory Poisson regression
curves.

**Evaluation:** The frequency plot revealed a positively
skewed distribution, with approximately 87% of matches
involving between zero and two goals.

The boxplot indicated higher median goals scored at
home (2) than away (1), alongside greater overall
variability in home scoring performance.

The exploratory Poisson regression curve indicated
a positive association between opponent rank and
goals scored.

The location-specific curves suggested that the
association between opponent rank and goals scored
may differ between home and away matches, motivating
investigation of a potential interaction.

Observation 8 was identified as an 8-0 home victory
against the opponent ranked 24th. Although unusual,
there is currently no evidence that this observation
is erroneous.

**Final decision:** Retain match location and opponent
rank as candidate explanatory variables. Compare
additive and interaction Poisson regression models.

Retain the eight-goal observation for initial
modelling and assess its influence through diagnostic
and sensitivity analyses before confirming the
final model.

**Supporting evidence:**

- Q2_goals_scored_distribution.png
- Q2_goals_scored_home_away.png
- Q2_goals_scored_opponent_rank.png
- Q2_goals_rank_by_location.png

**Final decision:** Retain the eight-goal observation
for initial modelling. Assess its influence during
subsequent model diagnostics. Candidate model
specifications will be informed by the exploratory
findings.

---
## Decision 3.5 – Q2: Candidate Model Specifications

**Date:** 09/12/2026

**Contributors:** Samira

**Decision:** Fit five candidate Poisson regression
models using a log link function.

- M0: Intercept-only model.
- M1: Match location only.
- M2: Opponent rank only.
- M3: Match location and opponent rank.
- M4: Match location, opponent rank and their
  interaction.

**Justification:** The response variable consists of
non-negative integer counts. A Poisson regression
model provides an appropriate initial modelling
framework.

The intercept-only model provides a baseline, while
the single-predictor models allow investigation of
each explanatory variable separately.

The additive model allows both explanatory variables
to be considered simultaneously.

The interaction model was motivated by exploratory
visualisations suggesting that the association
between opponent rank and goals scored may differ
between home and away matches.

**Alternatives considered:** Negative binomial and
quasi-Poisson regression may be considered if
subsequent diagnostics indicate overdispersion.
Alternative functional forms for opponent rank may
also be investigated if required.

**Evaluation:** All five candidate Poisson regression
models were fitted using 46 match observations.

The additive model (M3) achieved the lowest AIC
(133.43), compared with 144.49 for M0, 139.70 for M1,
138.23 for M2 and 135.07 for M4.

In M3, match location and opponent rank were both
statistically significant under the initial Poisson
assumptions, with p-values of 0.01137 and 0.00507,
respectively.

Holding opponent rank constant, expected goals
scored at home were approximately twice those
scored away.

Holding match location constant, a one-position
increase in opponent rank was associated with
approximately 5.59% higher expected goals.

The interaction term in M4 was not statistically
significant (p = 0.547). Including the interaction
also increased AIC relative to M3.

The residual deviance-to-degrees-of-freedom ratio
for M3 was approximately 1.158, suggesting that
including both explanatory variables may explain
some of the excess variation.

**Supporting evidence:**

- Q2_Samira_goals_scored.R
- Q2_candidate_model_coefficients.csv

**Final decision:** Retain M3 as the preferred
preliminary candidate. Conduct formal model
comparison using likelihood ratio tests and AIC
before proceeding to diagnostic assessment.

Final model selection remains subject to dispersion
assessment, residual diagnostics and sensitivity
analysis of the eight-goal observation.

---
## Decision Q3.6 – Q2: Model Comparison and Preliminary Selection

**Date:** 09/12/2026

**Contributors:** Samira

**Decision:** Compare the five candidate Poisson
regression models using AIC, BIC and likelihood
ratio tests between nested models.

**Justification:** AIC and BIC assess the balance
between model fit and complexity. Likelihood ratio
tests assess whether additional explanatory terms
provide a statistically significant improvement
in model fit under the assumed Poisson framework.

Using these criteria together supports a more
transparent and statistically justified model
selection process.

**Alternatives considered:**

- Intercept-only model (M0).
- Match location model (M1).
- Opponent rank model (M2).
- Additive model (M3).
- Interaction model (M4).

**Evaluation:** The additive Poisson regression model
(M3) achieved the lowest AIC (133.4326) and BIC
(138.9186) among the five candidate models.

Likelihood ratio tests demonstrated that adding
opponent rank to the location-only model significantly
improved model fit (p = 0.00405).

Similarly, adding match location to the opponent
rank-only model significantly improved model fit
(p = 0.00914).

The additive model also significantly improved fit
relative to the intercept-only model
(p = 0.000537).

Although the interaction model (M4) had a Delta AIC
of 1.639, indicating relatively similar support
under AIC, it had a higher BIC and the likelihood
ratio test provided insufficient evidence that
including the interaction improved model fit
(p = 0.54793).

These findings support retaining both explanatory
variables without an interaction under the initial
Poisson modelling assumptions.

**Supporting evidence:**

- Q2_model_comparison.csv
- Q2_likelihood_ratio_tests.csv
- Q2_model_AIC_comparison.png

**Final decision:** Select the additive Poisson
regression model (M3) as the preferred preliminary
model because it achieves the lowest AIC and BIC,
retains both relevant explanatory variables and
avoids unnecessary model complexity.

Final model selection remains subject to diagnostic
assessment, dispersion checks and sensitivity
analysis of the eight-goal observation.

---
## Decision 3.7 – Q2: Preliminary Model Interpretation

**Date:** 09/12/2026

**Contributors:** Samira

**Decision:** Interpret the additive Poisson regression
model using exponentiated coefficients, percentage
changes, 95% confidence intervals and model-based
predictions.

**Justification:** Poisson regression coefficients
are estimated on the log scale. Exponentiating the
coefficients allows their interpretation as expected
goal ratios.

Confidence intervals quantify uncertainty surrounding
the estimated associations, while model-based
predictions communicate the practical implications
of the fitted model.

**Statistical approach:**

- Exponentiate regression coefficients.
- Calculate 95% Wald confidence intervals.
- Calculate percentage changes in expected goals.
- Generate predicted mean goals across opponent ranks
  for home and away matches.
- Construct coefficient and prediction plots.

**Alternatives considered:** Reporting only log-scale
coefficients or p-values was considered less
interpretable and insufficient for communicating
effect sizes and uncertainty.

**Evaluation:** The preliminary additive Poisson
regression model estimated a home-to-away expected
goal ratio of 2.000 (95% CI: 1.169–3.421,
p = 0.01137).

Holding opponent rank constant, Ashford was
estimated to score 100% more goals at home
than away.

The expected goal ratio associated with a
one-position increase in opponent rank was
1.056 (95% CI: 1.016–1.097, p = 0.00507),
corresponding to a 5.59% increase in expected
goals after adjusting for match location.

Model-based predictions indicated that expected
home goals increased from 0.86 against the
strongest opponent to 3.00 against the weakest
opponent. Expected away goals increased from
0.43 to 1.50.

Both coefficient confidence intervals excluded
one under the preliminary Poisson assumptions.

The prediction plot communicated the estimated
associations, observed match outcomes and
uncertainty simultaneously. It also highlighted
the unusual eight-goal observation requiring
further diagnostic investigation.

**Supporting evidence:**

- Q2_preliminary_coefficient_interpretation.csv
- Q2_preliminary_model_predictions.csv
- Q2_preliminary_selected_predictions.csv
- Q2_preliminary_coefficient_plot.png
- Q2_preliminary_prediction_plot.png

**Final decision:** Retain the coefficient
interpretation table, prediction tables and
both graphs as preliminary analytical outputs.

Prioritise the model-based prediction plot
for potential inclusion in the final report
because it directly addresses both components
of the research question.

All estimates, confidence intervals and
conclusions remain subject to diagnostic
assessment and sensitivity analysis by Abel.

---
## Decision 3.8 – Q2: Preliminary Analysis Handover

**Date:** 09/12/2026

**Contributors:** Samira

**Decision:** Retain the additive Poisson regression
model (M3) as the preferred preliminary model and
proceed to independent diagnostic assessment.

**Justification:** M3 achieved the lowest AIC and BIC,
and likelihood ratio tests supported retaining both
explanatory variables without an interaction.

However, model selection criteria alone do not
establish model adequacy.

The unusual eight-goal observation, potential
overdispersion and possible dependence between
fixtures require further investigation.

**Alternatives considered:**

- Accepting M3 without further validation.
- Immediately excluding the eight-goal observation.
- Immediately replacing the Poisson model with
  an alternative count regression model.

These approaches were not selected because further
diagnostic evidence is required.

**Evaluation:** Preliminary exploratory analysis,
model fitting, model comparison and statistical
interpretation have been completed.

**Supporting evidence:**

- Q2_Samira_goals_scored.R
- Q2_model_comparison.csv
- Q2_likelihood_ratio_tests.csv
- Q2_preliminary_coefficient_interpretation.csv
- Q2_preliminary_prediction_plot.png
- Q2_handover.md

**Final decision:** Proceed with diagnostic and
sensitivity analyses before confirming the final
model and statistical conclusions.

**Status:** Preliminary analysis complete;
final model validation pending.

---
## Q2 model validation

**Date:** 20/12/2026

**Contributor:** Abel, with AI assistance

**Decision:** Assess the additive Poisson model M3 using dispersion,
residual, influence, rank-shape and sensitivity checks.

**Evaluation:** The Pearson dispersion ratio was 0.990 (approximate
p = 0.489), and the residual deviance ratio was 1.158 (approximate
p = 0.221). These checks provide no clear evidence of overdispersion.
The quadratic rank term improved deviance by 3.449 on one degree of
freedom (p = 0.063). The rank relationship warrants caution at the
extremes.

The 8–0 home match at rank 24 had Cook's distance 0.639 and leverage
0.162. It was the only observation above the Cook's distance screening
cutoff of 4/46. With all matches, the home goal ratio was 2.000
(95% CI 1.169–3.421) and the rank ratio was 1.056 (1.016–1.097).
Without the match, these were 1.706 (0.975–2.984) and 1.034
(0.993–1.077). Both intervals then included 1. The match materially
affects the strength of the evidence and remains in the main analysis.

The dataset has no opponent names. Using rank as a proxy gave 23
home and away residual pairs, with exploratory correlation 0.337
(95% CI −0.087 to 0.658). This check cannot establish independence.
The optional random-intercept model was not fitted because glmmTMB
was unavailable. The Pearson check did not trigger a negative-binomial fit.

**Recommendation:** Retain M3 provisionally and report the sensitivity
to the 8–0 match. Review the diagnostics and possible dependence with
Samira before agreeing on the final model and report conclusions.

**Evidence:** `code/Q2_abel_goals_scored.R`, the Q2 files in
`outputs/diagnostic plots/`,
`outputs/model comparisons/Q2_opponent_rank_linearity_check.csv`, and
`outputs/final figures and tables/Q2_M3_eight_goal_sensitivity_coefficients.csv`.

---
# Question 3 – Goals Conceded

**Research question:** How are match location and opponent
strength associated with the number of goals conceded
by Ashford United?

**Contributors:** Mahi and Rohit

**Dataset:** ashford_matches.csv

---
## Decision 4 – Q3: Initial Model Choice

**Date:** 09/12/26

**Contributors:** Mahi and Rohit

**Decision:** Investigate Poisson regression as the
initial modelling approach for goals conceded.

**Justification:** Goals conceded is a non-negative
integer count variable. Poisson regression provides an
appropriate starting point for investigating associations
between defensive performance, match location and
opponent rank.

**Response variable:**

- goals_conceded

**Explanatory variables:**

- home_away
- opponent_rank

**Alternative models:** Alternative count models will
be considered if the diagnostic assessment indicates
that the Poisson model is unsuitable.

**Evaluation:** Pending model fitting, model comparison
and diagnostic assessment.

**Final decision:** To be confirmed following the analysis.

---
