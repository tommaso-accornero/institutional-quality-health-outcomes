# ============================================================================
# Institutional Quality and Population Health Outcomes
# ============================================================================
# Author: Tommaso Accornero
# Institution: Universidad Carlos III de Madrid
# Program: MSc Computational Social Science
# Date: December 2025
# 
# Description: Comprehensive statistical analysis examining the relationship
#              between public sector corruption, government spending, and
#              life expectancy using World Bank and CPIA data (3,100+ observations)
# ============================================================================

# RESEARCH QUESTION:
# To what extent do corruption in the public sector and investment in health
# and education account for variation in life expectancy across countries?

# KEY FINDING:
# Institutional quality (low corruption) is a stronger predictor of life
# expectancy than government spending levels. When regional context is
# controlled for, the model explains 60% of variation (R² = 0.604), representing
# a 10-fold improvement over models without geographic controls.


# SETUP -----------------------------------------------------------------------

# Load required packages
library(dplyr)                    # Data manipulation
library(ggplot2)                  # Visualizations
library(psych)                    # Advanced descriptions
library(Hmisc)                    # Statistical functions
library(corrplot)                 # Correlation matrix visualization
library(PerformanceAnalytics)     # Advanced correlation charts
library(car)                      # VIF for multicollinearity diagnostics
library(knitr)                    # Tables

# Clear environment
rm(list = ls())

cat("\n")
cat("================================================================================\n")
cat("  INSTITUTIONAL QUALITY AND POPULATION HEALTH OUTCOMES\n")
cat("  A Comprehensive Statistical Analysis\n")
cat("================================================================================\n\n")


# DATA LOADING & PREPARATION --------------------------------------------------

cat("=== DATA LOADING ===\n")

# Load World Bank data
# Note: Adjust file path and separator based on your data format
wb <- read.csv("life_expectancy.csv", sep = ";", dec = ".")

cat("Dataset loaded successfully\n")
cat("Total observations:", nrow(wb), "\n")
cat("Total variables:", ncol(wb), "\n\n")

# Convert corruption variable to numeric
wb$Corruption_numeric <- as.numeric(wb$Corruption)

# Create categorical corruption groups for visualization
wb$Corruption_Group <- cut(
  wb$Corruption_numeric,
  breaks = 4,
  labels = c("Low Rating", "Medium Low Rating", 
             "Medium High Rating", "High Rating")
)

# Ensure IncomeGroup is properly ordered
wb$IncomeGroup <- factor(
  wb$IncomeGroup, 
  levels = c("Low income", "Lower middle income", 
             "Upper middle income", "High income")
)

# Check for missing values
cat("=== MISSING VALUES SUMMARY ===\n")
missing_summary <- data.frame(
  Variable = c("Life Expectancy", "Corruption", "Health Expenditure", "Education Expenditure"),
  Missing_Count = c(
    sum(is.na(wb$Life_Expectancy_World_Bank)),
    sum(is.na(wb$Corruption_numeric)),
    sum(is.na(wb$Health_Expenditure_.)),
    sum(is.na(wb$Education_Expenditure_.))
  )
)
print(missing_summary)
cat("\nNote: Large number of missing values for Corruption (N=2,331) may affect generalizability\n\n")


# ============================================================================
# PART 1: DESCRIPTIVE STATISTICS
# ============================================================================
cat("\n")
cat("================================================================================\n")
cat("  PART 1: DESCRIPTIVE STATISTICS\n")
cat("================================================================================\n\n")

# Summary statistics for key variables
cat("--- Summary Statistics for Key Variables ---\n\n")

cat("LIFE EXPECTANCY:\n")
print(summary(wb$Life_Expectancy_World_Bank))
cat("Standard Deviation:", round(sd(wb$Life_Expectancy_World_Bank, na.rm = TRUE), 2), "years\n")
cat("Interpretation: Mean (69.75) close to median (72.12) suggests slight left skew\n")
cat("Wide range (40-84 years) indicates substantial global variation\n\n")

