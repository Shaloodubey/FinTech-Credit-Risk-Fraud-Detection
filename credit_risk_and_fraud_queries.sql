-- ============================================================================
-- Project: FinTech Credit Risk, Fraud Detection & Loan Default Intelligence
-- ============================================================================

-- 1. Vintage Cohort Default Rate & Portfolio At Risk (PAR 90+) by City Tier & DTI Band
WITH loan_risk_bands AS (
    SELECT
        l.loan_id,
        b.city_tier,
        CASE
            WHEN l.dti_ratio < 30 THEN 'Low DTI (<30%)'
            WHEN l.dti_ratio BETWEEN 30 AND 50 THEN 'Moderate DTI (30-50%)'
            ELSE 'High DTI (>50%)'
        END AS dti_segment,
        l.loan_amount_inr,
        CASE WHEN l.loan_status = 'Default_90DPD' THEN 1 ELSE 0 END AS is_default
    FROM fact_loans l
    JOIN dim_borrowers b ON l.borrower_id = b.borrower_id
)
SELECT
    city_tier,
    dti_segment,
    COUNT(loan_id) AS total_loans,
    ROUND(SUM(loan_amount_inr) / 10000000.0, 2) AS disbursed_cr,
    ROUND(100.0 * SUM(is_default) / COUNT(loan_id), 2) AS default_rate_pct,
    ROUND(SUM(CASE WHEN is_default = 1 THEN loan_amount_inr ELSE 0 END) / 10000000.0, 2) AS npa_loss_cr
FROM loan_risk_bands
GROUP BY city_tier, dti_segment
ORDER BY npa_loss_cr DESC;

-- 2. Fraud Velocity Detection: Flag Borrowers Switching Cities Within 2 Hours (120 mins)
WITH txn_sequence AS (
    SELECT
        borrower_id,
        txn_id,
        txn_timestamp,
        ip_city,
        LAG(ip_city) OVER (PARTITION BY borrower_id ORDER BY txn_timestamp) AS prev_city,
        LAG(txn_timestamp) OVER (PARTITION BY borrower_id ORDER BY txn_timestamp) AS prev_time
    FROM fact_repayments_txns
)
SELECT
    borrower_id,
    txn_id,
    prev_city,
    ip_city AS current_city,
    TIMESTAMPDIFF(MINUTE, prev_time, txn_timestamp) AS mins_between_txns
FROM txn_sequence
WHERE prev_city IS NOT NULL
  AND prev_city <> ip_city
  AND TIMESTAMPDIFF(MINUTE, prev_time, txn_timestamp) <= 120;
