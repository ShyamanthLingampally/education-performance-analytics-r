# Massachusetts School SAT Analytics using R
# Author: Shyamanth Lingampally

rm(list = ls())

library(dplyr)
library(ggplot2)
library(ggrepel)
library(gridExtra)
library(caret)
library(glmnet)
library(Amelia)
library(reshape2)
library(MASS)

options(scipen = 999)

source("scripts/setup_functions.R")

dir.create("outputs", showWarnings = FALSE)
dir.create("outputs/plots", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# Load the data
school.data <- readRDS("data/school_data.rds")

# 1. Data Cleaning and Processing ------------------------------------------

# A. Initial summary
initial_summary <- datasummary(school.data)
write.csv(initial_summary, "outputs/tables/initial_data_summary.csv")

# B. Duplicate records
num_duplicates <- sum(duplicated(school.data))
school.data <- school.data[!duplicated(school.data), ]
remaining_duplicates <- sum(duplicated(school.data))
records_after_duplicate_removal <- nrow(school.data)

# C. Missing values heatmap
png("outputs/plots/missing_values_heatmap.png", width = 1200, height = 800)
missmap(school.data, main = "Missing Values Heatmap", col = c("yellow", "red"), legend = TRUE)
dev.off()

# D. Total missing values
total_missing <- sum(is.na(school.data))

# E. Remove missing records
school.data <- na.omit(school.data)
records_after_missing_value_removal <- nrow(school.data)

# F. Summary after cleaning
clean_summary <- datasummary(school.data)
write.csv(clean_summary, "outputs/tables/clean_data_summary.csv")

# Save data quality summary
data_quality_summary <- data.frame(
  metric = c(
    "duplicate_records_initial",
    "remaining_duplicate_records_after_removal",
    "records_after_duplicate_removal",
    "missing_values_total",
    "records_after_missing_value_removal"
  ),
  value = c(
    num_duplicates,
    remaining_duplicates,
    records_after_duplicate_removal,
    total_missing,
    records_after_missing_value_removal
  )
)
write.csv(data_quality_summary, "outputs/tables/data_quality_summary.csv", row.names = FALSE)

# G. Economic disadvantage levels
school.data$EconDisadvantage.Levels <- cut(
  school.data$Economically.Disadvantaged.Pct,
  breaks = 3,
  labels = c("low", "middle", "high")
)

# H. Average economically disadvantaged percentage by level
econ_summary <- school.data %>%
  group_by(EconDisadvantage.Levels) %>%
  summarise(
    avg_EconDisadvantaged = mean(Economically.Disadvantaged.Pct, na.rm = TRUE),
    count = n(),
    .groups = "drop"
  )
write.csv(econ_summary, "outputs/tables/economic_disadvantage_summary.csv", row.names = FALSE)

# Save cleaned data
write.csv(school.data, "outputs/tables/clean_school_data.csv")

# 2. Data Visualization and Insights ---------------------------------------

p1 <- ggplot(school.data, aes(x = EconDisadvantage.Levels, y = Avg.SAT)) +
  geom_boxplot(outlier.shape = NA) +
  geom_jitter(aes(color = White.Pct), size = 3, width = 0.2) +
  scale_color_gradient(low = "black", high = "lightblue") +
  theme_minimal() +
  labs(
    title = "Avg.SAT by Economic Disadvantage Levels",
    x = "Economic Disadvantage Level",
    y = "Average SAT Score",
    color = "White.Pct"
  )
ggsave("outputs/plots/avg_sat_by_economic_disadvantage.png", p1, width = 9, height = 6)

p2 <- ggplot(school.data, aes(x = factor(Asst.Level), y = Avg.SAT)) +
  geom_boxplot(outlier.shape = NA) +
  geom_jitter(aes(color = White.Pct), size = 3, width = 0.2) +
  scale_color_gradient(low = "darkgreen", high = "lightblue") +
  theme_minimal() +
  labs(
    title = "Avg.SAT by Assistance Level",
    x = "Assistance Level",
    y = "Average SAT Score",
    color = "White.Pct"
  )
ggsave("outputs/plots/avg_sat_by_assistance_level.png", p2, width = 9, height = 6)

outlier_record <- school.data %>%
  filter(Avg.SAT == max(Avg.SAT, na.rm = TRUE))
write.csv(outlier_record, "outputs/tables/highest_avg_sat_outlier_record.csv")

p3 <- ggplot(school.data, aes(x = Economically.Disadvantaged.Pct, y = Avg.SAT, color = White.Pct)) +
  geom_point(size = 5) +
  scale_color_gradient(low = "black", high = "lightblue") +
  theme_minimal() +
  labs(
    title = "Avg.SAT vs Economically Disadvantaged %",
    x = "Economically Disadvantaged %",
    y = "Average SAT",
    color = "White.Pct"
  )
ggsave("outputs/plots/avg_sat_vs_economic_disadvantage.png", p3, width = 9, height = 6)

p4 <- ggplot(school.data, aes(x = Economically.Disadvantaged.Pct, fill = factor(Asst.Level))) +
  geom_histogram(binwidth = 2, position = "stack") +
  theme_minimal() +
  labs(
    title = "Distribution of Economic Disadvantage by Assistance Level",
    x = "Economically Disadvantaged %",
    fill = "Assistance Level"
  )
ggsave("outputs/plots/economic_disadvantage_by_assistance_level_histogram.png", p4, width = 9, height = 6)

p5 <- ggplot(school.data, aes(x = Graduated.Pct, fill = EconDisadvantage.Levels)) +
  geom_histogram(binwidth = 2, position = "stack") +
  theme_minimal() +
  labs(
    title = "Graduation Rate by Economic Disadvantage Level",
    x = "Graduated %",
    fill = "Economic Disadvantage Level"
  )
ggsave("outputs/plots/graduation_rate_by_economic_disadvantage_histogram.png", p5, width = 9, height = 6)

school.data.num <- school.data %>% dplyr::select(where(is.numeric))
cor_matrix <- cor(school.data.num, use = "complete.obs")
write.csv(cor_matrix, "outputs/tables/correlation_matrix.csv")

melted_cor <- melt(cor_matrix)
p6 <- ggplot(melted_cor, aes(Var1, Var2, fill = value)) +
  geom_tile() +
  scale_fill_gradient2(low = "red", high = "blue", mid = "white", midpoint = 0, limits = c(-1, 1)) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90, hjust = 1)) +
  labs(title = "Correlation Heatmap", x = "", y = "", fill = "Correlation")
