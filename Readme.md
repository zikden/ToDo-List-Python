# Personal Dashboard — Платформа для управления задачами и продуктивности

**Personal Dashboard** — это комплексная платформа для управления задачами, трекинга привычек, финансового планирования и контроля инвестиций. Проект ориентирован как на индивидуальных пользователей, так и на команды, предлагая гибкий инструмент для повышения продуктивности и контроля над различными аспектами жизни.

---

## 📌 Основные цели проекта

Создать единую платформу для управления личной продуктивностью:
- **ToDo список** с календарём (без привязки к часам)
- **Заметки** в стиле Obsidian с синхронизацией с облаками
- **Трекер привычек** для формирования полезных привычек
- **Инвестиционный портфель** для контроля инвестиций
- **Учёт расходов и доходов** для финансового планирования

---

## 🎯 Non-Functional Requirements

| Параметр | Требование | Обоснование |
|----------|------------|-------------|
| **Доступность** | 99.9% | Допустимый downtime ~8.76 часов/год |
| **Latency** | P95 < 200ms при 1000 RPS | Комфортный пользовательский опыт |
| **Масштабирование** | Горизонтальное для всех сервисов | Обработка роста нагрузки |
| **Деплой** | Zero-downtime | Непрерывная работа сервиса |
| **RTO** | < 4 часов | Быстрое восстановление после сбоев |
| **RPO** | < 15 минут | Минимальная потеря данных |

---

## 🔒 Security требования

- **JWT с асимметричным шифрованием** (RS256) для аутентификации
- **Rate limiting** на Gateway (алгоритм token bucket)
- **Валидация всех входных данных** на уровне каждого сервиса
- **HTTPS** для всех внешних коммуникаций
- **Изолированные сети** для внутренней коммуникации микросервисов

---

## 🏗️ Архитектура проекта

Проект построен на **микросервисной архитектуре** с единым Gateway. Каждый сервис отвечает за отдельный блок функционала и использует оптимальный стек технологий. Все сервисы логируют данные в Kafka, что позволяет вести централизованное отслеживание событий и ошибок, с визуализацией в Grafana.

### Коммуникационная схема

```
┌─────────────┐
│   React     │
│  Frontend   │
└──────┬──────┘
       │ HTTPS
┌──────▼──────┐
│   Gateway   │ ← Go + gRPC gateway + JWT валидация
│     (Go)    │ ← Rate limiting + Circuit breaker
└──────┬──────┘
       │
┌──────┴──────────────────────────────────────┐
│              │                              │
│         gRPC │                         REST │
│              │                              │
┌────▼────┐ ┌────▼────┐ ┌────▼────┐   ┌────▼────┐
│  Auth   │ │  ToDo   │ │  Notes  │   │ Habits  │
│  (Go)   │ │(FastAPI)│ │(FastAPI)│   │(FastAPI)│
└────┬────┘ └────┬────┘ └────┬────┘   └────┬────┘
     │           │           │              │
     └───────────┴───────────┴──────────────┘
                         │
              ┌──────────┴──────────┐
              │                     │
         ┌────▼────┐          ┌────▼────┐
         │RabbitMQ │          │  Kafka  │
         │         │          │         │
         │Бизнес   │          │Логи и   │
         │ивенты   │          │метрики  │
         └─────────┘          └─────────┘
```

### Trade-offs и компромиссы

**Почему два брокера сообщений?**
- **RabbitMQ** для бизнес-ивентов: гарантии доставки, acknowledgments, сложные routing правила
- **Kafka** для логов и метрик: высокая пропускная способность, long-term retention, replay capability

**Почему DDD для Python сервисов?**
- Сложная бизнес-логика в заметках (связи, теги, синхронизация)
- Трекер привычек требует чёткой модели агрегатов и событий
- Позволяет легко добавлять новые фичи без нарушения существующей логики

**Технический долг (на будущее):**
- Возможно объединить RabbitMQ и Kafka в один брокер при росте инфраструктуры
- Flutter WebView обёртка может быть заменена на нативный UI при необходимости производительности
### Технологический стек

