# Infrastructure Setup Guide

## Table of Contents
- [Local Environment](#local-environment)
- [Infrastructure Components](#infrastructure-components)
- [Kafka Configuration](#kafka-configuration)
- [RabbitMQ Configuration](#rabbitmq-configuration)
- [Monitoring Setup](#monitoring-setup)
- [Logging](#logging)

## Local Environment

### Prerequisites
- Docker 24+
- Docker Compose 2.0+
- Make (optional, for convenience)

### Quick Start

```bash
# Start all services
docker-compose up -d

# Or use make
make up

# Start infrastructure only (databases, brokers, monitoring)
make up-dev

# Check service health
docker-compose ps
```

### Environment Variables

Copy `.env.example` to `.env` and configure:
- Database credentials
- Message broker credentials
- Grafana admin credentials
- JWT RSA key pair paths

## Infrastructure Components

### Databases

#### PostgreSQL 15
- **Used by**: Auth, Habits, Finance, Investments
- **Port**: 5432
- **Databases**: auth_db, habits_db, finance_db, investments_db
- **Backup**: pg_dump daily + WAL archiving

#### MongoDB 6
- **Used by**: Planner, Notes
- **Port**: 27017
- **Databases**: planner, notes
- **Backup**: mongodump daily + oplog

#### Redis 7
- **Purpose**: Caching, rate limiting, sessions
- **Port**: 6379
- **Persistence**: AOF enabled

### Message Brokers

## Kafka Configuration

### Topics

```yaml
topics:
  - name: service.logs
    partitions: 3
    replication_factor: 1
    retention.ms: 604800000  # 7 days
  
  - name: service.metrics
    partitions: 3
    replication_factor: 1
    retention.ms: 604800000
  
  - name: business.events
    partitions: 3
    replication_factor: 1
    retention.ms: 259200000  # 3 days
```

### Consumer Groups

- `grafana-loki`: Consumes logs for visualization
- `audit-service`: Consumes events for audit trail
- `analytics-service`: Consumes metrics for reporting

## RabbitMQ Configuration

### Exchanges

```yaml
exchanges:
  - name: business_events
    type: topic
    durable: true
    auto_delete: false
  
  - name: notifications
    type: direct
    durable: true
    auto_delete: false
```

### Queues

```yaml
queues:
  - name: task_events
    exchange: business_events
    routing_key: task.*
    durable: true
    dead_letter_exchange: dlx
  
  - name: habit_events
    exchange: business_events
    routing_key: habit.*
    durable: true
    dead_letter_exchange: dlx
  
  - name: finance_events
    exchange: business_events
    routing_key: finance.*
    durable: true
    dead_letter_exchange: dlx
  
  - name: dead_letters
    exchange: dlx
    durable: true
```

## Monitoring Setup

### Prometheus

**Configuration**: `infra/monitoring/prometheus.yml`

**Scrape targets**:
- All service `/metrics` endpoints
- Infrastructure (Redis, RabbitMQ, Kafka)
- Node exporter (system metrics)

**Key metrics**:
- Request rate per service
- Error rates (5xx responses)
- Latency percentiles (P50, P95, P99)
- Database connection pool usage
- Message queue depths

### Grafana

**Access**: http://localhost:3000 (default: admin/admin)

**Dashboards**:
1. **Overview**: Health status of all services
2. **Per-Service**: Latency, throughput, errors
3. **Infrastructure**: CPU, memory, disk, network
4. **Business**: User activity, feature usage

### Alerts

Configure alerts for:
- Service down/unhealthy
- High error rate (>5%)
- High latency (P95 > 500ms)
- Disk space low (<20%)
- Database connection pool exhausted

## Logging

### Format

JSON structured logging with fields:
```json
{
  "timestamp": "2024-01-15T10:30:00Z",
  "level": "INFO",
  "service": "planner-service",
  "request_id": "uuid",
  "user_id": "uuid",
  "message": "Task created successfully",
  "duration_ms": 45
}
```

### Levels
- **DEBUG**: Detailed debugging information
- **INFO**: General operational messages
- **WARNING**: Unusual but handled conditions
- **ERROR**: Error conditions that failed
- **CRITICAL**: Severe errors requiring immediate attention

### Log Aggregation

- **Loki**: Collects logs from all services via Promtail
- **Retention**: 7 days in Loki
- **Grafana**: Query and visualize logs

---

**Next Steps:**
1. Configure your `.env` file
2. Run `make up` to start infrastructure
3. Verify health checks: `docker-compose ps`
4. Access monitoring dashboards
5. Proceed to service-specific documentation
