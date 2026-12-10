# =====================================================================
# Glycaemic control and treatment patterns in type 2 diabetes
# (Nairobi Hospital outpatient clinic: SIMULATED training dataset, N = 50)
#
# Objectives
#   1. Assess the change in HbA1c over six months
#   2. Find the proportion of patients reaching the target (HbA1c <= 7%)
#   3. Compare outcomes across treatment types
#      (Lifestyle, Oral, Insulin, Combined)
#
# How to run: open the .Rproj file in RStudio, open this script, then press
# Ctrl + Shift + Enter. Results are saved in the "outputs" folder.
# =====================================================================

# ---- 0. Packages and settings ---------------------------------------
library(dplyr)     # data wrangling
library(tidyr)     # reshaping tables
library(readr)     # reading and writing CSV files
library(ggplot2)   # charts

dir.create("outputs", showWarnings = FALSE)   # make the folder if missing
target <- 7                                   # HbA1c target (%)

# ---- 1. Load and inspect the data -----------------------------------
dm <- read_csv("data/diabetes_hba1c.csv", show_col_types = FALSE)

glimpse(dm)                                   # column names and types
cat("\nRows:", nrow(dm), "\n")
cat("Missing values:", sum(is.na(dm)), "\n")
cat("Duplicate patient IDs:", sum(duplicated(dm$patient_id)), "\n")
print(summary(dm))

# ---- 2. Clean and prepare -------------------------------------------
dm <- dm %>%
  mutate(
    sex       = factor(sex, levels = c("F", "M"), labels = c("Female", "Male")),
    treatment = factor(treatment,
                       levels = c("Lifestyle", "Oral", "Insulin", "Combined")),
    # change = 6 months minus baseline (negative = improvement)
    hba1c_change       = hba1c_6m - hba1c_baseline,
    at_target_baseline = hba1c_baseline <= target,
    at_target_6m       = hba1c_6m <= target,
    age_group = cut(age, breaks = c(0, 39, 59, Inf),
                    labels = c("Under 40", "40 to 59", "60 and over")),
    duration_group = cut(duration_years, breaks = c(0, 5, 10, Inf),
                         right = FALSE, include.lowest = TRUE,
                         labels = c("Under 5 years", "5 to 9.9 years",
                                    "10+ years"))
  )

# Data check: does the recorded "achieved target" column agree with the
# HbA1c values? (It should: 1 when 6-month HbA1c is 7.0 or below.)
disagree <- dm %>% filter(as.integer(at_target_6m) != achieved_target)
cat("\nRows where the target flag disagrees with HbA1c <= 7:",
    nrow(disagree), "\n")

# ---- 3. Descriptive statistics --------------------------------------
mean_sd <- function(x) sprintf("%.1f (%.1f)", mean(x), sd(x))

table1 <- tibble(
  Characteristic = c(
    "Patients, n",
    "Age in years, mean (SD)",
    "Female, n (%)",
    "Duration of diabetes in years, median (IQR)",
    "Baseline HbA1c %, mean (SD)",
    "6-month HbA1c %, mean (SD)"
  ),
  Value = c(
    as.character(nrow(dm)),
    mean_sd(dm$age),
    sprintf("%d (%.0f%%)", sum(dm$sex == "Female"),
            100 * mean(dm$sex == "Female")),
    sprintf("%.1f (%.1f to %.1f)", median(dm$duration_years),
            quantile(dm$duration_years, 0.25),
            quantile(dm$duration_years, 0.75)),
    mean_sd(dm$hba1c_baseline),
    mean_sd(dm$hba1c_6m)
  )
)
cat("\n--- Table 1: patient characteristics ---\n")
print(as.data.frame(table1), row.names = FALSE)

by_treatment <- dm %>%
  group_by(treatment) %>%
  summarise(
    n               = n(),
    pct_of_patients = round(100 * n() / nrow(dm), 1),
    mean_age        = round(mean(age), 1),
    mean_baseline   = round(mean(hba1c_baseline), 2),
    mean_6m         = round(mean(hba1c_6m), 2),
    mean_change     = round(mean(hba1c_change), 2),
    n_at_target     = sum(at_target_6m),
    pct_at_target   = round(100 * mean(at_target_6m), 1),
    .groups = "drop"
  )
cat("\n--- Table 2: outcomes by treatment type ---\n")
print(as.data.frame(by_treatment), row.names = FALSE)

# ---- 4. Objective 1: change in HbA1c over six months ----------------
# Paired test, because the same patients are measured twice.
t_res <- t.test(dm$hba1c_6m, dm$hba1c_baseline, paired = TRUE)
w_res <- wilcox.test(dm$hba1c_6m, dm$hba1c_baseline, paired = TRUE,
                     exact = FALSE)   # non-parametric back-up

cat("\n--- Objective 1: change in HbA1c ---\n")
cat(sprintf("Mean change: %.2f percentage points (95%% CI %.2f to %.2f)\n",
            mean(dm$hba1c_change), t_res$conf.int[1], t_res$conf.int[2]))
cat(sprintf("Paired t-test p-value: %.4g\n", t_res$p.value))
cat(sprintf("Wilcoxon signed-rank p-value: %.4g\n", w_res$p.value))
cat(sprintf("Patients whose HbA1c fell: %d of %d\n",
            sum(dm$hba1c_change < 0), nrow(dm)))

# ---- 5. Objective 2: proportion reaching the target -----------------
b_base <- binom.test(sum(dm$at_target_baseline), nrow(dm))
b_6m   <- binom.test(sum(dm$at_target_6m), nrow(dm))

