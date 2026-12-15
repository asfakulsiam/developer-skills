# Architecture and reliability standard

Load this file when a task designs, audits or changes system structure: modules, jobs, webhooks, retries, timeouts, health checks, deploys, backups. SKILL.md §8 holds the binding summary; this file holds the full standard. Source: universalsystemdesign.md (all 24 sections and the final principle, wording kept) plus masterResource.md §12 (pattern contract and roadmap).

Default architecture: modular monolith (SKILL.md §4.2 C3). The five distributed patterns in the last part of this file are tools for a proven need, not a default.

Purpose: A reusable architecture and engineering standard for building secure, scalable, maintainable and reliable websites and web applications.

Scope: Applicable to SaaS platforms, marketplaces, healthcare platforms, e-commerce websites, booking systems, dashboards, content platforms, and other web applications.

---

## 1. Architecture Principles

Every project should follow these principles:

- Keep the architecture simple and maintainable.
- Separate business logic from UI and infrastructure.
- Make important operations reliable and recoverable.
- Protect data consistency.
- Design for failure, not just successful execution.
- Use asynchronous processing when appropriate.
- Avoid unnecessary dependencies and infrastructure.
- Prefer incremental improvements over premature complexity.

### 1.1 Modular Monolith (Default Architecture)

Start with a modular monolith unless the project has a proven reason to use distributed services.

A modular monolith means:

- One primary application.
- Clearly separated business modules.
- Defined module responsibilities.
- Controlled communication between modules.
- Shared infrastructure where appropriate.
- Independent internal development boundaries.

Example structure:

```
src/
├── app/
│   ├── api/
│   ├── (public)/
│   ├── (dashboard)/
│   └── (admin)/
│
├── modules/
│   ├── auth/
│   ├── users/
│   ├── payments/
│   ├── notifications/
│   ├── bookings/
│   └── administration/
│
├── server/
│   ├── database/
│   ├── integrations/
│   ├── jobs/
│   ├── queues/
│   ├── security/
│   └── monitoring/
│
├── shared/
│   ├── types/
│   ├── schemas/
│   ├── constants/
│   └── utilities/
│
└── components/
```

Adapt the structure to the framework and project's size. Do not create empty modules just to follow this template.

### 1.2 Microservices (When Necessary)

Use microservices only when there is a genuine need for:

- Independent deployment.
- Independent scaling.
- Separate team ownership.
- Different infrastructure requirements.
- Strong isolation between critical workloads.

Each service should own its responsibilities and data boundaries.

Do not split a working monolith simply because microservices are popular.

---

## 2. Communication Architecture

### 2.1 Synchronous Communication

Use direct API or internal module calls when an immediate response is required.

Examples:

- Authentication.
- User profile updates.
- Booking availability.
- Payment validation.
- Dashboard data.

### 2.2 Event-Driven Architecture

Use events when work can happen asynchronously.

Examples:

- User registered.
- Payment completed.
- Appointment booked.
- Order shipped.
- Email delivery requested.
- Subscription expired.

Typical flow:

```
User Action
    ↓
Application
    ↓
Database Transaction
    ↓
Event / Outbox Record
    ↓
Background Worker
    ↓
External Service
```

Use an outbox pattern when an important database change must reliably trigger asynchronous work. The business change and outbox record should be committed together.

Events should be durable, identifiable and safe to process more than once.

---

## 3. Data Architecture

### 3.1 Database Design

- Use a suitable database for the application's data model.
- Define clear ownership of data.
- Use indexes for frequently queried fields.
- Enforce unique constraints where necessary.
- Validate data at application boundaries.
- Use database transactions for related changes that must succeed or fail together.
- Avoid unnecessary database queries.
- Use pagination for large datasets.

### 3.2 Data Consistency

Use strong consistency for operations that require it, such as:

- Payments.
- Inventory.
- Booking capacity.
- Financial records.
- Account balances.

Use eventual consistency where delayed updates are acceptable, such as:

- Analytics.
- Search indexing.
- Notification delivery.
- Reporting.

### 3.3 CQRS

Command Query Responsibility Segregation separates write operations from read operations.

Use it selectively when:

- Read and write workloads differ significantly.
- Complex reporting affects normal application performance.
- Read models need independent optimization.

Do not introduce separate databases or full CQRS infrastructure without a measurable benefit.

---

## 4. Distributed Transactions and Saga

A normal database transaction cannot automatically cover unrelated external services.

Use a Saga pattern when a business workflow spans multiple independent systems.

Example:

```
Create Booking
    ↓
Reserve Capacity
    ↓
Process Payment
    ↓
Create External Meeting
    ↓
Send Confirmation
```

If a later step fails, execute an appropriate compensating action.

Examples:

- Payment succeeded but booking failed → initiate refund.
- Booking succeeded but meeting creation failed → retry meeting creation.
- Notification failed → retain it for retry.
- Cancellation succeeded but external cleanup failed → schedule cleanup.

Every important multi-step workflow should define:

- Its successful completion state.
- Failure states.
- Retry policy.
- Compensation actions.
- Manual recovery procedure.

---

## 5. Queue and Background Job Architecture

Background jobs should handle operations that do not need to block user requests.

Examples:

- Email and SMS delivery.
- Payment reconciliation.
- Scheduled reminders.
- Report generation.
- File processing.
- Data cleanup.
- External API synchronization.

A reliable job system should support:

- Persistent job storage.
- Unique job identifiers.
- Idempotency.
- Retry limits.
- Exponential backoff.
- Job leases or locking.
- Dead-letter states.
- Manual retry where safe.
- Execution logs.
- Monitoring and alerting.

Example lifecycle:

```
PENDING
   ↓
PROCESSING
   ├── SUCCESS → COMPLETED
   ├── RETRYABLE FAILURE → RETRYING
   └── RETRIES EXHAUSTED → FAILED / DEAD LETTER
```

Do not rely exclusively on in-memory jobs for important business operations.

---

## 6. Idempotency

Idempotency means repeating the same operation does not create duplicate effects.

Apply it to:

- Payment processing.
- Booking creation.
- Webhook handling.
- Notification delivery.
- Order creation.
- Subscription changes.
- Background jobs.

Use stable idempotency keys and database-level uniqueness where possible.

Example:

```
payment:{orderId}
booking:{userId}:{requestId}
notification:{eventId}:{channel}
webhook:{provider}:{eventId}
```

A repeated request should return or preserve the original result rather than creating another operation.

---

## 7. Retry and Failure Handling

Not every failure should be retried.

Classify failures into:

#### Retryable

- Network failures.
- Request timeouts.
- Temporary provider outages.
- HTTP 429.
- HTTP 5xx.

#### Non-retryable

- Invalid input.
- Permission denied.
- Invalid recipient.
- Unsupported operation.
- Permanent validation errors.

Use bounded retries with exponential backoff and jitter.

Example:

```
Attempt 1 → Immediately
Attempt 2 → 1 minute
Attempt 3 → 5 minutes
Attempt 4 → 15 minutes
Attempt 5 → 60 minutes
Then → Dead Letter
```

Adjust retry intervals and attempt limits according to the operation.

Never retry indefinitely.

---

## 8. Circuit Breaker Pattern

A circuit breaker protects the application from repeatedly calling an unhealthy external service.

Three states:

- CLOSED: Requests are allowed.
- OPEN: Requests are temporarily blocked.
- HALF-OPEN: A limited test request checks recovery.

Use it for services such as:

- Email providers.
- Payment providers.
- Video providers.
- SMS providers.
- External APIs.

Define:

- Failure thresholds.
- Open duration.
- Recovery behavior.
- Failure classification.
- Monitoring visibility.

Do not count ordinary validation errors as provider outages.

---

## 9. Timeout Management

Every external network request should have a defined timeout.

Examples:

| Operation | Example timeout |
|---|---|
| General API request | 10 seconds |
| Email provider | 10 seconds |
| SMS provider | 15 seconds |
| Payment provider | 20 seconds |
| File storage | 10 seconds |
| Health check | 3 seconds |

These are starting points, not universal requirements.

Also define:

- Connection timeout.
- Overall request timeout.
- Retry budget.
- Cancellation behavior.

