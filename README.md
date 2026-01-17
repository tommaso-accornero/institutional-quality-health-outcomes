---
title: "institutional_quality_README"
author: "Tommaso Accornero"
date: "2025-12-23"
output: html_document
editor_options: 
  markdown: 
    wrap: 72
---

# Institutional Quality and Population Health Outcomes

**A comprehensive statistical analysis examining how governance quality
and government spending relate to life expectancy across nations**

[![R](https://img.shields.io/badge/R-276DC3?style=flat&logo=r&logoColor=white)](https://www.r-project.org/)
[![World
Bank](https://img.shields.io/badge/Data-World_Bank-blue)](https://data.worldbank.org/)
[![CPIA](https://img.shields.io/badge/Data-CPIA-lightblue)](https://www.worldbank.org/en/data)

## Project Overview

This project investigates a fundamental question in development
economics and public health: **Does institutional quality matter more
than spending levels for population health?** Using cross-national panel
data from the World Bank and Country Policy and Institutional Assessment
(CPIA) indicators, the analysis reveals that governance quality
(measured by corruption control) consistently predicts life expectancy,
even when controlling for health and education spending.

**Central Finding:** When regional context is controlled for, the model
explains 60% of life expectancy variation—a 10-fold improvement over
models without geographic controls. Corruption remains significant
across all specifications, while spending levels become largely
irrelevant.

## Research Question

*To what extent do corruption in the public sector and investment in
health and education account for variation in life expectancy across
countries?*

## Project Structure

```         
institutional-quality-health-outcomes/
├── README.md                                    # This file
├── institutional_quality_health_analysis.R      # Complete analysis script
├── data/
│   └── life_expectancy.csv                     # World Bank data
└── visualizations/
    ├── life_expectancy_distribution.png
    ├── income_group_comparison.png
    ├── regional_comparison.png
    ├── corruption_groups_comparison.png
    ├── anova_income_groups.png
    ├── ttest_corruption_levels.png
    ├── correlation_health_spending.png
    ├── correlation_matrix.png
    ├── correlation_comprehensive.png
    ├── simple_regression_plot.png
    └── regression_diagnostics.png
```

## Methodology

### Three-Stage Analysis

**Stage 1: Descriptive Statistics** - Exploratory data analysis and
distribution examination - Life expectancy patterns by income group and
region - Visualization of corruption-health relationships -
Socioeconomic sample characterization

**Stage 2: Inferential Statistics** - **95% Confidence Interval**:
Global life expectancy estimate - **ANOVA**: Testing life expectancy
differences across income groups with Tukey HSD post-hoc - **Independent
t-test**: Comparing high vs. low corruption countries - **Pearson
correlation**: Health spending and life expectancy relationship

**Stage 3: Regression Analysis** - **Correlation matrix**: Examining
relationships between all key variables - **Simple linear regression**:
Corruption as sole predictor - **Multiple regression**: Adding health
and education expenditure - **Regional regression**: Controlling for
geographic context (breakthrough model) - **Diagnostics**: VIF
multicollinearity check, residual analysis

### Data Sources

-   **World Bank Open Data**:
    -   Life expectancy at birth (years)
    -   Current health expenditure (% GDP)
    -   Government expenditure on education (% GDP)
    -   Income group classifications (Low, Lower-Middle, Upper-Middle,
        High)
    -   Regional classifications (7 world regions)
-   **CPIA (Country Policy and Institutional Assessment)**:
    -   Public sector transparency and corruption ratings
    -   Scale: 1-6 (where 1 = high corruption, 6 = low corruption)
    -   Based on World Bank expert assessments
-   **Sample size**: 3,100+ country-year observations
-   **Coverage**: Global, with notable missing data (N=2,331 for
    corruption) from fragile/conflict-affected states
-   **Time period**: Multiple years (panel data structure)

### Key Variables

**Dependent Variable:** - `Life_Expectancy_World_Bank` - Life expectancy
at birth (years)

**Independent Variables:** - `Corruption_numeric` - CPIA transparency
rating (1-6 scale, higher = less corrupt) - `Health_Expenditure_.` -
Health spending (% of GDP) - `Education_Expenditure_.` - Education
spending (% of GDP)

**Control Variables:** - `IncomeGroup` - World Bank income
classification (4 categories) - `Region` - Geographic region (7
categories)

## Key Findings

### 1. Descriptive Patterns

**Income-Health Gradient:** - High-income countries: Mean life
expectancy \~78 years - Low-income countries: Mean life expectancy \~63
years - Clear gradient across all four income categories - Standard
deviation: \~9 years (substantial global variation)

**Regional Variation:** - Europe & Central Asia: Highest life expectancy
(\~75 years) - Sub-Saharan Africa: Lowest life expectancy (\~60 years) -
North America shows narrow distribution (consistent outcomes) -
Sub-Saharan Africa shows widest variation (long whiskers in boxplot)

**Corruption-Health Relationship:** - Countries with better governance
ratings (low corruption) have 8-10 years longer median life expectancy -
Largest jump occurs between "Medium-Low" and "Medium-High" corruption
ratings - Pattern consistent despite 70% missing data for corruption
variable

**Spending Patterns:** - Health expenditure: Mean 6.4% GDP, highly
skewed (some countries spend 25%) - Education expenditure: Mean 4.5%
GDP, similar skew to health - Both variables show similar distributions
(co-vary together)

### 2. Statistical Inference

**Global Life Expectancy Estimate:** - 95% Confidence Interval: [69.1,
70.4] years - Interpretation: True global average lies in this range
with 95% confidence

**Income Group Differences (ANOVA):** - F-statistic indicates very
strong differences between groups - p-value \< 2e-16 (extremely
significant) - Tukey HSD post-hoc: ALL pairwise comparisons
significant - Each income level has distinctly different average life
expectancy

**Corruption Effect (T-Test):** - High corruption countries: Mean = 61.3
years - Low corruption countries: Mean = 64.8 years (corrected) - Mean
difference: 7.3 years - t-statistic = -7.20, p \< 10⁻¹² - Extremely
strong evidence that governance quality matters

**Health Spending Correlation:** - Pearson r = 0.33 (moderate
positive) - p-value \< 2.2e-16 (highly significant) - However,
correlation ≠ causation (confounding factors likely present)

### 3. Regression Models

#### Model 1: Simple Linear Regression

```         
Life Expectancy = 54.13 + 3.24 × Corruption
```

-   **R² = 0.069** (7% of variation explained)
-   Corruption coefficient: β = 3.24 (p \< 2e-16)
-   Interpretation: Each 1-unit increase in corruption rating predicts
    3.24 years longer life
-   Moving from most corrupt (1) to least corrupt (5) = \~13 years
    difference

#### Model 2: Multiple Linear Regression

```         
Life Expectancy = f(Corruption, Health Spending, Education Spending)
```

-   **R² = 0.072** (7% - NO improvement!)
-   Corruption: β = 2.60 (p \< 0.001) ✓ Significant
-   Education: β = 0.42 (p = 0.004) ✓ Significant
-   Health: β = -0.04 (p = 0.724) ✗ Not significant
-   **Key insight**: Adding spending doesn't improve model fit
-   VIF check: All values \< 1.5 (no multicollinearity)

#### Model 3: Regional Regression (BREAKTHROUGH)

```         
Life Expectancy = f(Corruption, Spending, REGION)
```

-   **R² = 0.604** (60% - MASSIVE 10X IMPROVEMENT!)
-   Corruption: β = 2.05 (p \< 0.001) ✓ Still significant
-   Education: β = 0.08 (p = 0.430) ✗ Becomes non-significant
-   Health: β = -0.12 (p = 0.119) ✗ Remains non-significant
-   F-statistic: 128.4 (p \< 2.2e-16) - Extremely well-fitting model
-   Residual standard error: 4.65 years (down from 7.09)

**Regional Effects (vs. reference region):** - Sub-Saharan Africa:
-10.31 years (p \< 2e-16) ⬇️ Largest negative - Middle East & N. Africa:
-6.62 years (p \< 0.001) ⬇️ - Europe & Central Asia: +2.19 years (p =
0.007) ⬆️ - Latin America: +1.08 years (not significant) - South Asia:
+0.14 years (not significant)

## Interpretation & Implications

### Main Conclusion

**Regional developmental context dominates in explaining life expectancy
variation, but governance quality matters consistently:**

1.  **Geography is primary driver**: Regional context explains 60% of
    variation vs. 7% for spending/corruption alone
2.  **Governance always matters**: Corruption significant across ALL
    models, even controlling for everything else
3.  **Spending doesn't matter much**: Health and education spending
    become irrelevant when controlling for region
4.  **Quality \> Quantity**: Governance quality appears more important
    than spending levels

### Why This Matters

**Theoretical Implications:** - Broad socioeconomic development
(captured by region) is the main determinant - Within any development
level, governance quality still provides health benefits - Spending
efficiency (influenced by corruption) may matter more than spending
quantity - Simple spending increases unlikely to bridge regional
developmental gaps

**Policy Implications:** 1. **Focus on governance reform** alongside
health spending 2. **Regional context matters** - one-size-fits-all
policies won't work 3. **Corruption control** can improve efficiency of
existing resources 4. **Address root causes** - developmental
disparities, not just health budgets 5. **Governance provides benefits**
within any regional context

### Possible Mechanisms

**Why does corruption predict health outcomes?** - Better governance →
more efficient resource utilization - Less corruption → more funds
actually reach citizens - Good institutions → better public health
infrastructure - Transparency → accountability for health outcomes - Low
corruption → attracts better talent to public sector

**Why doesn't health spending correlate with outcomes?** - Quality
matters more than quantity - Rich countries may spend heavily on
end-of-life care (not life extension) - Poor countries have young
populations (high life expectancy despite low spending) - Corruption may
divert health funds to non-health uses - Health systems require
complementary factors (education, infrastructure, governance)

### Methodological Notes

**Strengths:** - Large sample (3,100+ observations) - Triangulation
across three analytical stages - Consistent findings across methods -
Appropriate diagnostics (VIF, residuals) - Clear progression from
description → inference → modeling

**Limitations:** 1. **Missing data bias**: 70% missing for corruption
(N=2,331) - Fragile states less likely to report - Results may not
generalize to most unstable countries 2. **Cross-sectional causation**:
Cannot establish causal relationships - Associations observed, not
causes - Possible reverse causation (health → governance) 3. **Regional
confounding**: Geography may capture unmeasured factors - Culture,
history, disease burden, climate, infrastructure 4. **Convenience
sample**: Not true random sample of all countries 5. **Subjective
measure**: CPIA ratings based on expert judgment, not objective

## Reproducibility

### Requirements

-   R version 4.0+
-   Required packages: tidyverse, ggplot2, dplyr, psych, Hmisc,
    corrplot, PerformanceAnalytics, car, knitr

### Running the Analysis

``` bash
# Clone repository
git clone https://github.com/tommaso-accornero/institutional-quality-health-outcomes.git

# Navigate to directory
cd institutional-quality-health-outcomes

# Open R or RStudio
R

# Run complete analysis
source("institutional_quality_health_analysis.R")
```

### Expected Output

The script will: 1. Load and prepare data 2. Generate 11 visualization
files (PNG format, 300 DPI) 3. Print comprehensive statistical output to
console 4. Display all key findings and interpretations 5. Provide
complete model summaries and diagnostics

Total runtime: \~2-3 minutes (depending on system)

### Data Access

-   **World Bank Data**: Free download from
    [data.worldbank.org](https://data.worldbank.org/)
-   **CPIA Indicators**: Available through World Bank data portal
-   The script expects a file named `life_expectancy.csv` with semicolon
    separator and European decimal format

## References

### Academic Literature

This analysis builds on research examining institutions and development:

-   **Acemoglu, D., & Robinson, J. A. (2012)**. *Why Nations Fail*.
    Crown Business.
-   **North, D. C. (1990)**. *Institutions, Institutional Change and
    Economic Performance*. Cambridge University Press.
-   **Cutler, D., Deaton, A., & Lleras-Muney, A. (2006)**. "The
    Determinants of Mortality." *Journal of Economic Perspectives*,
    20(3), 97-120.
-   **Sen, A. (1999)**. *Development as Freedom*. Oxford University
    Press.

### Data Sources

-   World Bank. (2024). *World Development Indicators*. Retrieved from
    <https://data.worldbank.org/>
-   World Bank. (2024). *Country Policy and Institutional Assessment
    (CPIA)*. Retrieved from <https://www.worldbank.org/en/data>

## About

**Author**: Tommaso Accornero\
**Institution**: Universidad Carlos III de Madrid\
**Program**: MSc Computational Social Science\
**Course**: Statistics and Data Science I\
**Date**: December 2025

**Connect with me:** - 📧 Email:
[tommaso.accornero\@outlook.com](mailto:tommaso.accornero@outlook.com){.email} -
💼 LinkedIn:
[linkedin.com/in/tommasoaccornero](https://linkedin.com/in/https://www.linkedin.com/in/tommaso-accornero-4084931a9/) -
🐙 GitHub:
[github.com/tommaso-accornero](https://github.com/tommaso-accornero)

## License

This project is available for educational and research purposes. Please
cite appropriately if you use this analysis in your work.

**Suggested Citation:**

```         
Accornero, T. (2025). Institutional Quality and Population Health Outcomes: 
A Comprehensive Statistical Analysis. Universidad Carlos III de Madrid.
Available at: https://github.com/tommaso-accornero/institutional-quality-health-outcomes
```

------------------------------------------------------------------------

*Analysis conducted as part of Statistics and Data Science coursework at
UC3M. All code, documentation, and analysis created by Tommaso
Accornero.*

**Note**: This project demonstrates progression through three stages of
statistical analysis (descriptive → inferential → regression),
showcasing ability to work with real-world data, conduct rigorous
statistical testing, and communicate complex findings clearly.
