BEGIN;
CREATE TABLE native_provider_sessions (
    session_id text PRIMARY KEY CHECK (session_id ~ '^[a-f0-9]{64}$'),
    challenge text NOT NULL CHECK (challenge ~ '^[a-f0-9]{64}$'),
    provider text NOT NULL CHECK (provider IN ('google.com', 'apple.com')),
    expires_at timestamptz NOT NULL DEFAULT (statement_timestamp() + interval '5 minutes'),
    pairing_code text NOT NULL CHECK (pairing_code ~ '^[a-f0-9]{8}$'),
    attempts smallint NOT NULL DEFAULT 0 CHECK (attempts BETWEEN 0 AND 5),
    verified_uid text
);
CREATE INDEX native_provider_sessions_expiry ON native_provider_sessions (expires_at);
COMMIT;
