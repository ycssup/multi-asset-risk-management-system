-- ============================================================
-- Step 16: Create PostgreSQL Tables
-- Project: Multi-Asset Portfolio Risk Management System
-- Purpose:
--   This script creates the core PostgreSQL tables for storing
--   ETF security master data, daily prices, and daily returns.
--
-- Tables created:
--   1. securities
--   2. prices
--   3. returns
--
-- Data source:
--   Cleaned CSV files generated from 01_data_collection_and_cleaning.ipynb
-- ============================================================


-- ============================================================
-- 1. Drop existing tables
-- ============================================================
-- We drop child tables first because they depend on the securities table
-- through foreign key relationships.

DROP TABLE IF EXISTS returns;
DROP TABLE IF EXISTS prices;
DROP TABLE IF EXISTS securities;


-- ============================================================
-- 2. Create securities table
-- ============================================================
-- This table stores ETF master information.
-- Each ticker should appear only once.

CREATE TABLE securities (
    ticker VARCHAR(10) PRIMARY KEY,
    security_name VARCHAR(100) NOT NULL,
    asset_class VARCHAR(50) NOT NULL,
    region VARCHAR(50),
    currency VARCHAR(10) NOT NULL,
    exchange VARCHAR(50),
    description TEXT
);


-- ============================================================
-- 3. Create prices table
-- ============================================================
-- This table stores daily OHLCV market data.
-- Each ticker should have only one price record per trading date.

CREATE TABLE prices (
    price_date DATE NOT NULL,
    ticker VARCHAR(10) NOT NULL,
    open_price DOUBLE PRECISION NOT NULL,
    high_price DOUBLE PRECISION NOT NULL,
    low_price DOUBLE PRECISION NOT NULL,
    close_price DOUBLE PRECISION NOT NULL,
    adj_close_price DOUBLE PRECISION NOT NULL,
    volume BIGINT NOT NULL,

    CONSTRAINT pk_prices PRIMARY KEY (price_date, ticker),

    CONSTRAINT fk_prices_ticker
        FOREIGN KEY (ticker)
        REFERENCES securities(ticker),

    CONSTRAINT chk_prices_positive
        CHECK (
            open_price > 0
            AND high_price > 0
            AND low_price > 0
            AND close_price > 0
            AND adj_close_price > 0
        ),

    CONSTRAINT chk_volume_non_negative
        CHECK (volume >= 0)
);


-- ============================================================
-- 4. Create returns table
-- ============================================================
-- This table stores daily simple returns.
-- Each ticker should have only one return record per trading date.

CREATE TABLE returns (
    return_date DATE NOT NULL,
    ticker VARCHAR(10) NOT NULL,
    daily_return DOUBLE PRECISION NOT NULL,

    CONSTRAINT pk_returns PRIMARY KEY (return_date, ticker),

    CONSTRAINT fk_returns_ticker
        FOREIGN KEY (ticker)
        REFERENCES securities(ticker)
);


-- ============================================================
-- 5. Create indexes
-- ============================================================
-- These indexes improve query performance when filtering by ticker
-- or by date range.

CREATE INDEX idx_prices_ticker
ON prices(ticker);

CREATE INDEX idx_prices_date
ON prices(price_date);

CREATE INDEX idx_returns_ticker
ON returns(ticker);

CREATE INDEX idx_returns_date
ON returns(return_date);


-- ============================================================
-- 6. Confirm table creation
-- ============================================================
-- This query lists the tables created in the public schema.

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;