A timeout must not leave business operations in an inconsistent state.

---

## 10. Webhook Architecture

Treat every external webhook as untrusted input.

A reliable webhook handler should:

1. Verify the provider signature.
2. Validate the payload.
3. Identify the provider event ID.
4. Persist the event.
5. Detect duplicates.
6. Process the event safely.
7. Record the processing result.
8. Retry eligible failures.
9. Log permanent failures.

Recommended event states:

```
RECEIVED
   ↓
PROCESSING
   ├── PROCESSED
   ├── FAILED
   └── RETRYING
```

Do not mark an event as permanently handled before its processing succeeds.

Use provider-specific retry policies and retain enough information to investigate failures.

---

## 11. Post-Commit Recovery

Any important operation performed after a database transaction commits needs a recovery strategy.

Examples:

- Sending a booking confirmation.
- Creating an external meeting.
- Publishing an order.
- Sending cancellation notifications.
- Updating another external system.

Recommended flow:

```
Database Transaction
    ↓
Commit Successful
    ↓
Post-Commit Action
    ↓
Success → Complete
    ↓
Failure → Persist Failure
    ↓
Repair Worker
    ↓
Retry Safely
```

Important rule:

A successful database operation must not silently lose its required follow-up actions.

Use an outbox or durable repair queue for important post-commit work.

---

## 12. Security Architecture

Security must be designed into every layer.

#### Authentication

- Secure password handling.
- Secure session management.
- Session expiration and revocation.
- Multi-factor authentication where appropriate.
- Protection against credential stuffing.

#### Authorization

- Role-based or attribute-based access control.
- Server-side permission checks.
- Resource ownership validation.
- Tenant isolation for multi-tenant applications.
- Least-privilege access.

#### API Security

- Input validation.
- Output sanitization.
- Rate limiting.
- CSRF protection where applicable.
- CORS restrictions.
- Request size limits.
- Secure error responses.

#### Infrastructure Security

- HTTPS everywhere.
- Secure HTTP headers.
- Secrets stored outside source code.
- No credentials committed to Git.
- Database access restrictions.
- Regular dependency updates.
- File upload validation.
- Protection against injection and SSRF.

Never rely on frontend checks as the only security boundary.

---

## 13. Rate Limiting and Abuse Protection

Apply rate limits to sensitive and expensive endpoints.

Examples:

- Login.
- Registration.
- OTP verification.
- Password reset.
- Search.
- Booking.
- Payment.
- File uploads.
- Public forms.
- Expensive AI or external API operations.

Use a shared, persistent rate limiter when the application runs across multiple instances.

Consider:

- IP address.
- Account identity.
- Endpoint.
- Time window.
- Risk level.

Return appropriate rate-limit responses and avoid exposing internal security details.

---

## 14. Monitoring and Observability

A production website should make failures visible.

#### Logging

Record:

- Request identifiers.
- Relevant user or resource identifiers.
- Operation name.
- Error details.
- External provider.
- Retry attempts.
- Processing status.
- Execution duration.

Never log passwords, authentication tokens, private keys, or sensitive personal data.

#### Metrics

Monitor:

- Request latency.
- Error rates.
- Database availability.
- Queue depth.
- Failed jobs.
- Webhook failures.
- External provider health.
- Background job execution.
- Payment failures.

#### Health Endpoints

Provide separate health checks:

```
/api/health
/api/health/ready
/api/health/jobs
```

Their responsibilities:

- "/health": Basic application and critical infrastructure health.
- "/health/ready": Whether the application can accept traffic.
- "/health/jobs": Whether scheduled jobs and background processing are functioning.

Do not expose secrets, internal stack traces, or sensitive infrastructure information publicly.

#### Alerting

Alert on:

- Application downtime.
- Database failures.
- Repeated job failures.
- Stopped scheduled jobs.
- Queue backlogs.
- Prolonged provider outages.
- Backup failures.

Use an independent monitoring service where possible.

---

## 15. Scheduled Jobs and Cron

Scheduled tasks should be reliable and observable.

Examples:

- Subscription expiration.
- Appointment reminders.
- Unpaid order expiration.
- Cleanup.
- Database maintenance.
- Reconciliation.
- Notification dispatch.

