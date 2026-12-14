SHELL := /bin/sh

ADMIN_EMAIL ?= admin@example.com

.PHONY: help env up setup migrate bootstrap down logs status

help: ## Show available Docker commands
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z0-9_-]+:.*##/ {printf "%-12s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

env: ## Create .env from .env.example if it does not exist
	@test -f .env || cp .env.example .env

up: env ## Build and start the app and PostgreSQL with Docker
	docker compose up -d --build

setup: migrate ## Start Docker services and apply database migrations

migrate: up ## Start Docker services and apply database migrations
	docker compose run --rm backend python manage.py migrate

bootstrap: migrate ## Create the initial admin account and demo data
	@set -eu; \
	password="$${ADMIN_PASSWORD:-}"; \
	if [ -z "$$password" ]; then \
	  printf 'Admin password (at least 12 characters): '; \
	  stty -echo; \
	  trap 'stty echo' 0 1 2 3 15; \
	  read password; \
	  stty echo; \
	  trap - 0 1 2 3 15; \
	  printf '\n'; \
	fi; \
	if [ "$${#password}" -lt 12 ]; then \
	  printf 'Password must contain at least 12 characters.\n' >&2; \
	  exit 1; \
	fi; \
	ADMIN_PASSWORD="$$password" docker compose run --rm -e ADMIN_PASSWORD backend python manage.py bootstrap --email $(ADMIN_EMAIL) --demo

down: ## Stop Docker services (keeps database data)
	docker compose down

logs: ## Follow Docker service logs
	docker compose logs -f

status: ## Show Docker service status
	docker compose ps
