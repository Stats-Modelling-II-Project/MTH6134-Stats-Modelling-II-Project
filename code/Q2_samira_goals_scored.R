# ==========================================================
# MTH6134 - Statistical Modelling II
# Group Project - Question 2
# Author: Samira
#
# Research Question:
# How are match location and opponent strength associated
# with the number of goals scored by Ashford United?
# ==========================================================


# 1. DATA IMPORT
# ----------------------------------------------------------

matches <- read.csv("data/ashford_matches.csv")


# 2. INITIAL DATA INSPECTION
# ----------------------------------------------------------

# View the first six observations
head(matches)
# Check the dimensions of the dataset
dim(matches)
# Identify the variable names
names(matches)
# Examine the structure and data types
str(matches)
# Obtain an initial summary of the dataset
summary(matches)
# Check for missing values in each variable
colSums(is.na(matches))
# Examine the categories of match location
table(matches$home_away)
# Examine the frequency of goals scored
table(matches$goals_scored)
# Check the range of opponent rankings
range(matches$opponent_rank)


# 3. DATA PREPARATION
# ----------------------------------------------------------

# Select variables relevant to Question 2
q2_data <- matches[, c("goals_scored",
                       "home_away",
                       "opponent_rank")]

# Check for missing values
colSums(is.na(q2_data))

# Check that goals scored contains valid count values
all(q2_data$goals_scored >= 0 &
      q2_data$goals_scored %% 1 == 0)

# Check the original match location categories
unique(q2_data$home_away)

# Convert match location into a categorical variable
# Use Away as the reference category
q2_data$home_away <- factor(
  q2_data$home_away,
  levels = c("Away", "Home")
)

# Check the reference category
levels(q2_data$home_away)

# Check opponent rank is numeric
is.numeric(q2_data$opponent_rank)

# Check opponent rankings are within the valid range
all(q2_data$opponent_rank %in% 1:24)

# Check for missing values after variable coding
colSums(is.na(q2_data))

# Inspect the prepared dataset
str(q2_data)
summary(q2_data)
dim(q2_data)


# 4. DESCRIPTIVE STATISTICS
# ----------------------------------------------------------
# 4.1 Overall goals scored statistics

overall_stats <- data.frame(
  Matches = nrow(q2_data),
  Total_Goals = sum(q2_data$goals_scored),
  Mean = mean(q2_data$goals_scored),
  Median = median(q2_data$goals_scored),
  SD = sd(q2_data$goals_scored),
  Variance = var(q2_data$goals_scored),
  Minimum = min(q2_data$goals_scored),
  Maximum = max(q2_data$goals_scored),
  Zero_Goal_Matches = sum(q2_data$goals_scored == 0)
)

# Display results
print(overall_stats)

# Save descriptive statistics
write.csv(
  overall_stats,
  "outputs/descriptive statistics/Q2_overall_summary.csv",
  row.names = FALSE
)

# 4.2 Goals scored by match location

location_stats <- do.call(
  rbind,
  lapply(split(q2_data$goals_scored,
               q2_data$home_away),
         function(x) {
           data.frame(
             Matches = length(x),
             Total_Goals = sum(x),
             Mean = mean(x),
             Median = median(x),
             SD = sd(x),
             Variance = var(x),
             Minimum = min(x),
             Maximum = max(x),
             Zero_Goal_Matches = sum(x == 0)
           )
         })
)

# Add match location as a column
location_stats <- data.frame(
  Location = rownames(location_stats),
  location_stats,
  row.names = NULL
)

# Display results
print(location_stats)

# Save results
write.csv(
  location_stats,
  "outputs/descriptive Statistics/Q2_home_away_summary.csv",
  row.names = FALSE
)

# 4.3 Frequency distribution of goals scored

goal_frequency <- as.data.frame(
  table(q2_data$goals_scored)
)

