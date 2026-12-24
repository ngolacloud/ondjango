-- The Ondjango store. Apply once, as the owner of the database:
--   psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -1 -f 0001_store.sql
CREATE SCHEMA ondjango;

-- One line per table and scope. Its revision changes with every write to the table, and
-- its lock is what a commit holds.
CREATE TABLE ondjango.tables (
    name text PRIMARY KEY,
    rev  bigint NOT NULL
);

-- `seq` keeps insertion order. `row` is `json`, not `jsonb`: it comes back byte for byte.
CREATE TABLE ondjango.rows (
    tbl text   NOT NULL,
    key text   NOT NULL,
    rev bigint NOT NULL,
    seq bigint GENERATED ALWAYS AS IDENTITY,
    row json   NOT NULL,
    PRIMARY KEY (tbl, key)
);
CREATE INDEX rows_in_order ON ondjango.rows (tbl, seq);

CREATE TABLE ondjango.outbox (
    position     bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    topic        text        NOT NULL,
    tenant       text,
    data         json        NOT NULL,
    leased_until timestamptz NOT NULL DEFAULT '-infinity'
);

CREATE TABLE ondjango.dead_letters (
    position bigint PRIMARY KEY,
    topic    text        NOT NULL,
    tenant   text,
    data     json        NOT NULL,
    reason   text        NOT NULL,
    at       timestamptz NOT NULL DEFAULT now()
);

CREATE SEQUENCE ondjango.ids;

-- Applies a whole transaction, or none of it when something it read has changed.
--   reads  [[table, key or null, revision], …]   a null key is the whole table
--   writes [[table, key, row as text], …]
--   events [[topic, tenant or null, data as text], …]
-- Every table involved is locked first, always in the same order, so two commits can
-- neither interleave nor deadlock. Needs READ COMMITTED: each statement after the locks
-- must see what the previous holder committed.
CREATE FUNCTION ondjango.commit(reads json, writes json, events json) RETURNS text
LANGUAGE plpgsql SET search_path = ondjango, pg_temp AS $$
DECLARE
    t text;
    w json;
    n bigint;
BEGIN
    FOR t IN
        SELECT DISTINCT (x->>0) COLLATE "C" FROM (
            SELECT json_array_elements(reads) UNION ALL SELECT json_array_elements(writes)
        ) AS involved(x) ORDER BY 1
    LOOP
        INSERT INTO tables VALUES (t, 0) ON CONFLICT DO NOTHING;
        PERFORM 1 FROM tables WHERE name = t FOR UPDATE;
    END LOOP;

    IF EXISTS (
        SELECT 1 FROM json_array_elements(reads) AS r
        WHERE (r->>2)::bigint <> CASE
            WHEN r->>1 IS NULL THEN (SELECT rev FROM tables WHERE name = r->>0)
            ELSE coalesce((SELECT rev FROM rows WHERE tbl = r->>0 AND key = r->>1), 0)
        END
    ) THEN
        RETURN 'conflict';
    END IF;

    FOR w IN SELECT x FROM json_array_elements(writes) WITH ORDINALITY AS a(x, i) ORDER BY i LOOP
        UPDATE tables SET rev = rev + 1 WHERE name = w->>0 RETURNING rev INTO n;
        INSERT INTO rows (tbl, key, rev, row) VALUES (w->>0, w->>1, n, (w->>2)::json)
            ON CONFLICT (tbl, key) DO UPDATE SET rev = excluded.rev, row = excluded.row;
    END LOOP;

    INSERT INTO outbox (topic, tenant, data)
        SELECT x->>0, x->>1, (x->>2)::json
        FROM json_array_elements(events) WITH ORDINALITY AS a(x, i) ORDER BY i;
    RETURN 'ok';
END
$$;
