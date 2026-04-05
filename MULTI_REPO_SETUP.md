# Multi-Repository Setup Guide

## 📚 Overview

Personal Dashboard состоит из **9 отдельных репозиториев**, каждый со своим кодовой базой и CI/CD:

| Repository | URL | Technology |
|------------|-----|------------|
| **personal-dashboard-platform** (Main) | https://github.com/zikden/personal-dashboard-platform | Docker Compose + Docs |
| **gateway-service** | https://github.com/zikden/gateway-service | Go + gRPC |
| **auth-service** | https://github.com/zikden/auth-service | Go + gRPC + JWT |
| **planner-service** | https://github.com/zikden/planner-service | Python + FastAPI + MongoDB |
| **notes-service** | https://github.com/zikden/notes-service | Python + FastAPI + MongoDB |
| **habits-tracker-service** | https://github.com/zikden/habits-tracker-service | Python + FastAPI + PostgreSQL |
| **finance-tracker-service** | https://github.com/zikden/finance-tracker-service | Python + FastAPI + PostgreSQL |
| **investments-service** | https://github.com/zikden/investments-service | Python + FastAPI + PostgreSQL |
| **frontend-react** | https://github.com/zikden/frontend-react | React + TypeScript |

---

## 🚀 Quick Start

### Option 1: Clone All Repositories (Recommended)

Create a workspace directory and clone everything:

```powershell
# Create workspace
mkdir C:\Work\Personal-Dashboard
cd C:\Work\Personal-Dashboard

# Clone main repository
git clone https://github.com/zikden/personal-dashboard-platform.git

# Clone all services
git clone https://github.com/zikden/gateway-service.git
git clone https://github.com/zikden/auth-service.git
git clone https://github.com/zikden/planner-service.git
git clone https://github.com/zikden/notes-service.git
git clone https://github.com/zikden/habits-tracker-service.git
git clone https://github.com/zikden/finance-tracker-service.git
git clone https://github.com/zikden/investments-service.git
git clone https://github.com/zikden/frontend-react.git  # When ready
```

Result structure:
```
C:\Work\Personal-Dashboard\
├── personal-dashboard-platform\    # docker-compose.yml + docs
├── gateway-service\
├── auth-service\
├── planner-service\
├── notes-service\
├── habits-tracker-service\
├── finance-tracker-service\
├── investments-service\
└── frontend-react\
```

### Option 2: Work on Individual Services Only

If you only need to work on one service:

```powershell
# Clone only what you need
git clone https://github.com/zikden/planner-service.git
cd planner-service

# Setup Python environment
poetry install

# Run tests
poetry run pytest

# Start service
uvicorn src.main:app --reload
```

---

## 🔧 Local Development Setup

### Step 1: Configure Environment

```powershell
cd C:\Work\Personal-Dashboard\personal-dashboard-platform

# Copy environment template
copy .env.example .env

# Edit .env file
notepad .env
```

### Step 2: Disable Auth for Local Development

In `.env` file:

```bash
# Disable auth validation (services will skip JWT checks)
AUTH_ENABLED=false
AUTH_SERVICE_URL=

# Disable services you don't need
ENABLE_GATEWAY=true
ENABLE_AUTH=false          # ← Auth disabled
ENABLE_PLANNER=true
ENABLE_NOTES=true
ENABLE_HABITS=true
ENABLE_FINANCE=true
ENABLE_INVESTMENTS=true
ENABLE_FRONTEND=false      # ← Frontend not ready yet
```

### Step 3: Start Infrastructure

```powershell
cd C:\Work\Personal-Dashboard\personal-dashboard-platform

# Start databases and message brokers
make up-dev

# Or use docker-compose directly
docker-compose up -d postgres mongodb redis rabbitmq kafka
```

### Step 4: Work on Individual Services

Each service runs independently:

```powershell
# Terminal 1 - Planner Service
cd C:\Work\Personal-Dashboard\planner-service
poetry install
poetry run uvicorn src.main:app --reload --port 8001

# Terminal 2 - Notes Service
cd C:\Work\Personal-Dashboard\notes-service
poetry install
poetry run uvicorn src.main:app --reload --port 8002

# Terminal 3 - Habits Service
cd C:\Work\Personal-Dashboard\habits-tracker-service
poetry install
poetry run uvicorn src.main:app --reload --port 8003
```

