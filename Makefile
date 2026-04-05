# Personal Dashboard - Makefile

.PHONY: help up down build test clean logs restart migrate

# ==================== Default Target ====================
help: ## Show this help message
	@echo 'Personal Dashboard - Available commands:'
	@echo ''
	@echo '  make up              - Start all services'
	@echo '  make down            - Stop all services'
	@echo '  make build           - Build all service images'
	@echo '  make test            - Run all tests'
	@echo '  make clean           - Remove containers and volumes'
	@echo '  make logs            - View logs from all services'
	@echo '  make restart         - Restart all services'
	@echo '  make migrate         - Run database migrations'
	@echo ''

# ==================== Docker Compose ====================
up: ## Start all services
	docker-compose up -d
	@echo "Services started! Access points:"
	@echo "  - Frontend: http://localhost:3001"
	@echo "  - Gateway API: http://localhost:8080"
	@echo "  - Grafana: http://localhost:3000 (admin/admin)"
	@echo "  - Prometheus: http://localhost:9090"
	@echo "  - RabbitMQ Management: http://localhost:15672 (admin/password)"

down: ## Stop all services
	docker-compose down

build: ## Build all service images
	docker-compose build --no-cache

logs: ## View logs from all services
	docker-compose logs -f

restart: ## Restart all services
	docker-compose restart

# ==================== Development ====================
up-dev: ## Start infrastructure only (databases, brokers, monitoring)
	docker-compose up -d postgres mongodb redis rabbitmq kafka

down-dev: ## Stop infrastructure
	docker-compose down postgres mongodb redis rabbitmq kafka

# ==================== Database ====================
migrate: ## Run database migrations
	@echo "Running migrations for all services..."
	docker-compose run --rm planner alembic upgrade head
	docker-compose run --rm habits alembic upgrade head
	docker-compose run --rm finance alembic upgrade head
	docker-compose run --rm investments alembic upgrade head

# ==================== Testing ====================
test: ## Run all tests
	@echo "Running tests for all services..."
	make test-auth
	make test-planner
	make test-notes
	make test-habits
	make test-finance
	make test-investments

test-auth: ## Test Auth service
	cd auth_service && go test ./... -v

test-planner: ## Test Planner service
	cd planner_service && poetry run pytest -v

test-notes: ## Test Notes service
	cd notes_service && poetry run pytest -v

test-habits: ## Test Habits service
	cd habits_tracker_service && poetry run pytest -v

test-finance: ## Test Finance service
	cd finance_tracker_service && poetry run pytest -v

test-investments: ## Test Investments service
	cd investments_service && poetry run pytest -v

# ==================== Code Quality ====================
lint: ## Run linters on all Python services
	make lint-planner
	make lint-notes
	make lint-habits
	make lint-finance
	make lint-investments

lint-planner:
	cd planner_service && poetry run flake8 src tests

lint-notes:
	cd notes_service && poetry run flake8 src tests

lint-habits:
	cd habits_tracker_service && poetry run flake8 src tests

lint-finance:
	cd finance_tracker_service && poetry run flake8 src tests

lint-investments:
	cd investments_service && poetry run flake8 src tests

format: ## Format all Python services
	make format-planner
	make format-notes
	make format-habits
	make format-finance
	make format-investments

format-planner:
	cd planner_service && poetry run black src tests

format-notes:
	cd notes_service && poetry run black src tests

format-habits:
	cd habits_tracker_service && poetry run black src tests

format-finance:
	cd finance_tracker_service && poetry run black src tests

format-investments:
	cd investments_service && poetry run black src tests

# ==================== Cleanup ====================
clean: ## Remove containers and volumes
	@echo "WARNING: This will remove all containers and volumes!"
	@echo "Are you sure? [y/N] " && read ans && [ $${ans:-N} = y ]
	docker-compose down -v

clean-images: ## Remove all docker images
	docker system prune -af

# ==================== Documentation ====================
docs: ## Generate documentation
	@echo "Documentation is in doc/ directory"
	@echo "Open doc/README.md to get started"