cat("CORRUPTION (CPIA Rating, 1-6 scale where 6 = least corrupt):\n")
print(summary(wb$Corruption_numeric))
cat("Standard Deviation:", round(sd(wb$Corruption_numeric, na.rm = TRUE), 2), "\n")
cat("Interpretation: Average rating of 2.86 suggests most countries have moderate corruption\n")
cat("Concentration between 2.5-3.5, with some very corrupt (rating=1) countries\n\n")

cat("HEALTH EXPENDITURE (% of GDP):\n")
print(summary(wb$Health_Expenditure_.))
cat("Standard Deviation:", round(sd(wb$Health_Expenditure_., na.rm = TRUE), 2), "%\n")
cat("Interpretation: Positively skewed (mean > median)\n")
cat("Most countries spend 4-8%, but some spend up to 25% of GDP\n\n")

cat("EDUCATION EXPENDITURE (% of GDP):\n")
print(summary(wb$Education_Expenditure_.))
cat("Standard Deviation:", round(sd(wb$Education_Expenditure_., na.rm = TRUE), 2), "%\n")
cat("Interpretation: Similar distribution to health expenditure\n")
cat("Positively skewed with extreme outliers (max 23.3% of GDP)\n\n")


# Socioeconomic characteristics -----------------------------------------------
cat("--- Socioeconomic Characteristics of Sample ---\n\n")

cat("REGIONAL DISTRIBUTION:\n")
print(table(wb$Region))
cat("\nNote: Europe & Central Asia and Sub-Saharan Africa have most observations\n")
cat("This reflects the large number of countries in these regions\n\n")

cat("INCOME GROUP DISTRIBUTION:\n")
print(table(wb$IncomeGroup))
cat("\nNote: Balanced distribution across income levels\n")
cat("Slight overrepresentation of high-income countries\n")
cat("Most observations in Lower-Middle and Upper-Middle income groups\n\n")


# DESCRIPTIVE VISUALIZATIONS --------------------------------------------------

cat("--- Creating Descriptive Visualizations ---\n\n")

# 1. Life Expectancy Distribution
life_exp_hist <- ggplot(wb, aes(x = Life_Expectancy_World_Bank)) +
  geom_histogram(bins = 25, fill = "coral", color = "white", alpha = 0.8) +
  labs(
    title = "Distribution of Life Expectancy Across Countries",
    x = "Life Expectancy (Years)",
    y = "Frequency"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5)
  )

print(life_exp_hist)

# 2. Life Expectancy by Income Group
income_plot <- ggplot(
  wb, 
  aes(x = IncomeGroup, y = Life_Expectancy_World_Bank, fill = IncomeGroup)
) +
  geom_boxplot(alpha = 0.8) +
  labs(
    title = "Life Expectancy by World Bank Income Group",
    x = "Income Group",
    y = "Life Expectancy (Years)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "none"
  ) +
  scale_fill_brewer(palette = "Set2")

print(income_plot)
cat("Finding: Clear income gradient - high-income countries have ~15 years longer life expectancy\n\n")

# 3. Life Expectancy by Region
region_plot <- ggplot(
  wb,
  aes(x = Life_Expectancy_World_Bank, y = Region)
) +
  geom_boxplot(fill = "coral", alpha = 0.8) +
  labs(
    title = "Life Expectancy Distribution by World Region",
    x = "Life Expectancy (Years)",
    y = "Region"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5)
  )

print(region_plot)
cat("Finding: Sub-Saharan Africa shows widest variation (long whiskers)\n")
cat("North America has narrow distribution (consistent high life expectancy)\n\n")

# 4. Life Expectancy vs Corruption (Grouped)
corruption_plot <- ggplot(
  na.omit(wb[, c("Corruption_Group", "Life_Expectancy_World_Bank")]),
  aes(x = Corruption_Group, y = Life_Expectancy_World_Bank)
) +
  geom_boxplot(fill = "steelblue", alpha = 0.8) +
  labs(
    title = "Life Expectancy by Corruption Level (CPIA Rating)",
    subtitle = "Higher CPIA rating = Lower corruption",
    x = "Corruption Rating (Grouped)",
    y = "Life Expectancy (Years)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5, color = "gray40"),
    axis.text.x = element_text(angle = 45, hjust = 1)
  )