### Step 5: Test Services

```powershell
# Test Planner Service
curl http://localhost:8001/health

# Test Notes Service
curl http://localhost:8002/health

# Run all tests
cd C:\Work\Personal-Dashboard\personal-dashboard-platform
make test
```

---

## 📝 Making Changes to Services

### Example: Update Planner Service

```powershell
# 1. Navigate to service
cd C:\Work\Personal-Dashboard\planner-service

# 2. Create feature branch
git checkout -b feature/add-task-priority

# 3. Make changes and test
poetry run pytest

# 4. Commit
git add .
git commit -m "feat: add task priority support

- Added Priority value object (LOW, MEDIUM, HIGH, URGENT)
- Updated Task entity with priority field
- Added priority filter to GetTasks query"

# 5. Push to GitHub
git push -u origin feature/add-task-priority

# 6. Create Pull Request on GitHub
# Go to https://github.com/zikden/planner-service/pulls
```

### Example: Update Multiple Services

```powershell
# After making changes to several services

cd C:\Work\Personal-Dashboard\personal-dashboard-platform

# Update docker-compose.yml if needed
notepad docker-compose.yml

# Commit orchestration changes
git add .
git commit -m "chore: update service ports in docker-compose"
git push
```

---

## 🔐 Auth Service Configuration

### For Production (Auth Enabled)

```bash
# In .env
AUTH_ENABLED=true
AUTH_SERVICE_URL=http://auth:50051

# Generate JWT keys
mkdir secrets
openssl genrsa -out secrets/jwt_private_key.pem 2048
openssl rsa -in secrets/jwt_private_key.pem -pubout -out secrets/jwt_public_key.pem
```

### For Local Development (Auth Disabled)

```bash
# In .env
AUTH_ENABLED=false
AUTH_SERVICE_URL=

# No JWT keys needed
```

When `AUTH_ENABLED=false`:
- Services skip JWT token validation
- You can test APIs without authentication
- Useful for rapid development
- **Never use this in production!**

---

## 🐳 Docker Compose Tips

### Start Specific Services

```bash
# Start only Python services (no frontend, no auth)
docker-compose up -d postgres mongodb redis planner notes habits finance investments

# Start only databases for testing
docker-compose up -d postgres mongodb redis

# Start everything
docker-compose up -d
```

### View Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f planner
docker-compose logs -f postgres
```

### Rebuild Services

```bash
# Rebuild after code changes
docker-compose up -d --build planner notes

# Rebuild everything
docker-compose up -d --build
```

### Cleanup

```bash
# Stop all services
docker-compose down

# Stop and remove volumes (WARNING: deletes data!)
docker-compose down -v
```

---

## 🧪 Testing Strategy

### Unit Tests (Per Service)

```powershell
# Python services
cd planner-service
poetry run pytest -v

# Go services
cd gateway-service
go test ./... -v
```

### Integration Tests

```powershell
cd C:\Work\Personal-Dashboard\personal-dashboard-platform

# Start infrastructure
make up-dev

# Run integration tests for each service
cd ..\planner-service
poetry run pytest tests/integration/ -v
```

### E2E Tests

```powershell
cd C:\Work\Personal-Dashboard\personal-dashboard-platform

# Start all services
make up

# Run E2E tests
cd ..\planner-service
poetry run pytest tests/e2e/ -v
```

---

## 📦 Service Dependencies

### Independent Services (Can Run Alone)
- ✅ **planner-service** (needs MongoDB, Redis)
- ✅ **notes-service** (needs MongoDB, Redis)
- ✅ **habits-tracker-service** (needs PostgreSQL, Redis)
- ✅ **finance-tracker-service** (needs PostgreSQL, Redis)
- ✅ **investments-service** (needs PostgreSQL, Redis)

### Services with Dependencies
- ⚠️ **gateway-service** (needs all backend services)
- ⚠️ **auth-service** (needs PostgreSQL, Redis)
- ⚠️ **frontend-react** (needs gateway or backend services)

---

## 🔄 CI/CD Pipeline

Each service has independent CI/CD:

```yaml
# .github/workflows/ci.yml (in each service repo)
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run tests
        run: make test
  
  build:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build Docker image
        run: docker build -t ${{ github.repository }} .
