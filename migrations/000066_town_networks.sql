BEGIN;

ALTER TABLE starter_farms ADD COLUMN town_networks jsonb NOT NULL DEFAULT '{}',
    ADD CHECK (jsonb_typeof(town_networks) = 'object');

ALTER TABLE starter_farm_commands ADD COLUMN town_network_key text,
    ADD COLUMN town_network_open boolean,
    ADD CHECK ((action = 'set_town_network') = (town_network_key IS NOT NULL)),
    ADD CHECK ((town_network_key IS NOT NULL) = (town_network_open IS NOT NULL)),
    ADD CHECK (town_network_key IS NULL OR town_network_key IN
        ('west:road', 'east:road', 'west:water', 'east:water', 'west:power', 'east:power',
         'west:wastewater', 'east:wastewater'));

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'fish_coast', 'build_shellfish_farm', 'seed_shellfish', 'harvest_shellfish', 'build_town', 'zone_town_site', 'set_town_network', 'upgrade_town_service', 'assign_town_staff', 'release_town_staff', 'fulfil_town_order', 'cancel_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_daily_quest', 'claim_weekly_quest', 'claim_prestige', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory'));

COMMIT;
