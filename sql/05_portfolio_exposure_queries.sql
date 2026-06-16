-- ============================================================
-- 05_portfolio_exposure_queries.sql
-- Portfolio Exposure Analysis
-- ============================================================

-- Purpose:
-- This script calculates portfolio exposure for the Equal Weight Baseline Portfolio.
--
-- At this stage, we already have:
-- 1. portfolios: portfolio-level information
-- 2. positions: ETF-level holdings and quantities
-- 3. prices: daily adjusted close prices
-- 4. securities: ETF master data, asset class, and region
--
-- The goal of this script is to calculate:
-- 1. Position market value
-- 2. Portfolio total market value
-- 3. Actual portfolio weight by ETF
-- 4. Exposure by asset class
-- 5. Exposure by region
-- 6. Single ETF concentration
--
-- Core formulas:
-- market_value = quantity * adjusted close price
-- actual_weight = market_value / total portfolio market value
--
-- Important design logic:
-- The positions table stores quantity, not market value.
-- Market value is calculated dynamically because prices change over time.

-- ============================================================
-- 1. Create reusable portfolio position exposure view
-- ============================================================

-- This view joins positions with prices and security master data.
-- It calculates market value and actual portfolio weight for each ETF.

CREATE OR REPLACE VIEW vw_portfolio_position_exposure AS

WITH position_market_value AS (
    SELECT
        pos.portfolio_id,
        pf.portfolio_name,
        pf.portfolio_type,
        pos.position_date,
        pos.ticker,
        s.security_name,
        s.asset_class,
        s.region,
        pos.quantity,
        pos.target_weight,
        p.adj_close_price,
        (pos.quantity * p.adj_close_price)::NUMERIC AS market_value
    FROM positions pos
    JOIN portfolios pf
        ON pos.portfolio_id = pf.portfolio_id
    JOIN securities s
        ON pos.ticker = s.ticker
    JOIN prices p
        ON pos.ticker = p.ticker
       AND pos.position_date = p.price_date
),

portfolio_total AS (
    SELECT
        portfolio_id,
        position_date,
        SUM(market_value) AS portfolio_market_value
    FROM position_market_value
    GROUP BY
        portfolio_id,
        position_date
)

SELECT
    pmv.portfolio_id,
    pmv.portfolio_name,
    pmv.portfolio_type,
    pmv.position_date,
    pmv.ticker,
    pmv.security_name,
    pmv.asset_class,
    pmv.region,
    pmv.quantity,
    pmv.target_weight,
    pmv.adj_close_price,
    pmv.market_value,
    pt.portfolio_market_value,
    pmv.market_value / pt.portfolio_market_value AS actual_weight
FROM position_market_value pmv
JOIN portfolio_total pt
    ON pmv.portfolio_id = pt.portfolio_id
   AND pmv.position_date = pt.position_date;

-- ============================================================
-- 2. Position-level exposure
-- ============================================================

-- This query shows market value and weight for each ETF position.

SELECT
    portfolio_name,
    position_date,
    ticker,
    security_name,
    asset_class,
    region,
    ROUND(quantity, 2) AS quantity,
    ROUND(adj_close_price::NUMERIC, 2) AS adj_close_price,
    ROUND(market_value, 2) AS market_value,
    ROUND((target_weight * 100)::NUMERIC, 2) AS target_weight_pct,
    ROUND((actual_weight * 100)::NUMERIC, 2) AS actual_weight_pct
FROM vw_portfolio_position_exposure
WHERE portfolio_name = 'Equal Weight Baseline Portfolio'
ORDER BY ticker;

-- ============================================================
-- 3. Portfolio total market value
-- ============================================================

-- This query confirms the total market value of the portfolio.

SELECT
    portfolio_name,
    position_date,
    ROUND(MAX(portfolio_market_value), 2) AS total_portfolio_market_value,
    COUNT(*) AS number_of_positions
FROM vw_portfolio_position_exposure
WHERE portfolio_name = 'Equal Weight Baseline Portfolio'
GROUP BY
    portfolio_name,
    position_date;

-- ============================================================
-- 4. Check target weight vs actual weight
-- ============================================================

-- For an equal-weight portfolio, each target weight should be 10%.
-- Actual weight should be very close to target weight.
-- Small differences may exist because quantity is rounded.

SELECT
    ticker,
    ROUND((target_weight * 100)::NUMERIC, 2) AS target_weight_pct,
    ROUND((actual_weight * 100)::NUMERIC, 2) AS actual_weight_pct,
    ROUND(((actual_weight - target_weight) * 100)::NUMERIC, 6) AS weight_difference_pct
FROM vw_portfolio_position_exposure
WHERE portfolio_name = 'Equal Weight Baseline Portfolio'
ORDER BY ticker;

