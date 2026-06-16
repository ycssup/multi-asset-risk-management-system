-- ============================================================
-- exposure_queries.sql
-- Market Data Validation and Basic Risk Queries
-- ============================================================

-- Purpose:
-- This script validates the market data loaded into PostgreSQL.
--
-- At this stage, we have:
-- 1. securities table: ETF master data
-- 2. prices table: daily OHLCV prices
-- 3. returns table: daily returns
--
-- We do not have portfolio positions yet, so this script focuses on:
-- - row count validation
-- - date range checks
-- - ticker-level data completeness
-- - joining market data with security master data
-- - basic return and volatility analysis by ticker and asset class


-- ============================================================
-- 1. Check row counts
-- ============================================================

SELECT
    'securities' AS table_name, COUNT(*) AS row_count
FROM
    securities

UNION ALL

SELECT
    'prices' AS table_name, COUNT(*) AS row_count
FROM
    prices

UNION ALL

SELECT
    'returns' AS table_name, COUNT(*) AS row_count
FROM
    returns

-- ============================================================
-- 2. Check price data date range
-- ============================================================

SELECT
    MIN(price_date) AS start_date,
    max(price_date) AS end_date,
    COUNT(DISTINCT price_date) AS number_of_trading_days,
    COUNT(DISTINCT ticker) AS number_of_tickers,
    COUNT(*) AS total_price_records 
FROM
    prices;

-- ============================================================
-- 3. Check return data date range
-- ============================================================

SELECT
    MIN(return_date) AS start_date,
    MAX(return_date) AS end_date,
    COUNT(DISTINCT return_date) AS number_of_trading_days,
    COUNT(DISTINCT ticker) AS number_of_tickers,
    COUNT(*) AS total_return_records
FROM
    returns;

-- ============================================================
-- 4. Check number of price records by ticker
-- ============================================================

SELECT
    ticker,
    count(*) AS price_records,
    MIN(price_date) AS first_price_date,
    MAX(price_date) AS last_price_date
FROM prices
GROUP BY ticker
ORDER BY ticker

-- ============================================================
-- 5. Check number of return records by ticker
-- ============================================================

SELECT
    ticker,
    COUNT(*) AS return_records,
    MIN(return_date) AS first_return_date,
    MAX(return_date) AS last_return_date
FROM returns
GROUP BY ticker
ORDER BY ticker;

-- ============================================================
-- 6. Join returns with securities master data
-- ============================================================

SELECT
    r.return_date,
    r.ticker,
    s.security_name,
    s.asset_class,
    s.region,
    r.daily_return
FROM returns r
JOIN  securities s
    ON r.ticker = s.ticker
ORDER BY r.return_date, r.ticker
LIMIT 20;

-- ============================================================
-- 7. Basic return statistics by ticker
-- ============================================================

SELECT
    r.ticker,
    s.security_name,
    s.asset_class,
    s.region,
    COUNT(*) AS observations,
    AVG(r.daily_return) AS avg_daily_return,
    STDDEV(r.daily_return) AS daily_volatility,
    MIN(r.daily_return) AS worst_daily_return,
    MAX(r.daily_return) AS best_daily_return
FROM returns r
JOIN securities s
    ON r.ticker = s.ticker
GROUP BY
    r.ticker,
    s.security_name,
    s.asset_class,
    s.region
ORDER BY r.ticker;

-- ============================================================
-- 8. Basic return statistics by asset class
-- ============================================================

SELECT
    s.asset_class,
    COUNT(*) AS observations,
    COUNT(DISTINCT r.ticker) AS number_of_tickers,
    AVG(r.daily_return) AS avg_daily_return,
    STDDEV(r.daily_return) AS daily_volatility,
    MIN(r.daily_return) AS worst_daily_return,
    MAX(r.daily_return) AS best_daily_return
FROM returns r
JOIN securities s
    ON r.ticker = s.ticker
GROUP BY s.asset_class
ORDER BY s.asset_class;

-- ============================================================
-- 9. Annualized return and volatility by ticker
-- ============================================================

SELECT
    r.ticker,
    s.asset_class,
    AVG(r.daily_return) * 252 AS annualized_return,
    STDDEV(r.daily_return) * SQRT(252) AS annualized_volatility
FROM returns r
JOIN securities s
    ON r.ticker = s.ticker
GROUP BY
    r.ticker,
    s.asset_class
ORDER BY r.ticker;

-- ============================================================
-- 10. Latest adjusted close price by ticker
-- ============================================================

SELECT
    p.price_date,
    p.ticker,
    s.security_name,
    s.asset_class,
    p.adj_close_price
FROM prices p
JOIN securities s
    ON p.ticker = s.ticker
WHERE p.price_date = (
    SELECT MAX(price_date)
    FROM prices
)
ORDER BY p.ticker;