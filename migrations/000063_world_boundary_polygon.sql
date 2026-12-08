BEGIN;
ALTER TABLE world_requests ADD COLUMN boundary jsonb
    CHECK (boundary IS NULL OR (side_meters IS NOT NULL AND jsonb_typeof(boundary) = 'array'
        AND jsonb_array_length(boundary) BETWEEN 3 AND 24));
COMMIT;
