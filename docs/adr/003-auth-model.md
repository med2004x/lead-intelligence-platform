# ADR-003: Tenant-Scoped API Tokens With Export-Specific Roles

## Status
Accepted

## Context

Connector administration, lead review, and CRM export operations have different blast radii and should not share one undifferentiated access model.

## Decision

Use tenant-scoped API tokens and service principals with role separation between connector administration, analyst review, and export execution.

## Consequences

This reduces accidental privilege spread, but requires explicit token rotation and audit logging for cross-system automation.
