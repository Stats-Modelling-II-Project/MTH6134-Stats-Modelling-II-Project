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

