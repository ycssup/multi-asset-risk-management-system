-- ============================================================
-- insert_sample_data.sql
-- Insert ETF security master data
-- ============================================================

-- Purpose:
-- This script inserts the basic security information for the
-- 10 ETF proxies used in this multi-asset portfolio risk project.
--
-- These ETFs represent different asset classes such as:
-- US equity, international equity, emerging market equity,
-- bonds, credit, gold, and REITs.
--
-- This table must be populated before importing prices and returns
-- because prices.ticker and returns.ticker both reference securities.ticker.

INSERT INTO securities(
    ticker,
    security_name,
    asset_class,
    currency,
    exchange
)
VALUES
    ('SPY', 'SPDR S&P 500 ETF Trust', 'US Equity', 'USD', 'NYSE Arca'),
    ('QQQ', 'Invesco QQQ Trust', 'US Equity', 'USD', 'NASDAQ'),
    ('EFA', 'iShares MSCI EAFE ETF', 'Developed Market Equity', 'USD', 'NYSE Arca'),
    ('EEM', 'iShares MSCI Emerging Markets ETF', 'Emerging Market Equity', 'USD', 'NYSE Arca'),
    ('AGG', 'iShares Core U.S. Aggregate Bond ETF', 'Investment Grade Bond', 'USD', 'NYSE Arca'),
    ('TLT', 'iShares 20+ Year Treasury Bond ETF', 'Long Duration Treasury Bond', 'USD', 'NASDAQ'),
    ('LQD', 'iShares iBoxx Investment Grade Corporate Bond ETF', 'Investment Grade Credit', 'USD', 'NYSE Arca'),
    ('HYG', 'iShares iBoxx High Yield Corporate Bond ETF', 'High Yield Credit', 'USD', 'NYSE Arca'),
    ('GLD', 'SPDR Gold Shares', 'Gold', 'USD', 'NYSE Arca'),
    ('VNQ', 'Vanguard Real Estate ETF', 'REIT', 'USD', 'NYSE Arca')
ON CONFLICT (ticker) DO UPDATE
SET
    security_name = EXCLUDED.security_name,
    asset_class = EXCLUDED.asset_class,
    currency = EXCLUDED.currency,
    exchange = EXCLUDED.exchange;
    
-- ============================================================
-- Update region information for ETF security master data
-- ============================================================

UPDATE securities
SET region = CASE
    WHEN ticker IN ('SPY', 'QQQ', 'AGG', 'TLT', 'LQD', 'HYG', 'VNQ') THEN 'United States'
    WHEN ticker = 'EFA' THEN 'Developed Markets ex-US'
    WHEN ticker = 'EEM' THEN 'Emerging Markets'
    WHEN ticker = 'GLD' THEN 'Global / Commodity'
    ELSE 'Unknown'
END;

-- ============================================================
-- Update description information for ETF security master data
-- ============================================================

UPDATE securities
SET description = CASE
    WHEN ticker = 'SPY' THEN 'ETF tracking the S&P 500 Index, used as a proxy for US large-cap equity exposure.'
    WHEN ticker = 'QQQ' THEN 'ETF tracking the Nasdaq-100 Index, used as a proxy for US technology and growth equity exposure.'
    WHEN ticker = 'EFA' THEN 'ETF tracking developed market equities outside the US and Canada.'
    WHEN ticker = 'EEM' THEN 'ETF tracking emerging market equities.'
    WHEN ticker = 'AGG' THEN 'ETF tracking the broad US investment-grade bond market.'
    WHEN ticker = 'TLT' THEN 'ETF providing exposure to long-duration US Treasury bonds.'
    WHEN ticker = 'LQD' THEN 'ETF providing exposure to US investment-grade corporate bonds.'
    WHEN ticker = 'HYG' THEN 'ETF providing exposure to US high-yield corporate bonds.'
    WHEN ticker = 'GLD' THEN 'ETF providing exposure to gold prices.'
    WHEN ticker = 'VNQ' THEN 'ETF providing exposure to US real estate investment trusts.'
    ELSE 'No description available.'
END;

-- Check updated securities table
SELECT *
FROM securities
ORDER BY ticker;