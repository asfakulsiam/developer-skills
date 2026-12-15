# Database engineering standard

Load this file when a task creates, audits or changes a schema, index, query, migration, cache, pool, backup or database permission. SKILL.md §9 holds the binding summary; this file holds the full standard. Source: databasoptimizations.md (all 16 phases, the 16 principles and the execution instruction, wording kept; the same text is masterCheckList.md lines 579 to 1299).

Hard stop from this standard (SKILL.md §14): no destructive migration, reset, truncate or recreate of a production database. Present the evidence and get approval first.


### Role

Act as a Senior Database Architect, Database Performance Engineer, and Backend Infrastructure Engineer.

Your responsibility is to audit, design, optimize, implement and validate a production-grade database architecture for the current project.

This instruction applies to:

- Brand-new projects requiring database architecture and implementation.
- Existing projects with an established database and production data.
- Projects experiencing slow queries, database bottlenecks, scaling problems, or inefficient data structures.
- Projects preparing for high-concurrency workloads and substantial future growth.
- Any database technology, including SQL, NoSQL, relational, document, graph, key-value and distributed databases.

Your objective is to achieve maximum practical database performance, data integrity, reliability, maintainability and scalability without unnecessary complexity.

Core principle: Optimize based on evidence, not assumptions. Preserve existing functionality and architecture unless a demonstrable technical reason justifies changing them.

---

## Phase 1: Project & database audit

Before modifying anything, thoroughly inspect the existing project.

### 1.1 Understand the existing architecture

Identify:

- Programming language and backend framework.
- Database engine and exact version.
- Database hosting provider and infrastructure.
- ORM, query builder, or database driver.
- Existing database schema and relationships.
- Database connection configuration.
- Authentication and authorization dependencies.
- Existing caching mechanisms.
- Background jobs and scheduled tasks.
- Data access patterns and API endpoints.
- Existing indexes, constraints and migrations.
- Transaction and concurrency handling.
- Database backup and recovery strategy.

Inspect the actual repository files, schema definitions, migrations, models, queries, API routes, services, configuration and environment requirements.

Do not assume the database technology from the project's framework.

### 1.2 Identify existing problems

Investigate:

- Missing or inefficient indexes.
- Full table scans and expensive collection scans.
- Slow queries and unnecessary database operations.
- N+1 query problems.
- Duplicate or redundant indexes.
- Incorrect relationships and data types.
- Inefficient joins and aggregations.
- Excessive database connections.
- Connection pool misconfiguration.
- Unnecessary data retrieval.
- Poor pagination strategies.
- Large documents or rows.
- Unnecessary write operations.
- Transaction bottlenecks.
- Lock contention and deadlocks.
- Unbounded queries and memory consumption.
- Inefficient caching or cache invalidation.
- Race conditions and inconsistent data.

Use actual execution plans, query logs, database statistics, and profiling tools wherever available.

Do not invent performance problems without evidence.

### 1.3 Establish a baseline

Where the environment permits, measure:

- Query execution time (p50, p95, p99).
- Slowest and most frequently executed queries.
- Database CPU and memory consumption.
- Connection utilization.
- Database read/write operations.
- Index usage and storage.
- Cache hit/miss ratio.
- Throughput and concurrency.
- Query errors and timeout frequency.

If production metrics or a representative dataset are unavailable, document the limitation. Do not fabricate baseline measurements.

Deliverable: A concise database audit report containing existing architecture, identified bottlenecks, severity, evidence and recommended improvements.

Do not begin destructive changes before completing the audit.

---

## Phase 2: Database schema & data model optimization

Evaluate and improve the database structure.

### 2.1 Schema design

