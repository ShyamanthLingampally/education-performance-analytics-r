# Massachusetts School SAT Analytics using R

This project analyzes Massachusetts high school performance data using R. The analysis focuses on how economic disadvantage, demographic composition, graduation rate, college attendance, and assistance level relate to average SAT performance.

The project covers the full analytics workflow: data cleaning, missing value analysis, visualization, principal component analysis, and predictive modeling using multiple linear regression techniques.

## Project Objective

The goal of this project is to understand the key factors associated with average SAT performance across Massachusetts high schools and compare several predictive models for estimating Avg.SAT.

## Tools Used

- R
- ggplot2
- dplyr
- caret
- glmnet
- Amelia
- ggrepel
- gridExtra
- PCA with `prcomp`
- Linear Regression
- Stepwise Regression
- Ridge Regression
- Lasso Regression

## Repository Structure

```text
massachusetts-school-sat-analytics-r/
│
├── README.md
├── PROJECT_SUMMARY.md
├── .gitignore
├── massachusetts-school-sat-analytics-r.Rproj
│
├── data/
│   └── school_data.rds
│
├── docs/
│   └── project_questions.pdf
│
├── scripts/
│   ├── setup_packages.R
│   ├── setup_functions.R
│   └── school_sat_analysis.R
│
├── report/
│   ├── school_sat_analytics_report.docx
│   └── school_sat_analytics_report.pdf
│
└── outputs/
    ├── plots/
    └── tables/
```

## Analysis Workflow

1. Loaded Massachusetts high school data from an RDS file.
2. Applied a custom data summary function to inspect median, mean, standard deviation, minimum, maximum, length, and missing values.
3. Checked and removed duplicate records.
4. Visualized missing values using a heatmap.
5. Removed records with missing values.
6. Created an economic disadvantage level variable with low, middle, and high categories.
7. Built visualizations to explore relationships between Avg.SAT and school-level factors.
8. Created a numerical-only dataset and calculated correlations.
9. Used PCA to reduce dimensionality and compare whether principal components separate high SAT schools.
10. Built and compared full linear regression, stepwise regression, ridge regression, and Lasso regression models.
11. Compared model performance using cross-validation, training, and holdout errors.

## Key Results

- Initial duplicate records found: 400
- Records after duplicate removal: 381
- Total missing values: 324
- Records after removing missing values: 290
- Economic disadvantage levels showed a strong relationship with Avg.SAT performance.
- Schools with lower economic disadvantage generally had higher Avg.SAT scores.
- Attending College Pct and Economically Disadvantaged Pct separated high SAT schools better than PCA's first two components.
- Stepwise regression had the best holdout RMSE among the tested models.

## Model Comparison

| Model | Holdout RMSE | Holdout MAE | Predictors |
|---|---:|---:|---:|
| Full Linear Regression | 72.27 | 55.41 | 23 |
| Stepwise Regression | 70.72 | 54.26 | 16 |
| Ridge Regression | 82.45 | 61.79 | 23 |
| Lasso Regression | 73.69 | 56.39 | 14 |

The stepwise model produced the lowest holdout RMSE while using fewer predictors than the full model, making it a strong candidate for production-style use in this project.

## Selected Visuals

### Avg.SAT by Economic Disadvantage

![Avg.SAT by Economic Disadvantage](outputs/plots/avg_sat_by_economic_disadvantage.png)

### Avg.SAT vs Economic Disadvantage

![Avg.SAT vs Economic Disadvantage](outputs/plots/avg_sat_vs_economic_disadvantage.png)

### Correlation Heatmap

![Correlation Heatmap](outputs/plots/correlation_heatmap.png)

### PCA vs Direct Correlation Scatter Plot

![PCA vs Correlation Scatter](outputs/plots/pca_vs_correlation_scatter.png)

## How to Run

1. Clone this repository.
2. Open the `.Rproj` file in RStudio.
3. Run the package setup file if packages are missing:

```r
source("scripts/setup_packages.R")
```

4. Run the main analysis script:

```r
source("scripts/school_sat_analysis.R")
```

The script reads the dataset from:

```text
data/school_data.rds
```

## Business and Analytics Value

This project demonstrates how school-level performance data can be cleaned, visualized, and modeled to identify factors associated with student outcomes. The workflow is relevant to education analytics, public policy analysis, business analytics, and predictive modeling roles.

## Resume Bullet

**School Performance Analytics using R:** Analyzed Massachusetts high school performance data using R, including missing value treatment, duplicate removal, data visualization, PCA, and predictive modeling. Built and compared full linear regression, stepwise regression, ridge, and Lasso models to evaluate drivers of Avg.SAT performance.

## Author

Shyamanth Lingampally  
MS Business Analytics
