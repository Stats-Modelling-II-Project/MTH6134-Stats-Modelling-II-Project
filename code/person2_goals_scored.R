# Analysis 2: Goals Scored
# Author: Samira Azizi
# Research question: How are match location and opponent strength associated with the number of goals scored?

# 1.  Importing data set 
matches <- read.csv(file.choose())

head(matches)
str(matches)
summary(matches)
dim(matches)
colSums(is.na(matches))

# 2.  Explantory data analysis (EDA) - calculating descriptive statistics
# Overall descriptive statistics
mean(matches$goals_scored)
median(matches$goals_scored)
var(matches$goals_scored)
sd(matches$goals_scored)
range(matches$goals_scored)

# Goals scored by match location
table(matches$home_away)

aggregate(goals_scored ~ home_away,
          data = matches, FUN = mean)

aggregate(goals_scored ~ home_away,
          data = matches, FUN = var)

aggregate(goals_scored ~ home_away,
          data = matches, FUN = sum)

# 3.  Producing explanatory graphs 
# Graph 1 - Distribution of goals scored
barplot(table(matches$goals_scored),
        main = "Distribution of Goals Scored",
        xlab = "Goals scored",
        ylab = "Number of matches",
        col = "steelblue")

# Graph 2 – Goals scored by match location
boxplot(goals_scored ~ home_away,
        data = matches,
        main = "Goals Scored by Match Location",
        xlab = "Match location",
        ylab = "Goals scored",
        col = c("lightblue", "lightgreen"))

# Graph 3 – Goals scored against opponent rank
plot(matches$opponent_rank,
     matches$goals_scored,
     main = "Goals Scored vs Opponent Rank",
     xlab = "Opponent rank",
     ylab = "Goals scored",
     pch = 19,
     col = "steelblue")

# 4.  Statistical modelling
# Set Away as the reference category
matches$home_away <- factor(
  matches$home_away,
  levels = c("Away", "Home")
)

# Null model
m0 <- glm(goals_scored ~ 1,
          family = poisson,
          data = matches)

# Match location model
m1 <- glm(goals_scored ~ home_away,
          family = poisson,
          data = matches)

# Opponent rank model
m2 <- glm(goals_scored ~ opponent_rank,
          family = poisson,
          data = matches)

# Full model
m3 <- glm(goals_scored ~ home_away + opponent_rank,
          family = poisson,
          data = matches)

summary(m3)

# Model comparison
AIC(m0, m1, m2, m3)

# Likelihood ratio tests
anova(m1, m3, test = "Chisq")
anova(m2, m3, test = "Chisq")


