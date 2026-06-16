# Multi-Asset Portfolio Risk Management System

## Project Overview

This project is a full-cycle **Multi-Asset Portfolio Risk Management System** built with **Python, PostgreSQL, SQL, and reporting outputs**.

The objective of this project is to simulate a realistic investment risk workflow used by an asset management or institutional investment team. The system covers the full process from market data collection, database storage, portfolio construction, portfolio analytics, optimization, VaR / Expected Shortfall, stress testing, risk limit monitoring, P&L attribution, and final reporting.

This project is designed to demonstrate practical skills in:

* Investment risk management
* Portfolio analytics
* Multi-asset risk monitoring
* SQL-based financial data management
* Python-based quantitative analysis
* Stress testing and scenario analysis
* Risk limit governance
* P&L attribution
* Final investment risk reporting

Version 1 of the project has been completed.

---

## Version 1 Status

**Project Status:** Version 1 Completed

Version 1 includes:

* Market data collection and cleaning
* PostgreSQL database design and data loading
* Portfolio construction
* Portfolio analytics
* Portfolio optimization
* VaR and Expected Shortfall
* Stress testing and scenario analysis
* Risk limit monitoring
* P&L attribution
* Final reporting package
* Output table inventory
* Chart inventory
* Final portfolio recommendation


---

## Core Asset Universe

The project uses a 10-ETF multi-asset universe:

| Ticker | Asset Class                 |
| ------ | --------------------------- |
| SPY    | US Equity                   |
| QQQ    | US Growth Equity            |
| EFA    | Developed Market Equity     |
| EEM    | Emerging Market Equity      |
| AGG    | Investment Grade Bond       |
| TLT    | Long Duration Treasury Bond |
| LQD    | Investment Grade Credit     |
| HYG    | High Yield Credit           |
| GLD    | Gold                        |
| VNQ    | REIT                        |

This ETF universe is used to represent a diversified multi-asset investment portfolio across equities, fixed income, credit, commodities, and real estate.

---

## Portfolio Universe

The project compares five portfolio construction approaches:

| Portfolio                       | Description                                                                 |
| ------------------------------- | --------------------------------------------------------------------------- |
| Equal Weight Baseline Portfolio | Simple 10% allocation to each ETF                                           |
| Strategic Allocation Portfolio  | Rule-based multi-asset allocation                                           |
| Maximum Sharpe Portfolio        | Optimization-based portfolio targeting highest Sharpe ratio                 |
| Minimum Volatility Portfolio    | Optimization-based portfolio targeting lowest volatility                    |
| Risk-Constrained Portfolio      | Optimization-based portfolio with practical risk and concentration controls |

The portfolio comparison is designed to evaluate the trade-off between return, volatility, drawdown, tail risk, stress loss, concentration, and risk governance quality.

---

## End-to-End Workflow

The full project workflow is:

```text
→ Market Data Collection
→ Data Cleaning
→ PostgreSQL Database Storage
→ Portfolio Construction
→ Portfolio Analytics
→ Portfolio Optimization
→ VaR and Expected Shortfall
→ Stress Testing and Scenario Analysis
→ Risk Limit Monitoring
→ P&L Attribution
→ Final Reporting and Portfolio Recommendation
```

This structure reflects a realistic investment risk management process where raw data is transformed into decision-ready risk reporting.

---

## Project Structure

```text
multi-asset-risk-management-system/
├── data/
│   ├── raw_market_data/
│   │   ├── etf_ohlcv_raw.csv
│   │   └── etf_ohlcv_raw.pkl
│   │
│   └── processed_market_data/
│       ├── etf_adj_close_prices_wide.csv
│       ├── etf_daily_returns_wide.csv
│       ├── prices.csv
│       ├── returns.csv
│       └── securities.csv
│
├── notebooks/
│   ├── 01_data_collection_and_cleaning.ipynb
│   ├── 02_load_market_data_to_postgresql.ipynb
│   ├── 03_portfolio_analytics.ipynb
│   ├── 04_portfolio_optimization.ipynb
│   ├── 05_var_expected_shortfall.ipynb
│   ├── 06_stress_testing_and_scenario_analysis.ipynb
│   ├── 07_risk_limit_monitoring.ipynb
│   ├── 08_pnl_attribution.ipynb
│   └── 09_reporting.ipynb
│
├── outputs/
│   ├── tables/
│   ├── charts/
│   └── database_exports/
│
├── reports/
│   ├── final_project_report.ipynb
│
├── sql/
│
├── .env.example
├── .gitignore
├── README.md
└── requirements.txt
```

