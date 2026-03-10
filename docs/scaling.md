# Scaling

## Traffic Model

- 30 to 80 provider connectors active per customer segment
- 2 million raw records per day across pull and webhook sources
- 200,000 to 400,000 enrichment tasks per day
- 50,000 qualified lead exports per day

## Horizontal Strategy

- Partition Kafka topics by provider and customer segment.
- Scale normalization consumers independently from enrichment workers.
- Run export workers per destination type to isolate SaaS-specific rate limits.

## Vertical Strategy

- PostgreSQL benefits from vertical scaling for write-heavy dedupe joins and JSONB indexes.
- Redis remains modest unless enrichment coordination windows become large.

## Known Limits

- Identity-graph resolution complexity increases sharply when domain quality is poor.
- Third-party enrichment cost, not compute, is the dominant scaling constraint.
- CRM API quotas can create long-tail export latency even when internal throughput is healthy.
