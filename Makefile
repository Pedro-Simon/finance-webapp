# ================================
# Finance Portfolio Management App
# Makefile - Helper Commands
# ================================

# ================================
# Variables
# ================================
COMPOSE=docker-compose
BACKEND_CONTAINER=finance-backend
FRONTEND_CONTAINER=finance-frontend
DB_CONTAINER=finance-db
BACKUP_DIR=backups

# Colors for output
GREEN=\033[0;32m
YELLOW=\033[1;33m
RED=\033[0;31m
NC=\033[0m # No Color

# ================================
# Help
# ================================
.PHONY: help
help: ## Show this help message
	@echo "$(GREEN)Finance Portfolio Management - Available Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(GREEN)Quick Start:$(NC)"
	@echo "  1. make setup            # Setup local dev environment (for testing)"
	@echo "  2. cp .env.example .env  # Create environment file"
	@echo "  3. make docker-build     # Build containers"
	@echo "  4. make dev              # Start all services"
	@echo ""
	@echo "$(GREEN)Common Tasks:$(NC)"
	@echo "  make test                # Run tests locally"
	@echo "  make lint                # Run linters locally"
	@echo "  make format              # Format code locally"

# ================================
# Setup & Installation
# ================================
.PHONY: setup
setup: ## Setup local development environment (pyenv + dependencies)
	@echo "$(GREEN)Setting up Python 3.11.9...$(NC)"
	@command -v pyenv >/dev/null 2>&1 || (echo "$(RED)pyenv not found. Install from https://github.com/pyenv/pyenv$(NC)" && exit 1)
	pyenv install -s 3.11.9
	@echo "$(GREEN)Creating virtualenv 'finance-webapp'...$(NC)"
	pyenv virtualenv 3.11.9 finance-webapp 2>/dev/null || echo "$(YELLOW)Virtualenv already exists, skipping creation$(NC)"
	pyenv local finance-webapp
	@echo "$(GREEN)Installing dependencies...$(NC)"
	pip install --upgrade pip
	pip install -r backend/requirements-dev.txt
	@echo "$(GREEN)Setup complete!$(NC)"
	@echo "$(YELLOW)You can now run: make test, make lint, make format$(NC)"
	@echo "$(YELLOW)Note: Using pyenv virtualenv 'finance-webapp' (Python 3.11.9)$(NC)"

.PHONY: docker-build
docker-build: ## Build all Docker images
	@echo "$(GREEN)Building Docker images...$(NC)"
	$(COMPOSE) build
	@echo "$(GREEN)Docker images built successfully!$(NC)"

# ================================
# Development
# ================================
.PHONY: dev
dev: ## Start all services (db + backend + frontend)
	@echo "$(GREEN)Starting all services...$(NC)"
	$(COMPOSE) up

.PHONY: dev-detached
dev-detached: ## Start all services in detached mode
	@echo "$(GREEN)Starting all services in background...$(NC)"
	$(COMPOSE) up -d
	@echo "$(GREEN)Services started! View logs with: make logs$(NC)"

.PHONY: dev-backend
dev-backend: ## Start backend only
	@echo "$(GREEN)Starting backend service...$(NC)"
	$(COMPOSE) up backend

.PHONY: dev-frontend
dev-frontend: ## Start frontend only
	@echo "$(GREEN)Starting frontend service...$(NC)"
	$(COMPOSE) up frontend

.PHONY: stop
stop: ## Stop all services
	@echo "$(YELLOW)Stopping all services...$(NC)"
	$(COMPOSE) stop

.PHONY: restart
restart: ## Restart all services
	@echo "$(YELLOW)Restarting all services...$(NC)"
	$(COMPOSE) restart

# ================================
# Database Management
# ================================
.PHONY: db-create
db-create: ## Create and start PostgreSQL container
	@echo "$(GREEN)Creating database...$(NC)"
	$(COMPOSE) up -d db
	@echo "$(GREEN)Waiting for database to be ready...$(NC)"
	@sleep 5
	@echo "$(GREEN)Database is ready!$(NC)"

.PHONY: db-start
db-start: ## Start PostgreSQL container
	@echo "$(GREEN)Starting database...$(NC)"
	$(COMPOSE) start db

.PHONY: db-stop
db-stop: ## Stop PostgreSQL container
	@echo "$(YELLOW)Stopping database...$(NC)"
	$(COMPOSE) stop db

.PHONY: db-restart
db-restart: ## Restart PostgreSQL container
	@echo "$(YELLOW)Restarting database...$(NC)"
	$(COMPOSE) restart db

.PHONY: db-shell
db-shell: ## Open PostgreSQL interactive shell (psql)
	@echo "$(GREEN)Opening database shell...$(NC)"
	$(COMPOSE) exec db psql -U postgres -d finance_db

.PHONY: db-logs
db-logs: ## View database logs
	$(COMPOSE) logs -f db

.PHONY: db-reset
db-reset: ## Reset database (⚠️  WARNING: Deletes all data!)
	@echo "$(RED)⚠️  WARNING: This will delete all database data!$(NC)"
	@read -p "Are you sure? (yes/no): " confirm; \
	if [ "$$confirm" = "yes" ]; then \
		echo "$(YELLOW)Stopping database...$(NC)"; \
		$(COMPOSE) stop db; \
		echo "$(YELLOW)Removing database volume...$(NC)"; \
		docker volume rm finance-postgres-data 2>/dev/null || true; \
		echo "$(GREEN)Database reset complete. Run 'make db-create' to recreate.$(NC)"; \
	else \
		echo "$(GREEN)Cancelled.$(NC)"; \
	fi

# ================================
# Database Migrations (Alembic)
# ================================
.PHONY: migrate
migrate: ## Run all pending migrations
	@echo "$(GREEN)Running database migrations...$(NC)"
	$(COMPOSE) exec backend alembic upgrade head
	@echo "$(GREEN)Migrations complete!$(NC)"

.PHONY: migrate-auto
migrate-auto: ## Auto-generate migration from model changes
	@read -p "Migration message: " msg; \
	$(COMPOSE) exec backend alembic revision --autogenerate -m "$$msg"
	@echo "$(GREEN)Migration created! Review it in backend/alembic/versions/$(NC)"

.PHONY: migrate-create
migrate-create: ## Create empty migration file
	@read -p "Migration name: " name; \
	$(COMPOSE) exec backend alembic revision -m "$$name"
	@echo "$(GREEN)Empty migration created!$(NC)"

.PHONY: migrate-down
migrate-down: ## Rollback one migration
	@echo "$(YELLOW)Rolling back last migration...$(NC)"
	$(COMPOSE) exec backend alembic downgrade -1
	@echo "$(GREEN)Rollback complete!$(NC)"

.PHONY: migrate-history
migrate-history: ## Show migration history
	$(COMPOSE) exec backend alembic history

.PHONY: migrate-current
migrate-current: ## Show current migration version
	$(COMPOSE) exec backend alembic current

# ================================
# Backup & Restore
# ================================
.PHONY: backup
backup: ## Create database backup with timestamp
	@echo "$(GREEN)Creating database backup...$(NC)"
	@mkdir -p $(BACKUP_DIR)
	@TIMESTAMP=$$(date +%Y%m%d_%H%M%S); \
	BACKUP_FILE="$(BACKUP_DIR)/finance_$$TIMESTAMP.sql"; \
	$(COMPOSE) exec -T db pg_dump -U postgres finance_db > $$BACKUP_FILE; \
	echo "$(GREEN)Backup created: $$BACKUP_FILE$(NC)"

.PHONY: restore
restore: ## Restore from latest backup (or specify: make restore FILE=backup.sql)
	@if [ -z "$(FILE)" ]; then \
		LATEST=$$(ls -t $(BACKUP_DIR)/finance_*.sql 2>/dev/null | head -1); \
		if [ -z "$$LATEST" ]; then \
			echo "$(RED)No backups found in $(BACKUP_DIR)/$(NC)"; \
			exit 1; \
		fi; \
		echo "$(YELLOW)Restoring from: $$LATEST$(NC)"; \
		$(COMPOSE) exec -T db psql -U postgres finance_db < $$LATEST; \
	else \
		echo "$(YELLOW)Restoring from: $(FILE)$(NC)"; \
		$(COMPOSE) exec -T db psql -U postgres finance_db < $(FILE); \
	fi
	@echo "$(GREEN)Restore complete!$(NC)"

.PHONY: list-backups
list-backups: ## List all available backups
	@echo "$(GREEN)Available backups:$(NC)"
	@ls -lh $(BACKUP_DIR)/finance_*.sql 2>/dev/null || echo "$(YELLOW)No backups found$(NC)"

# ================================
# Testing & Quality (Local)
# ================================
.PHONY: test
test: ## Run all tests locally (requires: make setup)
	@echo "$(GREEN)Running backend tests locally...$(NC)"
	@command -v pytest >/dev/null 2>&1 || (echo "$(RED)pytest not found. Run 'make setup' first.$(NC)" && exit 1)
	cd backend && pytest tests/ -v --cov=app --cov-report=term-missing

.PHONY: lint
lint: ## Run linters locally (flake8 + mypy)
	@echo "$(GREEN)Running flake8...$(NC)"
	@command -v flake8 >/dev/null 2>&1 || (echo "$(RED)flake8 not found. Run 'make setup' first.$(NC)" && exit 1)
	cd backend && flake8 app/ tests/
	@echo "$(GREEN)Running mypy...$(NC)"
	cd backend && mypy app/

.PHONY: format
format: ## Format code locally with black
	@echo "$(GREEN)Formatting Python code...$(NC)"
	@command -v black >/dev/null 2>&1 || (echo "$(RED)black not found. Run 'make setup' first.$(NC)" && exit 1)
	cd backend && black app/ tests/
	@echo "$(GREEN)Python code formatted!$(NC)"

# Docker versions (alternative)
.PHONY: test-docker
test-docker: ## Run tests in Docker container
	@echo "$(GREEN)Running backend tests in Docker...$(NC)"
	$(COMPOSE) exec backend pytest tests/ -v

.PHONY: lint-docker
lint-docker: ## Run linters in Docker container
	@echo "$(GREEN)Running linters in Docker...$(NC)"
	$(COMPOSE) exec backend flake8 app/ tests/
	$(COMPOSE) exec backend mypy app/

.PHONY: format-docker
format-docker: ## Format code in Docker container
	@echo "$(GREEN)Formatting in Docker...$(NC)"
	$(COMPOSE) exec backend black app/ tests/

# ================================
# Logs
# ================================
.PHONY: logs
logs: ## View logs from all containers
	$(COMPOSE) logs -f

.PHONY: logs-backend
logs-backend: ## View backend logs only
	$(COMPOSE) logs -f backend

.PHONY: logs-frontend
logs-frontend: ## View frontend logs only
	$(COMPOSE) logs -f frontend

.PHONY: logs-db
logs-db: ## View database logs only
	$(COMPOSE) logs -f db

# ================================
# Docker Management
# ================================
.PHONY: docker-clean
docker-clean: ## Remove stopped containers and unused images
	@echo "$(YELLOW)Cleaning Docker resources...$(NC)"
	docker container prune -f
	docker image prune -f
	@echo "$(GREEN)Docker cleanup complete!$(NC)"

.PHONY: docker-rebuild
docker-rebuild: ## Rebuild Docker images without cache
	@echo "$(YELLOW)Rebuilding Docker images from scratch...$(NC)"
	$(COMPOSE) build --no-cache
	@echo "$(GREEN)Rebuild complete!$(NC)"

# ================================
# Utilities
# ================================
.PHONY: clean
clean: ## Stop containers and clean up cache files
	@echo "$(YELLOW)Stopping all containers...$(NC)"
	$(COMPOSE) down
	@echo "$(YELLOW)Cleaning Python cache...$(NC)"
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	@echo "$(GREEN)Cleanup complete!$(NC)"

.PHONY: reset
reset: ## Nuclear option: stop containers, remove volumes, clean everything
	@echo "$(RED)⚠️  WARNING: This will delete ALL data including the database!$(NC)"
	@read -p "Are you sure? (yes/no): " confirm; \
	if [ "$$confirm" = "yes" ]; then \
		echo "$(YELLOW)Stopping and removing containers...$(NC)"; \
		$(COMPOSE) down -v; \
		echo "$(YELLOW)Removing Docker images...$(NC)"; \
		docker rmi $$(docker images -q finance-webapp_backend) 2>/dev/null || true; \
		docker rmi $$(docker images -q finance-webapp_frontend) 2>/dev/null || true; \
		echo "$(YELLOW)Cleaning Python cache...$(NC)"; \
		find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true; \
		echo "$(YELLOW)Cleaning Node modules...$(NC)"; \
		rm -rf frontend/node_modules 2>/dev/null || true; \
		echo "$(GREEN)Full reset complete! Run 'make docker-build' to start fresh.$(NC)"; \
	else \
		echo "$(GREEN)Cancelled.$(NC)"; \
	fi

.PHONY: ps
ps: ## Show running containers
	$(COMPOSE) ps

.PHONY: shell-backend
shell-backend: ## Open shell in backend container
	$(COMPOSE) exec backend /bin/bash

.PHONY: shell-frontend
shell-frontend: ## Open shell in frontend container
	$(COMPOSE) exec frontend /bin/sh

.PHONY: shell-db
shell-db: ## Open shell in database container
	$(COMPOSE) exec db /bin/bash

# ================================
# Quick Info
# ================================
.PHONY: status
status: ## Show service status and URLs
	@echo "$(GREEN)Service Status:$(NC)"
	@$(COMPOSE) ps
	@echo ""
	@echo "$(GREEN)Access URLs:$(NC)"
	@echo "  Frontend:      http://localhost:3000"
	@echo "  Backend API:   http://localhost:8000"
	@echo "  API Docs:      http://localhost:8000/docs"
	@echo "  Database:      localhost:5432"
	@echo ""
	@echo "$(GREEN)Useful Commands:$(NC)"
	@echo "  make logs      # View all logs"
	@echo "  make backup    # Backup database"
	@echo "  make help      # Show all commands"

