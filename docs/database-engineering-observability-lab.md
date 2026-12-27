# NullCanvas – Database Engineering & Observability Lab

## 1. Objective

Extend the existing NullCanvas application into a practical database engineering laboratory.

The goal is to develop hands-on experience with:

- PostgreSQL internals and performance optimization.
- MongoDB architecture and document modelling.
- SQL vs NoSQL trade-offs.
- Indexing and query execution.
- ACID transactions and concurrency.
- Locking and isolation levels.
- Replication and sharding.
- Database performance benchmarking.
- Application and infrastructure observability.
- Production-style troubleshooting and failure analysis.

This is primarily for improving backend engineering and HLD/system design interview skills.

**Important:** Do not create another application just for these experiments. Reuse NullCanvas's existing domain model and application where appropriate.

---

## 2. Existing NullCanvas Project

NullCanvas is an existing blogging application.

### Technology stack
- Backend: Spring Boot.
- Frontend: React + Vite.
- Rich text editor: Tiptap.
- Database: PostgreSQL.
- Blog content is stored as Tiptap JSON.
- Cover images are stored in S3-compatible object storage, with URLs stored in the database.

### Existing functionality
- Create blogs.
- Read/view blogs.
- Edit blogs.
- Delete blogs.
- Blog metadata management.
- Blog content management.
- Tags and tagging functionality.
- Blog dashboard.

### Existing deployment architecture

The application is already deployed on a separate Ubuntu laptop.

- Frontend, backend and PostgreSQL run on the Ubuntu machine.
- Cloudflare Tunnel (`cloudflared`) provides external access.
- Domain and subdomain routing are configured through Cloudflare.
- The application is accessible through its configured domain.

The user's MacBook is used for development and management.

**Do not assume NullCanvas runs on the MacBook.**
**Do not migrate the existing application or modify its deployment unnecessarily.**

---

## 3. Proposed Repository Structure

Reuse the existing NullCanvas repository.

Introduce a separate directory for experiments.

Suggested structure:

```text
nullcanvas/
├── backend/
├── frontend/
├── database-labs/
│   ├── README.md
│   ├── datasets/
│   ├── generators/
│   ├── postgres/
│   │   ├── indexing/
│   │   ├── transactions/
│   │   ├── locking/
│   │   ├── internals/
│   │   ├── replication/
│   │   └── modelling/
│   ├── mongodb/
│   │   ├── modelling/
│   │   ├── indexing/
│   │   ├── transactions/
│   │   ├── replication/
│   │   ├── sharding/
│   │   └── performance/
│   ├── benchmarks/
│   └── reports/
│
observability/
├── docker-compose.yml
├── prometheus/
│   └── prometheus.yml
├── grafana/
│   └── provisioning/
├── exporters/
├── loki/
└── tempo/
```

This is a proposed structure. Inspect the existing repository before deciding where to place files.

---

## 4. PostgreSQL Hands-on Curriculum

Target: Deep implementation-level understanding.

### A. Indexing and query optimization

Use NullCanvas's blog-domain data.

Generate 100K, 500K and eventually 1M records.

Experiments:

1. Sequential scans vs index scans.
2. B-tree indexes.
3. Composite indexes and column ordering.
4. Partial indexes.
5. Covering indexes and index-only scans.
6. Index selectivity.
7. EXPLAIN and EXPLAIN ANALYZE.
8. Nested loop, hash join and merge join.
9. Query optimization.
10. Index storage and write overhead.

### B. Transactions and isolation

Build transactional experiments using a bank transfer or payment domain.

Study:

- ACID.
- MVCC.
- Read committed.
- Repeatable read.
- Serializable.
- Dirty reads.
- Non-repeatable reads.
- Phantom reads.
- Lost updates.
- Serialization failures.

Use concurrent transactions to reproduce behaviours.

### C. Locking and concurrency

Implement:

- Pessimistic locking.
- SELECT FOR UPDATE.
- Optimistic locking.
- Version columns.
- Unique constraints.
- Deadlock reproduction.
- Concurrent ticket booking.

### D. PostgreSQL internals

Understand and experiment with:

- Write-ahead logging (WAL).
- Checkpoints.
- Shared buffers.
- VACUUM.
- Autovacuum.
- Dead tuples.
- MVCC visibility.
- TOAST.
- Connection pooling using PgBouncer.

### E. Replication and scaling

Build a local primary-replica setup.

Study:

- Streaming replication.
- Synchronous vs asynchronous replication.
- Replication lag.
- Read replicas.
- Failover.
- Read/write routing.
- Consistency implications.

### F. Advanced data modelling

Study:

- Normalization.
- Denormalization.
- Foreign keys.
- JSONB.
- CTEs.
- Window functions.
- Table partitioning.

---

