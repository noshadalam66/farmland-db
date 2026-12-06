BEGIN;

CREATE TABLE farm_leaderboard_reports (
    reporter_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    target_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    category text NOT NULL CHECK (category IN ('harvests', 'empire', 'wealth', 'farming', 'livestock', 'industry', 'city', 'sustainability')),
    reported_day date NOT NULL DEFAULT ((statement_timestamp() AT TIME ZONE 'UTC')::date),
    reported_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    CHECK (reporter_uid <> target_uid),
    PRIMARY KEY (reporter_uid, target_uid, category, reported_day)
);

CREATE INDEX farm_leaderboard_reports_target ON farm_leaderboard_reports (target_uid, reported_at DESC);

COMMIT;
