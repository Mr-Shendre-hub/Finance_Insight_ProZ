SELECT table_name 
FROM information_schema.tables 
WHERE table_schema='public';
SELECT COUNT(*) FROM transactions;
SELECT * FROM transactions LIMIT 5;


SELECT
  COUNT(*) AS total_txns,
  COUNT(CASE WHEN std_type = 'Credit' THEN 1 END) AS cnt_credit,
  COUNT(CASE WHEN std_type = 'Debit' THEN 1 END) AS cnt_debit,
  ROUND(SUM(CASE WHEN std_type = 'Credit' THEN signed_amount ELSE 0 END),2) AS total_income,
  ROUND(ABS(SUM(CASE WHEN std_type = 'Debit' THEN signed_amount ELSE 0 END)),2) AS total_expense,
  ROUND(SUM(signed_amount),2) AS net_amount
FROM public.transactions;


SELECT month_year,
       ROUND(SUM(signed_amount),2) AS net_amt,
       ROUND(SUM(CASE WHEN std_type='Credit' THEN signed_amount ELSE 0 END),2) AS income,
       ROUND(ABS(SUM(CASE WHEN std_type='Debit' THEN signed_amount ELSE 0 END)),2) AS expense
FROM public.transactions
GROUP BY month_year
ORDER BY month_year;


SELECT month_year,
net_amt, ROUND(100.0 * (net_amt - LAG(net_amt) OVER (ORDER BY month_year))/ NULLIF(ABS(LAG(net_amt) OVER (ORDER BY month_year)),0),2) AS pct_change_from_prev
FROM ( SELECT month_year, SUM(signed_amount) AS net_amt FROM public.transactions GROUP BY month_year
) t
ORDER BY month_year;


SELECT category,
       ROUND(SUM(expense_only),2) AS total_spend,
       ROUND(100.0 * SUM(expense_only) / NULLIF((SELECT SUM(expense_only) FROM public.transactions),0),2) AS pct_of_total_expense
FROM public.transactions
GROUP BY category
ORDER BY total_spend DESC
LIMIT 10;


SELECT merchant,
       ROUND(SUM(expense_only),2) AS total_spend
FROM public.transactions
GROUP BY merchant
ORDER BY total_spend DESC
LIMIT 10;


-- For Credit
SELECT
  'Credit' AS type,
  ROUND(AVG(signed_amount)::numeric,2) AS avg_amt,
  ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY signed_amount))::numeric,2) AS median_amt
FROM public.transactions
WHERE std_type = 'Credit'

UNION ALL

-- For Debit
SELECT
  'Debit' AS type,
  ROUND(AVG(ABS(signed_amount))::numeric,2) AS avg_amt,
  ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ABS(signed_amount)))::numeric,2) AS median_amt
FROM public.transactions
WHERE std_type = 'Debit';


SELECT COUNT(*) AS cnt_large_expenses
FROM public.transactions
WHERE std_type = 'Debit'
  AND ABS(signed_amount) > 6748.40;


  SELECT
  transaction_id,
  date,
  merchant,
  category,
  ABS(signed_amount) AS amount
FROM public.transactions
WHERE std_type = 'Debit'
  AND ABS(signed_amount) > 6748.40
ORDER BY amount DESC
LIMIT 10;


SELECT 
  ROUND(SUM(signed_amount),2) AS net_amount,
  ROUND(SUM(CASE WHEN std_type='Credit' THEN signed_amount ELSE 0 END),2) AS total_income,
  ROUND(ABS(SUM(CASE WHEN std_type='Debit' THEN signed_amount ELSE 0 END)),2) AS total_expense,
  ROUND(100.0 * SUM(signed_amount) / NULLIF(SUM(CASE WHEN std_type='Credit' THEN signed_amount ELSE 0 END),0),2) AS savings_rate_percent
FROM public.transactions;