### Folder Description

| Folder / File                 | Description                                                                                                                                                                                                                     |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `data/raw_market_data/`       | Stores the original ETF OHLCV market data downloaded from the data source.                                                                                                                                                      |
| `data/processed_market_data/` | Stores cleaned market data, including adjusted close prices, daily returns, price tables, return tables, and ETF security master data.                                                                                          |
| `notebooks/`                  | Contains the full end-to-end analytical workflow from data collection to final reporting.                                                                                                                                       |
| `outputs/tables/`             | Contains generated analytical tables, including portfolio analytics, optimization results, VaR/ES outputs, stress testing results, risk limit monitoring results, P&L attribution, scorecards, and final recommendation tables. |
| `outputs/charts/`             | Contains generated charts for portfolio risk-return analysis, cumulative performance, drawdown, correlation, optimization, VaR/ES, stress testing, risk limit monitoring, and P&L attribution.                                  |
| `outputs/database_exports/`   | Contains exported PostgreSQL tables and views used for review, validation, and reproducibility.                                                                                                                                 |
| `reports/`                    | Contains the final project report and project summary notebook.                                                                                                                                                                 |
| `sql/`                        | Contains SQL scripts for database schema design, data validation, portfolio construction, exposure analysis, limit monitoring, and reporting queries.                                                                           |
| `.env.example`                | Provides a template for required environment variables without exposing private credentials.                                                                                                                                    |
| `.gitignore`                  | Excludes local environment files, private credentials, cache files, and temporary files from version control.                                                                                                                   |
| `requirements.txt`            | Lists the Python packages required for the project.                                                                                                                                                                             |

Environment-specific files such as `.env` and `.venv/` are intentionally excluded from the repository for security and reproducibility reasons.



## Technology Stack

### Programming and Analytics

* Python
* pandas
* NumPy
* SciPy
* matplotlib
* seaborn
* yfinance

### Database

* PostgreSQL
* Neon PostgreSQL
* SQL

### Reporting

* CSV output tables
* PNG charts
* Jupyter Notebook reporting layer

---

## Database Design

The project uses PostgreSQL to store market data, portfolio data, and exposure information.

Core database objects include:

| Object                           | Purpose                                    |
| -------------------------------- | ------------------------------------------ |
| `securities`                     | ETF security master table                  |
| `prices`                         | Historical price data                      |
| `returns`                        | Daily ETF return data                      |
| `portfolios`                     | Portfolio metadata                         |
| `positions`                      | Portfolio holdings and position quantities |
| `vw_portfolio_position_exposure` | Portfolio exposure view                    |

The database layer separates raw market data, security master data, portfolio definitions, and calculated exposure views.

This design supports a more realistic data workflow than a pure notebook-only project.

---

## Notebook Modules

### Module 1 — Market Data Collection and Cleaning

Notebook:

```text
01_data_collection_and_cleaning.ipynb
```

This module collects historical ETF market data and transforms it into clean price and return datasets.

Key tasks include:

* Downloading historical ETF data
* Cleaning price data
* Creating long-format price and return tables
* Checking missing values
* Checking duplicate records
* Validating ticker coverage
* Saving cleaned outputs

Main outputs include:

* `prices.csv`
* `returns.csv`

---

### Module 2 — PostgreSQL Database Foundation

Notebook:

```text
02_load_market_data_to_postgresql.ipynb
```

This module creates the PostgreSQL database structure and loads cleaned market data into the database.

Key tasks include:

* Creating core tables
* Defining primary keys and foreign keys
* Loading ETF security master data
* Loading price and return data
* Creating portfolio exposure views
* Running SQL validation queries

This module demonstrates practical SQL and database design for financial data analysis.

---

### Module 3 — Portfolio Analytics

Notebook:

```text
03_portfolio_analytics.ipynb
```

This module calculates core portfolio analytics across all five portfolios.

Key metrics include:

* Daily portfolio returns
* Annualized return
* Annualized volatility
* Sharpe ratio
* Cumulative return
* Wealth index
* Maximum drawdown
* ETF correlation matrix
* Portfolio performance comparison

This module provides the foundation for understanding portfolio return and risk characteristics.

---

### Module 4 — Portfolio Optimization

Notebook:

```text
04_portfolio_optimization.ipynb
```

This module performs portfolio optimization using historical returns and covariance data.

Key components include:

* Monte Carlo simulation
* Efficient frontier approximation
* Maximum Sharpe optimization
* Minimum volatility optimization
* Risk-constrained optimization
* Concentration comparison
* Writing optimized portfolios back to PostgreSQL

