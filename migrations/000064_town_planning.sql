BEGIN;

ALTER TABLE starter_farms ADD COLUMN town_zoning jsonb NOT NULL DEFAULT '{}',
    ADD CHECK (jsonb_typeof(town_zoning) = 'object');

ALTER TABLE farm_town_buildings ADD COLUMN rotation smallint NOT NULL DEFAULT 0,
    ADD CHECK (rotation IN (0, 90, 180, 270) AND (rotation = 0 OR site_code IS NOT NULL));

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_check,
    ADD CONSTRAINT starter_farm_commands_town_site_check CHECK (town_site IS NULL OR action IN ('build_town', 'zone_town_site')),
    ADD COLUMN town_zone text,
    ADD COLUMN town_rotation smallint NOT NULL DEFAULT 0,
    ADD CHECK ((town_zone IS NOT NULL) = (action = 'zone_town_site')),
    ADD CHECK (town_zone IS NULL OR (town_site IS NOT NULL AND town_zone IN
        ('default', 'residential', 'commercial', 'education', 'healthcare', 'industrial', 'infrastructure', 'recreation'))),
    ADD CHECK (town_rotation IN (0, 90, 180, 270) AND
        (town_rotation = 0 OR (action = 'build_town' AND town_site IS NOT NULL)));

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'zone_town_site', 'upgrade_town_service', 'assign_town_staff', 'release_town_staff', 'fulfil_town_order', 'cancel_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_daily_quest', 'claim_weekly_quest', 'claim_prestige', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory'));

COMMIT;