ggsave("outputs/plots/correlation_heatmap.png", p6, width = 10, height = 8)

cor_vec <- cor_matrix[, "Avg.SAT"]
cor_sorted <- sort(cor_vec)
lowest_var <- names(cor_sorted)[1]
highest_var <- names(cor_sorted)[length(cor_sorted) - 1]

correlation_findings <- data.frame(
  relationship = c("lowest_correlation_with_AvgSAT", "highest_correlation_with_AvgSAT"),
  variable = c(lowest_var, highest_var),
  correlation = c(cor_vec[lowest_var], cor_vec[highest_var])
)
write.csv(correlation_findings, "outputs/tables/avg_sat_correlation_findings.csv", row.names = FALSE)

p7 <- ggplot(school.data, aes_string(x = lowest_var, y = highest_var, color = "Avg.SAT")) +
  geom_point(size = 3) +
  geom_text_repel(aes(label = SAT.label), size = 3, max.overlaps = 1000) +
  scale_color_gradient(low = "red", high = "blue") +
  theme_minimal() +
  labs(
    x = lowest_var,
    y = highest_var,
    title = "Scatter Plot of High and Low Correlates of Avg.SAT",
    subtitle = "Colored by Avg.SAT and labeled by SAT.label",
    color = "Avg.SAT"
  )
ggsave("outputs/plots/sat_correlates_scatter.png", p7, width = 10, height = 8)

# 3. Principal Component Analysis ------------------------------------------

school.data.pca <- school.data %>%
  select(-Asst.Level, -Avg.SAT, -EconDisadvantage.Levels, -SAT.label)

school.data.pca.s <- as.data.frame(scale(school.data.pca))

scale_check <- data.frame(
  variable = names(school.data.pca.s),
  mean = apply(school.data.pca.s, 2, mean),
  sd = apply(school.data.pca.s, 2, sd)
)
write.csv(scale_check, "outputs/tables/pca_scale_check.csv", row.names = FALSE)

total_variance_scaled <- sum(apply(school.data.pca.s, 2, var))

pcs <- prcomp(school.data.pca.s, scale. = FALSE)
total_variance_pcs <- sum(apply(pcs$x, 2, var))

pca_variance_summary <- data.frame(
  metric = c("total_variance_scaled_variables", "total_variance_principal_components"),
  value = c(total_variance_scaled, total_variance_pcs)
)
write.csv(pca_variance_summary, "outputs/tables/pca_variance_summary.csv", row.names = FALSE)

pca_loadings <- round(pcs$rotation[, 1:2], 3)
write.csv(pca_loadings, "outputs/tables/pca_loadings_pc1_pc2.csv")

pca_top_loadings <- data.frame(
  component = c("PC1", "PC1", "PC2", "PC2"),
  variable = c(
    names(sort(abs(pcs$rotation[, 1]), decreasing = TRUE)[1:2]),
    names(sort(abs(pcs$rotation[, 2]), decreasing = TRUE)[1:2])
  ),
  loading_abs = c(
    sort(abs(pcs$rotation[, 1]), decreasing = TRUE)[1:2],
    sort(abs(pcs$rotation[, 2]), decreasing = TRUE)[1:2]
  )
)
write.csv(pca_top_loadings, "outputs/tables/pca_top_loadings.csv", row.names = FALSE)

