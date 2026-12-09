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

print(overall_stats)
print(location_stats)
print(goal_frequency)
print(rank_stats)
