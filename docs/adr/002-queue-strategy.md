# ADR-002: Kafka For Ingestion And Enrichment Fan-Out

## Status
Accepted

## Context

The platform must absorb bursty provider imports, replay normalization logic, and decouple expensive enrichment work from raw capture.

## Decision

Use Kafka as the event backbone for raw import events, normalization outputs, enrichment requests, and export-ready notifications.

## Consequences

This supports replay and partitioned scaling, but adds operational overhead for topic governance and schema evolution.
