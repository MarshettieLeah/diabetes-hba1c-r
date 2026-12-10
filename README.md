# Glycaemic Control and Treatment Patterns in Type 2 Diabetes (R)

An R analysis of HbA1c change over six months among adults with type 2 diabetes
attending an outpatient diabetes clinic, comparing four treatment types.

> **Data note:** This project uses a **simulated dataset (N = 50)** from a data
> analysis training programme. It contains no real patient information, and the
> findings are for learning and demonstration only. They must not be used for
> clinical decisions.

## Objectives
1. Assess the change in HbA1c over six months
2. Find the proportion of patients reaching the target (HbA1c of 7% or below)
3. Compare outcomes across treatment types: Lifestyle, Oral, Insulin, Combined

## Key results (simulated data)
| Measure | Result |
|---|---|
| Patients | 50 (22 female, mean age 50.1 years) |
| Mean HbA1c at baseline | 8.9% (SD 1.8) |
| Mean HbA1c at 6 months | 7.9% (SD 1.9) |
| Mean change | -1.03 percentage points (95% CI -1.21 to -0.85), paired t-test p < 0.001 |
| Patients whose HbA1c fell | 47 of 50 |
| At target (7% or below) at baseline | 8/50 = 16.0% (95% CI 7.2 to 29.1) |
| At target at 6 months | 18/50 = 36.0% (95% CI 22.9 to 50.8) |

**By treatment type**

| Treatment | n | Mean change (points) | At target at 6 months |
|---|---|---|---|
| Lifestyle | 7 | -0.51 | 1 (14.3%) |
| Oral | 24 | -1.05 | 8 (33.3%) |
| Insulin | 8 | -1.32 | 7 (87.5%) |
| Combined | 11 | -1.08 | 2 (18.2%) |

- The share of patients reaching target differed between treatment types
  (Fisher's exact test, p = 0.007).
- The size of the HbA1c change did not differ clearly between treatment types
  (Kruskal-Wallis, p = 0.16).
- Patients with a higher baseline HbA1c had lower odds of reaching target
  (odds ratio 0.06 per 1 percentage point, 95% CI 0.01 to 0.36). Age, sex and
  duration of diabetes were not clearly linked to reaching target.
- Longer duration of diabetes was linked to a smaller improvement
  (+0.05 points per year, p = 0.005). This is exploratory.

## Limitations
- Only 50 patients, with small treatment groups (7 to 24), so estimates are imprecise.
- Observational data with no randomisation. Treatment type is probably linked to
  how severe or long-standing a patient's diabetes is, so differences between
  groups should not be read as one treatment being better than another.
- The regression models are exploratory and use few predictors for a small sample.
- Patients with high starting values tend to improve more by chance
  (regression to the mean).

## Project structure
```
.
├── data/diabetes_hba1c.csv        simulated dataset (50 patients)
├── R/01_hba1c_analysis.R          full analysis script
├── outputs/                       charts (PNG) and result tables (CSV)
└── README.md
```

## How to run
1. Install R and RStudio.
2. In RStudio, install the packages once:
   `install.packages(c("dplyr", "tidyr", "readr", "ggplot2"))`
3. Download this repository and open the folder as an RStudio project, or set the
   working directory to the project folder.
4. Open `R/01_hba1c_analysis.R` and press **Ctrl + Shift + Enter**.

## Methods in brief
- Data checks: missing values, duplicate IDs and consistency of the target flag
- Descriptive statistics: mean (SD), median (IQR), counts and percentages
- Paired t-test and Wilcoxon signed-rank test for HbA1c change
- Exact binomial confidence intervals for proportions at target
- Fisher's exact and Kruskal-Wallis tests for comparing treatment groups
- Logistic and linear regression (exploratory)
- Charts made with ggplot2

## Skills shown
R, tidyverse, ggplot2, data cleaning, descriptive and inferential statistics,
reproducible analysis, clear reporting of limitations.

## Author
[Masheti Leah Achitsa], Medical Laboratory Scientist, Nairobi, Kenya
