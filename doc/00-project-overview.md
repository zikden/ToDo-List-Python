# Project Overview - Personal Dashboard

## Table of Contents
- [Goals](#goals)
- [Architecture](#architecture)
- [Technology Stack](#technology-stack)
- [Non-Functional Requirements](#non-functional-requirements)
- [Security](#security)
- [Communication Flow](#communication-flow)

## Goals

Create a unified platform for personal productivity management:
- **ToDo List** with calendar view (no time slots)
- **Notes** in Obsidian style with cloud synchronization
- **Habits Tracker** for building healthy habits
- **Investment Portfolio** for investment control
- **Finance Tracker** for income and expense management

## Architecture

Microservices architecture with single Gateway pattern.

### Communication Diagram

```
┌─────────────┐
│   React     │
│  Frontend   │
└──────┬──────┘
       │ HTTPS
┌──────▼──────┐
│   Gateway   │ ← Go + gRPC + JWT validation
│     (Go)    │ ← Rate limiting + Circuit breaker
└──────┬──────┘
       │
┌──────┴────────────────────────────────┐
│          │                            │
│     gRPC │                       REST │
│          │                            │
┌────▼────┐ ┌────▼────┐ ┌────▼────┐ ┌────▼────┐
│  Auth   │ │ Planner │ │  Notes  │ │ Habits  │
│  (Go)   │ │(FastAPI)│ │(FastAPI)│ │(FastAPI)│
└────┬────┘ └────┬────┘ └────┬────┘ └────┬────┘
     │           │           │           │
     └───────────┴───────────┴───────────┘
                         │
              ┌──────────┴──────────┐
              │                     │
         ┌────▼────┐          ┌────▼────┐
         │RabbitMQ │          │  Kafka  │
         │         │          │         │
         │Business │          │Logs &   │
         │Events   │          │Metrics  │
         └─────────┘          └─────────┘
```

## Technology Stack

| Component | Technology | Justification |
|-----------|------------|---------------|
| Gateway | Go 1.21+ | Performance, gRPC support, learning |
| Auth Service | Go + gRPC + Protobuf | High security, binary protocol |
| Business Services | Python 3.12 + FastAPI | Rapid development, DDD, async support |
| Relational DB | PostgreSQL 15 | Reliability, JSONB, ACID |
| NoSQL | MongoDB 6 | Flexible schema for notes |
| Cache | Redis 7 | Speed, rate limiting, sessions |
| Event Broker | RabbitMQ 3.12 | Reliability, delivery confirmation |
| Logs & Metrics | Kafka + Prometheus | High throughput, retention |
| Monitoring | Grafana + Loki | Unified logs and metrics visualization |
| Frontend | React 18 + TypeScript | #1 UI library, type safety |
| State Management | Zustand + TanStack Query | Lightweight, simple |
| Mobile | Flutter 3.16 | WebView + native capabilities |

## Non-Functional Requirements

| Parameter | Requirement | Justification |
|-----------|-------------|---------------|
| Availability | 99.9% | ~8.76 hours downtime/year |
| Latency | P95 < 200ms @ 1000 RPS | Comfortable UX |
| Scaling | Horizontal for all services | Handle load growth |
| Deployment | Zero-downtime | Continuous service |
| RTO | < 4 hours | Fast recovery |
| RPO | < 15 minutes | Minimal data loss |

## Security

- **JWT with RS256** asymmetric encryption
- **Rate limiting** on Gateway (token bucket algorithm)
- **Input validation** at every service level
- **HTTPS** for all external communications
- **Isolated networks** for internal microservice communication

## Trade-offs

### Why Two Message Brokers?
- **RabbitMQ** for business events: delivery guarantees, acknowledgments, complex routing
- **Kafka** for logs/metrics: high throughput, long-term retention, replay capability

### Why DDD for Python Services?
- Complex business logic in notes (links, tags, sync)
- Habits tracker requires clear aggregate and event models
- Enables easy feature additions without breaking existing logic

### Technical Debt
- May consolidate RabbitMQ + Kafka into single broker as infrastructure grows
- Flutter WebView wrapper can be replaced with native UI if performance needed

---

**Next Steps:**
1. Read `01-infrastructure.md` for setup
2. Choose a service to start development
3. Run `make up` to start local environment
