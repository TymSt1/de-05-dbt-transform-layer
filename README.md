\# 🔄 dbt — Transform Layer \& Data Quality



A dbt project that transforms raw stock market data into clean, tested, documented analytical models. Replaces hand-written SQL transformation scripts with a modern analytics engineering framework — declarative models, automated testing, and full data lineage.



\*\*Part of the \[Data Engineering Roadmap](https://github.com/TymSt1) project series.\*\* Builds on the same stock dataset and PostgreSQL warehouse from \[Project 3](https://github.com/TymSt1/de-03-docker-data-stack) and \[Project 4](https://github.com/TymSt1/de-04-airflow-pipeline).



---



\## Architecture

```mermaid

flowchart LR

&nbsp;   subgraph Sources

&nbsp;       RP\["raw.stock\_prices\\n(TEXT types)"]

&nbsp;       RM\["raw.stock\_metadata\\n(TEXT types)"]

&nbsp;   end



&nbsp;   subgraph Staging\["Staging (views)"]

&nbsp;       SP\["stg\_stock\_prices\\ntyped · deduped · validated"]

&nbsp;       SM\["stg\_stock\_metadata\\ntyped · deduped"]

&nbsp;   end



&nbsp;   subgraph Intermediate\["Intermediate (views)"]

&nbsp;       IDR\["int\_daily\_returns\\nreturns · MAs · volume MA"]

&nbsp;       IPM\["int\_price\_with\_metadata\\nenriched with market cap"]

&nbsp;   end



&nbsp;   subgraph Marts\["Marts (tables)"]

&nbsp;       FDM\["fct\_daily\_metrics\\nvolatility · volume ratio · position"]

&nbsp;       FSS\["fct\_sector\_summary\\nbest/worst · avg return · volume"]

&nbsp;   end



&nbsp;   RP --> SP

&nbsp;   RM --> SM

&nbsp;   SP --> IDR

&nbsp;   SP --> IPM

&nbsp;   SM --> IPM

&nbsp;   IDR --> FDM

&nbsp;   FDM --> FSS



&nbsp;   style Sources fill:#a8d08d,color:#333

&nbsp;   style Staging fill:#89CFF0,color:#333

&nbsp;   style Intermediate fill:#89CFF0,color:#333

&nbsp;   style Marts fill:#5B9BD5,color:#fff

```



\### dbt Lineage Graph



!\[dbt Lineage Graph](docs/lineage\_graph.png)



\### Data Flow



| Layer | Schema | Materialization | Description |

|-------|--------|-----------------|-------------|

| \*\*Sources\*\* | `raw` | — | CSV data loaded as TEXT. No validation. |

| \*\*Staging\*\* | `public\_staging` | View | Typed, deduplicated, validated. Dirty rows dropped. |

| \*\*Intermediate\*\* | `public\_intermediate` | View | Daily returns, moving averages, enriched with metadata. |

| \*\*Marts\*\* | `public\_marts` | Table | Final analytics tables for dashboards and analysts. |



---



\## Project Structure

```

de-05-dbt-transform-layer/

├── docker-compose.yml              # PostgreSQL warehouse + pgAdmin (2 services)

├── .env.example                    # Environment variable template

├── .gitignore

├── Makefile                        # All automation commands

├── requirements.txt                # Python dependencies (dbt-postgres, psycopg2)

├── README.md

│

├── scripts/

│   └── seed\_raw.py                 # Load CSVs into raw layer

│

├── stock\_analytics/                # ← The dbt project

│   ├── dbt\_project.yml             # dbt configuration

│   ├── profiles.yml                # Warehouse connection

│   ├── packages.yml                # dbt packages (dbt\_utils)

│   │

│   ├── models/

│   │   ├── sources.yml             # Source definitions + freshness checks

│   │   ├── staging/

│   │   │   ├── \_staging\_\_models.yml

│   │   │   ├── stg\_stock\_prices.sql

│   │   │   └── stg\_stock\_metadata.sql

│   │   ├── intermediate/

│   │   │   ├── \_intermediate\_\_models.yml

│   │   │   ├── int\_daily\_returns.sql

│   │   │   └── int\_price\_with\_metadata.sql

│   │   └── marts/

│   │       ├── \_marts\_\_models.yml

│   │       ├── fct\_daily\_metrics.sql

│   │       └── fct\_sector\_summary.sql

│   │

│   ├── macros/

│   │   ├── calculate\_moving\_average.sql

│   │   ├── calculate\_volatility.sql

│   │   └── safe\_divide.sql

│   │

│   └── tests/

│       ├── assert\_no\_negative\_close.sql

│       └── assert\_dates\_continuous.sql

│

├── dags/

│   └── dbt\_dag.py                  # Airflow DAG (reference implementation)

│

├── include/sql/

│   └── init.sql                    # Raw schema creation

│

├── data/raw/                       # 15 stock CSVs + metadata

└── docs/

```



---



\## Quick Start



\### Prerequisites



\- \[Docker Desktop](https://docs.docker.com/get-docker/) (includes Docker Compose v2)

\- Python 3.10+

\- `make` (\[install on Windows](https://gnuwin32.sourceforge.net/packages/make.htm))



\### Setup

```bash

\# 1. Clone the repo

git clone https://github.com/TymSt1/de-05-dbt-transform-layer.git

cd de-05-dbt-transform-layer



\# 2. Create your .env from the template

cp .env.example .env



\# 3. Set up Python virtual environment

python -m venv venv

\# Windows: .\\venv\\Scripts\\Activate.ps1

\# Mac/Linux: source venv/bin/activate

pip install -r requirements.txt



\# 4. Start the warehouse

make up



\# 5. Install dbt packages

cd stock\_analytics \&\& dbt deps --profiles-dir . \&\& cd ..



\# 6. Run the full pipeline (seed → build → test)

make full

```



\### Access pgAdmin



Open \[http://localhost:8081](http://localhost:8081) and register a server:



\- \*\*Host\*\*: `warehouse`

\- \*\*Port\*\*: `5432`

\- \*\*Username / Password\*\*: from `.env`



---



\## Available Commands

```

make up              Start warehouse + pgAdmin

make down            Stop all services

make restart         Restart everything

make status          Show container status

make psql            Open psql shell on the warehouse



make seed            Load CSVs into raw layer

make run             dbt run (build all models)

make test            dbt test (run all tests)

make freshness       dbt source freshness check

make docs            dbt docs generate

make serve-docs      dbt docs serve (opens browser)

make full            seed + run + test (full pipeline)



make clean-dbt       Remove dbt target/ and logs/

make clean-volumes   Remove all Docker data and volumes

```



---



\## Models



\### Staging



\*\*stg\_stock\_prices\*\* — Cleans raw stock prices: casts TEXT to proper types (DATE, NUMERIC, BIGINT), trims whitespace, deduplicates by (date, symbol), and drops rows with null close prices.



\*\*stg\_stock\_metadata\*\* — Cleans raw metadata: casts types, deduplicates by symbol, defaults currency to USD.



\### Intermediate



\*\*int\_daily\_returns\*\* — Computes daily return percentage, 7/30/90-day moving averages of close price, and 30-day volume moving average using window functions.



\*\*int\_price\_with\_metadata\*\* — Enriches stock prices with company metadata (market cap, currency) via a join on symbol.



\### Marts



\*\*fct\_daily\_metrics\*\* — The primary analytics table. Adds 30-day rolling volatility, volume ratio (today vs. 30-day average), and daily price position (where close sits between low and high). 7,830 rows.



\*\*fct\_sector\_summary\*\* — Daily sector-level aggregates: average return, total volume, average close, and best/worst performers per sector per day. 2,088 rows.



---



\## Testing



39 total tests across all layers:



| Type | Count | Examples |

|------|-------|---------|

| \*\*not\_null\*\* | 18 | Every critical column checked |

| \*\*unique\*\* | 5 | Composite keys (date + symbol), metadata symbol |

| \*\*accepted\_values\*\* | 3 | Sectors, currency |

| \*\*expression\_is\_true\*\* | 2 | Close > 0, volatility >= 0 |

| \*\*custom singular\*\* | 2 | No negative close prices, no date gaps > 4 days |



Volume null test runs as a \*\*warning\*\* (147 nulls from intentional dirty data), all others as errors.

```

PASS=38  WARN=1  ERROR=0  TOTAL=39

```



---



\## Custom Macros



Three reusable Jinja macros to avoid duplicating window function logic:



\*\*`calculate\_moving\_average(column, window\_size, partition\_by, order\_by)`\*\* — Rolling average over a configurable window. Used for 7/30/90-day price MAs.



\*\*`calculate\_volatility(column, window\_size, partition\_by, order\_by)`\*\* — Rolling standard deviation. Used for 30-day return volatility.



\*\*`safe\_divide(numerator, denominator, decimals)`\*\* — Division that returns NULL instead of erroring on zero. Used for volume ratio and price position.



---



\## Airflow Integration



`dags/dbt\_dag.py` is a reference implementation showing how dbt integrates with Airflow in production:

```

seed raw data → dbt run → dbt test (quality gate) → dbt docs generate

```



If `dbt test` fails, the pipeline stops — bad data never reaches the marts. This is the standard pattern for dbt + Airflow in real data teams.



---



\## Dataset



\*\*15 stocks\*\* across 4 sectors with ~2 years of synthetic daily OHLCV data (Jan 2023 – Dec 2024):



| Sector | Tickers |

|--------|---------|

| Technology | AAPL, MSFT, GOOGL, NVDA |

| Finance | JPM, BAC, GS |

| Healthcare | JNJ, PFE, UNH, ABBV |

| Energy | XOM, CVX, COP, SLB |



Includes intentional dirty data (~2% missing values, ~1% duplicates) for the transformation layer to handle.



---



\## Key Concepts



\- \*\*dbt Core\*\* with PostgreSQL adapter for local development

\- \*\*Medallion architecture\*\*: sources → staging → intermediate → marts

\- \*\*Declarative SQL\*\*: write SELECT statements, dbt handles CREATE TABLE/VIEW

\- \*\*`{{ ref() }}`\*\* and \*\*`{{ source() }}`\*\* for automatic dependency resolution and lineage

\- \*\*Generic tests\*\*: not\_null, unique, accepted\_values, expression\_is\_true

\- \*\*Singular tests\*\*: custom SQL assertions for business logic validation

\- \*\*Custom Jinja macros\*\*: reusable transformation logic

\- \*\*Source freshness\*\*: automated staleness detection on raw data

\- \*\*dbt docs\*\*: auto-generated documentation with interactive lineage graph

\- \*\*Airflow integration\*\*: dbt test as a quality gate in orchestrated pipelines



---



\## vs. Project 4



| Aspect | Project 4 (Airflow + SQL) | Project 5 (dbt) |

|--------|--------------------------|------------------|

| Transformations | Hand-written `TRUNCATE + INSERT` | Declarative `SELECT` statements |

| Dependencies | Manual ordering in DAG | Automatic via `{{ ref() }}` |

| Testing | Custom quality DAG with branching | 39 declarative tests in YAML |

| Documentation | README only | Auto-generated docs + lineage graph |

| Lineage | Mental model in your head | Visual graph, click-through |

| Reusability | Copy-paste SQL | Jinja macros |