Requirements:

- Authentication for protected cron endpoints.
- Idempotent execution.
- Duplicate-run protection.
- Execution timeout.
- Heartbeat recording.
- Failure logging.
- Independent task failure handling.
- Monitoring for missed executions.

A failure in one independent task should not prevent unrelated tasks from running.

---

## 16. Backup and Disaster Recovery

Every production application should have a backup and recovery strategy.

Define:

- Backup frequency.
- Retention period.
- Storage location.
- Backup encryption.
- Access permissions.
- Restore procedure.
- Recovery Point Objective (RPO).
- Recovery Time Objective (RTO).

Important:

A successful backup job does not prove that the backup is restorable.

Test restoration periodically.

For critical applications, maintain a rollback strategy for deployments and database migrations.

---

## 17. API and Application Design

Use consistent API conventions.

- Clear endpoint naming.
- Consistent response structures.
- Proper HTTP status codes.
- Request validation.
- Pagination.
- Filtering and sorting.
- API versioning when necessary.
- Centralized error handling.
- Authentication and authorization.
- Request size and execution limits.

Keep business logic out of route handlers when it becomes substantial.

Use shared validation schemas where appropriate.

---

## 18. Testing Strategy

Test business behavior, failure cases, and recovery, not only successful requests.

#### Unit Tests

- Business rules.
- Validation.
- Calculations.
- Permission logic.

#### Integration Tests

- Database operations.
- Transactions.
- Authentication.
- Payment integrations.
- Webhook processing.

#### End-to-End Tests

- Registration.
- Login.
- Core user workflows.
- Payment and booking.
- Admin operations.

#### Reliability Tests

- Provider timeout.
- Database failure.
- Duplicate webhook.
- Duplicate job execution.
- Retry exhaustion.
- Circuit breaker opening and recovery.
- Partial workflow failure.
- Post-commit recovery.
- Backup restoration.

Before releasing a critical change, verify both the failure path and the successful recovery path.

---

## 19. Deployment and Release Management

Every project should have a controlled release process.

Recommended environments:

```
Development
    ↓
Testing / Preview
    ↓
Production
```

Requirements:

- Automated type checks.
- Linting and formatting.
- Automated tests.
- Build verification.
- Environment variable validation.
- Database migration review.
- Deployment health checks.
- Rollback strategy.

Do not automatically deploy unreviewed changes to production.

Database migrations must be compatible with the application versions that may run during deployment and rollback.

---

## 20. Performance and Scalability

Optimize based on actual bottlenecks.

Consider:

- Database indexing.
- Query optimization.
- Caching.
- Pagination.
- CDN delivery.
- Image optimization.
- Lazy loading.
- Code splitting.
- Background processing.
- Connection pooling.
- Horizontal scaling where necessary.

Do not introduce caching without defining:

- Cache invalidation.
- Expiration.
- Consistency requirements.
- Failure behavior.

Avoid premature optimization.

---

## 21. Architecture Decision Rules

Use the simplest pattern that solves the actual problem.

| Pattern | Use when |
|---|---|
| Modular monolith | Default for most applications |
| Microservices | Independent deployment or scaling is necessary |
| Event-driven architecture | Work can happen asynchronously |
| Outbox pattern | Database changes must reliably trigger events |
| CQRS | Read and write workloads need different models |
| Saga | A workflow spans multiple independent systems |
| Circuit breaker | External services may become unavailable |
| Retry with backoff | Temporary failures are recoverable |
| Idempotency | Operations may execute more than once |
| Distributed queue | Background processing needs durable coordination |
| Caching | Repeated reads create measurable bottlenecks |
| Rate limiting | Endpoints need abuse or workload protection |

Not every project needs every pattern.

---

## 22. Universal Engineering Rules

These rules apply regardless of the technology stack.

1. Never trust client-side validation alone.
2. Never expose secrets in source code or responses.
3. Never allow duplicate payment or booking operations.
4. Never retry operations indefinitely.
5. Never silently discard important failed background work.
6. Never assume an external provider is always available.
7. Never perform important post-commit work without a recovery strategy.
8. Never allow one independent scheduled task to unnecessarily block another.
9. Never deploy without basic verification.
10. Never assume a backup works without testing restoration.
11. Never introduce complex infrastructure without a demonstrated need.
12. Never claim a feature is production-ready without verifying it.

