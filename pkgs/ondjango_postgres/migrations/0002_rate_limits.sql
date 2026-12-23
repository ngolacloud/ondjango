-- The rate limit that replicas share (ADR 0015). Only needed with
-- ONDJANGO_RATE_LIMIT_SHARED=true.
--
-- UNLOGGED: a crash of the database empties it and every client starts afresh, which is
-- cheaper than writing each request to the log.
CREATE UNLOGGED TABLE ondjango.rate_limits (
    client  text        PRIMARY KEY,
    started timestamptz NOT NULL,
    count   bigint      NOT NULL
) WITH (fillfactor = 50);
CREATE INDEX rate_limits_by_age ON ondjango.rate_limits (started);

-- Counts one request of `who` and returns 0, or the milliseconds until its window ends
-- when it has had `most` already. One statement: the row lock makes replicas take turns,
-- and only the clock of the database counts.
CREATE FUNCTION ondjango.hit(who text, most bigint, window_ms bigint) RETURNS bigint
LANGUAGE sql SET search_path = ondjango, pg_temp AS $$
    INSERT INTO rate_limits AS r VALUES (who, clock_timestamp(), 1)
    ON CONFLICT (client) DO UPDATE SET
        started = CASE WHEN excluded.started - r.started >= window_ms * interval '1 ms'
                       THEN excluded.started ELSE r.started END,
        count   = CASE WHEN excluded.started - r.started >= window_ms * interval '1 ms'
                       THEN 1 ELSE least(r.count, most) + 1 END
    RETURNING CASE WHEN count <= most THEN 0 ELSE
        least(window_ms, greatest(1, ceil(extract(epoch FROM
            started + window_ms * interval '1 ms' - clock_timestamp()) * 1000)))::bigint END
$$;