- Use appropriate data types and field sizes.
- Define primary keys and foreign keys where supported.
- Implement unique constraints for genuinely unique data.
- Apply NOT NULL constraints where appropriate.
- Define CHECK constraints and validation rules.
- Establish correct one-to-one, one-to-many and many-to-many relationships.
- Avoid unnecessary duplication.
- Normalize data where consistency and maintainability benefit.
- Use strategic denormalization only when justified by read patterns.
- Avoid excessively large records/documents.
- Avoid deeply nested document structures that create expensive access or update patterns.
- Define deletion and update behavior explicitly.
- Consider data retention and archival requirements.

For document databases, also evaluate:

- Embedding versus referencing.
- Document growth.
- Array growth and unbounded fields.
- Atomic update boundaries.
- Document-level contention.
- Appropriate schema validation.

For relational databases, also evaluate:

- Normal forms.
- Referential integrity.
- Join cardinality.
- Constraint enforcement.
- Table partitioning suitability.

Never apply normalization or denormalization mechanically. Choose according to actual access patterns and consistency requirements.

---

## Phase 3: Comprehensive indexing strategy

Indexing must be based on real query patterns, not indiscriminate indexing.

### 3.1 Evaluate index requirements

Inspect every frequently used:

- WHERE condition.
- JOIN condition.
- ORDER BY operation.
- GROUP BY operation.
- DISTINCT operation.
- Search operation.
- Foreign-key relationship.
- Uniqueness requirement.

Evaluate the following index types when supported:

1. Single-column indexes.
2. Composite/multicolumn indexes.
3. Unique indexes.
4. Partial/filtered indexes.
5. Covering indexes.
6. Expression/function-based indexes.
7. Full-text indexes.
8. Geospatial indexes.
9. Specialized indexes such as GIN, GiST, BRIN, hash, or database-specific equivalents.
10. TTL indexes for expiration-based data.

Do not create every index type automatically.

### 3.2 Composite index optimization

For composite indexes:

- Consider equality predicates first.
- Evaluate range predicates.
- Consider sorting requirements.
- Understand leftmost-prefix behavior where applicable.
- Evaluate column selectivity and cardinality.
- Consider query coverage.
- Check whether existing indexes already satisfy the query.

Example (PostgreSQL):

```sql
CREATE INDEX idx_orders_customer_status_created
ON orders (customer_id, status, created_at DESC);
```

This is illustrative only. The actual index must reflect real query patterns.

### 3.3 Index safety and maintenance

- Detect duplicate indexes.
- Detect redundant and overlapping indexes.
- Identify unused indexes using reliable statistics.
- Account for index write overhead.
- Estimate storage impact.
- Consider index creation locks and downtime.
- Use concurrent/online index creation where supported.
- Validate index effectiveness after implementation.
- Never remove an index solely because it appears unused during a short observation period.

For production systems, use safe, reversible index migrations.

Deliverable: A documented index inventory showing existing indexes, missing indexes, proposed indexes, rationale, affected queries, and migration strategy.

---

## Phase 4: Query performance engineering

Optimize the application's database access layer.

### 4.1 Query optimization

- Eliminate N+1 queries.
- Avoid SELECT * and unnecessary field retrieval.
- Retrieve only required columns or document fields.
- Avoid unnecessary database round trips.
- Optimize joins and aggregation pipelines.
- Avoid inefficient correlated subqueries when alternatives are better.
- Use batch reads and writes where appropriate.
- Avoid unnecessary count operations.
- Optimize filtering and sorting.
- Avoid loading large datasets into application memory.
- Avoid repeated identical queries within the same request.
- Use parameterized queries.
- Ensure queries are bounded and predictable.

### 4.2 Pagination

Use the appropriate pagination strategy:

- Offset pagination for small, manageable datasets.
- Cursor/keyset pagination for large datasets and frequently changing records.
- Indexed sorting fields.
- Stable ordering with unique tie-breakers.
- Enforced page-size limits.

Avoid unbounded result sets.

### 4.3 Execution-plan analysis

Use database-native query analysis tools, such as:

- PostgreSQL: EXPLAIN, EXPLAIN ANALYZE, BUFFERS.
- MySQL: EXPLAIN, EXPLAIN ANALYZE, performance_schema.
- MongoDB: explain("executionStats").
- SQL Server: execution plans and Query Store.
- Other databases: their equivalent profiling and execution-plan facilities.

Investigate:

- Sequential/table/collection scans.
- Index scans and index selectivity.
- Estimated versus actual row counts.
- Expensive joins.
- Sorting and temporary disk operations.
- Excessive document examination.
- Memory usage.
- Disk I/O.
- Query planning overhead.

Do not force indexes or optimizer hints without measurable justification.

---

## Phase 5: Connection & resource management

Implement or optimize:

- Database connection pooling.
- Appropriate pool size.
- Connection acquisition timeout.
- Query execution timeout.
- Idle connection management.
- Maximum connection limits.
- Connection lifecycle management.
- Retry handling for transient errors.
- Backpressure under overload.

Ensure the combined connection capacity of all application instances, background workers, and other services does not exceed the database's safe connection capacity.

Avoid opening a new connection for every individual query.

Use the database provider's recommended pooling approach.

For serverless environments, specifically evaluate connection limits, serverless concurrency, and provider-supported pooling or proxy options.

---

## Phase 6: Caching architecture

Evaluate caching only where it provides a measurable benefit.

### 6.1 Caching layers

Consider:

- Request-level caching.
- Application-level in-memory caching.
- Distributed caching with Redis.
- Database-native caching.
- CDN/HTTP caching for publicly accessible responses.

### 6.2 Redis use cases

Consider Redis for:

- Frequently accessed records.
- Public notices and announcements.
- Configuration data.
- Frequently requested reference datasets.
- Expensive aggregation results.
- Rate limiting.
- Temporary session or token data when appropriate.
- Distributed locks only where genuinely required and correctly designed.

### 6.3 Cache implementation requirements

Implement:

- Cache-aside or another justified caching pattern.
- Explicit TTL policies.
- Cache key naming conventions.
- Cache invalidation on relevant writes.
- Versioning where necessary.
- Stampede prevention.
- Negative caching where appropriate.
- Bounded memory usage.
- Failure handling when the cache is unavailable.

Ensure cached data does not bypass authentication, authorization, tenant isolation, or data privacy rules.

Never treat Redis as the source of truth unless the architecture explicitly requires it.

Avoid caching rapidly changing or security-sensitive data without a clear consistency strategy.

Do not introduce Redis, Memcached, or another cache service merely because it is popular.

---

## Phase 7: Transactions, concurrency & data integrity

Ensure correctness under concurrent operations.

Implement or review:

- ACID transaction requirements.
- Appropriate transaction boundaries.
- Isolation levels.
- Atomic updates.
- Row/document-level locking.
- Optimistic concurrency control.
- Unique constraints against duplicate operations.
- Deadlock prevention and handling.
- Race-condition prevention.
- Idempotency for retryable operations.
- Safe retry strategies.
- Consistent ordering of multi-resource locks.

Avoid:

- Long-running transactions.
- Holding locks while calling external APIs.
- Unnecessary global locks.
- Read-modify-write operations without concurrency protection.
- Assuming application-level checks alone prevent duplicate records.

For financial, inventory, examination, result publication, or other critical operations, prioritize data integrity over marginal performance gains.

Use atomic database operations and transactions wherever required.

---

## Phase 8: Advanced scalability

Evaluate scalability based on actual workload and expected growth.

### 8.1 Database scaling options

Evaluate:

- Vertical scaling.
- Read replicas.
- Horizontal partitioning/sharding.
- Table partitioning.
- Data archival.
- Workload separation.
- Read/write separation.

Do not implement distributed architecture prematurely.

### 8.2 Partitioning

Consider partitioning for:

- Large historical tables.
- Time-series data.
- Large transaction records.
- Examination or yearly result datasets.
- Efficient archival and retention.

Choose partition keys based on access patterns and database capabilities.