```

---

## 📋 Common Workflows

### Workflow 1: Develop New Feature in One Service

```powershell
# 1. Clone only the service you need
git clone https://github.com/zikden/planner-service.git
cd planner-service

# 2. Setup development environment
poetry install

# 3. Start required infrastructure
docker-compose up -d mongodb redis

# 4. Develop and test
poetry run uvicorn src.main:app --reload

# 5. Commit and push
git add .
git commit -m "feat: add new feature"
git push
```

### Workflow 2: Test Service Integration

```powershell
# 1. Clone main repository
git clone https://github.com/zikden/personal-dashboard-platform.git
cd personal-dashboard-platform

# 2. Clone all services at same level
cd ..
git clone https://github.com/zikden/planner-service.git
git clone https://github.com/zikden/notes-service.git
# ... (clone others)

# 3. Update docker-compose.yml to use local builds
# Change:
#   build:
#     context: https://github.com/zikden/planner-service.git#main
# To:
#   build:
#     context: ../planner-service

# 4. Start everything
cd personal-dashboard-platform
docker-compose up -d --build
```

### Workflow 3: Fix Bug Across Multiple Services

```powershell
# Fix in planner-service
cd C:\Work\Personal-Dashboard\planner-service
git checkout -b bugfix/fix-task-validation
# ... make changes ...
git commit -am "fix: correct task validation logic"
git push

# Fix in notes-service
cd C:\Work\Personal-Dashboard\notes-service
git checkout -b bugfix/fix-markdown-parsing
# ... make changes ...
git commit -am "fix: handle edge case in markdown parser"
git push

# Update orchestration in main repo
cd C:\Work\Personal-Dashboard\personal-dashboard-platform
git commit -am "chore: document bugfixes in changelog"
git push
```

---

## 🎯 Best Practices

### 1. Independent Development
- Each service should be developable independently
- Use `.env` to disable services you don't need
- Document service dependencies clearly

### 2. Version Control
- One feature/fix per branch per service
- Semantic commit messages
- Reference issues/PRs across repos when needed

### 3. Testing
- Unit tests in each service repo
- Integration tests in main repo or per service
- E2E tests in main repo

### 4. Documentation
- Each service has its own README
- Main repo has orchestration docs
- Keep API contracts documented

---

## 🔗 Useful Commands Summary

```powershell
# Clone all repositories
git clone https://github.com/zikden/personal-dashboard-platform.git
git clone https://github.com/zikden/gateway-service.git
git clone https://github.com/zikden/auth-service.git
git clone https://github.com/zikden/planner-service.git
git clone https://github.com/zikden/notes-service.git
git clone https://github.com/zikden/habits-tracker-service.git
git clone https://github.com/zikden/finance-tracker-service.git
git clone https://github.com/zikden/investments-service.git

# Start infrastructure
cd personal-dashboard-platform
make up-dev

# Develop a service
cd ../planner-service
poetry install
poetry run uvicorn src.main:app --reload --port 8001

# Run tests
make test

# Commit changes
git add .
git commit -m "feat: description"
git push

# View status
git status
docker-compose ps
```

---

## ❓ FAQ

**Q: Do I need to clone all repositories?**  
A: No! Clone only what you need. For developing a single service, you only need that service's repo + main repo for docker-compose.

**Q: Can I run services without Docker?**  
A: Yes! Each service can run locally. You still need databases (PostgreSQL, MongoDB) and brokers (RabbitMQ, Kafka) - easiest via Docker.

**Q: How do I test service-to-service communication?**  
A: Use the main repo's docker-compose to run multiple services together, or test locally with service URLs.

**Q: What if I want to disable Auth?**  
A: Set `AUTH_ENABLED=false` in `.env`. Services will skip JWT validation.

**Q: How do I update a service in production?**  
A: Each service deploys independently. Push to main → CI/CD builds Docker image → deploy.

---

**Happy coding! 🚀**