Key interpretation:

* The Maximum Sharpe Portfolio has strong historical performance but may be highly concentrated.
* The Minimum Volatility Portfolio provides defensive characteristics but may have lower return potential.
* The Risk-Constrained Portfolio provides a more practical balance between return, risk, and concentration control.

---

### Module 5 — VaR and Expected Shortfall

Notebook:

```text
05_var_expected_shortfall.ipynb
```

This module measures portfolio downside risk using Value at Risk and Expected Shortfall.

Methods include:

* Historical VaR
* Historical Expected Shortfall
* Parametric VaR
* Parametric Expected Shortfall
* Monte Carlo VaR
* Monte Carlo Expected Shortfall
* Rolling VaR and ES

Key interpretation:

* VaR estimates the loss threshold at a given confidence level.
* Expected Shortfall measures average loss beyond the VaR threshold.
* Historical ES is generally more conservative than normal-assumption methods because it captures fat-tail behavior.
* The Maximum Sharpe Portfolio has higher tail risk.
* The Minimum Volatility Portfolio has lower tail risk.
* The Risk-Constrained Portfolio provides a more balanced tail risk profile.

---

### Module 6 — Stress Testing and Scenario Analysis

Notebook:

```text
06_stress_testing_and_scenario_analysis.ipynb
```

This module builds a top-down multi-factor stress testing framework.

The framework follows:

```text
→ Top-Down Macro Scenario
→ Risk Factor Shock
→ ETF Sensitivity
→ ETF-Level Scenario Shock
→ Portfolio Stress Return / P&L
→ Loss Driver Analysis
```

Stress scenarios include:

* Equity Crash
* Interest Rate Shock
* Credit Spread Widening
* Inflation Shock
* Risk-On Rally
* Liquidity Shock

Key risk factors include:

* Global equity shock
* Growth equity shock
* Developed ex-US equity shock
* Emerging market shock
* Interest rate shock
* Investment grade credit spread shock
* High yield credit spread shock
* Gold shock
* REIT shock
* Liquidity shock

This module calculates ETF-level scenario shocks, portfolio-level stress returns, worst scenario losses, top loss drivers, and asset-class stress contributions.

It demonstrates a professional forward-looking risk analysis framework beyond historical VaR.

---

### Module 7 — Risk Limit Monitoring

Notebook:

```text
07_risk_limit_monitoring.ipynb
```

This module converts risk analytics into a risk governance workflow.

The framework follows:

```text
→ Risk Metric
→ Risk Limit
→ Warning / Breach Flag
→ Severity
→ Recommended Action
→ Breach Log and Monitoring Summary
```

Risk limits include:

* Maximum single ETF weight
* Top 3 ETF concentration
* Minimum number of active positions
* Asset class exposure limits
* Regional exposure limits
* Liquidity-sensitive ETF exposure limits
* 95% Historical VaR limit
* 95% Historical Expected Shortfall limit
* Worst scenario stress loss limit
* Annualized volatility limit
* Maximum drawdown limit

The module creates:

* Risk limit monitoring results
* Breach logs
* Portfolio breach summary
* Category-level summary
* Recommended action logs
* High-priority action list

This module demonstrates how risk metrics can be converted into actionable risk governance outputs.

---

### Module 8 — P&L Attribution

Notebook:

```text
08_pnl_attribution.ipynb
```

This module explains portfolio performance by decomposing P&L into portfolio-level and ticker-level contributions.

Key components include:

* Portfolio daily P&L estimation
* Cumulative P&L
* Ticker-level P&L contribution
* Top contributors
* Top detractors
* Contribution summary by portfolio
* Attribution charts

This module connects portfolio return results with the underlying drivers of performance.

It helps answer not only whether a portfolio made or lost money, but why.

---

### Module 9 — Final Reporting

Notebook:

```text
09_reporting.ipynb
```

This module consolidates all previous analytics outputs into a final reporting package.

Key reporting outputs include:

* Risk-return summary
* Tail risk summary
* Stress testing summary
* Risk limit monitoring summary
* P&L attribution summary
* Portfolio scorecard
* Executive summary
* Final portfolio recommendation
* Output table inventory
* Chart inventory
* Final output summary

This module transforms quantitative analytics into decision-ready reporting.

---

## Key Output Tables

Version 1 generates a full set of output tables in:

```text
outputs/tables/
```

Important final reporting tables include:

| Output Table                                     | Purpose                                                          |
| ------------------------------------------------ | ---------------------------------------------------------------- |
| `09_notebook_risk_return_summary.csv`            | Portfolio return, volatility, Sharpe ratio, and drawdown summary |
| `09_notebook_tail_risk_summary.csv`              | VaR and Expected Shortfall summary                               |
| `09_notebook_stress_testing_summary.csv`         | Worst scenario stress loss summary                               |
| `09_notebook_risk_limit_monitoring_summary.csv`  | Risk limit warning and breach summary                            |
| `09_notebook_pnl_attribution_summary.csv`        | Portfolio-level P&L attribution summary                          |
| `09_notebook_portfolio_scorecard.csv`            | Portfolio scorecard across multiple dimensions                   |
| `09_notebook_executive_summary.csv`              | Executive-level portfolio comparison                             |
| `09_notebook_final_portfolio_recommendation.csv` | Final portfolio recommendation                                   |
| `09_notebook_output_table_inventory.csv`         | Inventory of final reporting output tables                       |
| `09_notebook_chart_inventory.csv`                | Inventory of final reporting charts                              |
| `09_notebook_final_output_summary.csv`           | Final reporting package completeness summary                     |

---

## Key Charts

Version 1 generates charts in:

```text
outputs/charts/
```

Selected final reporting charts include:

### Final Portfolio Risk-Return Profile

![Final Portfolio Risk-Return Profile](outputs/charts/09_notebook_final_portfolio_risk_return_scatter.png)

### Final Downside Risk Comparison

![Final Downside Risk Comparison](outputs/charts/09_notebook_final_downside_risk_comparison.png)

### Final Worst Scenario Stress Loss

![Final Worst Scenario Stress Loss](outputs/charts/09_notebook_final_worst_scenario_stress_loss.png)

### Final Risk Limit Status Heatmap

![Final Risk Limit Status Heatmap](outputs/charts/09_notebook_final_risk_limit_status_heatmap.png)

### Final Action Priority Summary

![Final Action Priority Summary](outputs/charts/09_notebook_final_action_priority_summary.png)

### Final Portfolio P&L Attribution Summary

![Final Portfolio P\&L Attribution Summary](outputs/charts/09_notebook_final_portfolio_pnl_attribution_summary.png)

---

## Final Portfolio Recommendation

The final recommendation framework compares portfolios across multiple dimensions:

* Return efficiency
* Volatility control
* Sharpe ratio
* Drawdown risk
* VaR and Expected Shortfall
* Stress testing resilience
* Risk limit status
* P&L attribution
* Concentration risk
* Overall scorecard ranking

Based on the full Version 1 workflow, the **Risk-Constrained Portfolio** is the preferred portfolio from a practical investment risk management perspective.

The reason is that the Risk-Constrained Portfolio provides the most balanced trade-off across:

* Return potential
* Risk control
* Tail risk management
* Stress resilience
* Diversification
* Concentration control
* Risk governance quality

The Maximum Sharpe Portfolio may deliver stronger historical return efficiency, but it can be more concentrated and exposed to higher downside or tail risk.

The Minimum Volatility Portfolio is more defensive, but it may sacrifice return potential.

The Equal Weight and Strategic Allocation portfolios are useful benchmarks, but they are less tailored to the full risk-return optimization and governance framework.

Therefore, the **Risk-Constrained Portfolio** represents the most realistic recommendation for a professional investment risk monitoring framework.

---

## Key Risk Management Insights

### 1. Return alone is not enough

A portfolio with the highest return is not necessarily the best portfolio.

The project evaluates portfolios across multiple dimensions, including volatility, drawdown, tail risk, stress loss, risk limits, and P&L attribution.

---

### 2. Expected Shortfall adds important tail risk information

VaR identifies a loss threshold, but Expected Shortfall measures the average loss beyond that threshold.

This makes ES especially useful for understanding downside severity.

---

### 3. Stress testing provides forward-looking risk insight

Historical risk metrics are useful, but they do not fully explain how portfolios may behave under severe macro scenarios.

The stress testing framework adds forward-looking scenario analysis to the risk process.

---

### 4. Risk limits convert analytics into governance

Risk limit monitoring turns risk metrics into practical warning, breach, severity, and action signals.

This is an important part of real-world investment risk management.

---

### 5. P&L attribution improves explainability

P&L attribution explains the drivers of portfolio performance.

A professional risk report should explain both what happened and why it happened.

---

### 6. Reporting is the final decision layer

The final reporting notebook consolidates all analytics into scorecards, executive summaries, charts, inventories, and portfolio recommendations.

