# Data Model

## Core Entities

- `source_connectors`: provider metadata, cursor state, rate-limit policy, and health status.
- `import_runs`: one execution of a connector schedule, including counts and failure reasons.
- `raw_records`: immutable references to archived source payloads.
- `companies`: canonical organizations with normalized domains, names, sizes, and geography.
- `contacts`: canonical people with normalized roles, email, phone, and account ownership metadata.
- `company_contact_links`: relationship table linking people to organizations with confidence scores.
- `source_identities`: provider-to-canonical identity links.
- `signals`: normalized activities such as hiring, funding, site changes, and social engagement.
- `enrichment_results`: outputs of verification or expansion jobs.
- `lead_scores`: numeric score, bucket, and feature contribution document.
- `export_jobs`: CRM or file export batches with routing state.

## Indexing Strategy

- Unique partial indexes on normalized domains and verified emails.
- GIN indexes for JSONB feature contributions and provider metadata.
- Composite indexes on `(account_id, score_bucket, updated_at)` for export selection.
- Graph lookup indexes on `source_identities(source_system, external_id)`.

## Relationship Notes

The canonical lead view is materialized from companies, contacts, active signals, and the most recent scoring record. This keeps operational writes normalized while still supporting downstream query efficiency.