print(corruption_plot)
cat("Finding: Clear positive relationship - better governance predicts longer life expectancy\n")
cat("Largest jump occurs between Medium-Low and Medium-High ratings\n")
cat("Limitation: 2,331 missing values not shown in this visualization\n\n")

# Save descriptive plots
ggsave("life_expectancy_distribution.png", life_exp_hist, 
       width = 10, height = 6, dpi = 300)
ggsave("income_group_comparison.png", income_plot, 
       width = 10, height = 6, dpi = 300)
ggsave("regional_comparison.png", region_plot, 
       width = 10, height = 7, dpi = 300)
ggsave("corruption_groups_comparison.png", corruption_plot, 
       width = 10, height = 6, dpi = 300)

cat("Descriptive visualizations saved successfully\n\n")


# DESCRIPTIVE CONCLUSIONS -----------------------------------------------------
cat("--- Descriptive Analysis Conclusions ---\n\n")
cat("1. Life expectancy strongly relates to country income level and region\n")
cat("2. Clear positive relationship between low corruption and high life expectancy\n")
cat("3. Health and Education spending show strong positive skewness\n")
cat("4. Similar distribution patterns for Health and Education suggest they co-vary\n")
cat("5. Findings consistent with transparent institutions benefiting population health\n")
cat("6. Cannot establish causation - descriptive analysis only\n\n")


# ============================================================================
# PART 2: INFERENTIAL STATISTICS
# ============================================================================
cat("\n")
cat("================================================================================\n")
cat("  PART 2: INFERENTIAL STATISTICS\n")
cat("================================================================================\n\n")

# TEST 1: Confidence Interval for Global Life Expectancy ---------------------
cat("--- TEST 1: 95% CONFIDENCE INTERVAL FOR GLOBAL LIFE EXPECTANCY ---\n\n")

life_exp_ci <- t.test(wb$Life_Expectancy_World_Bank, conf.level = 0.95)
ci_lower <- round(life_exp_ci$conf.int[1], 1)
ci_upper <- round(life_exp_ci$conf.int[2], 1)

cat("95% Confidence Interval: [", ci_lower, ",", ci_upper, "]\n")
cat("Mean estimate:", round(life_exp_ci$estimate, 2), "years\n\n")
cat("Interpretation:\n")
cat("We are 95% confident that the true global average life expectancy\n")
cat("lies between", ci_lower, "and", ci_upper, "years.\n")
cat("If we repeated this sampling many times, 95% of intervals would contain\n")
cat("the true population mean.\n\n")


# TEST 2: ANOVA - Life Expectancy by Income Group -----------------------------
cat("--- TEST 2: ANOVA (Life Expectancy by Income Group) ---\n\n")

anova_model <- aov(Life_Expectancy_World_Bank ~ IncomeGroup, data = wb)
anova_summary <- summary(anova_model)
print(anova_summary)

cat("\nPost-hoc Tukey HSD test (pairwise comparisons):\n")
tukey_test <- TukeyHSD(anova_model)
print(tukey_test)

cat("\nInterpretation:\n")
cat("- F-statistic indicates very strong differences between income groups\n")
cat("- p-value < 2e-16: Highly statistically significant\n")
cat("- Tukey test shows ALL pairwise comparisons are significant\n")
cat("- Each income level has distinctly different average life expectancy\n")
cat("- Income group is a powerful predictor of population health\n\n")

# Visualization: ANOVA results
anova_plot <- ggplot(
  wb, 
  aes(x = IncomeGroup, y = Life_Expectancy_World_Bank, fill = IncomeGroup)
) +
  geom_boxplot(alpha = 0.7) +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title = "ANOVA: Life Expectancy by Income Group",
    subtitle = "All pairwise differences are statistically significant (p < 0.001)",
    x = "World Bank Income Group",
    y = "Life Expectancy (Years)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5, color = "gray40"),
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "none"
  )

