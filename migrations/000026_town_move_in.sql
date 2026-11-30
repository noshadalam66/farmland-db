BEGIN;

ALTER TABLE farm_town_buildings
    ADD COLUMN move_in_at timestamptz;

UPDATE farm_town_buildings
SET move_in_at = built_at
WHERE kind = 'rowhouse';

ALTER TABLE farm_town_buildings
    ADD CONSTRAINT farm_town_buildings_move_in_check
    CHECK (move_in_at IS NULL OR (kind = 'rowhouse' AND move_in_at >= built_at));

COMMIT;