cat("\n--- Objective 2: HbA1c at or below 7% ---\n")
cat(sprintf("Baseline: %d/%d = %.1f%% (95%% CI %.1f to %.1f)\n",
            sum(dm$at_target_baseline), nrow(dm),
            100 * b_base$estimate,
            100 * b_base$conf.int[1], 100 * b_base$conf.int[2]))
cat(sprintf("6 months: %d/%d = %.1f%% (95%% CI %.1f to %.1f)\n",
            sum(dm$at_target_6m), nrow(dm),
            100 * b_6m$estimate,
            100 * b_6m$conf.int[1], 100 * b_6m$conf.int[2]))

# ---- 6. Objective 3: compare treatment types ------------------------
cat("\n--- Objective 3: treatment comparison ---\n")
tab <- table(Treatment = dm$treatment, AtTarget = dm$at_target_6m)
print(tab)
# Fisher's exact test is used because some groups are small.
cat(sprintf("Fisher's exact test (target by treatment): p = %.4g\n",
            fisher.test(tab)$p.value))
cat(sprintf("Kruskal-Wallis test (HbA1c change by treatment): p = %.4g\n",
            kruskal.test(hba1c_change ~ treatment, data = dm)$p.value))

# What is linked to reaching the target? (exploratory, small sample)
m_logit <- glm(at_target_6m ~ hba1c_baseline + age + sex + duration_years,
               data = dm, family = binomial)
or_table <- exp(cbind(OR = coef(m_logit), confint.default(m_logit)))
or_table <- round(or_table[-1, ], 2)   # drop the intercept row
cat("\nLogistic regression: odds ratios (95% CI, Wald) for reaching target\n")
print(or_table)

m_lin <- lm(hba1c_change ~ hba1c_baseline + age + sex + duration_years,
            data = dm)
cat("\nLinear regression: HbA1c change (6m minus baseline)\n")
print(round(summary(m_lin)$coefficients, 3))

# ---- 7. Charts ------------------------------------------------------
theme_set(theme_minimal(base_size = 12))
trt_cols <- scale_colour_brewer(palette = "Dark2")

# 7a. Each patient's HbA1c at baseline and at six months
long <- dm %>%
  select(patient_id, treatment, hba1c_baseline, hba1c_6m) %>%
  pivot_longer(c(hba1c_baseline, hba1c_6m),
               names_to = "visit", values_to = "hba1c") %>%
  mutate(visit = factor(visit, levels = c("hba1c_baseline", "hba1c_6m"),
                        labels = c("Baseline", "6 months")))

p1 <- ggplot(long, aes(visit, hba1c, group = patient_id, colour = treatment)) +
  geom_line(alpha = 0.6) +
  geom_point(size = 1.8) +
  geom_hline(yintercept = target, linetype = "dashed") +
  facet_wrap(~ treatment, nrow = 1) +
  trt_cols +
  labs(title = "HbA1c at baseline and after six months",
       subtitle = "Each line is one patient. Dashed line = target of 7%.",
       x = NULL, y = "HbA1c (%)") +
  theme(legend.position = "none")

# 7b. Percentage reaching the target, by treatment
p2 <- ggplot(by_treatment, aes(treatment, pct_at_target, fill = treatment)) +
  geom_col(width = 0.65) +
  geom_text(aes(label = paste0(n_at_target, "/", n)), vjust = -0.5) +
  scale_fill_brewer(palette = "Dark2") +
  scale_y_continuous(limits = c(0, 100)) +
  labs(title = "Patients reaching HbA1c of 7% or below at six months",
       subtitle = "Labels show patients at target / patients in group",
       x = "Treatment type", y = "Patients at target (%)") +
  theme(legend.position = "none")

# 7c. Change in HbA1c by treatment
p3 <- ggplot(dm, aes(treatment, hba1c_change, fill = treatment)) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_boxplot(alpha = 0.6, outlier.shape = NA) +
  geom_jitter(width = 0.12, size = 1.8) +
  scale_fill_brewer(palette = "Dark2") +
  labs(title = "Change in HbA1c over six months, by treatment",
       subtitle = "Below the dashed line = improvement",
       x = "Treatment type",
       y = "Change in HbA1c (percentage points)") +
  theme(legend.position = "none")

# 7d. Baseline against six-month HbA1c
p4 <- ggplot(dm, aes(hba1c_baseline, hba1c_6m, colour = treatment)) +
  geom_abline(slope = 1, intercept = 0, colour = "grey50") +
  geom_hline(yintercept = target, linetype = "dashed") +
  geom_point(size = 2.5) +
  trt_cols +
  labs(title = "Six-month HbA1c against baseline HbA1c",
       subtitle = "Points below the grey line improved. Below the dashed line = at target.",
       x = "Baseline HbA1c (%)", y = "HbA1c at 6 months (%)",
       colour = "Treatment")

ggsave("outputs/fig1_hba1c_baseline_vs_6m_by_patient.png", p1,
       width = 11, height = 4.5, dpi = 150)
ggsave("outputs/fig2_percent_at_target_by_treatment.png", p2,
       width = 8, height = 5, dpi = 150)
ggsave("outputs/fig3_change_in_hba1c_by_treatment.png", p3,
       width = 8, height = 5, dpi = 150)
ggsave("outputs/fig4_baseline_vs_6m_scatter.png", p4,
       width = 8, height = 5.5, dpi = 150)

# ---- 8. Save tables -------------------------------------------------
write_csv(table1, "outputs/table1_patient_characteristics.csv")
write_csv(by_treatment, "outputs/table2_outcomes_by_treatment.csv")
write_csv(as.data.frame(or_table) %>% tibble::rownames_to_column("term"),
          "outputs/table3_logistic_odds_ratios.csv")

cat("\nDone. Charts and tables are in the 'outputs' folder.\n")