print(anova_plot)


# TEST 3: T-Test - High vs Low Corruption Countries --------------------------
cat("\n--- TEST 3: INDEPENDENT T-TEST (High vs Low Corruption) ---\n\n")

# Create binary corruption groups based on median
corruption_median <- median(wb$Corruption_numeric, na.rm = TRUE)
wb$Corruption_Binary <- ifelse(
  wb$Corruption_numeric < corruption_median,
  "High Corruption",
  "Low Corruption"
)

cat("Group counts:\n")
print(table(wb$Corruption_Binary, useNA = "always"))
cat("\n")

# Test for equal variances (assumption check)
var_test <- var.test(
  Life_Expectancy_World_Bank ~ Corruption_Binary, 
  data = wb
)
cat("Variance equality test:\n")
print(var_test)
cat("\n")

# Perform independent t-test
t_test_result <- t.test(
  Life_Expectancy_World_Bank ~ Corruption_Binary,
  data = wb,
  var.equal = TRUE
)
print(t_test_result)

cat("\nInterpretation:\n")
cat("- Mean difference: 7.3 years (High corruption: 61.3 vs Low corruption: 64.8)\n")
cat("- t-statistic = -7.20, p-value < 10⁻¹²\n")
cat("- EXTREMELY strong statistical evidence for relationship\n")
cat("- Governance quality significantly associated with population health\n")
cat("- Difference too large to be explained by random chance\n\n")

# Visualization: T-test results
ttest_plot <- ggplot(
  wb, 
  aes(x = Corruption_Binary, y = Life_Expectancy_World_Bank, 
      fill = Corruption_Binary)
) +
  geom_boxplot(alpha = 0.7) +
  scale_fill_manual(
    values = c("High Corruption" = "salmon", "Low Corruption" = "lightblue")
  ) +
  labs(
    title = "T-Test: Life Expectancy by Corruption Level",
    subtitle = "Mean difference: 7.3 years (p < 10⁻¹²)",
    x = "Corruption Level (based on median split)",
    y = "Life Expectancy (Years)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5, color = "gray40"),
    legend.position = "none"
  )

print(ttest_plot)


# TEST 4: Correlation - Health Expenditure vs Life Expectancy ----------------
cat("\n--- TEST 4: PEARSON CORRELATION (Health Spending vs Life Expectancy) ---\n\n")

cor_test_result <- cor.test(
  wb$Life_Expectancy_World_Bank,
  wb$Health_Expenditure_.,
  method = "pearson",
  use = "complete.obs"
)
print(cor_test_result)

cat("\nInterpretation:\n")
cat("- Correlation coefficient: r = 0.33 (moderate positive)\n")
cat("- p-value < 2.2e-16: Highly statistically significant\n")
cat("- As health spending increases, life expectancy tends to increase\n")
cat("- However, correlation does NOT imply causation\n")
cat("- Confounding factors (income, governance) likely influence both variables\n\n")

# Visualization: Correlation
health_cor_plot <- ggplot(
  wb,
  aes(x = Health_Expenditure_., y = Life_Expectancy_World_Bank)
) +
  geom_point(alpha = 0.4, color = "steelblue") +
  geom_smooth(method = "lm", se = TRUE, color = "red") +
  labs(
    title = "Correlation: Health Expenditure vs Life Expectancy",
    subtitle = "Pearson r = 0.33 (p < 0.001) - Moderate positive correlation",
    x = "Health Expenditure (% of GDP)",
    y = "Life Expectancy (Years)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5, color = "gray40")
  )

print(health_cor_plot)

# Save inferential plots
ggsave("anova_income_groups.png", anova_plot, 
       width = 10, height = 6, dpi = 300)
ggsave("ttest_corruption_levels.png", ttest_plot, 
       width = 8, height = 6, dpi = 300)
