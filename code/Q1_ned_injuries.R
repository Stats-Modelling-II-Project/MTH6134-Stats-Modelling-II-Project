
players <- read.csv("data/league_players.csv")
# 2 Data
nrow(players)                        # Number of players
length(unique(players$team))         # Number of clubs
sum(is.na(players))      # Total missing values
colSums(is.na(players))  # Missing values by variable

summary(players)                     # Descriptive statistics

sum(players$injured)                 # Number of injured players
mean(players$injured) * 100          # Percentage of injured players



aggregate(age ~ injured, data = players, mean)                  # Mean age by injury status
(previous_rates <- aggregate(injured * 100 ~ prev_injuries,
                             data = players, mean))             # Injury prevalence by previous injuries (%)
aggregate(injured * 100 ~ training_load, data = players, mean)  # Injury prevalence by training load (%)
aggregate(injured * 100 ~ team, data = players, mean)           # Injury prevalence by club (%)

# Save Figure 1
png("outputs/exploratory graphs/Q1_previous_injuries.png",
    width = 1200, height = 800, res = 150, bg = "white")

barplot(previous_rates[,2],
        names.arg = previous_rates[,1],
        xlab = "Number of previous injuries",
        ylab = "Injury prevalence (%)",
        ylim = c(0,50),
        col = "lightblue")

dev.off()                # Figure 1: Injury prevalence by previous injuries



# Export overall statistics for CSV1
overall_stats <- c(
  "Number of players" = nrow(players),
  "Number of clubs" = length(unique(players$team)),
  "Total missing values" = sum(is.na(players)),
  "Number of injured players" = sum(players$injured),
  "Percentage injured" = mean(players$injured) * 100,
  setNames(colSums(is.na(players)),
           paste("Missing values:", names(players)))
)

write.csv(data.frame(
  Statistic = names(overall_stats),
  Value = overall_stats
), "outputs/descriptive statistics/Q1_overall_summary.csv", row.names = FALSE)


# Export numerical descriptive statistics for CSV 2
dataset_summary <- t(sapply(players[sapply(players, is.numeric)], summary))

colnames(dataset_summary) <- c(
  "Minimum", "Q1", "Median", "Mean", "Q3", "Maximum"
)

write.csv(data.frame(
  Variable = rownames(dataset_summary),
  dataset_summary
), "outputs/descriptive statistics/Q1_dataset_summary.csv", row.names = FALSE)


# Export grouped statistics for CSV 3
grouped_stats <- rbind(
  data.frame(Statistic = "Mean age by injury status (years)",
             Group = c("Not injured", "Injured"),
             Value = aggregate(age ~ injured, players, mean)[,2]),
  
  data.frame(Statistic = "Injury prevalence by previous injuries (%)",
             Group = previous_rates[,1],
             Value = previous_rates[,2]),
  
  data.frame(Statistic = "Injury prevalence by training load (%)",
             Group = aggregate(injured ~ training_load, players, mean)[,1],
             Value = aggregate(injured ~ training_load, players, mean)[,2] * 100),
  
  data.frame(Statistic = "Injury prevalence by club (%)",
             Group = aggregate(injured ~ team, players, mean)[,1],
             Value = aggregate(injured ~ team, players, mean)[,2] * 100)
)

write.csv(grouped_stats, "outputs/descriptive statistics/Q1_grouped_statistics.csv", row.names = FALSE)




# 4a Model Selection
model_full <- glm(injured ~ age + position + training_load +
                    prev_injuries + bmi + minutes_played,
                  data = players, family = binomial)   # fit the initial full model

summary(model_full)   # initial model estimates

drop1(model_full, test = "Chisq")  # perform likelihood ratio tests


model_reduced1 <- update(model_full, . ~ . - minutes_played) # remove minutes played

drop1(model_reduced1, test = "Chisq") # reassess remaining terms

model_reduced2 <- update(model_reduced1, . ~ . - bmi) # remove BMI

drop1(model_reduced2, test = "Chisq") # reassess remaining terms

model_reduced3 <- update(model_reduced2, . ~ . - position) # remove playing position

drop1(model_reduced3, test = "Chisq") # check remaining terms are significant


# Check whether including club as a random effect improves the model
# Install lme4 if not already installed: install.packages("lme4")
library(lme4)

model_mixed <- glmer(injured ~ age + training_load +
                       prev_injuries + (1 | team),
                     data = players, family = binomial) # random intercept for club

summary(model_mixed) # examine mixed model

AIC(model_reduced3, model_mixed) # compare AIC
BIC(model_reduced3, model_mixed) # compare BIC



# Export likelihood ratio test results
lrt_results <- rbind(
  cbind(Model = "Full",
        drop1(model_full, test = "Chisq")),
  cbind(Model = "Reduced 1",
        drop1(model_reduced1, test = "Chisq")),
  cbind(Model = "Reduced 2",
        drop1(model_reduced2, test = "Chisq")),
  cbind(Model = "Reduced 3",
        drop1(model_reduced3, test = "Chisq"))
)