| Компонент | Технология | Причина выбора |
|-----------|------------|----------------|
| **Gateway** | Go 1.21+ | Производительность, поддержка gRPC, обучение новому языку |
| **Auth Service** | Go + gRPC + Protobuf | Высокая безопасность, бинарный протокол, производительность |
| **Бизнес-сервисы** | Python 3.12 + FastAPI | Быстрая разработка, DDD, богатая экосистема, async support |
| **Реляционная БД** | PostgreSQL 15 | Надёжность, JSONB, ACID, сложные запросы |
| **NoSQL** | MongoDB 6 | Гибкая схема для заметок, документоориентированность |
| **Кэш** | Redis 7 | Скорость, rate limiting, сессии, pub/sub |
| **Брокер ивентов** | RabbitMQ 3.12 | Надёжность, подтверждения доставки, сложные routing |
| **Логи и метрики** | Kafka + Prometheus | Высокая пропускная способность, retention, replay |
| **Мониторинг** | Grafana + Loki | Визуализация логов и метрик в одном месте |
| **Фронтенд** | React 18 + TypeScript | UI библиотека №1, типизация, большая экосистема |
| **State Management** | Zustand + TanStack Query | Лёгкость, simplicity, серверный кэш |
| **Мобильное приложение** | Flutter 3.16 | WebView + нативные возможности, кроссплатформенность |

### DDD архитектура для Python сервисов

Каждый Python микросервис построен по **Domain-Driven Design** для обеспечения чистой бизнес-логики и лёгкости расширения:

```
service/
├── domain/               # Чистая бизнес-логика (никаких внешних зависимостей)
│   ├── entities/         # Сущности с ID (Task, Note, Habit)
│   ├── value_objects/    # Неизменяемые объекты (Email, DueDate, Priority)
│   ├── aggregates/       # Корни агрегатов (Task с подзадачами)
│   ├── events/           # Доменные события (TaskCreated, NoteSynced)
│   └── repositories/     # Абстракции (интерфейсы)
├── application/          # Use cases
│   ├── commands/         # Команды (CreateTask, DeleteNote)
│   ├── queries/          # Запросы (GetCalendar, SearchNotes)
│   └── handlers/         # Обработчики
├── infrastructure/       # Технические детали
│   ├── db/               # Реализации репозиториев (SQLAlchemy, Motor)
│   ├── messaging/        # RabbitMQ, Kafka клиенты
│   └── api/              # FastAPI роутеры
├── interfaces/           # Входные адаптеры
│   ├── rest/             # REST эндпоинты
│   └── consumers/        # RabbitMQ консьюмеры
└── shared/               # Общие утилиты
    ├── exceptions/       # Кастомные исключения
    ├── config/           # Конфигурация
    └── logger/           # Структурированное логирование
```

**Принципы DDD:**
- **Domain слой** не зависит от внешних библиотек (только чистая бизнес-логика)
- **Application слой** оркеструет use cases без знаний об инфраструктуре
- **Infrastructure слой** реализует интерфейсы из domain
- **Interfaces слой** адаптирует внешние запросы к application
---

## 📋 Микросервисы

### 1️⃣ Сервис авторизации (Auth Service)

**Responsibility:**
Сервис обеспечивает регистрацию, аутентификацию и авторизацию пользователей, а также управление ролями и токенами доступа.

**Технологический стек:**
- Язык: **Go** (производительность, безопасность)
- База данных: **PostgreSQL** (ACID, надёжность)
- Коммуникация: **gRPC + Protobuf** (бинарный протокол)
- Логи: **Kafka**

**Функционал:**
- Регистрация и логин пользователей
- Управление ролями и разрешениями (RBAC)
- JWT-аутентификация (RS256)
- Обновление и отзыв токенов
- Password hashing (bcrypt/argon2)

**Ожидаемый результат:**
- Безопасное хранение паролей
- Выдача access + refresh токенов
- Валидация и верификация JWT
- Rate limiting на login/register