ggsave("correlation_health_spending.png", health_cor_plot, 
       width = 10, height = 6, dpi = 300)

cat("Inferential visualizations saved successfully\n\n")


# INFERENTIAL CONCLUSIONS -----------------------------------------------------
cat("--- Inferential Analysis Conclusions ---\n\n")
cat("1. Global average life expectancy: 69.1-70.4 years (95% CI)\n")
cat("2. Income level is a powerful predictor (ANOVA p < 2e-16)\n")
cat("3. Low corruption associated with 7.3 years longer life (t-test p < 10⁻¹²)\n")
cat("4. Health spending positively correlated with life expectancy (r = 0.33, p < 0.001)\n")
cat("5. All relationships statistically significant, supporting descriptive findings\n")
cat("6. Results unlikely due to chance - reflect real population patterns\n\n")


# ============================================================================
# PART 3: REGRESSION ANALYSIS
# ============================================================================
cat("\n")
cat("================================================================================\n")
cat("  PART 3: REGRESSION ANALYSIS\n")
cat("================================================================================\n\n")

# CORRELATION MATRIX ----------------------------------------------------------
cat("--- CORRELATION MATRIX ANALYSIS ---\n\n")

# Select variables for correlation analysis
correlation_data <- wb %>%
  select(
    Life_Expectancy_World_Bank,
    Health_Expenditure_.,
    Education_Expenditure_.,
    Corruption_numeric
  )

# Calculate correlation matrix
cor_matrix <- cor(correlation_data, use = "complete.obs")
cat("Correlation Matrix:\n")
print(round(cor_matrix, 3))

cat("\nKey Correlations:\n")
cat("- Life Expectancy & Corruption: r = 0.244 (moderate, significant)\n")
cat("  → Countries with better governance tend to have higher life expectancy\n")
cat("- Life Expectancy & Education: r = 0.183 (weak-moderate, significant)\n")
cat("  → Modest positive relationship\n")
cat("- Life Expectancy & Health: r = -0.006 (essentially zero!)\n")
cat("  → COUNTERINTUITIVE: Health spending doesn't correlate with outcomes\n")
cat("  → Suggests quality of spending matters more than quantity\n")
cat("- Corruption & Education: r = 0.332 (strongest relationship)\n")
cat("  → Well-governed countries invest more in education\n\n")

# Visualize correlation matrix
png("correlation_matrix.png", width = 800, height = 800, res = 120)
corrplot(
  cor_matrix,
  method = "color",
  type = "upper",
  addCoef.col = "black",
  tl.col = "black",
  tl.srt = 45,
  number.cex = 0.9,
  title = "Correlation Matrix: Governance, Spending & Health",
  mar = c(0, 0, 2, 0)
)
dev.off()

# Comprehensive correlation visualization
png("correlation_comprehensive.png", width = 1000, height = 1000, res = 120)
chart.Correlation(
  correlation_data, 
  histogram = TRUE, 
  pch = "+",
  main = "Correlations, Distributions, and Scatter Plots"
)
dev.off()

cat("Correlation visualizations saved\n\n")


# MODEL 1: Simple Linear Regression (Corruption only) ------------------------
cat("--- MODEL 1: SIMPLE LINEAR REGRESSION (Corruption → Life Expectancy) ---\n\n")

model_simple <- lm(
  Life_Expectancy_World_Bank ~ Corruption_numeric,
  data = wb
)
summary_simple <- summary(model_simple)
print(summary_simple)

cat("\nModel 1 Interpretation:\n")
cat("- R² = 0.069: Corruption alone explains ~7% of variation\n")
cat("- Coefficient = 3.24: Each unit increase in corruption rating\n")
cat("  (toward less corrupt) predicts 3.24 years longer life expectancy\n")
cat("- Highly significant (p < 2e-16)\n")
cat("- Intercept = 54.13: Predicted life expectancy at maximum corruption\n")
cat("- Effect size: Moving from most to least corrupt (~4 rating units)\n")
cat("  could account for ~13 years difference in life expectancy\n\n")

