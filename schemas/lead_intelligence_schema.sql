CREATE TABLE source_connectors (
    connector_id UUID PRIMARY KEY,
    account_id UUID NOT NULL,
    source_system TEXT NOT NULL,
    display_name TEXT NOT NULL,
    rate_limit_per_minute INTEGER NOT NULL,
    cursor_state JSONB NOT NULL DEFAULT '{}'::jsonb,
    status TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE import_runs (
    run_id UUID PRIMARY KEY,
    connector_id UUID NOT NULL REFERENCES source_connectors(connector_id),
    started_at TIMESTAMPTZ NOT NULL,
    finished_at TIMESTAMPTZ,
    records_seen INTEGER NOT NULL DEFAULT 0,
    records_failed INTEGER NOT NULL DEFAULT 0,
    failure_reason TEXT
);

CREATE TABLE raw_records (
    raw_record_id UUID PRIMARY KEY,
    run_id UUID NOT NULL REFERENCES import_runs(run_id),
    source_system TEXT NOT NULL,
    external_id TEXT NOT NULL,
    archive_uri TEXT NOT NULL,
    payload_hash TEXT NOT NULL,
    received_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (source_system, external_id, payload_hash)
);

CREATE TABLE companies (
    company_id UUID PRIMARY KEY,
    account_id UUID NOT NULL,
    legal_name TEXT NOT NULL,
    normalized_domain TEXT,
    employee_band TEXT,
    country_code TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX companies_domain_idx
    ON companies (account_id, normalized_domain)
    WHERE normalized_domain IS NOT NULL;

CREATE TABLE contacts (
    contact_id UUID PRIMARY KEY,
    account_id UUID NOT NULL,
    full_name TEXT NOT NULL,
    normalized_email TEXT,
    direct_phone TEXT,
    title TEXT,
    seniority TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX contacts_email_idx
    ON contacts (account_id, normalized_email)
    WHERE normalized_email IS NOT NULL;

CREATE TABLE company_contact_links (
    company_id UUID NOT NULL REFERENCES companies(company_id),
    contact_id UUID NOT NULL REFERENCES contacts(contact_id),
    relationship_type TEXT NOT NULL,
    confidence_score NUMERIC(5,2) NOT NULL,
    PRIMARY KEY (company_id, contact_id)
);

CREATE TABLE source_identities (
    source_identity_id UUID PRIMARY KEY,
    account_id UUID NOT NULL,
    source_system TEXT NOT NULL,
    external_id TEXT NOT NULL,
    entity_type TEXT NOT NULL,
    entity_id UUID NOT NULL,
    link_confidence NUMERIC(5,2) NOT NULL,
    UNIQUE (account_id, source_system, external_id, entity_type)
);

CREATE TABLE signals (
    signal_id UUID PRIMARY KEY,
    account_id UUID NOT NULL,
    company_id UUID REFERENCES companies(company_id),
    contact_id UUID REFERENCES contacts(contact_id),
    signal_type TEXT NOT NULL,
    signal_timestamp TIMESTAMPTZ NOT NULL,
    payload JSONB NOT NULL
);

CREATE TABLE enrichment_results (
    enrichment_result_id UUID PRIMARY KEY,
    account_id UUID NOT NULL,
    entity_type TEXT NOT NULL,
    entity_id UUID NOT NULL,
    enrichment_type TEXT NOT NULL,
    status TEXT NOT NULL,
    attributes JSONB NOT NULL,
    completed_at TIMESTAMPTZ
);

CREATE TABLE lead_scores (
    score_id UUID PRIMARY KEY,
    account_id UUID NOT NULL,
    company_id UUID REFERENCES companies(company_id),
    contact_id UUID REFERENCES contacts(contact_id),
    numeric_score NUMERIC(5,2) NOT NULL,
    score_bucket TEXT NOT NULL,
    feature_breakdown JSONB NOT NULL,
    scored_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX lead_scores_export_idx
    ON lead_scores (account_id, score_bucket, scored_at DESC);

CREATE TABLE export_jobs (
    export_job_id UUID PRIMARY KEY,
    account_id UUID NOT NULL,
    destination_type TEXT NOT NULL,
    destination_config JSONB NOT NULL,
    minimum_score NUMERIC(5,2) NOT NULL,
    status TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);
