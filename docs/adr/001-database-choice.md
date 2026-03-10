# ADR-001: PostgreSQL As Canonical Record Store

## Status
Accepted

## Context

Canonical entities, identity links, and export state require transactional consistency and rich indexing over structured and semi-structured fields.

## Decision

Use PostgreSQL as the primary operational data store, with JSONB for source metadata and feature breakdown payloads.

## Consequences

This enables strong consistency and flexible querying, but it pushes careful index design and periodic archiving of historical scoring records.