-- ============================================================
-- 5. Exposure by asset class
-- ============================================================

-- This query aggregates market value and weight by asset class.
-- This is one of the most important views for portfolio risk monitoring.

SELECT
    portfolio_name,
    position_date,
    asset_class,
    count(*) AS numbe_of_positions,
    ROUND(SUM(market_value), 2) AS asset_class_market_value,
    ROUND((SUM(market_value) / MAX(portfolio_market_value) * 100)::NUMERIC, 2) AS asset_class_weight_pct
FROM vw_portfolio_position_exposure
WHERE portfolio_name = 'Equal Weight Baseline Portfolio'
GROUP BY
    portfolio_name,
    position_date,
    asset_class
ORDER BY asset_class_weight_pct DESC;

-- ============================================================
-- 6. Exposure by region
-- ============================================================

-- This query aggregates market value and weight by region.

SELECT
    portfolio_name,
    position_date,
    region,
    COUNT(*) AS number_of_positions,
    ROUND(SUM(market_value), 2) AS region_market_value,
    ROUND((SUM(market_value) / MAX(portfolio_market_value) * 100)::NUMERIC, 2) AS region_weight_pct
FROM vw_portfolio_position_exposure
WHERE portfolio_name = 'Equal Weight Baseline Portfolio'
GROUP BY
    portfolio_name,
    position_date,
    region
ORDER BY region_weight_pct DESC;

-- ============================================================
-- 7. Single ETF concentration
-- ============================================================

-- This query ranks ETF positions by portfolio weight.
-- It helps identify single-name concentration risk.

SELECT
    portfolio_name,
    position_date,
    ticker,
    security_name,
    asset_class,
    region,
    ROUND(market_value, 2) AS market_value,
    ROUND((actual_weight * 100)::NUMERIC, 2) AS actual_weight_pct
FROM vw_portfolio_position_exposure
WHERE portfolio_name = 'Equal Weight Baseline Portfolio'
ORDER BY actual_weight DESC;

-- ============================================================
-- 8. Portfolio exposure summary
-- ============================================================

-- This summary checks whether total actual weight equals 100%.

SELECT
    portfolio_name,
    position_date,
    ROUND(SUM(market_value), 2) AS total_market_value,
    ROUND((SUM(actual_weight) * 100)::NUMERIC, 2) AS total_actual_weight_pct,
    ROUND((SUM(target_weight) * 100)::NUMERIC, 2) AS total_target_weight_pct,
    COUNT(*) AS number_of_positions
FROM vw_portfolio_position_exposure
WHERE portfolio_name = 'Equal Weight Baseline Portfolio'
GROUP BY
    portfolio_name,
    position_date;

-- ============================================================
-- Compare portfolio total market value and weight
-- ============================================================

-- What this step does:
-- This step compares total market value, total actual weight, and total target weight
-- across all portfolios.
--
-- Why this step matters:
-- Before comparing portfolio exposure, we first confirm that each portfolio is complete.
--
-- Expected result:
-- - Each portfolio should have 10 positions
-- - Total market value should be close to USD 10,000,000
-- - Total actual weight should be 100%
-- - Total target weight should be 100%

SELECT
    portfolio_name,
    portfolio_type,
    position_date,
    ROUND(SUM(market_value), 2) AS total_market_value,
    ROUND((SUM(actual_weight) * 100)::NUMERIC, 2) AS total_actual_weight_pct,
    ROUND((SUM(target_weight) * 100)::NUMERIC, 2) AS total_target_weight_pct,
    COUNT(*) AS number_of_positions
FROM vw_portfolio_position_exposure
GROUP BY
    portfolio_name,
    portfolio_type,
    position_date
ORDER BY portfolio_name;

-- ============================================================
-- Compare position-level weights across portfolios
-- ============================================================

-- What this step does:
-- This step compares ETF-level target weight and actual weight across portfolios.
--
-- Why this step matters:
-- Portfolio construction starts from position-level allocation.
-- This query helps us understand how the strategic portfolio differs from the equal-weight baseline.
--
-- Expected result:
-- - Equal Weight Baseline Portfolio: each ETF should be about 10%
-- - Strategic Allocation Portfolio: weights should follow the strategic allocation design

SELECT
    portfolio_name,
    portfolio_type,
    position_date,
    ticker,
    security_name,
    asset_class,
    region,
    ROUND(market_value, 2) AS market_value,
    ROUND((target_weight * 100)::NUMERIC, 2) AS target_weight_pct,
    ROUND((actual_weight * 100)::NUMERIC, 2) AS actual_weight_pct
FROM vw_portfolio_position_exposure
ORDER BY
    portfolio_name,
    ticker;

