# Project Summary: Massachusetts School SAT Analytics

## Overview

This project analyzes Massachusetts high school data to understand the relationship between school-level characteristics and average SAT performance. The analysis includes data cleaning, exploratory visualization, principal component analysis, and predictive modeling.

## Dataset

The dataset includes school-level variables such as enrollment, language background, economic disadvantage, race/ethnicity percentages, average class size, teacher salary, spending per pupil, graduation rate, college attendance, assistance level, and Avg.SAT.

## Main Questions

- How much missing and duplicate data exists in the dataset?
- How does economic disadvantage relate to Avg.SAT performance?
- Which variables are most strongly correlated with Avg.SAT?
- Does PCA separate high Avg.SAT schools better than direct school performance variables?
- Which predictive model performs best on holdout data?

## Methods

- Data cleaning and duplicate removal
- Missing value heatmap
- Economic disadvantage segmentation
- Boxplots, scatter plots, histograms, and correlation heatmap
- Principal Component Analysis using `prcomp`
- Full linear regression
- Stepwise regression
- Ridge regression
- Lasso regression
- Model evaluation using CV, training, and holdout RMSE/MAE

## Key Findings

- After cleaning, 290 complete records remained for modeling.
- Lower economic disadvantage was associated with higher Avg.SAT performance.
- The strongest direct separation of high SAT schools came from economic disadvantage and college attendance measures.
- PCA captured broad variance in the data but did not separate high SAT schools as clearly as the direct variables.
- Stepwise regression produced the strongest holdout performance among the tested models.

## Recommended Model

The stepwise regression model is recommended because it produced the lowest holdout RMSE while using fewer predictors than the full model.
