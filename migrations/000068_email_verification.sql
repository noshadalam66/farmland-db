BEGIN;

CREATE TABLE player_email_verification (
    player_uid text PRIMARY KEY CHECK (length(player_uid) BETWEEN 1 AND 128),
    recipient_digest bytea NOT NULL CHECK (octet_length(recipient_digest) = 32),
    code_digest bytea CHECK (octet_length(code_digest) = 32),
    expires_at timestamptz NOT NULL,
    resent_after timestamptz NOT NULL,
    send_day date NOT NULL,
    sends smallint NOT NULL CHECK (sends BETWEEN 1 AND 5),
    attempts smallint NOT NULL DEFAULT 0 CHECK (attempts BETWEEN 0 AND 5),
    verified_digest bytea CHECK (octet_length(verified_digest) = 32)
);

COMMIT;
