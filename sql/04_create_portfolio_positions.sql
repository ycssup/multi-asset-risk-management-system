-- ============================================================
-- 04_create_portfolio_positions.sql
-- Create Portfolio and Positions Tables
-- ============================================================

-- Purpose:
-- This script creates the portfolio layer of the risk management system.
--
-- At this stage, we already have:
-- 1. securities: ETF master data
-- 2. prices: daily OHLCV prices
-- 3. returns: daily returns
--
-- Now we create:
-- 1. portfolios: portfolio-level information
-- 2. positions: ETF-level holdings for each portfolio
--
-- In this script, we first build an Equal-Weight Baseline Portfolio.
--
-- Assumptions:
-- - Portfolio NAV: USD 10,000,000
-- - Asset universe: all 10 ETFs in the securities table
-- - Target weight: 1 / number of ETFs
-- - Position date: latest available price date
-- - Quantity is calculated using latest adjusted close price


-- ============================================================
-- 1. Create portfolios table
-- ============================================================

CREATE TABLE IF NOT EXISTS portfolios (
    portfolio_id SERIAL PRIMARY KEY,
    portfolio_name VARCHAR(100) UNIQUE NOT NULL,
    portfolio_type VARCHAR(50),
    base_currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    initial_nav NUMERIC(18, 2) NOT NULL,
    inception_date DATE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ============================================================
-- 2. Create positions table
-- ============================================================

CREATE TABLE IF NOT EXISTS positions (
    portfolio_id INTEGER NOT NULL REFERENCES portfolios(portfolio_id) ON DELETE CASCADE,
    position_date DATE NOT NULL,
    ticker VARCHAR(20) NOT NULL REFERENCES securities(ticker),
    quantity NUMERIC(20, 6) NOT NULL,
    target_weight NUMERIC(10, 6),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (portfolio_id, position_date, ticker)
);


-- ============================================================
-- 3. Create indexes for faster query performance
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_positions_portfolio_id
ON positions(portfolio_id);

CREATE INDEX IF NOT EXISTS idx_positions_ticker
ON positions(ticker);

CREATE INDEX IF NOT EXISTS idx_positions_date
ON positions(position_date);


-- ============================================================
-- 4. Insert Equal-Weight Baseline Portfolio
-- ============================================================

INSERT INTO portfolios (
    portfolio_name,
    portfolio_type,
    base_currency,
    initial_nav,
    inception_date,
    description
)
VALUES (
    'Equal Weight Baseline Portfolio',
    'Equal Weight',
    'USD',
    10000000.00,
    '2015-01-02',
    'A simulated USD 10 million equal-weight multi-asset ETF portfolio used as the baseline portfolio.'
)
ON CONFLICT (portfolio_name) DO UPDATE
SET
    portfolio_type = EXCLUDED.portfolio_type,
    base_currency = EXCLUDED.base_currency,
    initial_nav = EXCLUDED.initial_nav,
    inception_date = EXCLUDED.inception_date,
    description = EXCLUDED.description;


-- ============================================================
-- 5. Insert Equal-Weight Positions
-- ============================================================

-- Logic:
-- target_weight = 1 / number of ETFs
-- target_market_value = initial_nav * target_weight
-- quantity = target_market_value / latest adjusted close price

WITH portfolio AS (
    SELECT
        portfolio_id,
        initial_nav
    FROM portfolios
    WHERE portfolio_name = 'Equal Weight Baseline Portfolio'
),

latest_date AS (
    SELECT
        MAX(price_date) AS position_date
    FROM prices
),

latest_prices AS (
    SELECT
        p.ticker,
        p.price_date,
        p.adj_close_price
    FROM prices p
    JOIN latest_date d
        ON p.price_date = d.position_date
),

security_count AS (
    SELECT
        COUNT(*)::NUMERIC AS number_of_securities
    FROM securities
),

calculated_positions AS (
    SELECT
        pf.portfolio_id,
        lp.price_date AS position_date,
        s.ticker,
        1.0 / sc.number_of_securities AS target_weight,
        pf.initial_nav * (1.0 / sc.number_of_securities) AS target_market_value,
        lp.adj_close_price,
        (pf.initial_nav * (1.0 / sc.number_of_securities)) / lp.adj_close_price AS quantity
    FROM portfolio pf
    CROSS JOIN securities s
    CROSS JOIN security_count sc
    JOIN latest_prices lp
        ON s.ticker = lp.ticker
)

INSERT INTO positions (
    portfolio_id,
    position_date,
    ticker,
    quantity,
    target_weight
)
SELECT
    portfolio_id,
    position_date,
    ticker,
    quantity,
    target_weight
FROM calculated_positions
ON CONFLICT (portfolio_id, position_date, ticker) DO UPDATE
SET
    quantity = EXCLUDED.quantity,
    target_weight = EXCLUDED.target_weight;


-- ============================================================
-- 6. Validate portfolios table
-- ============================================================

SELECT
    portfolio_id,
    portfolio_name,
    portfolio_type,
    base_currency,
    initial_nav,
    inception_date,
    description
FROM portfolios
ORDER BY portfolio_id;


-- ============================================================
-- 7. Validate positions table
-- ============================================================

SELECT
    pos.portfolio_id,
    pf.portfolio_name,
    pos.position_date,
    pos.ticker,
    s.security_name,
    s.asset_class,
    s.region,
    pos.quantity,
    pos.target_weight
FROM positions pos
JOIN portfolios pf
    ON pos.portfolio_id = pf.portfolio_id
JOIN securities s
    ON pos.ticker = s.ticker
WHERE pf.portfolio_name = 'Equal Weight Baseline Portfolio'
ORDER BY pos.ticker;


-- ============================================================
-- Insert Strategic Allocation Portfolio
-- ============================================================

-- What this step does:
-- This step creates a second portfolio named Strategic Allocation Portfolio.
--
-- Why this step matters:
-- The equal-weight portfolio is a clean baseline, but real investment portfolios
-- usually follow a strategic asset allocation instead of equal weights.
--
-- This portfolio will allow us to compare:
-- 1. Equal Weight Baseline Portfolio
-- 2. Strategic Allocation Portfolio
--
-- Portfolio assumptions:
-- - Portfolio NAV: USD 10,000,000
-- - Base currency: USD
-- - Position date: latest available price date
-- - Position quantity is calculated using latest adjusted close price

INSERT INTO portfolios (
    portfolio_name,
    portfolio_type,
    base_currency,
    initial_nav,
    inception_date,
    description
)
VALUES (
    'Strategic Allocation Portfolio',
    'Strategic Allocation',
    'USD',
    10000000.00,
    '2015-01-02',
    'A simulated USD 10 million multi-asset ETF portfolio based on strategic asset allocation weights.'
)
ON CONFLICT (portfolio_name) DO UPDATE
SET
    portfolio_type = EXCLUDED.portfolio_type,
    base_currency = EXCLUDED.base_currency,
    initial_nav = EXCLUDED.initial_nav,
    inception_date = EXCLUDED.inception_date,
    description = EXCLUDED.description;

-- ============================================================
-- Insert Strategic Allocation Positions
-- ============================================================

-- What this step does:
-- This step inserts ETF-level positions for the Strategic Allocation Portfolio.
--
-- Why this step matters:
-- The positions table stores quantity, not market value.
-- Market value will be calculated dynamically later by joining positions with prices.
--
-- Target allocation:
-- SPY 25%, QQQ 10%, EFA 10%, EEM 5%
-- AGG 20%, TLT 10%, LQD 10%, HYG 5%
-- GLD 3%, VNQ 2%
--
-- Total target weight = 100%

WITH portfolio AS (
    SELECT
        portfolio_id,
        initial_nav
    FROM portfolios
    WHERE portfolio_name = 'Strategic Allocation Portfolio'
),

latest_date AS (
    SELECT
        MAX(price_date) AS position_date
    FROM prices
),

latest_prices AS (
    SELECT
        p.ticker,
        p.price_date,
        p.adj_close_price
    FROM prices p
    JOIN latest_date d
        ON p.price_date = d.position_date
),

target_weights AS (
    SELECT *
    FROM (
        VALUES
            ('SPY', 0.25::NUMERIC),
            ('QQQ', 0.10::NUMERIC),
            ('EFA', 0.10::NUMERIC),
            ('EEM', 0.05::NUMERIC),
            ('AGG', 0.20::NUMERIC),
            ('TLT', 0.10::NUMERIC),
            ('LQD', 0.10::NUMERIC),
            ('HYG', 0.05::NUMERIC),
            ('GLD', 0.03::NUMERIC),
            ('VNQ', 0.02::NUMERIC)
    ) AS t(ticker, target_weight)
),

calculated_positions AS (
    SELECT
        pf.portfolio_id,
        lp.price_date AS position_date,
        tw.ticker,
        tw.target_weight,
        pf.initial_nav * tw.target_weight AS target_market_value,
        lp.adj_close_price,
        (pf.initial_nav * tw.target_weight) / lp.adj_close_price AS quantity
    FROM portfolio pf
    JOIN target_weights tw
        ON 1 = 1
    JOIN latest_prices lp
        ON tw.ticker = lp.ticker
)

INSERT INTO positions (
    portfolio_id,
    position_date,
    ticker,
    quantity,
    target_weight
)
SELECT
    portfolio_id,
    position_date,
    ticker,
    quantity,
    target_weight
FROM calculated_positions
ON CONFLICT (portfolio_id, position_date, ticker) DO UPDATE
SET
    quantity = EXCLUDED.quantity,
    target_weight = EXCLUDED.target_weight;

-- ============================================================
-- Validate Strategic Allocation Portfolio
-- ============================================================

-- What this step does:
-- This step checks whether the Strategic Allocation Portfolio and its positions
-- have been inserted correctly.
--
-- Expected results:
-- - One portfolio record named Strategic Allocation Portfolio
-- - 10 ETF positions
-- - Total target weight = 100%

SELECT
    portfolio_id,
    portfolio_name,
    portfolio_type,
    base_currency,
    initial_nav,
    inception_date,
    description
FROM portfolios
ORDER BY portfolio_id;


SELECT
    pf.portfolio_name,
    pos.position_date,
    pos.ticker,
    s.security_name,
    s.asset_class,
    s.region,
    ROUND(pos.quantity, 2) AS quantity,
    ROUND((pos.target_weight * 100)::NUMERIC, 2) AS target_weight_pct
FROM positions pos
JOIN portfolios pf
    ON pos.portfolio_id = pf.portfolio_id
JOIN securities s
    ON pos.ticker = s.ticker
WHERE pf.portfolio_name = 'Strategic Allocation Portfolio'
ORDER BY pos.ticker;


SELECT
    pf.portfolio_name,
    pos.position_date,
    COUNT(*) AS number_of_positions,
    ROUND((SUM(pos.target_weight) * 100)::NUMERIC, 2) AS total_target_weight_pct
FROM positions pos
JOIN portfolios pf
    ON pos.portfolio_id = pf.portfolio_id
WHERE pf.portfolio_name = 'Strategic Allocation Portfolio'
GROUP BY
    pf.portfolio_name,
    pos.position_date;