# Rename columns
names(goal_frequency) <- c("Goals_Scored", "Frequency")

# Calculate percentages
goal_frequency$Percentage <- round(
  100 * goal_frequency$Frequency / nrow(q2_data),
  2
)

# Display results
print(goal_frequency)

# Save results
write.csv(
  goal_frequency,
  "outputs/descriptive statistics/Q2_goal_frequency.csv",
  row.names = FALSE
)

#4.4 Opponent rank descriptive statistics

rank_stats <- data.frame(
  Mean_Rank = mean(q2_data$opponent_rank),
  Median_Rank = median(q2_data$opponent_rank),
  SD_Rank = sd(q2_data$opponent_rank),
  Minimum_Rank = min(q2_data$opponent_rank),
  Maximum_Rank = max(q2_data$opponent_rank),
  Spearman_Correlation = cor(
    q2_data$opponent_rank,
    q2_data$goals_scored,
    method = "spearman"
  )
)

# Display results
print(rank_stats)

# Save results
write.csv(
  rank_stats,
  "outputs/descriptive statistics/Q2_opponent_rank_summary.csv",
  row.names = FALSE
)

# Checking results
print(overall_stats)
print(location_stats)
print(goal_frequency)
print(rank_stats)

# 5. EXPLORATORY GRAPHS
# ----------------------------------------------------------

library(ggplot2)

# Define the output folder
graph_folder <- "outputs/exploratory graphs"

# Ensure the output folder exists
dir.create(graph_folder,
           recursive = TRUE,
           showWarnings = FALSE)

# Set a consistent theme for all graphs
theme_set(theme_minimal(base_size = 12))

# 5.1 Distribution of goals scored

p1 <- ggplot(q2_data, aes(x = goals_scored)) +
  geom_bar(fill = "steelblue", colour = "white") +
  scale_x_continuous(breaks = 0:8) +
  labs(
    title = "Distribution of Goals Scored",
    x = "Goals scored per match",
    y = "Number of matches"
  )

print(p1)

ggsave(
  file.path(graph_folder, "Q2_goals_scored_distribution.png"),
  plot = p1,
  width = 7,
  height = 5,
  dpi = 300
)

# 5.2 Goals scored by match location

p2 <- ggplot(
  q2_data,
  aes(x = home_away,
      y = goals_scored,
      fill = home_away)
) +
  geom_boxplot(
    alpha = 0.6,
    outlier.shape = NA,
    width = 0.5
  ) +
  geom_jitter(
    position = position_jitter(
      width = 0.12,
      height = 0,
      seed = 6134
    ),
    alpha = 0.6,
    size = 2
  ) +
  scale_fill_manual(
    values = c("Away" = "grey70",
               "Home" = "steelblue")
  ) +
  scale_y_continuous(breaks = 0:8) +
  labs(
    title = "Goals Scored by Match Location",
    x = "Match location",
    y = "Goals scored"
  ) +
  theme(legend.position = "none")

print(p2)

ggsave(
  file.path(graph_folder, "Q2_goals_scored_home_away.png"),
  plot = p2,
  width = 7,
  height = 5,
  dpi = 300
)

# 5.3 Goals scored against opponent rank

p3 <- ggplot(
  q2_data,
  aes(x = opponent_rank,
      y = goals_scored)
) +
  geom_point(
    position = position_jitter(
      width = 0.15,
      height = 0,
      seed = 6134
    ),
    colour = "steelblue",
    size = 2.5,
    alpha = 0.7
  ) +
  geom_smooth(
    method = "glm",
    formula = y ~ x,
    method.args = list(family = poisson()),
    se = TRUE,
    colour = "darkblue"
  ) +
  scale_x_continuous(breaks = seq(1, 24, by = 2)) +
  scale_y_continuous(breaks = 0:8) +
  labs(
    title = "Goals Scored Against Opponent Rank",
    x = "Opponent rank (higher = weaker opponent)",
    y = "Goals scored"
  )

