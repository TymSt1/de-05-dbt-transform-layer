-- ============================================================
-- Stock Analytics Data Warehouse — Raw Layer Only
-- dbt manages all transformation layers (staging → marts)
-- ============================================================

-- ── Raw schema ───────────────────────────────────────────────
CREATE SCHEMA IF NOT EXISTS raw;

-- Raw data loaded directly from CSV files
-- TEXT types to accept dirty data without breaking on load
CREATE TABLE IF NOT EXISTS raw.stock_prices (
    id              SERIAL PRIMARY KEY,
    date            TEXT,
    symbol          TEXT,
    name            TEXT,
    sector          TEXT,
    open            TEXT,
    high            TEXT,
    low             TEXT,
    close           TEXT,
    volume          TEXT,
    loaded_at       TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS raw.stock_metadata (
    id                  SERIAL PRIMARY KEY,
    symbol              TEXT,
    name                TEXT,
    sector              TEXT,
    market_cap_billions TEXT,
    currency            TEXT,
    loaded_at           TIMESTAMP DEFAULT NOW()
);

-- ── Indexes ──────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_raw_prices_symbol ON raw.stock_prices (symbol);
CREATE INDEX IF NOT EXISTS idx_raw_prices_date ON raw.stock_prices (date);

COMMENT ON SCHEMA raw IS 'Raw data loaded from CSV files — text types, no validation. dbt handles everything downstream.';