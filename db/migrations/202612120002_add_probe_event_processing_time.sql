UPDATE sqlbat_probe_events
SET payload = '{}'::jsonb;

ALTER TABLE sqlbat_probe_events
    DROP COLUMN source;

ALTER TABLE sqlbat_probe_events
    ADD COLUMN processed_at timestamptz NOT NULL;
