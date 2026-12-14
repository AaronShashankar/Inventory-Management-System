# Stockroom - Inventory Management System

Stockroom is an inventory management system with a Django/PostgreSQL backend and a React/TypeScript web interface.

![Stockroom dashboard](docs/screenshots/dashboard-desktop.png)

## Run locally with Docker

You need Docker Desktop (or Docker Engine with the Compose plugin) and `make`. Run these commands from the project root:

```sh
make setup
make bootstrap
```

`make setup` builds the containers, starts the app and PostgreSQL, and applies database migrations. `make bootstrap` prompts for an initial administrator password. Enter a unique password with at least 12 characters; it will not be shown while you type.

Open **http://localhost:18080** and sign in with **admin@example.com** and the password you entered. Bootstrap also creates demo inventory data.

Useful commands:

| Command | Action |
| --- | --- |
| `make up` | Build and start the Docker services |
| `make migrate` | Start services and apply migrations |
| `make bootstrap` | Create the initial admin and demo data |
| `make logs` | Follow service logs |
| `make status` | Show service status |
| `make down` | Stop services; keep database data |
| `make help` | List Makefile commands |

The web app is available on port **18080**. The backend API is on **8000**, and PostgreSQL is on **55439** bound to localhost. If you change the database port, update both `docker-compose.yml` and `.env`.

The checked-in Compose file is for local development. See [deployment](docs/deployment.md) before exposing the application publicly. Do not commit `.env` or credentials.

## What it does

- Organization-scoped session authentication, four roles, invitations, password reset, and team administration.
- Products, categories, base units, suppliers, warehouses, and storage bins.
- Draft and posted receipts, issues, transfers, and adjustments; immutable movement history, nonnegative balances, idempotent posting, and reconciliation.
- Purchase order draft, submission, cancellation, closure, and partial goods receipts with over-receipt protection.
- Live dashboard, stock and low-stock reports, movement history, CSV export, and audit trail.
- Responsive interface with role-aware navigation, loading, empty, and error states, and posting confirmation.

Inventory quantities are whole numbers. Purchase amounts use decimal arithmetic. **This is an operational inventory system, not a general ledger, tax engine, or certified inventory valuation system.**

## Project map

```text
backend/apps/accounts/    Identity, memberships, authorization, audit
backend/apps/catalog/     Products, units, categories, suppliers, warehouses
backend/apps/inventory/   Documents, movements, balances, posting services
backend/apps/purchasing/  Orders, receipts, purchase lifecycle
backend/apps/reporting/   Read-only metrics and exports
backend/apps/api/         HTTP contracts, scoped serializers, view orchestration
frontend/src/features/    Feature-level screens and forms
frontend/src/components/  Accessible shared UI and navigation
frontend/src/lib/          HTTP, CSRF, tenant headers, downloads
```

## Documentation

- [Architecture and decisions](docs/architecture.md)
- [Database and invariants](docs/database.md)
- [API contract and examples](docs/api-contract.md)
- [Permissions and authentication](docs/permissions.md)
- [Identity and settings algorithms](docs/algorithms/identity-and-settings.md)
- [Stock posting algorithm](docs/algorithms/stock-posting.md)
- [Idempotency algorithm](docs/algorithms/idempotency.md)
- [Purchasing and partial receipts](docs/algorithms/purchasing.md)
- [Reports, thresholds, reconciliation, and money](docs/algorithms/reporting-and-finance.md)
- [Deployment, backup, restore, and incident handling](docs/deployment.md)
- [Testing and acceptance](docs/testing.md)
- [Blueprint coverage and remaining considerations](docs/implementation-status.md)

Repository: https://github.com/AaronShashankar/Inventory-Management-System
