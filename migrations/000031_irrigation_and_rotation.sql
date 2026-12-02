BEGIN;

ALTER TABLE starter_farms
    ADD COLUMN irrigated boolean NOT NULL DEFAULT false,
    ADD COLUMN last_crop text CHECK (last_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit')),
    ADD COLUMN rotated boolean NOT NULL DEFAULT false,
    ADD CHECK (NOT rotated OR planted_crop IS NOT NULL);

ALTER TABLE farm_expansion_plots
    ADD COLUMN irrigated boolean NOT NULL DEFAULT false,
    ADD COLUMN last_crop text CHECK (last_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit')),
    ADD COLUMN rotated boolean NOT NULL DEFAULT false,
    ADD CHECK (NOT rotated OR planted_crop IS NOT NULL);

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation')),
    DROP CONSTRAINT starter_farm_commands_plot_matches_action,
    ADD CONSTRAINT starter_farm_commands_plot_matches_action CHECK (
        plot_id IS NULL OR action IN ('plant', 'harvest', 'water', 'fertilize', 'queue_crop', 'clear_crop_queue', 'install_irrigation')
    );

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta
        CHECK ((reason IN ('crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale') AND coin_delta > 0)
            OR (reason IN ('parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase')
                AND coin_delta < 0));

COMMIT;