print(p3)

ggsave(
  file.path(graph_folder, "Q2_goals_scored_opponent_rank.png"),
  plot = p3,
  width = 7,
  height = 5,
  dpi = 300
)

# 5.4 Goals scored against opponent rank by location

p4 <- ggplot(
  q2_data,
  aes(x = opponent_rank,
      y = goals_scored,
      colour = home_away)
) +
  geom_point(
    position = position_jitter(
      width = 0.15,
      height = 0,
      seed = 6134
    ),
    size = 2.5,
    alpha = 0.7
  ) +
  geom_smooth(
    method = "glm",
    formula = y ~ x,
    method.args = list(family = poisson()),
    se = FALSE
  ) +
  scale_colour_manual(
    values = c("Away" = "darkorange",
               "Home" = "steelblue")
  ) +
  scale_x_continuous(breaks = seq(1, 24, by = 2)) +
  scale_y_continuous(breaks = 0:8) +
  labs(
    title = "Goals Scored by Opponent Rank and Location",
    x = "Opponent rank (higher = weaker opponent)",
    y = "Goals scored",
    colour = "Match location"
  ) +
  theme(legend.position = "bottom")

print(p4)

ggsave(
  file.path(graph_folder, "Q2_goals_rank_by_location.png"),
  plot = p4,
  width = 7,
  height = 5,
  dpi = 300
)

# 5.5 Investigate unusually high scoring observation

matches[matches$goals_scored == 8, ]


# 6. INITIAL POISSON REGRESSION MODELS
# ----------------------------------------------------------

# 6.1 Model 0: Intercept-only model

m0 <- glm(
  goals_scored ~ 1,
  family = poisson(link = "log"),
  data = q2_data
)

summary(m0)

# Estimated mean goals scored
exp(coef(m0))

# 6.2 Model 1: Match location

m1 <- glm(
  goals_scored ~ home_away,
  family = poisson(link = "log"),
  data = q2_data
)

summary(m1)

# Exponentiated coefficients
exp(coef(m1))

# 6.3 Model 2: Opponent rank

m2 <- glm(
  goals_scored ~ opponent_rank,
  family = poisson(link = "log"),
  data = q2_data
)

summary(m2)

# Exponentiated coefficients
exp(coef(m2))

# 6.4 Model 3: Additive model

m3 <- glm(
  goals_scored ~ home_away + opponent_rank,
  family = poisson(link = "log"),
  data = q2_data
)

summary(m3)

# Exponentiated coefficients
exp(coef(m3))

# 6.5 Model 4: Interaction model

m4 <- glm(
  goals_scored ~ home_away * opponent_rank,
  family = poisson(link = "log"),
  data = q2_data
)

summary(m4)

# Exponentiated coefficients
exp(coef(m4))

# 6.6 Check candidate model fitting

candidate_models <- list(
  M0 = m0,
  M1 = m1,
  M2 = m2,
  M3 = m3,
  M4 = m4
)

# Check whether all models converged
sapply(candidate_models, function(model) {
  model$converged
})

# Check the number of observations used
sapply(candidate_models, nobs)

# Check the number of estimated parameters
sapply(candidate_models, function(model) {
  length(coef(model))
})

# 6.7 Extract candidate model coefficients

model_coefficients <- do.call(
  rbind,
  lapply(names(candidate_models), function(model_name) {
    
    model <- candidate_models[[model_name]]
    coefficients <- coef(summary(model))
    
    data.frame(
      Model = model_name,
      Term = rownames(coefficients),
      Estimate = coefficients[, 1],
      Standard_Error = coefficients[, 2],
      Z_Value = coefficients[, 3],
      P_Value = coefficients[, 4],
      Exp_Coefficient = exp(coefficients[, 1]),
      row.names = NULL
    )
  })
)

# Display coefficient table
print(model_coefficients)

