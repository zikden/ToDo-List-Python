# Personal Dashboard - Project Structure

## Overview

This document provides a complete overview of the project structure following the documentation-driven architecture.

## Directory Structure

```
C:\Work\Python\ToDo-List-Python\
│
├── 📄 README.md                           # Main project documentation
├── 📄 Makefile                            # Build and development commands
├── 📄 docker-compose.yml                  # Service orchestration
├── 📄 .env.example                        # Environment variables template
├── 📄 .gitignore                          # Git ignore rules
│
├── 📁 doc/                               # Documentation
│   ├── 📄 README.md                      # Documentation index
│   ├── 📄 00-project-overview.md         # Architecture overview
│   ├── 📄 01-infrastructure.md           # Infrastructure setup
│   ├── 📄 02-auth-service.md             # Auth service docs
│   ├── 📄 03-planner-service.md          # Planner service docs
│   ├── 📄 04-notes-service.md            # Notes service docs
│   ├── 📄 05-habits-service.md           # Habits service docs
│   ├── 📄 06-finance-service.md          # Finance service docs
│   ├── 📄 07-investments-service.md      # Investments service docs
│   ├── 📄 08-gateway.md                  # Gateway docs
│   ├── 📄 09-frontend-react.md           # Frontend docs
│   ├── 📄 10-mobile-flutter.md           # Mobile app docs
│   ├── 📄 11-testing-strategy.md         # Testing guide
│   └── 📄 12-deployment.md               # Deployment guide
│
├── 📁 docker/                            # Docker configurations
│   ├── 📄 Dockerfile.python              # Python service Dockerfile
│   └── 📄 Dockerfile.go                  # Go service Dockerfile
│
├── 📁 infra/                             # Infrastructure configs
│   └── 📁 monitoring/
│       ├── 📄 prometheus.yml
│       ├── 📄 loki-config.yml
│       └── 📁 grafana/
│           └── 📁 provisioning/
│
├── 📁 gateway_service/                   # Gateway (Go)
│   ├── 📄 go.mod
│   ├── 📁 cmd/
│   │   └── 📄 main.go
│   ├── 📁 internal/
│   │   ├── 📁 config/
│   │   ├── 📁 gateway/
│   │   ├── 📁 middleware/
│   │   └── 📁 jwt/
│   ├── 📁 proto/
│   └── 📁 pkg/
│
├── 📁 auth_service/                      # Auth Service (Go)
│   ├── 📄 go.mod
│   ├── 📁 cmd/
│   │   └── 📄 main.go
│   ├── 📁 internal/
│   │   ├── 📁 config/
│   │   ├── 📁 domain/
│   │   │   ├── 📁 entities/
│   │   │   └── 📁 repositories/
│   │   ├── 📁 application/
│   │   │   └── 📁 services/
│   │   ├── 📁 infrastructure/
│   │   │   ├── 📁 db/
│   │   │   └── 📁 grpc/
│   │   └── 📁 middleware/
│   ├── 📁 proto/
│   └── 📁 pkg/
│       ├── 📁 jwt/
│       └── 📁 password/
│
├── 📁 planner_service/                   # Planner Service (Python + MongoDB)
│   ├── 📄 pyproject.toml
│   ├── 📁 src/
│   │   ├── 📁 domain/
│   │   │   ├── 📁 entities/
│   │   │   ├── 📁 value_objects/
│   │   │   ├── 📁 aggregates/
│   │   │   ├── 📁 events/
│   │   │   └── 📁 repositories/
│   │   ├── 📁 application/
│   │   │   ├── 📁 commands/
│   │   │   ├── 📁 queries/
│   │   │   └── 📁 handlers/
│   │   ├── 📁 infrastructure/
│   │   │   ├── 📁 db/
│   │   │   ├── 📁 messaging/
│   │   │   └── 📁 api/
│   │   ├── 📁 interfaces/
│   │   │   ├── 📁 rest/
│   │   │   └── 📁 consumers/
│   │   └── 📁 shared/
│   │       ├── 📁 exceptions/
│   │       ├── 📁 config/
│   │       └── 📁 logger/
│   └── 📁 tests/
│
├── 📁 notes_service/                     # Notes Service (Python + MongoDB)
│   ├── 📄 pyproject.toml
│   ├── 📁 src/                           # Same DDD structure as planner
│   └── 📁 tests/
│
├── 📁 habits_tracker_service/            # Habits Service (Python + PostgreSQL)
│   ├── 📄 pyproject.toml
│   ├── 📁 src/                           # Same DDD structure
│   └── 📁 tests/
│
├── 📁 finance_tracker_service/           # Finance Service (Python + PostgreSQL)
│   ├── 📄 pyproject.toml
│   ├── 📁 src/                           # Same DDD structure
│   └── 📁 tests/
│
├── 📁 investments_service/               # Investments Service (Python + PostgreSQL)
│   ├── 📄 pyproject.toml
│   ├── 📁 src/                           # Same DDD structure
│   └── 📁 tests/
│
└── 📁 frontend/                          # React Frontend (TypeScript)
    ├── 📁 src/
    ├── 📁 public/
    └── 📁 tests/
```

