SHELL := /bin/sh

PYTHON ?= backend/.venv/bin/python
ADMIN_EMAIL ?= admin@example.com

# Export so ADMIN_PASSWORD can be supplied as either an environment variable
# or a command-line make variable without printing it in the command output.
export ADMIN_PASSWORD

.PHONY: help env db-up db-down backend-install frontend-install install setup migrate bootstrap backend frontend docker-up docker-down docker-migrate docker-bootstrap

help: ## Show available commands
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z0-9_-]+:.*##/ {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

env: ## Create .env from .env.example if it does not exist
	@test -f .env || cp .env.example .env

db-up: ## Start the local PostgreSQL database
	docker compose up -d db

db-down: ## Stop the local PostgreSQL database
	docker compose stop db

backend-install: ## Create the Python virtual environment and install backend dependencies
	python3 -m venv backend/.venv
	$(PYTHON) -m pip install -r backend/requirements.txt

frontend-install: ## Install frontend dependencies
	cd frontend && npm ci

install: backend-install frontend-install ## Install backend and frontend dependencies

setup: env db-up backend-install frontend-install migrate ## Prepare the local development environment

migrate: ## Apply database migrations
	$(PYTHON) backend/manage.py migrate

bootstrap: ## Create the initial admin and demo data (set ADMIN_PASSWORD first)
	@test -n "$$ADMIN_PASSWORD" || (echo 'Set ADMIN_PASSWORD before running make bootstrap.' >&2; exit 1)
	$(PYTHON) backend/manage.py bootstrap --email $(ADMIN_EMAIL) --demo

backend: ## Run the Django development server at 127.0.0.1:8000
	$(PYTHON) backend/manage.py runserver 127.0.0.1:8000

frontend: ## Run the Vite development server at 127.0.0.1:5173
	cd frontend && npm run dev

docker-up: env ## Build and start the full application with Docker Compose
	docker compose up -d --build

docker-down: ## Stop the Docker Compose application
	docker compose down

docker-migrate: ## Apply migrations in the Docker backend container
	docker compose exec backend python manage.py migrate

docker-bootstrap: ## Create the initial admin and demo data in Docker (set ADMIN_PASSWORD first)
	@test -n "$$ADMIN_PASSWORD" || (echo 'Set ADMIN_PASSWORD before running make docker-bootstrap.' >&2; exit 1)
	docker compose exec -e ADMIN_PASSWORD backend python manage.py bootstrap --email $(ADMIN_EMAIL) --demo
