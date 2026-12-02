BEGIN;

ALTER TABLE starter_farms
    ADD COLUMN vegetables integer NOT NULL DEFAULT 0 CHECK (vegetables >= 0),
    ADD COLUMN potato integer NOT NULL DEFAULT 0 CHECK (potato >= 0),
    ADD COLUMN barley integer NOT NULL DEFAULT 0 CHECK (barley >= 0),
    ADD COLUMN soybean integer NOT NULL DEFAULT 0 CHECK (soybean >= 0),
    ADD COLUMN cotton integer NOT NULL DEFAULT 0 CHECK (cotton >= 0),
    ADD COLUMN sugarcane integer NOT NULL DEFAULT 0 CHECK (sugarcane >= 0),
    ADD COLUMN fruit integer NOT NULL DEFAULT 0 CHECK (fruit >= 0),
    DROP CONSTRAINT starter_farms_planted_crop_check,
    ADD CHECK (planted_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit')),
    DROP CONSTRAINT starter_farms_queue_requires_crop,
    ADD CONSTRAINT starter_farms_queue_requires_crop CHECK (queued_crop IS NULL OR (planted_at IS NOT NULL AND queued_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit')));

ALTER TABLE farm_expansion_plots
    DROP CONSTRAINT farm_expansion_plots_planted_crop_check,
    ADD CHECK (planted_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit')),
    DROP CONSTRAINT farm_expansion_plots_queue_requires_crop,
    ADD CONSTRAINT farm_expansion_plots_queue_requires_crop CHECK (queued_crop IS NULL OR (planted_at IS NOT NULL AND queued_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit')));

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_crop_check,
    ADD CHECK (crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit'));

COMMIT;
