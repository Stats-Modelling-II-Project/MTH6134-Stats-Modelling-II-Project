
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
