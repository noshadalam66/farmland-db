BEGIN;

CREATE TABLE farm_leaderboard_holds (
    player_uid text PRIMARY KEY REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    reason text NOT NULL CHECK (length(reason) BETWEEN 1 AND 160),
    created_at timestamptz NOT NULL DEFAULT statement_timestamp()
);

CREATE TABLE farm_leaderboard_publications (
    day date PRIMARY KEY,
    published_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    weights integer[] NOT NULL CHECK (cardinality(weights) = 5)
);

CREATE TABLE farm_leaderboard_scores (
    day date NOT NULL REFERENCES farm_leaderboard_publications(day) ON DELETE CASCADE,
    category text NOT NULL CHECK (category IN ('empire', 'wealth', 'farming', 'livestock', 'industry', 'city', 'sustainability')),
    player_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    score bigint NOT NULL CHECK (score > 0),
    PRIMARY KEY (day, category, player_uid)
);
CREATE INDEX farm_leaderboard_scores_order ON farm_leaderboard_scores (day, category, score DESC);

CREATE INDEX farm_progression_suspicious_harvests ON farm_progression_days (day, player_uid)
    WHERE track = 'farming' AND events > 5000;

-- The bound is deliberately above legitimate production even when both
-- fields and the shortest crops are used continuously.
CREATE VIEW farm_leaderboard_exclusions AS
SELECT player_uid FROM farm_leaderboard_holds
UNION
SELECT player_uid FROM farm_progression_days
WHERE track = 'farming' AND events > 5000 AND day BETWEEN (statement_timestamp() AT TIME ZONE 'UTC')::date - 7
    AND (statement_timestamp() AT TIME ZONE 'UTC')::date;

COMMIT;
