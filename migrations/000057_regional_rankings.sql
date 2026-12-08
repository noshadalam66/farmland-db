BEGIN;

ALTER TABLE farm_leaderboard_scores ADD COLUMN region_id text;
CREATE INDEX farm_leaderboard_scores_region_order
    ON farm_leaderboard_scores (day, category, region_id, score DESC) WHERE region_id IS NOT NULL;

COMMIT;