scores <- data.frame(pcs$x)
scores <- cbind(scores, Avg.SAT = school.data$Avg.SAT, SAT.label = school.data$SAT.label)

pca_plot <- ggplot(scores, aes(x = PC1, y = PC2, color = Avg.SAT)) +
  geom_point(size = 5) +
  geom_text_repel(aes(label = SAT.label), size = 3, max.overlaps = 1000) +
  scale_color_gradient(low = "red", high = "blue") +
  theme_minimal() +
  labs(title = "PCA: PC1 vs PC2", x = "PC1", y = "PC2", color = "Avg.SAT")

cor_plot <- ggplot(school.data, aes_string(x = lowest_var, y = highest_var, color = "Avg.SAT")) +
  geom_point(size = 5) +
  geom_text_repel(aes(label = SAT.label), size = 3, max.overlaps = 1000) +
  scale_color_gradient(low = "red", high = "blue") +
  theme_minimal() +
  labs(title = paste("Scatter:", highest_var, "vs", lowest_var), x = lowest_var, y = highest_var, color = "Avg.SAT")

png("outputs/plots/pca_vs_correlation_scatter.png", width = 1400, height = 700)
grid.arrange(pca_plot, cor_plot, ncol = 2)
dev.off()

# 4. Predictive Models using Multiple Linear Regression --------------------

school.data.mlr <- school.data %>%
  select(-EconDisadvantage.Levels, -SAT.label)

set.seed(1)
train.rows <- sample(rownames(school.data.mlr), floor(nrow(school.data.mlr) * 0.6))
train.df <- school.data.mlr[train.rows, ]
holdout.rows <- setdiff(rownames(school.data.mlr), train.rows)
holdout.df <- school.data.mlr[holdout.rows, ]

set.seed(1)
ctrl_5fold <- trainControl(method = "cv", number = 5)

model.full <- train(
  Avg.SAT ~ ., data = train.df,
  method = "lm",
  trControl = ctrl_5fold
)
metric.full <- collectMetrics(model.full, train.df, holdout.df, "Avg.SAT")

predicted_full <- predict(model.full, train.df)
residuals_full <- train.df$Avg.SAT - predicted_full
full_resid_plot <- ggplot(data.frame(predicted_full, residuals_full), aes(x = predicted_full, y = residuals_full)) +
  geom_point() +
  geom_hline(yintercept = 0, color = "red") +
  labs(title = "Residual Plot - Full Model", x = "Predicted", y = "Residuals") +
  theme_minimal()
ggsave("outputs/plots/full_model_residual_plot.png", full_resid_plot, width = 8, height = 5)

set.seed(1)
model.stepwise <- train(
  Avg.SAT ~ ., data = train.df,
  method = "glmStepAIC",
  direction = "both",
  trace = FALSE,
  trControl = trainControl(method = "cv")
)
metric.stepwise <- collectMetrics(model.stepwise, train.df, holdout.df, "Avg.SAT")

set.seed(1)
lambda_ridge <- 10^seq(5, 2, by = -0.1)
model.ridge <- train(
  Avg.SAT ~ ., data = train.df,
  method = "glmnet",
  tuneGrid = expand.grid(alpha = 0, lambda = lambda_ridge),
  trControl = trainControl(method = "cv")
)
metric.ridge <- collectMetrics(
  model.ridge, train.df, holdout.df, "Avg.SAT",
  length(coef(model.ridge$finalModel, s = model.ridge$bestTune$lambda)) - 1
)

set.seed(1)
lambda_lasso <- 10^seq(4, 0, by = -0.1)
model.lasso <- train(
  Avg.SAT ~ ., data = train.df,
  method = "glmnet",
  tuneGrid = expand.grid(alpha = 1, lambda = lambda_lasso),
  trControl = trainControl(method = "cv")
)
metric.lasso <- collectMetrics(
  model.lasso, train.df, holdout.df, "Avg.SAT",
  sum(coef(model.lasso$finalModel, s = model.lasso$bestTune$lambda) != 0) - 1
)

predicted_lasso <- predict(model.lasso, train.df)
residuals_lasso <- train.df$Avg.SAT - predicted_lasso
lasso_resid_plot <- ggplot(data.frame(predicted_lasso, residuals_lasso), aes(x = predicted_lasso, y = residuals_lasso)) +
  geom_point() +
  geom_hline(yintercept = 0, color = "red") +
  labs(title = "Residual Plot - Lasso Model", x = "Predicted", y = "Residuals") +
  theme_minimal()
ggsave("outputs/plots/lasso_residual_plot.png", lasso_resid_plot, width = 8, height = 5)

model_comparison <- bind_rows(
  Full = metric.full,
  Stepwise = metric.stepwise,
  Ridge = metric.ridge,
  Lasso = metric.lasso,
  .id = "model"
)
write.csv(model_comparison, "outputs/tables/model_metrics.csv", row.names = FALSE)

print(model_comparison)