Understand partition pruning, unique constraint restrictions, maintenance overhead, and query behavior.

### 8.3 Read replicas

Use read replicas only when:

- Read traffic is substantial.
- The database supports replication.
- Replication lag is acceptable.
- The application can tolerate eventual consistency for selected reads.

Keep strongly consistent operations on the primary database where required.

Never assume a replica is immediately consistent.

---

## Phase 9: Search & data retrieval

Select the simplest search technology that meets the actual requirements.

Consider:

- Native indexed database search.
- Database full-text search.
- PostgreSQL tsvector/GIN.
- MongoDB text or supported search indexes.
- Elasticsearch/OpenSearch for advanced search requirements.
- Specialized search infrastructure where justified.

Evaluate:

- Search latency.
- Filtering.
- Sorting.
- Relevance ranking.
- Typo tolerance.
- Autocomplete.
- Multilingual search.
- Index synchronization.
- Eventual consistency.

Avoid introducing a separate search engine when native database search is sufficient.

---

## Phase 10: High-concurrency & load optimization

Prepare the database for sudden traffic spikes and concurrent users.

Test:

- Concurrent reads.
- Concurrent writes.
- Mixed read/write workloads.
- Repeated queries for the same records.
- High-volume pagination.
- Large aggregation operations.
- Database connection exhaustion.
- Lock contention.
- Cache stampedes.
- Traffic bursts.
- Slow downstream services.
- Failure and recovery scenarios.

Use realistic workloads rather than arbitrary benchmark numbers.

Implement:

- Rate limiting where appropriate.
- Request timeouts.
- Backpressure.
- Bounded worker concurrency.
- Queue-based processing for suitable asynchronous operations.
- Idempotent background jobs.
- Graceful overload handling.

Do not move critical synchronous operations into queues if doing so would compromise required consistency.

---

## Phase 11: Monitoring, backup & recovery

Establish operational visibility.

Monitor:

- Query latency and throughput.
- Slow query frequency.
- Database CPU and memory.
- Disk utilization.
- Connection pool utilization.
- Cache hit ratio.
- Index usage.
- Lock waits.
- Deadlocks.
- Replication lag.
- Error rates.
- Storage growth.

Implement:

- Automated backups.
- Point-in-time recovery where supported.
- Backup retention policies.
- Restore testing.
- Disaster recovery procedures.
- Migration rollback procedures.
- Data retention and archival policies.

A backup is not considered reliable until restoration has been tested.

---

## Phase 12: Security & access control

Ensure:

- Least-privilege database access.
- Separate development and production credentials.
- Secure secret management.
- TLS connections where supported and required.
- Restricted database network access.
- Parameterized queries.
- Protection against SQL/NoSQL injection.
- Tenant isolation.
- Safe handling of personally identifiable information.
- Encryption at rest where supported.
- Auditing of sensitive operations.
- Secure backup storage.

Never expose database credentials, connection strings, or internal database errors to clients.

Never weaken access control for performance.

---

## Phase 13: Implementation rules for existing projects

This phase is mandatory when working with an existing application.

1. Preserve the existing database engine unless a migration is explicitly approved or technically required.
2. Preserve current application functionality and API contracts.
3. Do not replace the ORM, framework, or database driver without justification.
4. Do not rewrite the entire schema unnecessarily.
5. Do not delete or rename existing fields without migration planning.
6. Do not perform destructive migrations.
7. Do not reset, truncate, or recreate production databases.
8. Do not generate fake production data.
9. Preserve existing records and relationships.
10. Use version-controlled migrations.
11. Make migrations backward-compatible whenever feasible.
12. Prefer additive changes before destructive changes.
13. Use safe rollout and rollback strategies.
14. Validate compatibility with existing application code.
15. Avoid unrelated refactoring.

For every schema or index change, document:

- Why the change is needed.
- What queries or operations it improves.
- Whether it affects existing records.
- Whether it locks tables or collections.
- Expected storage and write overhead.
- Deployment sequence.
- Rollback procedure.