---

### 2️⃣ Планировщик задач (Planer Service)

**Responsibility:**
Главный сервис для работы с задачами, заметками, календарем и планированием событий.

**Технологический стек:**
- Язык: **Python 3.12**
- Фреймворк: **FastAPI** (async, автогенерация OpenAPI)
- БД: **MongoDB** (гибкая схема для заметок, Markdown контент)
- ORM: **Motor** (async MongoDB driver)
- Сборка: **Poetry**
- Логи: **Kafka**

**Функционал:**
- Создание, редактирование и удаление задач
- Преобразование заметок в задачи
- Календарный вид задач и мероприятий (без time slots)
- Фильтры и сортировка задач по срокам, проектам, тегам
- Напоминания и уведомления
- Markdown редактор для заметок
- Связи между заметками (backlinks как в Obsidian)

**Domain модели:**
- Entities: `Task`, `Note`, `Project`, `Tag`
- Value Objects: `DueDate`, `Priority`, `TaskStatus`, `MarkdownContent`
- Aggregates: `Task` (с подзадачами), `Note` (с ссылками)
- Events: `TaskCreated`, `TaskCompleted`, `NoteSynced`

**Ожидаемый результат:**
- CRUD для задач и заметок
- Календарный вид (месяц/неделя/день)
- Markdown рендеринг и редактирование
- Связи между заметками
- Публикация событий в RabbitMQ

---

### 3️⃣ Трекер привычек (Habits Tracker Service)

**Responsibility:**
Сервис для формирования полезных привычек и контроля за отказом от негативных.

**Технологический стек:**
- Язык: **Python 3.12**
- Фреймворк: **FastAPI**
- ORM: **SQLAlchemy** (async)
- БД: **PostgreSQL** (реляционные данные, статистика)
- Сборка: **Poetry**
- Логи: **Kafka**

**Функционал:**
- Создание привычек (положительных и отрицательных)
- Визуальное отслеживание прогресса (streaks, heatmaps)
- Напоминания и мотивационные уведомления
- Статистика по привычкам (графики выполнения)
- Категоризация привычек
- Цели и метрики прогресса

**Domain модели:**
- Entities: `Habit`, `HabitLog`, `Category`
- Value Objects: `Frequency`, `Streak`, `HabitType` (positive/negative)
- Aggregates: `Habit` (с логами выполнения)
- Events: `HabitCreated`, `HabitLogged`, `StreakCompleted`

**Ожидаемый результат:**
- CRUD для привычек
- Логирование выполнения
- Подсчёт streaks и статистики
- Визуализация прогресса
- Напоминания через RabbitMQ

---

### 4️⃣ Отслеживание финансов (Finance Tracker Service)

**Responsibility:**
Сервис для учета расходов и доходов с возможностью интеграции с банками.

**Технологический стек:**
- Язык: **Python 3.12**
- Фреймворк: **FastAPI**
- ORM: **SQLAlchemy** (async)
- БД: **PostgreSQL** (транзакции, аналитика)
- Сборка: **Poetry**
- Логи: **Kafka**

**Функционал:**
- Добавление доходов и расходов вручную
- Импорт данных из банков (интеграция с российскими и зарубежными банками)
- Категории расходов и доходов
- Визуализация статистики (графики, диаграммы)
- Бюджеты и лимы расходов
- Экспорт отчётов (CSV, PDF)

**Domain модели:**
- Entities: `Transaction`, `Category`, `Budget`, `BankAccount`
- Value Objects: `Money`, `Currency`, `TransactionType`, `DateRange`
- Aggregates: `Transaction` (с категориями)
- Events: `TransactionCreated`, `BudgetExceeded`, `BankSynced`

**Ожидаемый результат:**
- CRUD для транзакций
- Категоризация расходов/доходов
- Статистика и визуализация
- Интеграция с банками (API)
- Бюджетирование и алерты

---

### 5️⃣ Контроль инвестиций (Investments Service)

