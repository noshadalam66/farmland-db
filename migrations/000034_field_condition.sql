BEGIN;

ALTER TABLE starter_farms
    ADD COLUMN soil_nutrients integer NOT NULL DEFAULT 75 CHECK (soil_nutrients BETWEEN 0 AND 100),
    ADD COLUMN pests_treated boolean NOT NULL DEFAULT false;

ALTER TABLE farm_expansion_plots
    ADD COLUMN soil_nutrients integer NOT NULL DEFAULT 75 CHECK (soil_nutrients BETWEEN 0 AND 100),
    ADD COLUMN pests_treated boolean NOT NULL DEFAULT false;

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests')),
    DROP CONSTRAINT starter_farm_commands_plot_matches_action,
    ADD CONSTRAINT starter_farm_commands_plot_matches_action CHECK (
        plot_id IS NULL OR action IN ('plant', 'harvest', 'water', 'fertilize', 'queue_crop', 'clear_crop_queue', 'install_irrigation', 'hire_farmhand', 'treat_pests')
    );

COMMIT;