## 5. MongoDB Hands-on Curriculum

Target: Practical implementation plus architectural understanding.

### A. Document modelling

Model the same blogging/e-commerce domain.

Compare:

- Embedded documents.
- Referenced documents.
- One-to-many relationships.
- Document growth.
- Schema validation.
- Denormalization.

Specifically compare PostgreSQL JSONB blog content with MongoDB document storage.

### B. Indexing and aggregation

Implement:

- Single-field indexes.
- Compound indexes.
- Multikey indexes.
- Unique indexes.
- Text indexes.
- Aggregation pipelines.
- COLLSCAN vs IXSCAN.
- explain("executionStats").

### C. Transactions

Experiment with:

- Single-document atomicity.
- Multi-document ACID transactions.
- Transaction commit and rollback.
- Write conflicts.
- Concurrent updates.

Use a replica set for multi-document transaction experiments.

### D. Replication and consistency

Build a three-member replica set.

Study:

- Primary and secondary nodes.
- Elections.
- Write concern.
- Read concern.
- Read preference.
- Replication lag.
- Majority acknowledgement.

### E. Sharding

Study and experiment with:

- Shard keys.
- Range-based sharding.
- Hashed sharding.
- Chunk distribution.
- Balancing.
- Hot partitions.
- Targeted queries.
- Scatter-gather queries.

### F. Performance and internals

Study:

- WiredTiger.
- Journaling.
- Connection pooling.
- Cache management.
- Index memory usage.
- Backup and restore.
- Slow query profiling.

---

## 6. Reuse NullCanvas Data

Do not clone an entire blogging platform.

Use the existing domain model and create synthetic datasets.

Suggested entities:

- Users.
- Blogs.
- Blog content.
- Tags.
- Comments.
- Revisions.
- Categories.

Use Python and Faker to generate realistic test datasets.

Target:
- 100K records initially.
- 500K records.
- 1M records where hardware permits.

Generate equivalent logical datasets for PostgreSQL and MongoDB.

Important: Never use production data for destructive experiments.

Create isolated experimental databases:

```text
PostgreSQL:
  nullcanvas_prod       # Existing application – protected
  nullcanvas_lab        # Disposable experiments

MongoDB:
  nullcanvas_lab        # Disposable experiments
```

The experimental databases must be independent of the production application database.

---

## 7. Observability Architecture

A major part of this project is learning to measure database and application performance.

Recommended stack:

| Purpose | Tool |
|---|---|
| Metrics collection | Prometheus |
| Visualization | Grafana |
| PostgreSQL metrics | postgres_exporter |
| MongoDB metrics | Percona MongoDB Exporter |
| Application metrics | Spring Boot Actuator + Micrometer |
| Load testing | Grafana k6 |
| Infrastructure metrics | Node Exporter |
| Centralized logging | Loki |
| Distributed tracing | OpenTelemetry + Tempo |

### Deployment placement

The application runs on a separate Ubuntu laptop.

The observability stack should run on that same Ubuntu server initially, subject to available resources.

The MacBook is used for:
- Development.
- Python experiment scripts.
- k6 load generation.
- SSH management.
- Accessing Grafana dashboards.

Do not migrate NullCanvas to the MacBook.

### Monitoring dashboards

Create four Grafana dashboards.

#### Dashboard 1: Application overview

Monitor:
- Requests per second.
- p50 latency.
- p95 latency.
- p99 latency.
- HTTP error rate.
- Active requests.
- JVM heap.
- Garbage collection pauses.
- Thread count.
- Database connection pool.

#### Dashboard 2: PostgreSQL

Monitor:
- Active connections.
- Transactions per second.
- Cache hit ratio.
- Sequential scans.
- Index scans.
- Deadlocks.
- Rollbacks.
- Replication lag.
- Database size.
- Slow query statistics.

Use PostgreSQL built-in observability tools:

- EXPLAIN ANALYZE.
- pg_stat_activity.
- pg_stat_statements.
- pg_stat_user_tables.

#### Dashboard 3: MongoDB

Monitor:
- Operations per second.
- Connections.
- Read/write latency.
- Memory usage.
- Page faults.
- Replication lag.
- WiredTiger cache.
- Index usage.
- Document operations.

Use MongoDB tools:

- explain("executionStats").
- db.serverStatus().
- db.currentOp().
- Database profiler.

#### Dashboard 4: Infrastructure

Monitor:
- CPU utilization.
- RAM consumption.
- Disk I/O.
- Disk usage.
- Network throughput.
- Network errors.
- Container CPU and memory.

---

## 8. Load Testing

Use Grafana k6.

Example workload scenarios:

| Test | Virtual users | Duration |
|---|---:|---:|
| Baseline | 10 | 2 minutes |
| Normal load | 50 | 5 minutes |
| High load | 100 | 5 minutes |
| Stress test | 250 | 5 minutes |
| Spike test | 500 | 1 minute |