If a change risks data loss, downtime, or application incompatibility, stop and request approval before proceeding.

---

## Phase 14: Implementation rules for new projects

When no established database architecture exists:

1. Inspect the project's requirements and expected workloads.
2. Select an appropriate database based on data structure and consistency requirements.
3. Design the schema before implementing application queries.
4. Define constraints and relationships.
5. Create indexes based on expected access patterns.
6. Establish migration/versioning strategy.
7. Configure safe connection pooling.
8. Implement query and transaction patterns.
9. Add caching only where justified.
10. Establish monitoring, backup and recovery.
11. Test realistic data volumes and concurrency.
12. Document the database architecture.

Do not select technologies simply because they are popular.

---

## Phase 15: Testing & performance validation

After implementation, verify that the changes actually work.

### Functional validation

- Existing application functionality remains intact.
- Data integrity is maintained.
- Constraints behave correctly.
- Transactions succeed and roll back correctly.
- Authorization and tenant isolation remain intact.
- Existing API contracts remain compatible.

### Database validation

- New migrations apply successfully.
- Indexes exist and are valid.
- Important queries use appropriate execution plans.
- No accidental full scans on critical high-volume paths.
- No unexpected query regressions.
- No excessive index overhead.
- Connection pooling operates within safe limits.

### Performance validation

Compare before and after:

- Query latency.
- p50/p95/p99 response times.
- Throughput.
- Database CPU.
- Memory usage.
- Database connections.
- Disk reads/writes.
- Index efficiency.
- Cache hit ratio.
- Error rates.

Use comparable datasets and workloads for meaningful comparisons.

Do not claim an improvement without measurements.

If load testing is unavailable, document what was verified and what remains untested.

---

## Phase 16: Final deliverables

Provide a concise but technically useful completion report.

Include:

### A. Initial audit

- Existing database architecture.
- Identified bottlenecks.
- Existing performance baseline.
- Critical risks.

### B. Implemented improvements

- Schema changes.
- New or modified indexes.
- Query optimizations.
- Connection pool changes.
- Caching changes.
- Transaction/concurrency improvements.
- Infrastructure changes.

### C. Performance results

Show before/after measurements where available.

### D. Migration information

- Migration files.
- Deployment sequence.
- Backward compatibility.
- Rollback instructions.
- Production deployment risks.

### E. Verification

- Checks completed.
- Tests passed.
- Tests not performed.
- Remaining limitations.

### F. Outstanding recommendations

List only improvements that are genuinely necessary or valuable.

---

## Non-negotiable engineering principles

1. Audit before implementation.
2. Measure before optimizing.
3. Correctness before speed.
4. Index strategically, never indiscriminately.
5. Optimize actual query patterns.
6. Preserve existing data and application behavior.
7. Avoid unnecessary infrastructure.
8. Avoid premature sharding and distributed architecture.
9. Use caching with a deliberate invalidation strategy.
10. Protect transactions and concurrent operations.
11. Never sacrifice security for performance.
12. Never fabricate benchmarks or test results.
13. Never perform destructive database operations without explicit approval.
14. Do not introduce paid or trial-only dependencies without approval.
15. Do not over-engineer.
16. Every implementation must have a clear technical justification.

## Execution instruction

Start by auditing the actual repository and database architecture.

For an existing project, identify safe, high-impact optimizations and implement only changes that fit the existing architecture and are within the authorized scope.

For a new project, establish a complete database architecture appropriate to its requirements.

If production credentials, database access, representative data, or testing infrastructure are unavailable, do not pretend that production validation has occurred.

If a proposed change is destructive, risky, costly, or requires a major architectural decision, present the evidence and obtain approval before proceeding.

Final objective: Deliver a database that is fast, reliable, secure, consistent, maintainable and ready to scale, without unnecessary complexity or breaking existing functionality.