**Responsibility:**
Сервис помогает пользователю планировать и контролировать инвестиции с уведомлениями о возможностях вложений.

**Технологический стек:**
- Язык: **Python 3.12**
- Фреймворк: **FastAPI**
- ORM: **SQLAlchemy** (async)
- БД: **PostgreSQL** (транзакции, временные ряды)
- Сборка: **Poetry**
- Логи: **Kafka**

**Функционал:**
- Отслеживание текущих инвестиций (акции, облигации, фонды)
- Push-уведомления для откладывания средств на инвестиции
- Рекомендации по облигациям и акциям
- AI-подсказки по покупке акций на основе новостей и форумов (перспектива)
- Портфельная аналитика и диверсификация
- Отслеживание дивидендов и прибыли

**Domain модели:**
- Entities: `Investment`, `Portfolio`, `Stock`, `Dividend`
- Value Objects: `ShareCount`, `PurchasePrice`, `InvestmentType`, `ROI`
- Aggregates: `Portfolio` (с инвестициями)
- Events: `InvestmentAdded`, `DividendReceived`, `RecommendationGenerated`

**Ожидаемый результат:**
- CRUD для инвестиций
- Портфельный трекинг
- Рекомендательная система (базовая)
- Уведомления о возможностях
- Аналитика портфеля

---

## 📦 Общая инфраструктура

### Брокеры сообщений

**RabbitMQ (Бизнес-ивенты):**
- Обмен событиями между сервисами (TaskCreated, HabitLogged, etc.)
- Гарантии доставки с acknowledgments
- Dead letter queues для обработки ошибок
- Routing через exchanges и binding keys

**Kafka (Логи и метрики):**
- Централизованное логирование всех сервисов
- Метрики производительности (latency, error rates)
- Long-term retention для аудита
- Потребление Grafana Loki для визуализации

### Мониторинг и Observability

**Prometheus:**
- Метрики: request rate, error rate, latency (P50, P95, P99)
- Business metrics: active users, tasks created, habits completed
- Custom metrics per service

**Grafana Dashboards:**
- Overview: health status всех сервисов
- Per-service: latency, throughput, error rates
- Infrastructure: CPU, memory, disk, network
- Business: user activity, feature usage

**Алерты:**
- Service down / unhealthy
- High error rate (>5%)
- High latency (P95 > 500ms)
- Disk space low (<20%)
- Database connection pool exhausted

### Логирование

**Формат:** JSON structured logging
**Уровни:** DEBUG, INFO, WARNING, ERROR, CRITICAL
**Поля:** timestamp, level, service, request_id, user_id, message, duration_ms

### CI/CD Pipeline

**GitHub Actions:**
- Unit тесты при каждом push
- Integration тесты с testcontainers
- Build Docker образов
- Push в container registry
- Deploy на staging/production

---

## 🖥️ Фронтенд и мобильное приложение

### Frontend (React 18 + TypeScript)

**Структура:**
- Pages: основные экраны (Dashboard, Calendar, Notes, Habits, Finance, Investments)
- Components: переиспользуемые UI элементы
- Services: API интеграция (axios interceptors, JWT refresh)
- Stores: Zustand для client state, TanStack Query для server state

**Ключевые особенности:**
- Кастомный календарь (FullCalendar без time slots)
- Markdown редактор (CodeMirror)
- Графики и визуализация (Recharts/Chart.js)
- Responsive дизайн

### Mobile (Flutter 3.16)

**Подход:** WebView обёртка с нативными возможностями
**Функции:**
- JWT безопасное хранение (Keychain/Keystore)
- Push уведомления
- Offline режим с локальной БД (SQLite)
- Biometric auth (Face ID, Fingerprint)

---

## 🧪 Тестирование

**Стратегия:**
- **Unit тесты:** domain слой (entities, value objects, handlers)
- **Интеграционные тесты:** testcontainers для БД и брокеров
- **E2E тесты:** Playwright для критических user flows
- **Нагрузочное тестирование:** Locust (1000 RPS, P95 < 200ms)