# Define output folder
model_folder <- "outputs/model comparisons"

dir.create(
  model_folder,
  recursive = TRUE,
  showWarnings = FALSE
)

# Save coefficient table
write.csv(
  model_coefficients,
  file.path(model_folder,
            "Q2_candidate_model_coefficients.csv"),
  row.names = FALSE
)

# Interpret the figures for each model
summary(m0)
summary(m1)
summary(m2)
summary(m3)
summary(m4)


# 7. MODEL COMPARISON AND SELECTION
# ----------------------------------------------------------

# 7.1 Compare candidate models using AIC and BIC

model_comparison <- data.frame(
  Model = names(candidate_models),
  Specification = c(
    "Intercept only",
    "Match location",
    "Opponent rank",
    "Additive model",
    "Interaction model"
  ),
  Parameters = sapply(candidate_models, function(m) {
    length(coef(m))
  }),
  AIC = sapply(candidate_models, AIC),
  BIC = sapply(candidate_models, BIC),
  Residual_Deviance = sapply(candidate_models, deviance),
  Residual_DF = sapply(candidate_models, df.residual),
  row.names = NULL
)

# Calculate differences from the lowest AIC and BIC
model_comparison$Delta_AIC <-
  model_comparison$AIC - min(model_comparison$AIC)

model_comparison$Delta_BIC <-
  model_comparison$BIC - min(model_comparison$BIC)

# Rank models by AIC
model_comparison <- model_comparison[
  order(model_comparison$AIC), ]

# Display results
print(model_comparison)

# Save model comparison table
write.csv(
  model_comparison,
  file.path(model_folder, "Q2_model_comparison.csv"),
  row.names = FALSE
)

# 7.2 Likelihood ratio tests between nested models

# Does match location improve the baseline model?
lrt_01 <- anova(m0, m1, test = "Chisq")

# Does opponent rank improve the baseline model?
lrt_02 <- anova(m0, m2, test = "Chisq")

# Does opponent rank improve the location-only model?
lrt_13 <- anova(m1, m3, test = "Chisq")

# Does match location improve the rank-only model?
lrt_23 <- anova(m2, m3, test = "Chisq")

# Does the interaction improve the additive model?
lrt_34 <- anova(m3, m4, test = "Chisq")

# Does the additive model improve the baseline model?
lrt_03 <- anova(m0, m3, test = "Chisq")

# Display all likelihood ratio tests
print(lrt_01)
print(lrt_02)
print(lrt_13)
print(lrt_23)
print(lrt_34)
print(lrt_03)

# 7.3 Summarise likelihood ratio tests

lrt_results <- list(
  "M0 vs M1" = lrt_01,
  "M0 vs M2" = lrt_02,
  "M1 vs M3" = lrt_13,
  "M2 vs M3" = lrt_23,
  "M3 vs M4" = lrt_34,
  "M0 vs M3" = lrt_03
)

lrt_table <- do.call(
  rbind,
  lapply(names(lrt_results), function(comparison) {
    
    result <- lrt_results[[comparison]]
    
    data.frame(
      Comparison = comparison,
      DF = result$Df[2],
      Deviance_Difference = result$Deviance[2],
      P_Value = result[["Pr(>Chi)"]][2]
    )
  })
)

# Indicate statistical significance
lrt_table$Significant_5_Percent <-
  lrt_table$P_Value < 0.05

# Display results
print(lrt_table)

# Save likelihood ratio test results
write.csv(
  lrt_table,
  file.path(model_folder,
            "Q2_likelihood_ratio_tests.csv"),
  row.names = FALSE
)

# 7.4 Visualise model comparison

