# Architecture

## Service Boundaries

- `Connector Control Plane`: manages provider credentials, schedules, and pull cursors.
- `Ingestion Adapters`: fetch or receive source data and persist raw payloads to object storage.
- `Normalization Service`: maps provider-specific records into canonical companies, contacts, and activity signals.
- `Identity Graph Service`: resolves duplicates and maintains cross-provider links.
- `Enrichment Workers`: perform email verification, firmographic expansion, social discovery, and technology fingerprint lookups.
- `Scoring Service`: computes explainable lead quality scores and route-specific buckets.
- `Export Service`: sends qualified leads to CRM destinations or data files.

## Data Ownership

Raw payload ownership remains with the source adapter domain. Canonical entities and link graphs belong to the normalization boundary. Score explanations and export job state are owned by their respective services to avoid overloading one schema with multiple operational concerns.

## Storage Model

- Raw payloads: object storage, immutable, versioned by connector run.
- Operational state: PostgreSQL.
- Queueing and fan-out: Kafka.
- Short-lived coordination and rate-limit state: Redis.

## Failure Isolation

Provider outages only affect their own ingestion partitions. Enrichment failures degrade lead completeness but not raw capture. Export failures are retried independently and do not roll back canonical lead creation.
