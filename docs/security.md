# Security

## Access Model

- Connector administration uses tenant-scoped service principals.
- Analyst review tools require elevated review roles with audit logging.
- Export workers assume destination-specific credentials only for the duration of a job.

## Data Protection

- Raw payload archives are encrypted at rest and retained with lifecycle policy by account tier.
- PII fields such as direct email and phone are tokenized in lower-trust analytics surfaces.
- Score explanations are visible internally but filtered in customer-facing export previews.

## Control Points

- Provider webhooks are signed and replay-protected.
- Enrichment providers are isolated behind outbound egress policy and per-provider secrets.
- Cross-tenant reads are blocked by account-scoped query filters and audit events.