These are initial illustrative workloads. Adjust them based on the Ubuntu server's actual resources.

Measure:
- Throughput (RPS).
- p50/p95/p99 latency.
- Error rate.
- CPU and memory.
- Database connections.
- Query execution time.

Use identical workloads before and after optimizations.

Do not compare runs with different datasets, concurrency, cache conditions or hardware conditions without accounting for those differences.

---

## 9. Experiment Methodology

Every experiment must follow this process:

1. Understand the underlying theory.
2. Implement the smallest working example.
3. Generate controlled data.
4. Establish a baseline.
5. Run controlled workloads.
6. Collect metrics.
7. Introduce a change or optimization.
8. Repeat the same workload.
9. Compare results.
10. Document findings and trade-offs.

Example: PostgreSQL indexing experiment.

```text
Generate 100K blogs
       |
Run query without index
       |
Capture EXPLAIN ANALYZE
       |
Run k6 workload
       |
Record Grafana metrics
       |
Create index
       |
Repeat identical workload
       |
Compare results
```

Every experiment should have a report containing:

- Objective.
- Setup.
- Dataset size.
- Query or workload.
- Baseline measurements.
- Changes introduced.
- Measurements after changes.
- Query execution plans.
- Explanation of results.
- Trade-offs.
- Interview questions.

Do not invent benchmark results. Capture actual measurements.

---

## 10. Implementation Order

Suggested six-week database sequence:

| Week | Focus |
|---|---|
| 1 | PostgreSQL indexing and query optimization |
| 2 | PostgreSQL transactions, MVCC and locking |
| 3 | PostgreSQL internals, replication and modelling |
| 4 | MongoDB document modelling, indexing and aggregation |
| 5 | MongoDB transactions and replica sets |
| 6 | MongoDB sharding, performance and SQL vs NoSQL comparison |

Observability setup should be introduced before the first benchmark experiment.

Suggested setup order:

1. Docker Compose and Prometheus.
2. Grafana.
3. PostgreSQL exporter.
4. Spring Boot Actuator + Micrometer.
5. k6.
6. MongoDB and its exporter.
7. Node Exporter.
8. Loki and Tempo.

Do not install the entire stack simultaneously if server resources are limited.

---

## 11. Critical Constraints and Safety

1. Preserve the existing NullCanvas deployment.
2. Never run destructive experiments against production data.
3. Use separate experimental databases.
4. Never expose PostgreSQL, MongoDB, Prometheus or exporter ports publicly.
5. Cloudflare Tunnel is for application access, not database exposure.
6. Keep Grafana private or protect it using Cloudflare Access.
7. Use Docker volumes for persistent monitoring data.
8. Establish resource limits after inspecting the Ubuntu machine.
9. Avoid running large load tests against the production application.
10. Prefer synthetic data.
11. Make experiments reproducible.
12. Do not introduce Kubernetes just for this lab.

---

## 12. First Tasks for Codex

Before writing code or changing infrastructure:

### Task 1: Inspect the existing repository
- Identify the repository structure.
- Inspect backend entities and repositories.
- Identify PostgreSQL schema.
- Understand how blog content and tags are stored.
- Identify existing Docker configuration.
- Do not modify application code yet.

### Task 2: Inspect the existing Ubuntu deployment
Ask the user for access or command outputs where necessary.

Determine:
- CPU model and cores.
- RAM.
- Available disk space.
- Ubuntu version.
- Docker and Docker Compose availability.
- Current container/process deployment model.
- PostgreSQL version and location.
- Existing ports.
- Cloudflare Tunnel configuration.
- Current resource utilization.

Do not assume all services run in Docker.

### Task 3: Design the observability deployment
Based on actual hardware and existing deployment:
- Propose a lightweight Docker Compose setup.
- Preserve existing services and ports.
- Avoid unnecessary duplication of PostgreSQL.
- Configure internal-only monitoring endpoints.
- Configure Prometheus scrape targets.
- Provision initial Grafana dashboards.

### Task 4: Begin the first PostgreSQL experiment
- Create an isolated experimental database.
- Generate synthetic blog data.
- Implement indexing experiments.
- Integrate k6 and Grafana.
- Capture actual benchmark results.
- Produce a written experiment report.

### Working principle

Act as a senior backend/database engineer mentoring the user.

Explain why each component is introduced, what engineering problem it solves, how to measure it and what trade-offs exist.

Prefer theory followed by implementation and deliberate failure testing.

Do not turn this into a generic CRUD project or a tutorial-following exercise.

**The end goal is to develop the ability to reason about unfamiliar databases and distributed architectures confidently in senior backend and HLD interviews.**