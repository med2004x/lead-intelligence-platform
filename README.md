# Lead Intelligence Platform

Lead Intelligence Platform is a case study for a B2B data acquisition system that ingests company and contact signals from multiple providers, normalizes them into a canonical model, enriches the records, scores quality, and exports curated lead sets into downstream CRMs. The design focuses on data trust, replayability, and bounded enrichment cost.

## Problem Statement

Revenue teams buying or scraping lead data usually inherit three problems at once: low-confidence source quality, duplicate records across providers, and enrichment costs that spike without improving conversion rates. This system solves that by separating ingestion from enrichment, introducing a canonical identity graph, and scoring each lead before export so sales systems only receive records above a quality threshold.

## Architecture

See [`docs/diagrams/system-overview.mmd`](docs/diagrams/system-overview.mmd).

## Documentation Index

- [`docs/architecture.md`](docs/architecture.md)
- [`docs/system-design.md`](docs/system-design.md)
- [`docs/data-model.md`](docs/data-model.md)
- [`docs/scaling.md`](docs/scaling.md)
- [`docs/operations.md`](docs/operations.md)
- [`docs/security.md`](docs/security.md)
- Diagram pack in [`docs/diagrams/`](docs/diagrams/)

## Key Design Decisions

- Raw provider payloads are stored immutably before normalization so the platform can replay mapping logic when provider schemas drift.
- Deduplication happens against a canonical entity graph instead of one flat lead table, which preserves provenance while still collapsing duplicates.
- Enrichment is policy-driven and budget-aware, allowing operators to cap expensive lookups by segment and confidence score.
- CRM export is decoupled from scoring so export failures do not block ingestion or enrichment.
- Quality scoring is explainable: feature contributions are stored alongside the final score to support sales feedback loops.

## Tech Stack

- API and orchestration: Python `3.12`, FastAPI
- Stream transport: Kafka `3.7`
- Transactional storage: PostgreSQL `16`
- Caching and work scheduling: Redis `7`
- Batch analytics: dbt `1.8` on warehouse mirror
- Object storage: S3-compatible raw payload archive

## How It Works

Provider adapters publish raw payloads into Kafka topics partitioned by source. A normalization service maps those payloads into canonical company, person, and signal records and writes them to PostgreSQL while also updating an entity-link graph. Enrichment workers fetch missing attributes such as firmographics, email validity, and social signals, then feed a scoring service that calculates lead quality tiers. Export workers pull only records that meet route-specific thresholds and push them to Salesforce, HubSpot, or CSV sinks.

## Scalability Model

The platform scales horizontally by partitioning ingestion and enrichment workloads by source and account segment. The first bottleneck is usually third-party enrichment latency and cost rather than CPU. The design therefore treats enrichment as an asynchronous budgeted pipeline, while normalization and dedupe remain transactionally consistent in PostgreSQL.

## Running Locally

This case study is documentation-only. It is intended to describe a production architecture rather than ship a runnable service.

## Configuration

Primary configuration domains described in the docs:

- Source connector credentials and rate limits
- Dedupe thresholds and canonical merge policies
- Enrichment budgets per customer segment
- CRM export routing, field mappings, and retry windows

## API Reference or CLI Usage

The platform would typically expose:

- `POST /imports/providers/{source}/runs`
- `GET /leads/{lead_id}`
- `POST /exports/jobs`
- `GET /scoring/policies`

## Tests

No runnable test suite is included because this repository is a case study. Validation consists of schema consistency, ADR coverage, and architecture coherence across docs and diagrams.

## License

MIT
