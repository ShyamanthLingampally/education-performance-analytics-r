# Package setup for Massachusetts School SAT Analytics project

cran_packages <- c(
  "dplyr",
  "ggplot2",
  "ggrepel",
  "gridExtra",
  "caret",
  "glmnet",
  "Amelia",
  "reshape2",
  "MASS"
)

missing_packages <- cran_packages[!cran_packages %in% rownames(installed.packages())]

if (length(missing_packages) > 0) {
  install.packages(missing_packages, dependencies = TRUE)
}

invisible(lapply(cran_packages, library, character.only = TRUE))