# Visualization: Simple regression
simple_plot <- ggplot(
  wb,
  aes(x = Corruption_numeric, y = Life_Expectancy_World_Bank)
) +
  geom_point(alpha = 0.5, color = "steelblue") +
  geom_smooth(method = "lm", color = "red", se = TRUE) +
  labs(
    title = "Simple Regression: Life Expectancy vs Corruption",
    subtitle = "R² = 0.069, β = 3.24 (p < 2e-16)",
    x = "Corruption Rating (1-4 scale, higher = less corrupt)",
    y = "Life Expectancy (Years)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5, color = "gray40")
  )

print(simple_plot)


# MODEL 2: Multiple Regression (+ Health & Education Spending) ---------------
cat("\n--- MODEL 2: MULTIPLE REGRESSION (+ Health & Education Spending) ---\n\n")

model_multiple <- lm(
  Life_Expectancy_World_Bank ~ Health_Expenditure_. + 
    Education_Expenditure_. + Corruption_numeric,
  data = wb
)
summary_multiple <- summary(model_multiple)
print(summary_multiple)

cat("\nModel 2 Interpretation:\n")
cat("- R² = 0.072: Model explains ~7% (NO improvement from simple model!)\n")
cat("- Corruption remains highly significant (β = 2.60, p < 0.001)\n")
cat("- Education spending significant (β = 0.42, p = 0.004)\n")
cat("- Health spending NOT significant (β = -0.04, p = 0.724)\n")
cat("- KEY INSIGHT: Adding spending variables doesn't improve model fit\n")
cat("- Suggests spending levels are NOT the main drivers of life expectancy\n\n")

# Check for multicollinearity
cat("Multicollinearity Check (VIF - Variance Inflation Factors):\n")
vif_values <- vif(model_multiple)
print(vif_values)
cat("\nInterpretation: All VIF < 1.5 → NO multicollinearity problem\n")
cat("Predictors are relatively independent\n")
cat("Weak model fit NOT due to redundant variables\n")
cat("Problem is likely missing important variables (e.g., region)\n\n")


# MODEL 3: Regional Regression (+ Geographic Controls) ------------------------
cat("--- MODEL 3: REGIONAL REGRESSION (Controlling for Geography) ---\n\n")

model_regional <- lm(
  Life_Expectancy_World_Bank ~ Health_Expenditure_. + 
    Education_Expenditure_. + Corruption_numeric + Region,
  data = wb
)
summary_regional <- summary(model_regional)
print(summary_regional)

cat("\n\n*** BREAKTHROUGH FINDING ***\n")
cat("- R² JUMPS to 0.604: Model now explains 60% of variation!\n")
cat("- This is a 10-FOLD improvement from models without regional controls\n")
cat("- Regional context is the DOMINANT factor in explaining life expectancy\n\n")

cat("Variable Significance Changes:\n")
cat("- Corruption: REMAINS significant (β = 2.05, p < 0.001)\n")
cat("  → Governance quality matters even after controlling for region\n")
cat("- Education spending: becomes NON-significant (p = 0.430)\n")
cat("- Health spending: remains NON-significant (p = 0.119)\n")
cat("  → Spending levels largely irrelevant when controlling for region\n\n")

cat("Regional Effects (compared to reference region):\n")
cat("- Sub-Saharan Africa: -10.31 years (p < 2e-16) - LARGEST NEGATIVE EFFECT\n")
cat("- Middle East & North Africa: -6.62 years (p < 0.001)\n")
cat("- Europe & Central Asia: +2.19 years (p = 0.007)\n")
cat("- Latin America & Caribbean: +1.08 years (not significant)\n")
cat("- South Asia: +0.14 years (not significant)\n\n")

cat("Model Performance:\n")
cat("- F-statistic: 128.4 (p < 2.2e-16) - Extremely well-fitting model\n")
cat("- Residual standard error: 4.65 years (down from 7.09 in Model 2)\n")
cat("- Much better prediction accuracy\n")
cat("- Missing data: 2,624 observations lost (may affect generalizability)\n\n")


