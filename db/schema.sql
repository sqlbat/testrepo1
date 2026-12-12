-- PostgreSQL schema: users, projects, tasks, comments, and the SQLBat probe fixture tables.
-- Apply to an empty database:  psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f db/schema.sql

CREATE FUNCTION set_updated_at() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    -- clock_timestamp(), not now(): now() is fixed at transaction start, so a
    -- row inserted and later updated in one transaction would keep its old value.
    NEW.updated_at = clock_timestamp();
    RETURN NEW;
END;
$$;

CREATE TABLE users (
    id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email      text        NOT NULL,
    name       text        NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT users_email_not_blank CHECK (email ~ '[^[:space:]]'),
    CONSTRAINT users_name_not_blank  CHECK (name ~ '[^[:space:]]')
);

-- Emails are unique regardless of case.
CREATE UNIQUE INDEX users_email_lower_key ON users (lower(email));

CREATE TABLE projects (
    id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_id    bigint      NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    name        text        NOT NULL,
    description text        NOT NULL DEFAULT '',
    archived_at timestamptz,
    created_at  timestamptz NOT NULL DEFAULT now(),
    updated_at  timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT projects_name_not_blank CHECK (name ~ '[^[:space:]]'),
    CONSTRAINT projects_owner_name_key UNIQUE (owner_id, name)
);

CREATE TABLE tasks (
    id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_id  bigint      NOT NULL REFERENCES projects (id) ON DELETE CASCADE,
    creator_id  bigint      NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    assignee_id bigint               REFERENCES users (id) ON DELETE SET NULL,
    title       text        NOT NULL,
    description text        NOT NULL DEFAULT '',
    status      text        NOT NULL DEFAULT 'todo',
    priority    smallint    NOT NULL DEFAULT 0,
    due_date    date,
    created_at  timestamptz NOT NULL DEFAULT now(),
    updated_at  timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT tasks_title_not_blank CHECK (title ~ '[^[:space:]]'),
    CONSTRAINT tasks_status_valid    CHECK (status IN ('todo', 'in_progress', 'done', 'canceled')),
    CONSTRAINT tasks_priority_range  CHECK (priority BETWEEN 0 AND 3)
);

CREATE INDEX tasks_project_id_status_idx ON tasks (project_id, status);
CREATE INDEX tasks_creator_id_idx        ON tasks (creator_id);
-- Tasks per assignee, optionally by status. Not partial, so it also serves the
-- assignee_id lookup that ON DELETE SET NULL runs when a user is deleted.
CREATE INDEX tasks_assignee_id_status_idx ON tasks (assignee_id, status);

CREATE TABLE comments (
    id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    task_id    bigint      NOT NULL REFERENCES tasks (id) ON DELETE CASCADE,
    author_id  bigint      NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    body       text        NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT comments_body_not_blank CHECK (body ~ '[^[:space:]]')
);

CREATE INDEX comments_task_id_created_at_idx ON comments (task_id, created_at);
CREATE INDEX comments_author_id_idx          ON comments (author_id);

CREATE TRIGGER users_set_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER projects_set_updated_at
    BEFORE UPDATE ON projects
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER tasks_set_updated_at
    BEFORE UPDATE ON tasks
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER comments_set_updated_at
    BEFORE UPDATE ON comments
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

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
