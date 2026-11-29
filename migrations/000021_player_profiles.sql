BEGIN;

CREATE TABLE player_profiles (
    player_uid text PRIMARY KEY CHECK (char_length(player_uid) BETWEEN 1 AND 128),
    display_name text NOT NULL CHECK (char_length(display_name) <= 32 AND display_name !~ '[[:cntrl:]]'),
    farm_name text NOT NULL CHECK (char_length(farm_name) <= 48 AND farm_name !~ '[[:cntrl:]]'),
    revision integer NOT NULL DEFAULT 1 CHECK (revision > 0),
    updated_at timestamptz NOT NULL DEFAULT statement_timestamp()
);

COMMIT;