-- ============================================================
-- Compare asset class exposure across portfolios
-- ============================================================

-- What this step does:
-- This step aggregates market value and weight by asset class for each portfolio.
--
-- Why this step matters:
-- Asset class exposure is a core view in portfolio risk monitoring.
-- It tells us whether the portfolio is more exposed to equity risk, duration risk,
-- credit risk, commodity risk, or real estate risk.
--
-- Expected result:
-- - Equal Weight Portfolio should have US Equity around 20%
-- - Strategic Allocation Portfolio should have US Equity around 35%
--   because SPY 25% + QQQ 10% = 35%

SELECT
    portfolio_name,
    portfolio_type,
    position_date,
    asset_class,
    COUNT(*) AS number_of_positions,
    ROUND(SUM(market_value), 2) AS asset_class_market_value,
    ROUND((SUM(market_value) / MAX(portfolio_market_value) * 100)::NUMERIC, 2) AS asset_class_weight_pct
FROM vw_portfolio_position_exposure
GROUP BY
    portfolio_name,
    portfolio_type,
    position_date,
    asset_class
ORDER BY
    portfolio_name,
    asset_class_weight_pct DESC;

-- ============================================================
-- Compare region exposure across portfolios
-- ============================================================

-- What this step does:
-- This step aggregates market value and weight by region for each portfolio.
--
-- Why this step matters:
-- Region exposure helps identify geographic concentration risk.
-- A portfolio may be diversified by asset class but still concentrated in one region.
--
-- Expected result:
-- Strategic Allocation Portfolio should have higher United States exposure
-- because SPY, QQQ, AGG, TLT, LQD, HYG, and VNQ are classified as United States.

SELECT
    portfolio_name,
    portfolio_type,
    position_date,
    region,
    COUNT(*) AS number_of_positions,
    ROUND(SUM(market_value), 2) AS region_market_value,
    ROUND((SUM(market_value) / MAX(portfolio_market_value) * 100)::NUMERIC, 2) AS region_weight_pct
FROM vw_portfolio_position_exposure
GROUP BY
    portfolio_name,
    portfolio_type,
    position_date,
    region
ORDER BY
    portfolio_name,
    region_weight_pct DESC;

-- ============================================================
-- Compare single ETF concentration across portfolios
-- ============================================================

-- What this step does:
-- This step ranks ETF positions by actual portfolio weight.
--
-- Why this step matters:
-- Single ETF concentration is important because a large position can dominate
-- portfolio performance and risk.
--
-- Expected result:
-- - Equal Weight Portfolio: all ETFs should be close to 10%
-- - Strategic Allocation Portfolio: SPY and AGG should be the largest positions

SELECT
    portfolio_name,
    portfolio_type,
    position_date,
    ticker,
    security_name,
    asset_class,
    region,
    ROUND(market_value, 2) AS market_value,
    ROUND((actual_weight * 100)::NUMERIC, 2) AS actual_weight_pct
FROM vw_portfolio_position_exposure
ORDER BY
    portfolio_name,
    actual_weight DESC;

-- ============================================================
-- Allocation difference: Strategic Allocation vs Equal Weight
-- ============================================================

-- What this step does:
-- This step compares ticker-level weights between:
-- 1. Strategic Allocation Portfolio
-- 2. Equal Weight Baseline Portfolio
--
-- Why this step matters:
-- This is the clearest way to identify overweight and underweight positions.
--
-- Interpretation:
-- Positive difference = Strategic Allocation is overweight versus Equal Weight
-- Negative difference = Strategic Allocation is underweight versus Equal Weight

WITH equal_weight AS (
    SELECT
        ticker,
        actual_weight AS equal_weight_actual_weight
    FROM vw_portfolio_position_exposure
    WHERE portfolio_name = 'Equal Weight Baseline Portfolio'
),

strategic_allocation AS (
    SELECT
        ticker,
        security_name,
        asset_class,
        region,
        actual_weight AS strategic_actual_weight
    FROM vw_portfolio_position_exposure
    WHERE portfolio_name = 'Strategic Allocation Portfolio'
)

SELECT
    sa.ticker,
    sa.security_name,
    sa.asset_class,
    sa.region,
    ROUND((ew.equal_weight_actual_weight * 100)::NUMERIC, 2) AS equal_weight_pct,
    ROUND((sa.strategic_actual_weight * 100)::NUMERIC, 2) AS strategic_weight_pct,
    ROUND(((sa.strategic_actual_weight - ew.equal_weight_actual_weight) * 100)::NUMERIC, 2) AS active_weight_pct
FROM strategic_allocation sa
JOIN equal_weight ew
    ON sa.ticker = ew.ticker
ORDER BY active_weight_pct DESC;