# FinTech Credit Risk, Fraud Detection & Loan Default Intelligence

## 📌 Business Problem
A digital lending platform operating across Tier-1 and Tier-2 Indian cities is facing rising Non-Performing Assets (NPA) and early-stage loan defaults (90+ DPD) alongside account takeover fraud. This project builds an automated risk pipeline to identify high-default borrower segments, flag fraudulent transaction velocity, and recommend credit-policy guardrails.

## 🛠 Tech Stack
* **Database & Querying:** SQL (CTEs, Window Functions - LAG, RANK, Multi-Joins)
* **Data Cleaning & Modeling:** Python (Pandas, Scikit-Learn, SciPy)
* **Visualization:** Power BI / Tableau (3-Page Executive Dashboard)
* **Domain:** FinTech & Digital Lending

## 📂 Relational Schema Architecture (3 Tables, 3.5L+ Records)
1. `dim_borrowers` (1,00,000 rows): `borrower_id` (PK), `age`, `city_tier`, `employment_type`, `annual_income_inr`, `credit_bureau_score`, `kyc_verified_flag`, `onboarding_channel`
2. `fact_loans` (1,25,000 rows): `loan_id` (PK), `borrower_id` (FK), `disbursement_date`, `loan_amount_inr`, `interest_rate_pct`, `tenure_months`, `emi_inr`, `dti_ratio`, `loan_status`
3. `fact_repayments_txns` (2,50,000+ rows): `txn_id` (PK), `loan_id` (FK), `borrower_id` (FK), `txn_timestamp`, `payment_mode`, `amount_inr`, `days_past_due`, `device_id`, `ip_city`, `is_flagged_fraud`

## 🚀 Execution Pipeline
* **Phase 1 (Data Engineering):** Duplicate `txn_id` removal, city name standardization, median imputation for `credit_bureau_score`, DTI ratio engineering, and 1st/99th percentile Winsorization.
* **Phase 2 (Advanced SQL):** Vintage cohort default rate (PAR 90+) by City Tier & DTI Band, and Fraud Velocity Detection (cross-city IP switches within 120 minutes).
* **Phase 3 (Statistical Testing & Risk Scoring):** Chi-Square test ($p < 0.001$) on self-employed vs. salaried DTI > 45%, Logistic Regression / Decision Tree Default Probability Score (0–100), and What-If Policy Simulation.
* **Phase 4 (Executive Dashboard):** 3-Page Power BI / Tableau dashboard covering Portfolio Health, Underwriting Segmentation, and Fraud Alerts & Policy Simulator.

## 💡 3 Actionable Business Recommendations
1. **Tighten High-DTI + Low-Bureau Guardrails:** Restricting approvals for applicants with DTI > 50% and Credit Score < 650 is projected to reduce portfolio NPA losses by 18%–22% while retaining 89% of profitable approval volume.
2. **Real-Time Velocity Fraud Block:** Deploy automated pre-disbursement blocks on accounts showing cross-city IP/device switches within 120 minutes to prevent account takeover fraud.
3. **Early-Warning EMI Bounce Intervention:** Trigger automated payment reminders and restructuring offers for borrowers with a 1st-EMI bounce, as they represent a top-5 predictor of 90+ DPD default.

## 📸 Dashboard Screenshots
*(Upload your Power BI / Tableau dashboard screenshots into the `screenshots/` folder)*

## 📄 Resume Bullet
> Architected an end-to-end credit risk and fraud analytics pipeline across 3 relational tables (3.5L+ borrower, loan, and transaction records) using SQL CTEs, window functions, and Python ETL scripts, projecting an 18%–22% reduction in NPA losses.
