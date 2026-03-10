# Operations

## SLO Targets

- Raw connector ingestion latency: p95 under 5 minutes from provider availability
- Normalization completion: p95 under 10 minutes from raw event arrival
- Qualified lead export freshness: p95 under 20 minutes for premium segments
- Export delivery success: at least 99.5 percent per destination over rolling 30 days

## Operational Controls

- Per-source circuit breakers stop connector retries when provider error rates spike.
- Enrichment budgets are enforced by account segment and enrichment type.
- Dedupe merge decisions above a risk threshold are routed to analyst review queues.
- CRM exports use idempotency keys and replay-safe batch cursors.

## Runbooks

### Provider Schema Drift

Pause the affected connector, compare raw archive payloads against the last accepted schema version, patch the normalization mapper, then replay archived payload references through the normalization topic.

### Enrichment Cost Spike

Lower expensive enrichment concurrency, disable non-core enrichment types for low-tier accounts, and review score impact before restoring the budget ceiling.

### CRM Export Backlog

Throttle batch size per destination, backfill failed exports from stored job checkpoints, and monitor destination API quotas before resuming full concurrency.