## Service Architecture Pattern

### Python Services (DDD Architecture)

All Python services follow this DDD structure:

```
service/
├── domain/               # Pure business logic (NO external dependencies)
│   ├── entities/         # Objects with identity (Task, Note, Habit)
│   ├── value_objects/    # Immutable objects (Email, Money, Priority)
│   ├── aggregates/       # Aggregate roots (Task with subtasks)
│   ├── events/           # Domain events (TaskCreated, HabitLogged)
│   └── repositories/     # Repository interfaces (abstractions)
│
├── application/          # Use cases (orchestration layer)
│   ├── commands/         # CUD operations (CreateTask, UpdateNote)
│   ├── queries/          # Read operations (GetCalendar, SearchNotes)
│   └── handlers/         # Command/Query handlers
│
├── infrastructure/       # Technical implementations
│   ├── db/               # Repository implementations (SQLAlchemy, Motor)
│   ├── messaging/        # RabbitMQ/Kafka clients
│   └── api/              # FastAPI routers
│
├── interfaces/           # Input adapters
│   ├── rest/             # REST endpoints
│   └── consumers/        # RabbitMQ consumers
│
└── shared/               # Common utilities
    ├── exceptions/       # Custom exceptions
    ├── config/           # Configuration management
    └── logger/           # Structured logging
```

### Go Services (Gateway & Auth)

Go services follow this structure:

```
service/
├── cmd/                  # Application entry points
│   └── main.go
├── internal/             # Private application code
│   ├── config/           # Configuration
│   ├── domain/           # Business logic
│   ├── application/      # Use cases
│   ├── infrastructure/   # External integrations
│   └── middleware/       # HTTP/gRPC middleware
├── proto/                # Protobuf definitions
└── pkg/                  # Reusable packages
```

## Technology Stack Summary

| Service | Language | Framework | Database | ORM/Driver |
|---------|----------|-----------|----------|------------|
| Gateway | Go 1.21+ | net/http + gRPC | - | - |
| Auth | Go 1.21+ | gRPC | PostgreSQL | lib/pq |
| Planner | Python 3.12 | FastAPI | MongoDB | Motor |
| Notes | Python 3.12 | FastAPI | MongoDB | Motor |
| Habits | Python 3.12 | FastAPI | PostgreSQL | SQLAlchemy+asyncpg |
| Finance | Python 3.12 | FastAPI | PostgreSQL | SQLAlchemy+asyncpg |
| Investments | Python 3.12 | FastAPI | PostgreSQL | SQLAlchemy+asyncpg |

## Communication Patterns

### Synchronous
- **Frontend → Gateway**: HTTPS/REST
- **Gateway → Auth**: gRPC
- **Gateway → Business Services**: HTTPS/REST

### Asynchronous
- **Business Events**: RabbitMQ (task.created, habit.logged, etc.)
- **Logs & Metrics**: Kafka (service.logs, service.metrics)

## Quick Start Commands

```bash
# Start everything
make up

# Start infrastructure only
make up-dev

# Run tests
make test

# Run linters
make lint

# Format code
make format

# View logs
make logs

# Database migrations
make migrate

# Clean everything
make clean
```

## Development Workflow

1. **Setup**: Copy `.env.example` to `.env` and configure credentials
2. **Start**: Run `make up-dev` to start databases and brokers
3. **Develop**: Work on individual services in their directories
4. **Test**: Run `make test` for all services or `make test-<service>` for specific
5. **Verify**: Access monitoring dashboards (Grafana, Prometheus)
6. **Deploy**: Follow `doc/12-deployment.md` for production deployment

## Next Steps

1. Read `doc/00-project-overview.md` for architecture details
2. Choose a service to work on
3. Follow service-specific documentation in `doc/`
4. Start development with `make up`

---

**Architecture Status**: ✅ Complete
**Documentation Status**: 🔄 In Progress
**Implementation Status**: 🚧 Scaffolded