# Clean variable names and column headings CSV1 4a
lrt_results$Variable <- sub("[0-9]+$", "", rownames(lrt_results))

lrt_results <- lrt_results[, c("Model", "Variable",
                               "Df", "Deviance", "AIC",
                               "LRT", "Pr(>Chi)")]

names(lrt_results)[7] <- "P_value"

write.csv(lrt_results,
          "outputs/model comparisons/Q1_likelihood_ratio_tests.csv",
          row.names = FALSE)

# Export model comparison results CSV2 4a
model_comparison <- data.frame(
  Model = c("Reduced logistic", "Mixed-effects logistic"),
  AIC = c(AIC(model_reduced3), AIC(model_mixed)),
  BIC = c(BIC(model_reduced3), BIC(model_mixed))
)

write.csv(model_comparison,
          "outputs/model comparisons/Q1_AIC_BIC.csv",
          row.names = FALSE)


# Export coefficient estimates for all candidate models
model_coefficients <- rbind(
  cbind(Model = "Full",
        as.data.frame(coef(summary(model_full)))),
  cbind(Model = "Reduced 1",
        as.data.frame(coef(summary(model_reduced1)))),
  cbind(Model = "Reduced 2",
        as.data.frame(coef(summary(model_reduced2)))),
  cbind(Model = "Reduced 3",
        as.data.frame(coef(summary(model_reduced3)))),
  cbind(Model = "Mixed-effects",
        as.data.frame(coef(summary(model_mixed))))
)

# Clean term names and column headings
model_coefficients$Term <- sub("[0-9]+$", "",
                               rownames(model_coefficients))

model_coefficients <- model_coefficients[, c(1, 6, 2:5)]

names(model_coefficients) <- c(
  "Model", "Term", "Estimate",
  "Std_error", "Z_value", "P_value"
)

write.csv(model_coefficients,
          "outputs/model comparisons/Q1_candidate_model_coefficients.csv",
          row.names = FALSE)


# 4b Goodness of fit and diagnostics

res <- rstandard(model_reduced3) # standardised deviance residuals
pred <- fitted(model_reduced3) # predicted injury probabilities

# Save Figure 2: residual plot
png("outputs/diagnostic plots/Q1_deviance_residuals.png",
    width = 1200, height = 800, res = 150, bg = "white")

plot(pred, res,
     xlab = "Fitted injury probabilities",
     ylab = "Standardised deviance residuals")

abline(h = 0, col = "red")

dev.off()

leverage <- hatvalues(model_reduced3) # calculate leverage
summary(leverage)

cook <- cooks.distance(model_reduced3) # calculate Cook's distance
max(cook) # maximum Cook's distance

# Save Figure 3: Cook's distance plot
png("outputs/diagnostic plots/Q1_cooks_distance.png",
    width = 1200, height = 800, res = 150, bg = "white")

plot(cook, type = "h",
     xlab = "Observation number",
     ylab = "Cook's distance")

dev.off()

# Group players by predicted injury probabilities
groups <- cut(pred,
              breaks = unique(quantile(pred, probs = seq(0, 1, 0.1))),
              include.lowest = TRUE)

# Compare observed and predicted injury proportions
goodness_of_fit <- aggregate(
  cbind(observed = players$injured, predicted = pred),
  by = list(group = groups), FUN = mean
)

print(goodness_of_fit)

# Export diagnostic statistics CSV1 4b
diagnostic_stats <- data.frame(
  Statistic = c("Minimum leverage",
                "First quartile leverage",
                "Median leverage",
                "Mean leverage",
                "Third quartile leverage",
                "Maximum leverage",
                "Maximum Cook's distance"),
  Value = c(as.numeric(summary(leverage)), max(cook))
)

write.csv(diagnostic_stats,
          "outputs/diagnostic plots/Q1_diagnostic_statistics.csv",
          row.names = FALSE)

# Export goodness of fit results CSV2 4b
write.csv(goodness_of_fit,
          "outputs/diagnostic plots/Q1_goodness_of_fit.csv",
          row.names = FALSE)


# 4c Interpretation and uncertainty

odds_ratios <- exp(coef(model_reduced3)) # calculate odds ratios
confidence_intervals <- exp(confint(model_reduced3)) # calculate 95% confidence intervals

# Create final results table
final_results <- data.frame(
  Variable = names(odds_ratios),
  Odds_ratio = odds_ratios,
  Lower_95_CI = confidence_intervals[,1],
  Upper_95_CI = confidence_intervals[,2]
)

print(final_results)

# Export final results
write.csv(final_results,
          "outputs/final figures and tables/Q1_odds_ratios_and_CI.csv",
          row.names = FALSE)
