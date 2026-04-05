# Documentation Index

This directory contains comprehensive documentation for the Personal Dashboard project.

## Documentation Files

| File | Description |
|------|----------|
| `00-project-overview.md` | General project overview, architecture, NFR |
| `01-infrastructure.md` | Docker, Kafka, RabbitMQ, Prometheus, Grafana setup |
| `02-auth-service.md` | Auth Service implementation (Go + gRPC) |
| `03-planner-service.md` | Planner Service (Python + FastAPI + MongoDB) |
| `04-notes-service.md` | Notes Service (Python + FastAPI + MongoDB) |
| `05-habits-service.md` | Habits Tracker Service (Python + FastAPI + PostgreSQL) |
| `06-finance-service.md` | Finance Tracker Service (Python + FastAPI + PostgreSQL) |
| `07-investments-service.md` | Investments Service (Python + FastAPI + PostgreSQL) |
| `08-gateway.md` | Gateway implementation (Go + gRPC + JWT) |
| `09-frontend-react.md` | React Frontend (TypeScript + Zustand) |
| `10-mobile-flutter.md` | Mobile App (Flutter WebView) |
| `11-testing-strategy.md` | Testing strategy (Unit, Integration, E2E, Load) |
| `12-deployment.md` | Deployment guide (Docker, SSL, Backups, Rollback) |

## Quick Start

1. Read `00-project-overview.md` to understand the architecture
2. Follow `01-infrastructure.md` to set up your local environment
3. Choose a service documentation (02-07) to start development
4. Use `11-testing-strategy.md` for testing patterns
5. Follow `12-deployment.md` for production deployment

## Getting Started

```bash
# Clone the repository
git clone <repository-url>

# Start all services
make up

# Or start infrastructure only
make up-dev

# Run tests
make test

# View logs
make logs
```

## Architecture Overview

See `00-project-overview.md` for detailed architecture diagrams.

### Technology Stack
- **Gateway**: Go 1.21+ with gRPC
- **Auth Service**: Go + gRPC + PostgreSQL
- **Business Services**: Python 3.12 + FastAPI + DDD
- **Databases**: PostgreSQL 15 + MongoDB 6
- **Messaging**: RabbitMQ 3.12 (business events) + Kafka (logs/metrics)
- **Cache**: Redis 7
- **Monitoring**: Prometheus + Grafana + Loki
- **Frontend**: React 18 + TypeScript + Zustand
- **Mobile**: Flutter 3.16 (WebView)

### DDD Structure
All Python services follow this structure:
```
service/
├── domain/               # Pure business logic
├── application/          # Use cases
├── infrastructure/       # Technical implementations
├── interfaces/           # Input adapters
└── shared/               # Common utilities
```

---

For detailed information, refer to the specific documentation files listed above.
