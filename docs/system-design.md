# System Design

## Ingestion Strategy

Connectors publish raw payload references rather than oversized blobs directly into the bus. This keeps message sizes predictable and allows replay using the raw archive if normalization rules are updated.

## Dedupe Strategy

Canonical merge uses weighted evidence: domain match, legal entity name similarity, verified phone overlap, and employee profile overlap. Low-confidence collisions are linked but not merged, which preserves analyst review paths.

## Scoring Strategy

Scores combine source freshness, company fit, contact validity, engagement signals, and enrichment completeness. The scoring model emits both a numeric score and a ranked feature breakdown so downstream teams can explain why a lead was accepted or rejected.

## Export Strategy

Exports are pull-based. Downstream systems request the next batch of leads that satisfy a saved segment and minimum score. This avoids tight coupling between lead creation spikes and CRM rate limits.

## Alternatives Considered

- Full warehouse-first ingestion was rejected because near-real-time routing to outbound systems would suffer.
- Fully synchronous enrichment during ingestion was rejected because provider latency would collapse throughput and inflate failure rates.
