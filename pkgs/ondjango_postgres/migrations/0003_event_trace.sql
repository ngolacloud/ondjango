-- When an event was published, and the trace it belongs to (ADR 0027).
--
-- The trace is a setting of the transaction, read as the default of the column, so
-- `ondjango.commit` of three arguments stays as it was and a replica that has not been
-- updated yet goes on working.
ALTER TABLE ondjango.outbox
    ADD COLUMN at    timestamptz NOT NULL DEFAULT now(),
    ADD COLUMN trace text DEFAULT nullif(current_setting('ondjango.trace', true), '');
ALTER TABLE ondjango.dead_letters ADD COLUMN trace text;

CREATE FUNCTION ondjango.commit(reads json, writes json, events json, trace text) RETURNS text
LANGUAGE plpgsql SET search_path = ondjango, pg_temp AS $$
BEGIN
    PERFORM set_config('ondjango.trace', coalesce(trace, ''), true);
    RETURN commit(reads, writes, events);
END
$$;
