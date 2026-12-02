BEGIN;

ALTER TABLE starter_farms
    ADD COLUMN seed_batch_id uuid,
    ADD COLUMN queued_seed_batch_id uuid,
    ADD COLUMN reserved_seed_coins integer NOT NULL DEFAULT 0 CHECK (reserved_seed_coins >= 0),
    ADD CHECK (planted_crop IS NOT NULL OR seed_batch_id IS NULL),
    ADD CHECK (queued_crop IS NOT NULL OR (queued_seed_batch_id IS NULL AND reserved_seed_coins = 0));

ALTER TABLE farm_expansion_plots
    ADD COLUMN seed_batch_id uuid,
    ADD COLUMN queued_seed_batch_id uuid,
    ADD COLUMN reserved_seed_coins integer NOT NULL DEFAULT 0 CHECK (reserved_seed_coins >= 0),
    ADD CHECK (planted_crop IS NOT NULL OR seed_batch_id IS NULL),
    ADD CHECK (queued_crop IS NOT NULL OR (queued_seed_batch_id IS NULL AND reserved_seed_coins = 0));

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta
        CHECK ((reason IN ('crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund') AND coin_delta > 0)
            OR (reason IN ('parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase')
                AND coin_delta < 0));

COMMIT;