**Покрытие:**
- Domain слой: >90%
- Application слой: >80%
- Infrastructure: >70%

---

## 🚀 Деплой

### Требования к серверу (Production)

**Минимальные:**
- CPU: 4 cores
- RAM: 8 GB
- Disk: 50 GB SSD
- OS: Ubuntu 22.04 LTS

**Рекомендуемые:**
- CPU: 8 cores
- RAM: 16 GB
- Disk: 100 GB SSD
- Load balancer + multiple instances

### SSL и безопасность

- Let's Encrypt для SSL сертификатов
- Auto-renewal через certbot
- HSTS headers
- CORS конфигурация

### Бэкапы и восстановление

**PostgreSQL:**
- Daily full backup (pg_dump)
- WAL archiving для point-in-time recovery
-Retention: 7 дней

**MongoDB:**
- Daily mongodump
- Oplog для incremental backup
- Retention: 7 дней

**Rollback стратегия:**
- Blue-green deployment
- Автоматический rollback при health check failure
- Manual rollback через CI/CD pipeline

### Disaster Recovery

- RTO: < 4 часов
- RPO: < 15 минут
- Multi-region backup (опционально)
- Runbook для восстановления

---

## 📚 Структура документации

Проект включает детальную документацию для каждого компонента:

| Файл | Описание |
|------|----------|
| `00-project-overview.md` | Общий обзор проекта, архитектура, NFR |
| `01-infrastructure.md` | Docker, Kafka, RabbitMQ, Prometheus, Grafana |
| `02-auth-service.md` | Auth Service (Go + gRPC) |
| `03-planer-service.md` | Planer Service (Python + FastAPI + MongoDB) |
| `04-habits-service.md` | Habits Tracker Service (Python + FastAPI) |
| `05-finance-service.md` | Finance Tracker Service (Python + FastAPI) |
| `06-investments-service.md` | Investments Service (Python + FastAPI) |
| `07-notes-service.md` | Notes Service (Python + FastAPI + MongoDB) |
| `08-gateway.md` | Gateway (Go + gRPC + JWT) |
| `09-frontend-react.md` | React Frontend (TypeScript + Zustand) |
| `10-mobile-flutter.md` | Mobile App (Flutter WebView) |
| `11-testing-strategy.md` | Testing (Unit, Integration, E2E, Load) |
| `12-deployment.md` | Deployment (Docker, SSL, Backups, Rollback) |

---

## 🎯 Ожидаемый результат

Эта документация позволяет **джуниор-разработчику**:
1. ✅ Понять общую архитектуру за 30 минут
2. ✅ Начать разрабатывать любой сервис, следуя пошаговым инструкциям
3. ✅ Запустить всё окружение локально одной командой (`docker-compose up`)
4. ✅ Написать тесты, используя предоставленные паттерны
5. ✅ Задеплоить в production, следуя чек-листу

---

## 🚀 Планы по развитию

### Краткосрочные (1-3 месяца)
- [ ] Базовая реализация Auth Service
- [ ] CRUD для Planer Service
- [ ] Интеграция с российскими банками для Finance Tracker

### Среднесрочные (3-6 месяцев)
- [ ] AI-подсказки и автоматизация планирования задач
- [ ] Расширенная аналитика и визуализация привычек
- [ ] Мобильное приложение (Flutter WebView)

### Долгосрочные (6-12 месяцев)
- [ ] Интеграция с иностранными банками
- [ ] AI рекомендации по инвестициям
- [ ] Нативное мобильное приложение (опционально)
- [ ] Team collaboration features

---

## 🤝 Contributing

Для начала разработки:
1. Clone репозиторий
2. Установите Docker и Docker Compose
3. Следуйте инструкции в `doc/` директории
4. Запустите `docker-compose up` для локального окружения

---

## 📝 License

[Указать лицензию]

---

**Personal Dashboard** — ваш комплексный инструмент для повышения продуктивности и контроля над всеми аспектами жизни.
