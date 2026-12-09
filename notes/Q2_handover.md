# Question 2 - Preliminary Analysis and Handover

**Prepared by:** Samira  
**Date:** 09/12/2026  
**Next contributor:** Abel  
**Status:** Preliminary analysis completed; model validation pending.

## 1. Research question

How are match location and opponent strength associated with the number of goals scored by Ashford United?

## 2. Dataset and variables

**Dataset:** `ashford_matches.csv`

- Number of observations: 46 matches.
- Response variable: `goals_scored`.
- Categorical explanatory variable: `home_away`.
- Numerical explanatory variable: `opponent_rank`.
- Reference category: Away.
- Higher numerical opponent ranks represent weaker opponents.

## 3. Exploratory analysis findings

- Ashford scored 60 goals across 46 matches.
- Mean goals scored per match: 1.304.
- Variance of goals scored: 1.994.
- Mean home goals: 1.739.
- Mean away goals: 0.870.
- Fourteen matches ended without Ashford scoring.
- Spearman correlation between opponent rank and goals scored: 0.289.
- One unusual observation was identified: an 8–0 home victory against the opponent ranked 24th.

The eight-goal observation has been retained in the preliminary analysis but requires investigation during model validation.

## 4. Candidate models

Five Poisson regression models with a log link were fitted.

| Model | Specification | AIC | BIC |
|---|---|---:|---:|
| M0 | Intercept only | 144.492 | 146.320 |
| M1 | Match location | 139.696 | 143.353 |
| M2 | Opponent rank | 138.229 | 141.886 |
| M3 | Additive model | 133.433 | 138.919 |
| M4 | Interaction model | 135.072 | 142.386 |

## 5. Preliminary model selection

The additive Poisson regression model (M3) was selected provisionally.

Model specification:

`goals_scored ~ home_away + opponent_rank`

M3 achieved the lowest AIC and BIC among the five candidate models.

Likelihood ratio tests supported retaining opponent rank after accounting for match location (p = 0.00405) and match location after accounting for opponent rank (p = 0.00914).

The interaction did not significantly improve model fit (p = 0.54793), although M4 received relatively similar support under AIC.

## 6. Preliminary statistical findings

| Variable | Goal ratio | 95% Wald CI | P-value |
|---|---:|---:|---:|
| Home vs Away | 2.000 | 1.169–3.421 | 0.01137 |
| Opponent rank | 1.056 | 1.016–1.097 | 0.00507 |

Holding opponent rank constant, expected goals scored at home were twice those scored away.

Holding match location constant, each one-position increase in opponent rank was associated with a 5.59% increase in expected goals.

These findings are conditional on the preliminary Poisson modelling assumptions.

## 7. Remaining analytical work

The following analyses are proposed for model validation:

- Assess Pearson and residual deviance dispersion.
- Examine residuals against fitted values and explanatory variables.
- Assess the assumed log-linear relationship with opponent rank.
- Investigate influential observations using appropriate influence measures.
- Conduct sensitivity analysis with and without the eight-goal observation.
- Compare coefficient estimates, confidence intervals and conclusions across sensitivity models.
- Consider potential dependence between home and away fixtures against the same opponents.
- Investigate alternative count regression models if diagnostics indicate that the Poisson model is inadequate.
- Confirm the final model and regenerate interpretation outputs if required.

The unusual observation should not be permanently excluded solely because it is extreme.

## 8. Reproducibility

The preliminary analysis is contained in:

`Q2_Samira_goals_scored.R`

The preferred preliminary model is stored as `preferred_model` and `m3` when the script is executed.

All exploratory graphs, descriptive statistics, model comparisons and preliminary interpretation outputs are stored in the corresponding shared output folders.

## 9. Recommended final report figure

The preliminary model-based prediction plot is recommended for potential inclusion in the group report:

`Q2_preliminary_prediction_plot.png`

The figure displays predicted mean goals by opponent rank and match location, observed match outcomes and pointwise 95% confidence intervals.

The figure and statistical conclusions should be reassessed following model validation.

## 10. Final status

Preliminary model development, selection and interpretation are complete.

Final model adequacy, sensitivity analysis and statistical conclusions remain pending. Both contributors should review the validated results before finalising Question 2 for the group report.
