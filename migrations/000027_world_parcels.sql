BEGIN;

CREATE TABLE farm_world_parcels (
    world_id uuid NOT NULL REFERENCES world_requests (world_id) ON DELETE CASCADE,
    parcel_code text NOT NULL CHECK (parcel_code ~ '^[0-3]-[0-3]$'),
    bought_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    PRIMARY KEY (world_id, parcel_code)
);

ALTER TABLE starter_farm_commands
    ADD COLUMN parcel_code text,
    ADD CONSTRAINT starter_farm_commands_world_parcel_check
        CHECK ((action = 'buy_world_parcel' AND parcel_code IS NOT NULL AND parcel_code ~ '^[0-3]-[0-3]$')
               OR (action <> 'buy_world_parcel' AND parcel_code IS NULL)),
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel'));

COMMIT;