---

## 23. Implementation Strategy for New Projects

Apply this standard progressively.

#### Phase 1: Foundation

- Architecture and module boundaries.
- Database design.
- Authentication and authorization.
- Input validation.
- API conventions.
- Security baseline.

#### Phase 2: Business Reliability

- Database transactions.
- Idempotency.
- Error handling.
- External API timeouts.
- Payment and webhook safety.

#### Phase 3: Background Processing

- Durable queues.
- Retry policies.
- Dead-letter handling.
- Scheduled jobs.
- Post-commit recovery.

#### Phase 4: Production Operations

- Structured logging.
- Health checks.
- Monitoring and alerting.
- Backups and restoration.
- Deployment and rollback procedures.

#### Phase 5: Scale and Optimization

- Performance measurement.
- Caching.
- Queue optimization.
- Database scaling.
- Selective CQRS or service extraction if justified.

---

## 24. Instructions for AI Development Agents

When applying this standard to an existing website:

1. Audit the repository before proposing changes.
2. Identify the current architecture, framework, database, hosting, integrations, authentication and deployment workflow.
3. Map existing features against this standard.
4. Identify actual implementation gaps rather than assuming missing functionality.
5. Classify findings by criticality and business impact.
6. Identify existing solutions that should be preserved.
7. Avoid duplicating existing infrastructure.
8. Recommend the smallest safe implementation.
9. Present the audit and implementation plan before making changes.
10. Implement only after approval.
11. Make focused, reviewable changes.
12. Add tests for new behavior and failure recovery.
13. Run relevant tests, type checks, linting and builds.
14. Document architecture decisions and operational requirements.
15. Report completed work, remaining gaps, and verification results.

Do not automatically implement every pattern in this document. The project determines which patterns are appropriate.

Do not rewrite a working application, introduce microservices, add a message broker, or purchase external services merely to satisfy this standard.

---

## Final principle

A good website architecture is not the architecture with the most patterns, services, or infrastructure.

It is an architecture where:

- Business operations are correct.
- Data remains consistent.
- Failures are contained.
- Important work can recover.
- Security is enforced.
- Performance is measurable.
- Deployment is controlled.
- The system can evolve without unnecessary complexity.

Build simple. Design for failure. Recover automatically. Scale when necessary.

---

## Pattern contract (masterResource.md §12)

The source catalog says every app should default to one of these five patterns. This skill keeps the modular monolith as the default (C3) and uses this table to choose a pattern once the need is proven.

| Pattern | What | When | Anti-pattern to avoid |
|---|---|---|---|
| Microservices | Independent deployable services, each owning a business capability and its DB | Team > 10, domains have different scaling needs | distributed monolith |
| Event-Driven | Service publishes an event; consumers react independently | Async workflows, fan-out, audit trails | synchronous chains |
| CQRS | Separate read model and write model | Read/write loads differ, complex read queries | one model for everything |
| Saga | Sequence of local transactions plus compensating actions | Multi-service workflows with failure paths | distributed 2PC |
| Circuit Breaker | CLOSED → OPEN → HALF-OPEN; fail fast on unhealthy dependency | Any remote call | infinite retries |

## System design roadmap (6 stages)

1. Internet basics: client-server, DNS, HTTP vs HTTPS, TCP vs UDP, REST vs GraphQL, 4xx vs 5xx.
2. Databases: SQL vs NoSQL, indexing, ACID vs BASE, replication, sharding.
3. APIs and communication: request-response, REST, GraphQL, gRPC/Protobuf, WebSockets, message queues.
4. Caching: cache-aside, write-through vs write-back, TTL, invalidation, Redis, CDN.
5. Scaling and load balancing: vertical vs horizontal, LB algorithms, stateless vs stateful, read replicas, background workers, bottlenecks.
6. Auth and security: authn vs authz, sessions/cookies/JWT, OAuth 2.0/OIDC, hashing/salting, TLS, OWASP Top 10.
