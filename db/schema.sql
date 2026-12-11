CREATE TABLE sqlbat_probe_batches (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE sqlbat_probe_events (
    batch_id bigint NOT NULL REFERENCES sqlbat_probe_batches (id),
    payload jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);

COMMENT ON TABLE sqlbat_probe_events IS 'Stores the events collected in each SQLBat smoke-test batch.';