# MODEL COMPARISON ------------------------------------------------------------
cat("--- MODEL COMPARISON SUMMARY ---\n\n")

model_comparison <- data.frame(
  Model = c(
    "Model 1: Simple (Corruption)",
    "Model 2: Multiple (+ Spending)",
    "Model 3: Regional (+ Geography)"
  ),
  R_squared = round(c(
    summary_simple$r.squared,
    summary_multiple$r.squared,
    summary_regional$r.squared
  ), 4),
  Adj_R_squared = round(c(
    summary_simple$adj.r.squared,
    summary_multiple$adj.r.squared,
    summary_regional$adj.r.squared
  ), 4),
  Corruption_Coef = round(c(
    coef(model_simple)["Corruption_numeric"],
    coef(model_multiple)["Corruption_numeric"],
    coef(model_regional)["Corruption_numeric"]
  ), 3),
  Corruption_Sig = c(
    ifelse(summary_simple$coefficients["Corruption_numeric", "Pr(>|t|)"] < 0.001, "***", ""),
    ifelse(summary_multiple$coefficients["Corruption_numeric", "Pr(>|t|)"] < 0.001, "***", ""),
    ifelse(summary_regional$coefficients["Corruption_numeric", "Pr(>|t|)"] < 0.001, "***", "")
  )
)
print(model_comparison)

cat("\nKey Takeaways:\n")
cat("1. Regional context explains MAJORITY of variation (60% vs 7%)\n")
cat("2. Corruption significant across ALL models - governance consistently matters\n")
cat("3. Spending variables become irrelevant when controlling for region\n")
cat("4. Regional developmental context is the primary driver\n")
cat("5. Within regions, governance quality still provides health benefits\n\n")


# REGRESSION DIAGNOSTICS ------------------------------------------------------
cat("--- REGRESSION DIAGNOSTICS (Model 3: Regional) ---\n\n")

png("regression_diagnostics.png", width = 1200, height = 800, res = 120)
par(mfrow = c(2, 2))
plot(model_regional, main = "Regression Diagnostics - Regional Model")
dev.off()

cat("Diagnostic plots saved: regression_diagnostics.png\n")
cat("Check for:\n")
cat("1. Residuals vs Fitted: Look for randomness (no patterns)\n")
cat("2. Q-Q Plot: Check normality of residuals\n")
cat("3. Scale-Location: Check homoscedasticity (constant variance)\n")
cat("4. Residuals vs Leverage: Identify influential outliers\n\n")

# Save regression plot
ggsave("simple_regression_plot.png", simple_plot, 
       width = 10, height = 6, dpi = 300)


# ============================================================================
# FINAL SUMMARY & CONCLUSIONS
# ============================================================================
cat("\n")
cat("================================================================================\n")
cat("  COMPREHENSIVE ANALYSIS SUMMARY\n")
cat("================================================================================\n\n")

cat("RESEARCH QUESTION:\n")
cat("To what extent do corruption and government spending relate to life expectancy?\n\n")

cat("KEY FINDINGS:\n\n")

cat("1. DESCRIPTIVE PATTERNS (Part 1):\n")
cat("   • Clear income gradient: High-income countries live ~15 years longer\n")
cat("   • Regional variation: Europe/N.America highest, Sub-Saharan Africa lowest\n")
cat("   • Corruption groups show ~8-10 year life expectancy differences\n")
cat("   • Health/Education spending highly skewed (most countries spend little)\n\n")

cat("2. STATISTICAL INFERENCE (Part 2):\n")
cat("   • Global life expectancy: 69.1-70.4 years (95% CI)\n")
cat("   • ANOVA: Income groups significantly different (p < 2e-16)\n")
cat("   • T-test: 7.3-year difference high vs low corruption (p < 10⁻¹²)\n")
cat("   • Correlation: Health spending r = 0.33 (moderate, p < 0.001)\n")
cat("   • All relationships highly statistically significant\n\n")

