.PHONY: help up down restart status seed run test freshness docs serve-docs full clean-dbt clean-volumes

# ── Help ──────────────────────────────────────────────────────
help: ## Show all available commands
	@echo.
	@echo Stock Analytics dbt Project
	@echo ============================
	@echo.
	@echo   INFRASTRUCTURE
	@echo   make up                  Start warehouse + pgAdmin
	@echo   make down                Stop all services
	@echo   make restart             Restart everything
	@echo   make status              Show container status
	@echo   make psql                Open psql shell on the warehouse
	@echo.
	@echo   DATA
	@echo   make seed                Load CSVs into raw layer
	@echo.
	@echo   DBT
	@echo   make run                 dbt run (build all models)
	@echo   make test                dbt test (run all tests)
	@echo   make freshness           dbt source freshness check
	@echo   make docs                dbt docs generate
	@echo   make serve-docs          dbt docs serve (opens browser)
	@echo   make full                seed + run + test (full pipeline)
	@echo.
	@echo   CLEANUP
	@echo   make clean-dbt           Remove dbt target/ and logs/
	@echo   make clean-volumes       Remove all Docker data and volumes
	@echo.

# ── Infrastructure ────────────────────────────────────────────
up: ## Start warehouse + pgAdmin
	docker compose up -d
	@echo.
	@echo Warehouse:  localhost:5433
	@echo pgAdmin:    http://localhost:8081

down: ## Stop all services
	docker compose down

restart: down up ## Restart everything

status: ## Show container status
	docker compose ps -a

psql: ## Open psql shell on the warehouse
	docker exec -it stock_warehouse psql -U stockdb_user -d stock_analytics

# ── Data ──────────────────────────────────────────────────────
seed: ## Load CSVs into raw layer
	python scripts/seed_raw.py

# ── dbt ───────────────────────────────────────────────────────
run: ## dbt run — build all models
	cd stock_analytics && dbt run --profiles-dir .

test: ## dbt test — run all tests
	cd stock_analytics && dbt test --profiles-dir .

freshness: ## dbt source freshness check
	cd stock_analytics && dbt source freshness --profiles-dir .

docs: ## dbt docs generate
	cd stock_analytics && dbt docs generate --profiles-dir .

serve-docs: docs ## dbt docs serve (opens browser)
	cd stock_analytics && dbt docs serve --profiles-dir .

full: seed run test ## Full pipeline: seed → run → test
	@echo.
	@echo Full pipeline complete!

# ── Cleanup ───────────────────────────────────────────────────
clean-dbt: ## Remove dbt target/ and logs/
	cd stock_analytics && dbt clean --profiles-dir .

clean-volumes: down ## Remove all Docker data and volumes (destroys everything)
	docker volume rm -f de-05-dbt-transform-layer_warehouse-data de-05-dbt-transform-layer_pgadmin-data
	@echo All volumes removed.