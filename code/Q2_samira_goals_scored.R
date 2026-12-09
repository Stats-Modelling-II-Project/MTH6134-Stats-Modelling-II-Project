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

