BEGIN;

ALTER TABLE world_requests
    ADD COLUMN side_meters integer,
    ADD CONSTRAINT world_requests_side_meters_check CHECK (
        side_meters IS NULL OR (
            side_meters BETWEEN 500 AND 3000 AND
            area_km2 = (1 + (side_meters - 1) / 1000) ^ 2
        )
    );

COMMIT;
