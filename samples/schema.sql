-- SPDX-License-Identifier: MIT
-- A fictional, representative SQLite schema for the FieldOps case study.

PRAGMA foreign_keys = ON;

CREATE TABLE service_request (
    request_id TEXT PRIMARY KEY,
    tenant_domain TEXT NOT NULL CHECK (tenant_domain LIKE '%.example'),
    summary TEXT NOT NULL,
    requested_by TEXT NOT NULL CHECK (requested_by LIKE '%@%.example'),
    status TEXT NOT NULL CHECK (status IN ('requested', 'accepted', 'declined')),
    created_at TEXT NOT NULL
);

CREATE TABLE service_job (
    job_id TEXT PRIMARY KEY,
    request_id TEXT NOT NULL UNIQUE,
    state TEXT NOT NULL CHECK (
        state IN (
            'accepted',
            'in_progress',
            'awaiting_external',
            'ready_for_review',
            'closed'
        )
    ),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),
    updated_at TEXT NOT NULL,
    FOREIGN KEY (request_id) REFERENCES service_request(request_id)
);

CREATE TABLE work_event (
    event_id TEXT PRIMARY KEY,
    job_id TEXT NOT NULL,
    event_type TEXT NOT NULL,
    actor_role TEXT NOT NULL,
    detail_json TEXT NOT NULL CHECK (json_valid(detail_json)),
    occurred_at TEXT NOT NULL,
    FOREIGN KEY (job_id) REFERENCES service_job(job_id)
);

CREATE TABLE external_reference (
    reference_id TEXT PRIMARY KEY,
    job_id TEXT NOT NULL,
    authority_type TEXT NOT NULL CHECK (
        authority_type IN (
            'accounting_record',
            'payment_status',
            'message_delivery',
            'warranty_case'
        )
    ),
    provider_reference TEXT NOT NULL,
    observed_status TEXT NOT NULL,
    observed_at TEXT,
    UNIQUE (authority_type, provider_reference),
    FOREIGN KEY (job_id) REFERENCES service_job(job_id)
);
