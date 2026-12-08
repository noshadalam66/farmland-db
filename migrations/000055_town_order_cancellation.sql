BEGIN;

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'cancel_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_prestige', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory'));

ALTER TABLE starter_farm_commands DROP CONSTRAINT starter_farm_commands_town_order_check,
    ADD CONSTRAINT starter_farm_commands_town_order_check CHECK (
        (action IN ('fulfil_town_order', 'cancel_town_order') AND town_order_key IN ('wheat_supply', 'flour_supply', 'milk_supply',
            'bread_supply', 'retail_yogurt', 'wholesale_rice', 'export_clothing')
            AND town_order_key IS NOT NULL AND town_order_date IS NOT NULL)
        OR (action NOT IN ('fulfil_town_order', 'cancel_town_order') AND town_order_key IS NULL AND town_order_date IS NULL)
    );

DROP INDEX starter_farm_commands_one_daily_order;
CREATE UNIQUE INDEX starter_farm_commands_one_daily_order
    ON starter_farm_commands (player_uid, town_order_date, town_order_key)
    WHERE action IN ('fulfil_town_order', 'cancel_town_order');

COMMIT;
