# Run from the repository root.
# Reads:  data/ashford_matches.csv
# Writes: outputs/diagnostic plots/
#         outputs/model comparisons/
#         outputs/final figures and tables/

repo_root <- getwd()
data_file <- file.path(repo_root, "data", "ashford_matches.csv")

if (!file.exists(data_file)) {
  stop("Can't find data/ashford_matches.csv. Set the working directory to the repository root.")
}

diagnostic_dir <- file.path(repo_root, "outputs", "diagnostic plots")
comparison_dir <- file.path(repo_root, "outputs", "model comparisons")
final_dir <- file.path(repo_root, "outputs", "final figures and tables")

dir.create(diagnostic_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(comparison_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(final_dir, recursive = TRUE, showWarnings = FALSE)

matches <- read.csv(data_file, stringsAsFactors = FALSE)
required_vars <- c("goals_scored", "home_away", "opponent_rank")

missing_vars <- setdiff(required_vars, names(matches))
if (length(missing_vars) > 0) {
  stop("Missing required column(s): ", paste(missing_vars, collapse = ", "))
}

matches$source_row <- seq_len(nrow(matches))

# Check the analysis variables before fitting any models.
if (anyNA(matches[required_vars])) {
  stop("There are missing values in the analysis variables. Inspect them before fitting models.")
}
if (any(matches$goals_scored < 0) ||
    any(matches$goals_scored != floor(matches$goals_scored))) {
  stop("goals_scored must contain non-negative whole-number counts.")
}

matches$home_away <- factor(trimws(matches$home_away))
if (!"Away" %in% levels(matches$home_away)) {
  stop("Expected home_away to include the level 'Away'. Check its spelling and capitalization.")
}
matches$home_away <- relevel(matches$home_away, ref = "Away")

# ------------------------------------------------------------
# 1. Fit the preliminary preferred model: additive Poisson M3
# ------------------------------------------------------------

m3 <- glm(
  goals_scored ~ home_away + opponent_rank,
  family = poisson(link = "log"),
  data = matches
)

if (!isTRUE(m3$converged)) {
  warning("M3 did not converge. Check the data and model output.")
}

# ------------------------------------------------------------
# 2. Overdispersion and Poisson goodness-of-fit checks
# ------------------------------------------------------------

pearson_chisq <- sum(residuals(m3, type = "pearson")^2)
resid_deviance <- deviance(m3)
resid_df <- df.residual(m3)

dispersion_results <- data.frame(
  check = c("Pearson dispersion", "Residual deviance dispersion"),
  statistic = c(pearson_chisq, resid_deviance),
  df = c(resid_df, resid_df),
  ratio = c(pearson_chisq / resid_df, resid_deviance / resid_df),
  approximate_p_value = c(
    pchisq(pearson_chisq, df = resid_df, lower.tail = FALSE),
    pchisq(resid_deviance, df = resid_df, lower.tail = FALSE)
  )
)

write.csv(
  dispersion_results,
  file.path(diagnostic_dir, "Q2_dispersion_goodness_of_fit.csv"),
  row.names = FALSE
)
print(dispersion_results)

# Preliminary model coefficients and Wald 95% confidence intervals.
coefficient_table <- function(model, model_name) {
  sm <- summary(model)$coefficients
  critical <- qnorm(0.975)

  data.frame(
    model = model_name,
    term = rownames(sm),
    estimate_log_scale = sm[, "Estimate"],
    standard_error = sm[, "Std. Error"],
    goal_ratio = exp(sm[, "Estimate"]),
    ci_95_low = exp(sm[, "Estimate"] - critical * sm[, "Std. Error"]),
    ci_95_high = exp(sm[, "Estimate"] + critical * sm[, "Std. Error"]),
    p_value = sm[, "Pr(>|z|)"],
    row.names = NULL
  )
}

m3_coefficients <- coefficient_table(m3, "M3 Poisson")
write.csv(
  m3_coefficients,
  file.path(final_dir, "Q2_M3_validated_candidate_coefficients.csv"),
  row.names = FALSE
)

# ------------------------------------------------------------
# 3. Residual diagnostic plots
# ------------------------------------------------------------

png(
  file.path(diagnostic_dir, "Q2_M3_residual_diagnostics.png"),
  width = 1400, height = 1100, res = 160
)

par(mfrow = c(2, 2), mar = c(4, 4, 2, 1))

plot(
  fitted(m3), residuals(m3, type = "pearson"),
  xlab = "Fitted mean goals", ylab = "Pearson residual",
  main = "Residuals vs fitted"
)
abline(h = 0, lty = 2, col = "red")

qqnorm(
  residuals(m3, type = "deviance"),
  main = "Deviance residual Q-Q plot"
)
qqline(residuals(m3, type = "deviance"), col = "red")

plot(
  matches$opponent_rank, residuals(m3, type = "pearson"),
  xlab = "Opponent rank", ylab = "Pearson residual",
  main = "Residuals vs opponent rank"
)
abline(h = 0, lty = 2, col = "red")

boxplot(
  residuals(m3, type = "pearson") ~ matches$home_away,
  xlab = "Match location", ylab = "Pearson residual",
  main = "Residuals by match location"
)
abline(h = 0, lty = 2, col = "red")

dev.off()

# ------------------------------------------------------------
# 4. Leverage and influential-observation checks
# ------------------------------------------------------------

influence_table <- data.frame(
  source_row = matches$source_row,
  goals_scored = matches$goals_scored,
  home_away = matches$home_away,
  opponent_rank = matches$opponent_rank,
  pearson_residual = residuals(m3, type = "pearson"),
  deviance_residual = residuals(m3, type = "deviance"),
  leverage = hatvalues(m3),
  cooks_distance = cooks.distance(m3)
)

n <- nrow(matches)
p <- length(coef(m3))
cook_cutoff <- 4 / n
leverage_cutoff <- 2 * p / n

influence_table$flag_cooks_distance <-
  influence_table$cooks_distance > cook_cutoff
influence_table$flag_leverage <-
  influence_table$leverage > leverage_cutoff

write.csv(
  influence_table,
  file.path(diagnostic_dir, "Q2_M3_influence_and_leverage.csv"),
  row.names = FALSE
)

png(
  file.path(diagnostic_dir, "Q2_M3_influence_plots.png"),
  width = 1400, height = 700, res = 160
)

par(mfrow = c(1, 2), mar = c(4, 4, 2, 1))
plot(
  influence_table$source_row, influence_table$cooks_distance,
  type = "h", xlab = "Original data row", ylab = "Cook's distance",
  main = "Influence by observation"
)
abline(h = cook_cutoff, col = "red", lty = 2)

plot(
  influence_table$source_row, influence_table$leverage,
  type = "h", xlab = "Original data row", ylab = "Leverage",
  main = "Leverage by observation"
)
abline(h = leverage_cutoff, col = "red", lty = 2)

dev.off()

# ------------------------------------------------------------
# 5. Check whether opponent rank has a log-linear effect
# ------------------------------------------------------------

m3_quadratic <- glm(
  goals_scored ~ home_away + opponent_rank + I(opponent_rank^2),
  family = poisson(link = "log"),
  data = matches
)

rank_shape_test <- anova(m3, m3_quadratic, test = "Chisq")
rank_shape_table <- as.data.frame(rank_shape_test)
rank_shape_table$model <- rownames(rank_shape_table)
rownames(rank_shape_table) <- NULL

write.csv(
  rank_shape_table,
  file.path(comparison_dir, "Q2_opponent_rank_linearity_check.csv"),
  row.names = FALSE
)

# Plot the observed counts and fitted curves from linear and quadratic models.
rank_grid <- expand.grid(
  opponent_rank = seq(
    min(matches$opponent_rank),
    max(matches$opponent_rank),
    length.out = 100
  ),
  home_away = levels(matches$home_away)
)
rank_grid$home_away <- factor(
  rank_grid$home_away,
  levels = levels(matches$home_away)
)

rank_grid$fit_linear <- predict(m3, newdata = rank_grid, type = "response")
rank_grid$fit_quadratic <- predict(
  m3_quadratic, newdata = rank_grid, type = "response"
)

png(
  file.path(diagnostic_dir, "Q2_opponent_rank_fitted_relationship.png"),
  width = 1200, height = 800, res = 160
)

location_levels <- levels(matches$home_away)
par(mfrow = c(1, length(location_levels)), mar = c(4, 4, 3, 1))

for (location in location_levels) {
  observed <- matches$home_away == location
  grid_location <- rank_grid$home_away == location

  plot(
    matches$opponent_rank[observed],
    matches$goals_scored[observed],
    xlab = "Opponent rank", ylab = "Goals scored",
    main = paste("Location:", location),
    pch = 16
  )
  lines(
    rank_grid$opponent_rank[grid_location],
    rank_grid$fit_linear[grid_location],
    col = "blue", lwd = 2
  )
  lines(
    rank_grid$opponent_rank[grid_location],
    rank_grid$fit_quadratic[grid_location],
    col = "red", lwd = 2, lty = 2
  )
  legend(
    "topleft",
    legend = c("Linear rank", "Quadratic rank"),
    col = c("blue", "red"), lty = c(1, 2), lwd = 2, bty = "n"
  )
}

dev.off()

# ------------------------------------------------------------
# 6. Sensitivity analysis for the unusual eight-goal match
# ------------------------------------------------------------

eight_goal_rows <- which(
  matches$goals_scored == 8 & matches$home_away == "Home"
)

sensitivity_results <- m3_coefficients
sensitivity_results$analysis <- "All matches"

if (length(eight_goal_rows) == 0) {
  message("No 8-goal home match was found; check the data and coding.")
} else {
  matches_without_eight <- matches[-eight_goal_rows, ]

  m3_without_eight <- glm(
    goals_scored ~ home_away + opponent_rank,
    family = poisson(link = "log"),
    data = matches_without_eight
  )

  without_eight_coefficients <- coefficient_table(
    m3_without_eight, "M3 without 8-goal match"
  )
  without_eight_coefficients$analysis <- "Without 8-goal match"

  sensitivity_results <- rbind(
    sensitivity_results,
    without_eight_coefficients
  )

  write.csv(
    matches[eight_goal_rows, ],
    file.path(diagnostic_dir, "Q2_eight_goal_observation.csv"),
    row.names = FALSE
  )
}

write.csv(
  sensitivity_results,
  file.path(final_dir, "Q2_M3_eight_goal_sensitivity_coefficients.csv"),
  row.names = FALSE
)

# ------------------------------------------------------------
# 7. Check for repeated matches against the same opponent
# ------------------------------------------------------------

# Use an opponent-name column if present. Otherwise opponent_rank is used
# as a proxy, assuming each rank identifies one opponent.
opponent_name_candidates <- c(
  "opponent", "opponent_name", "opponent_team",
  "opposition", "opposition_name"
)
opponent_name_column <- intersect(opponent_name_candidates, names(matches))

if (length(opponent_name_column) > 0) {
  opponent_id <- as.character(matches[[opponent_name_column[1]]])
  opponent_id_source <- opponent_name_column[1]
} else {
  opponent_id <- as.character(matches$opponent_rank)
  opponent_id_source <- "opponent_rank (proxy; verify ranks identify opponents)"
}

opponent_counts <- as.data.frame(table(opponent_id), stringsAsFactors = FALSE)
names(opponent_counts) <- c("opponent_id", "number_of_matches")
opponent_counts <- opponent_counts[order(-opponent_counts$number_of_matches), ]
opponent_counts$source_used <- opponent_id_source

write.csv(
  opponent_counts,
  file.path(diagnostic_dir, "Q2_repeated_opponent_matches.csv"),
  row.names = FALSE
)

# Explore dependence using paired home and away Pearson residuals.
# Rank is a proxy here because the dataset does not name opponents.
paired_rows <- data.frame(
  opponent_id = opponent_id,
  location = as.character(matches$home_away),
  residual = residuals(m3, type = "pearson")
)
home_rows <- subset(paired_rows, location == "Home", select = c(opponent_id, residual))
away_rows <- subset(paired_rows, location == "Away", select = c(opponent_id, residual))
names(home_rows)[2] <- "home_residual"
names(away_rows)[2] <- "away_residual"
if (!anyDuplicated(home_rows$opponent_id) && !anyDuplicated(away_rows$opponent_id)) {
  residual_pairs <- merge(home_rows, away_rows, by = "opponent_id")
  if (nrow(residual_pairs) >= 3) {
    paired_test <- cor.test(residual_pairs$home_residual, residual_pairs$away_residual)
    paired_summary <- data.frame(
      id_source = opponent_id_source,
      pairs = nrow(residual_pairs),
      correlation = unname(paired_test$estimate),
      ci_95_low = paired_test$conf.int[1],
      ci_95_high = paired_test$conf.int[2],
      exploratory_p_value = paired_test$p.value
    )
    write.csv(residual_pairs, file.path(diagnostic_dir, "Q2_paired_residuals.csv"), row.names = FALSE)
    write.csv(paired_summary, file.path(diagnostic_dir, "Q2_paired_residual_dependence.csv"), row.names = FALSE)
  }
}

# If there are repeated opponents and glmmTMB is installed, fit a Poisson
# random-intercept model as a dependence sensitivity check.
if (any(opponent_counts$number_of_matches > 1)) {
  if (requireNamespace("glmmTMB", quietly = TRUE)) {
    matches$opponent_group <- factor(opponent_id)

    opponent_random_intercept <- tryCatch(
      glmmTMB::glmmTMB(
        goals_scored ~ home_away + opponent_rank + (1 | opponent_group),
        family = poisson(link = "log"),
        data = matches
      ),
      error = function(e) {
        message("Random-intercept model failed: ", conditionMessage(e))
        NULL
      }
    )

    if (!is.null(opponent_random_intercept)) {
      random_effect_coefficients <- as.data.frame(
        summary(opponent_random_intercept)$coefficients$cond
      )
      random_effect_coefficients$term <- rownames(
        summary(opponent_random_intercept)$coefficients$cond
      )
      rownames(random_effect_coefficients) <- NULL

      write.csv(
        random_effect_coefficients,
        file.path(comparison_dir, "Q2_opponent_random_intercept_coefficients.csv"),
        row.names = FALSE
      )
      saveRDS(
        opponent_random_intercept,
        file.path(final_dir, "Q2_opponent_random_intercept_model.rds")
      )
    }
  } else {
    message(
      "Repeated opponents were found. glmmTMB is not installed, ",
      "so no random-intercept model was fitted."
    )
  }
} else {
  message("No repeated opponents were identified using ", opponent_id_source, ".")
}

# ------------------------------------------------------------
# 8. Consider a negative-binomial alternative if overdispersion is indicated
# ------------------------------------------------------------

pearson_ratio <- pearson_chisq / resid_df
pearson_gof_p <- pchisq(
  pearson_chisq, df = resid_df, lower.tail = FALSE
)

if (pearson_ratio > 1 && pearson_gof_p < 0.05) {
  if (requireNamespace("MASS", quietly = TRUE)) {
    m3_negative_binomial <- MASS::glm.nb(
      goals_scored ~ home_away + opponent_rank,
      data = matches
    )

    nb_coefficients <- coefficient_table(
      m3_negative_binomial, "Negative binomial"
    )

    write.csv(
      nb_coefficients,
      file.path(comparison_dir, "Q2_negative_binomial_coefficients.csv"),
      row.names = FALSE
    )

    model_comparison <- data.frame(
      model = c("M3 Poisson", "Negative binomial"),
      AIC = c(AIC(m3), AIC(m3_negative_binomial))
    )

    write.csv(
      model_comparison,
      file.path(comparison_dir, "Q2_Poisson_negative_binomial_AIC.csv"),
      row.names = FALSE
    )

    saveRDS(
      m3_negative_binomial,
      file.path(final_dir, "Q2_negative_binomial_candidate.rds")
    )
  } else {
    message("Overdispersion was indicated, but MASS is unavailable for glm.nb().")
  }
} else {
  message(
    "The Pearson dispersion check did not trigger the negative-binomial fit. ",
    "Review residual plots and the dispersion table before concluding."
  )
}

# Save the fitted M3 candidate so it can be reviewed and compared later.
saveRDS(m3, file.path(final_dir, "Q2_M3_validated_candidate.rds"))

message("Validation script finished. Review the CSVs and plots before deciding on a final model.")