This is what turns technical analysis into decision-ready investment risk communication.

---

## How to Run the Project

### 1. Clone the repository

```bash
git clone <repository-url>
cd multi-asset-risk-management-system
```

### 2. Create a Python environment

```bash
python -m venv .venv
```

Activate the environment.

On Windows:

```bash
.venv\Scripts\activate
```

On macOS / Linux:

```bash
source .venv/bin/activate
```

### 3. Install requirements

```bash
pip install -r requirements.txt
```

### 4. Configure database connection

Create a local `.env` file based on `.env.example`.

Example:

```text
DATABASE_URL=your_postgresql_connection_string
```

Do not upload the `.env` file to GitHub.

### 5. Run SQL setup

Run the SQL files in the `sql/` folder to create the required PostgreSQL tables and views.

Recommended order:

```text
01_create_tables.sql
02_insert_sample_data.sql
03_market_data_validation_queries.sql
04_create_portfolio_positions.sql
05_portfolio_exposure_queries.sql
06_limit_monitoring_queries.sql
07_risk_reporting_queries.sql
```

### 6. Run notebooks in order

Recommended notebook order:

```text
02_load_market_data_to_postgresql.ipynb
03_portfolio_analytics.ipynb
04_portfolio_optimization.ipynb
05_var_expected_shortfall.ipynb
06_stress_testing_and_scenario_analysis.ipynb
07_risk_limit_monitoring.ipynb
08_pnl_attribution.ipynb
09_reporting.ipynb
```

---

## Requirements

Main Python libraries include:

```text
pandas
numpy
matplotlib
seaborn
scipy
sqlalchemy
psycopg2-binary
python-dotenv
yfinance
jupyter
```

See `requirements.txt` for the full package list.

---

## Data Source

The project uses historical ETF market data downloaded through Python.

The ETF data is used for educational and portfolio analytics purposes only.

---

## Limitations

This project is a Version 1 risk analytics system and has several limitations.

First, the portfolio universe uses ETFs rather than individual securities, derivatives, or private assets.

Second, the risk limits are internal project assumptions and are not regulatory, client mandate, or investment committee-approved limits.

Third, VaR, ES, optimization, and stress testing results depend on historical data and modeling assumptions.

Fourth, transaction costs, taxes, bid-ask spreads, market impact, and rebalancing costs are not fully modeled.

Fifth, liquidity risk is approximated using selected liquidity-sensitive ETFs rather than full order book, redemption, or trading volume analysis.

Sixth, the current reporting system uses static CSV files and PNG charts. A production-grade system would likely include scheduled database pipelines, automated dashboard refresh, access controls, and formal report distribution.

---

## Future Enhancements

Planned future improvements include:

* Power BI dashboard
* Automated PDF or Excel report generation
* Benchmark-relative performance analysis
* Tracking error and information ratio
* Factor exposure and factor attribution
* Rolling risk reports
* Liquidity-adjusted VaR
* Drawdown recovery analysis
* Multi-currency portfolio reporting
* FX attribution
* Database write-back for reporting outputs
* Scheduled risk report generation
* Portfolio rebalancing recommendations
* More modular production-level Python package design

---

## Professional Relevance

This project is designed to demonstrate practical skills relevant to roles such as:

* Investment Risk Analyst
* Portfolio Risk Analyst
* Market Risk Analyst
* Risk Analytics Analyst
* Asset Management Risk Analyst
* Portfolio Construction Analyst
* Financial Data Analyst

The project combines investment knowledge, quantitative analysis, SQL database workflow, Python analytics, and risk reporting.

It reflects the type of workflow used in investment risk management teams to monitor portfolios, evaluate downside risk, identify concentration issues, perform stress testing, explain P&L drivers, and support investment decision-making.

---

## Version 1 Completion Summary

Version 1 successfully builds an end-to-end multi-asset portfolio risk management workflow.

The completed system includes:

```text
Data Collection
→ PostgreSQL Storage
→ Portfolio Construction
→ Portfolio Analytics
→ Optimization
→ VaR and Expected Shortfall
→ Stress Testing
→ Risk Limit Monitoring
→ P&L Attribution
→ Final Reporting
→ Portfolio Recommendation
```

The main achievement of Version 1 is that it transforms raw market data into a structured investment risk reporting package.

This makes the project more than a coding exercise. It is a practical simulation of an institutional-style portfolio risk management workflow.

---

## Disclaimer

This project is for educational and demonstration purposes only.

It does not constitute investment advice, portfolio management advice, risk advisory service, or a recommendation to buy or sell any financial instrument.
