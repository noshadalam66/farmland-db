BEGIN;

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both')),
    DROP CONSTRAINT starter_farm_commands_crop_matches_action,
    ADD CONSTRAINT starter_farm_commands_crop_matches_action CHECK (
        action = 'plant'
        OR (action IN ('sell', 'queue_crop', 'plant_both') AND crop IS NOT NULL)
        OR (action NOT IN ('plant', 'sell', 'queue_crop', 'plant_both') AND crop IS NULL)
    );

CREATE INDEX starter_farm_field_harvest_receipts_idx ON starter_farm_commands (player_uid, action)
    WHERE action IN ('harvest', 'harvest_both');

DROP INDEX starter_farm_harvest_receipts_idx;

COMMIT;
