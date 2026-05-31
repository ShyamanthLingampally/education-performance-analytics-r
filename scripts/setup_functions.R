# Reusable helper functions for the Massachusetts School SAT Analytics project

library(dplyr)

# Summary function from the project startup code.
datasummary <- function(data.df) {
  data.frame(
    median = sapply(data.df, function(x) suppressWarnings(median(x, na.rm = TRUE))),
    mean = sapply(data.df, function(x) suppressWarnings(mean(x, na.rm = TRUE))),
    sd = sapply(data.df, function(x) suppressWarnings(sd(x, na.rm = TRUE))),
    min = sapply(data.df, function(x) suppressWarnings(min(x, na.rm = TRUE))),
    max = sapply(data.df, function(x) suppressWarnings(max(x, na.rm = TRUE))),
    length = sapply(data.df, length),
    miss.value = sapply(data.df, function(x) sum(is.na(x)))
  )
}

regression_metrics <- function(predicted, actual) {
  data.frame(
    ME = mean(predicted - actual),
    RMSE = sqrt(mean((predicted - actual)^2)),
    MAE = mean(abs(predicted - actual))
  )
}

collectMetrics <- function(model, train.df, holdout.df, dp_var, nPredictors) {
  if (missing(nPredictors)) {
    coefs <- coef(model$finalModel)
    nPredictors <- length(coefs) - 1
  }

  cv_best <- model$results %>%
    slice_min(RMSE, n = 1, with_ties = FALSE) %>%
    dplyr::select(RMSE, MAE)

  train_summary <- regression_metrics(
    predicted = predict(model, train.df),
    actual = train.df[[dp_var]]
  )

  holdout_summary <- regression_metrics(
    predicted = predict(model, holdout.df),
    actual = holdout.df[[dp_var]]
  )

  data.frame(
    CV_RMSE = cv_best$RMSE,
    CV_MAE = cv_best$MAE,
    Training_ME = train_summary$ME,
    Training_RMSE = train_summary$RMSE,
    Training_MAE = train_summary$MAE,
    Holdout_ME = holdout_summary$ME,
    Holdout_RMSE = holdout_summary$RMSE,
    Holdout_MAE = holdout_summary$MAE,
    nPredictors = nPredictors
  )
}