p5 <- ggplot(
  model_comparison,
  aes(
    x = reorder(Model, -Delta_AIC),
    y = Delta_AIC,
    fill = Model == "M3"
  )
) +
  geom_col(width = 0.65) +
  geom_text(
    aes(label = round(Delta_AIC, 2)),
    hjust = -0.2,
    size = 4
  ) +
  geom_hline(
    yintercept = 2,
    linetype = "dashed",
    colour = "grey40"
  ) +
  scale_fill_manual(
    values = c("TRUE" = "steelblue",
               "FALSE" = "grey70")
  ) +
  scale_y_continuous(
    expand = expansion(mult = c(0, 0.15))
  ) +
  coord_flip() +
  labs(
    title = "Comparison of Candidate Poisson Models",
    subtitle = "Lower Delta AIC indicates greater relative support",
    x = "Candidate model",
    y = "Delta AIC"
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "none")

print(p5)

ggsave(
  file.path(model_folder,
            "Q2_model_AIC_comparison.png"),
  plot = p5,
  width = 7,
  height = 5,
  dpi = 300
)

# 7.5 Identify the preferred preliminary model

# Identify the model with the lowest AIC
best_aic_model <- model_comparison$Model[
  which.min(model_comparison$AIC)
]

# Identify the model with the lowest BIC
best_bic_model <- model_comparison$Model[
  which.min(model_comparison$BIC)
]

print(best_aic_model)
print(best_bic_model)

# Preliminary selection based on model comparison
# Subject to diagnostic and sensitivity analyses

preferred_model <- m3

summary(preferred_model)

# Checking results and graphs

print(model_comparison)
print(lrt_table)
print(best_aic_model)
print(best_bic_model)


# 8. PRELIMINARY MODEL INTERPRETATION
# ----------------------------------------------------------

# 8.1 Extract coefficients and confidence intervals

coef_summary <- coef(summary(preferred_model))

coef_ci <- confint.default(
  preferred_model,
  level = 0.95
)

interpretation_table <- data.frame(
  Term = rownames(coef_summary),
  Estimate = coef_summary[, 1],
  Standard_Error = coef_summary[, 2],
  P_Value = coef_summary[, 4],
  Goal_Ratio = exp(coef_summary[, 1]),
  Lower_95_CI = exp(coef_ci[, 1]),
  Upper_95_CI = exp(coef_ci[, 2]),
  Percentage_Change =
    (exp(coef_summary[, 1]) - 1) * 100,
  row.names = NULL
)

# Remove intercept from interpretation table
interpretation_table <- interpretation_table[
  interpretation_table$Term != "(Intercept)", ]

print(interpretation_table)

# 8.2 Visualise estimated goal ratios

interpretation_table$Variable <- c(
  "Home vs Away",
  "Opponent rank (per position)"
)

p6 <- ggplot(
  interpretation_table,
  aes(x = Variable, y = Goal_Ratio)
) +
  geom_hline(
    yintercept = 1,
    linetype = "dashed",
    colour = "grey40"
  ) +
  geom_errorbar(
    aes(
      ymin = Lower_95_CI,
      ymax = Upper_95_CI
    ),
    width = 0.15,
    colour = "steelblue"
  ) +
  geom_point(
    size = 3.5,
    colour = "steelblue"
  ) +
  scale_y_log10() +
  coord_flip() +
  labs(
    title = "Estimated Associations with Goals Scored",
    subtitle = "Preliminary additive Poisson model",
    x = NULL,
    y = "Expected goal ratio (95% CI)"
  ) +
  theme_minimal(base_size = 12)

print(p6)

# 8.3 Generate model-based predictions

prediction_data <- expand.grid(
  opponent_rank = 1:24,
  home_away = factor(
    c("Away", "Home"),
    levels = levels(q2_data$home_away)
  )
)

# Obtain predictions on the log scale
predictions <- predict(
  preferred_model,
  newdata = prediction_data,
  type = "link",
  se.fit = TRUE
)

# Transform predictions to the response scale
prediction_data$Expected_Goals <-
  exp(predictions$fit)

prediction_data$Lower_95_CI <-
  exp(predictions$fit -
        1.96 * predictions$se.fit)

