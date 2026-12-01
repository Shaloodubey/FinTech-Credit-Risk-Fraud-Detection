import pandas as pd
import numpy as np
from scipy.stats import chi2_contingency
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report

# 1. Load Relational Tables
borrowers = pd.read_csv("dim_borrowers.csv")
loans = pd.read_csv("fact_loans.csv")
txns = pd.read_csv("fact_repayments_txns.csv")

# 2. Data Sanitization & Winsorization
txns.drop_duplicates(subset=["txn_id"], inplace=True)
borrowers["credit_bureau_score"] = borrowers.groupby("employment_type")["credit_bureau_score"].transform(
    lambda x: x.fillna(x.median())
)

# Winsorize annual_income_inr at 1st and 99th percentiles
low, high = borrowers["annual_income_inr"].quantile([0.01, 0.99])
borrowers["annual_income_inr"] = borrowers["annual_income_inr"].clip(low, high)

# Merge for Modeling
df = loans.merge(borrowers, on="borrower_id", how="left")
df["is_default"] = (df["loan_status"] == "Default_90DPD").astype(int)

# 3. Hypothesis Testing: Self-Employed with DTI > 45% vs Salaried
high_dti = df[df["dti_ratio"] > 45]
contingency = pd.crosstab(high_dti["employment_type"], high_dti["is_default"])
chi2, p_val, _, _ = chi2_contingency(contingency)
print(f"Chi-Square p-value: {p_val:.6f}")

# 4. Interpretable Risk Scorecard (Logistic Regression)
features = pd.get_dummies(df[["dti_ratio", "credit_bureau_score", "loan_amount_inr", "employment_type", "city_tier"]], drop_first=True)
X_train, X_test, y_train, y_test = train_test_split(features, df["is_default"], test_size=0.2, random_state=42)

model = LogisticRegression(max_iter=1000)
model.fit(X_train, y_train)
df["default_prob_score"] = (model.predict_proba(features)[:, 1] * 100).round(2)

print(classification_report(y_test, model.predict(X_test)))
df.to_csv("fintech_risk_scored_output.csv", index=False)