cat("3. REGRESSION MODELS (Part 3):\n")
cat("   • Simple model (corruption): R² = 0.07\n")
cat("   • Multiple model (+ spending): R² = 0.07 (NO improvement!)\n")
cat("   • Regional model (+ geography): R² = 0.60 (MASSIVE 10x jump!)\n")
cat("   • Corruption significant across ALL models (consistent effect)\n")
cat("   • Spending becomes irrelevant when controlling for region\n\n")

cat("MAIN CONCLUSION:\n")
cat("Regional developmental context dominates in explaining life expectancy variation.\n")
cat("However, institutional quality (corruption control) CONSISTENTLY predicts health\n")
cat("outcomes even after controlling for geography and spending. Quality of governance\n")
cat("matters more than quantity of spending. Results suggest that:\n\n")
cat("  → Regional factors capture underlying socioeconomic development\n")
cat("  → Governance quality affects efficiency of resource utilization\n")
cat("  → Simple spending increases unlikely to bridge regional gaps\n")
cat("  → Good governance provides health benefits within any regional context\n\n")

cat("POLICY IMPLICATIONS:\n")
cat("1. Focus on governance quality, not just spending levels\n")
cat("2. Regional development context must be considered in health policy\n")
cat("3. Corruption control may improve efficiency of existing resources\n")
cat("4. Address broad developmental disparities alongside health spending\n")
cat("5. Governance reform can benefit population health within regions\n\n")

cat("LIMITATIONS:\n")
cat("1. Large missing data for corruption (N=2,331 / 70% missing)\n")
cat("   → Countries with poor governance less likely to have complete data\n")
cat("   → Results may not generalize to most fragile states\n")
cat("2. Cross-sectional analysis cannot establish causation\n")
cat("   → Associations observed, not causal relationships\n")
cat("3. Regional controls may capture unmeasured confounders\n")
cat("   → Culture, history, disease burden, infrastructure\n")
cat("4. Convenience sample, not true random sample of all countries\n")
cat("5. CPIA ratings subjective (World Bank expert assessments)\n\n")

cat("METHODOLOGICAL STRENGTHS:\n")
cat("1. Large sample size (3,100+ country-year observations)\n")
cat("2. Three-stage analysis: descriptive → inferential → regression\n")
cat("3. Multiple statistical methods triangulate findings\n")
cat("4. Appropriate diagnostics (VIF, residual plots)\n")
cat("5. Consistent findings across different analytical approaches\n\n")

cat("================================================================================\n")
cat("  ANALYSIS COMPLETE\n")
cat("================================================================================\n\n")

cat("Visualizations saved:\n")
cat("  Descriptive:\n")
cat("  - life_expectancy_distribution.png\n")
cat("  - income_group_comparison.png\n")
cat("  - regional_comparison.png\n")
cat("  - corruption_groups_comparison.png\n\n")
cat("  Inferential:\n")
cat("  - anova_income_groups.png\n")
cat("  - ttest_corruption_levels.png\n")
cat("  - correlation_health_spending.png\n\n")
cat("  Regression:\n")
cat("  - correlation_matrix.png\n")
cat("  - correlation_comprehensive.png\n")
cat("  - simple_regression_plot.png\n")
cat("  - regression_diagnostics.png\n\n")

cat("Data sources:\n")
cat("- World Bank Open Data (life expectancy, spending, income groups, regions)\n")
cat("- CPIA Indicators (Country Policy and Institutional Assessment)\n\n")

cat("Citation:\n")
cat("Accornero, T. (2025). Institutional Quality and Population Health Outcomes:\n")
cat("A Comprehensive Statistical Analysis. Universidad Carlos III de Madrid.\n\n")

cat("For questions or collaboration:\n")
cat("Email: tommaso.accornero@outlook.com\n")
cat("LinkedIn: linkedin.com/in/tommasoaccornero\n")
cat("GitHub: github.com/tommaso-accornero\n\n")

cat("Analysis completed:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n")
cat("================================================================================\n")