prediction_data$Upper_95_CI <-
  exp(predictions$fit +
        1.96 * predictions$se.fit)

print(prediction_data)

# 8.4 Predictions at selected opponent ranks

selected_predictions <- subset(
  prediction_data,
  opponent_rank %in% c(1, 6, 12, 18, 24)
)

selected_predictions <- selected_predictions[
  order(
    selected_predictions$opponent_rank,
    selected_predictions$home_away
  ), ]

print(selected_predictions)

# 8.5 Plot predicted goals with confidence intervals

p7 <- ggplot(
  prediction_data,
  aes(
    x = opponent_rank,
    y = Expected_Goals,
    colour = home_away,
    fill = home_away
  )
) +
  geom_ribbon(
    aes(
      ymin = Lower_95_CI,
      ymax = Upper_95_CI
    ),
    alpha = 0.15,
    colour = NA
  ) +
  geom_line(linewidth = 1.1) +
  geom_point(
    data = q2_data,
    aes(
      x = opponent_rank,
      y = goals_scored,
      colour = home_away
    ),
    inherit.aes = FALSE,
    position = position_jitter(
      width = 0.15,
      height = 0,
      seed = 6134
    ),
    alpha = 0.45,
    size = 2
  ) +
  scale_colour_manual(
    values = c(
      "Away" = "darkorange",
      "Home" = "steelblue"
    )
  ) +
  scale_fill_manual(
    values = c(
      "Away" = "darkorange",
      "Home" = "steelblue"
    )
  ) +
  scale_x_continuous(
    breaks = c(1, 6, 12, 18, 24)
  ) +
  labs(
    title = "Predicted Goals by Opponent Rank and Location",
    subtitle = "Additive Poisson model with 95% confidence intervals",
    x = "Opponent rank (higher = weaker opponent)",
    y = "Goals scored per match",
    colour = "Match location",
    fill = "Match location"
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

print(p7)

# 8.6 Save preliminary interpretation outputs

final_folder <-
  "outputs/final figures and tables"

dir.create(
  final_folder,
  recursive = TRUE,
  showWarnings = FALSE
)

# Save coefficient interpretation table
write.csv(
  interpretation_table,
  file.path(
    final_folder,
    "Q2_preliminary_coefficient_interpretation.csv"
  ),
  row.names = FALSE
)

# Save all model predictions
write.csv(
  prediction_data,
  file.path(
    final_folder,
    "Q2_preliminary_model_predictions.csv"
  ),
  row.names = FALSE
)

# Save selected predictions
write.csv(
  selected_predictions,
  file.path(
    final_folder,
    "Q2_preliminary_selected_predictions.csv"
  ),
  row.names = FALSE
)

# Save coefficient plot
ggsave(
  file.path(
    final_folder,
    "Q2_preliminary_coefficient_plot.png"
  ),
  plot = p6,
  width = 7,
  height = 5,
  dpi = 300
)

# Save model prediction plot
ggsave(
  file.path(
    final_folder,
    "Q2_preliminary_prediction_plot.png"
  ),
  plot = p7,
  width = 8,
  height = 5,
  dpi = 300
)

# Checking results

print(interpretation_table)
print(selected_predictions)


# 9. FINAL CHECKS AND HANDOVER
# ----------------------------------------------------------

# 9.1 Confirm candidate models converged

convergence_check <- sapply(
  candidate_models,
  function(m) m$converged
)

print(convergence_check)

# 9.2 Confirm all models used the same observations

observation_check <- sapply(
  candidate_models,
  nobs
)

print(observation_check)

# 9.3 Confirm preliminary model selection

print(formula(preferred_model))
print(AIC(preferred_model))
print(BIC(preferred_model))

# 9.4 Confirm reference category

print(levels(q2_data$home_away))

# 9.5 Record software and package versions

sessionInfo()

