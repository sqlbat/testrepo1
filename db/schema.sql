CREATE TABLE sqlbat_probe_batches (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE sqlbat_probe_events (
    batch_id bigint NOT NULL REFERENCES sqlbat_probe_batches (id),
    payload jsonb NOT NULL,
    source text,
    created_at timestamptz NOT NULL DEFAULT now()
);

-- Smoke-test fixture for SQLBat's clean review heading.

CREATE TABLE sqlbat_probe_event_failures (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    batch_id bigint NOT NULL REFERENCES sqlbat_probe_batches (id),
    failure_reason text NOT NULL
);
