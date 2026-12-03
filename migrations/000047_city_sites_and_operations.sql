BEGIN;

ALTER TABLE farm_town_buildings
    DROP CONSTRAINT farm_town_buildings_kind_check,
    ADD CONSTRAINT farm_town_buildings_kind_check
        CHECK (kind IN ('road', 'cottage', 'water_tower', 'workshop', 'school', 'clinic', 'road_extension', 'power_station', 'water_treatment', 'rowhouse', 'park', 'hospital', 'apartment', 'grocery', 'restaurant', 'pharmacy', 'college', 'logistics_yard', 'fire_station', 'community_center', 'bridge', 'utility_hub', 'waste_center'));

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_building_kind_check,
    ADD CONSTRAINT starter_farm_commands_building_kind_check
        CHECK (building_kind IN ('road', 'cottage', 'water_tower', 'workshop', 'school', 'clinic', 'road_extension', 'power_station', 'water_treatment', 'rowhouse', 'park', 'hospital', 'apartment', 'grocery', 'restaurant', 'pharmacy', 'college', 'logistics_yard', 'fire_station', 'community_center', 'bridge', 'utility_hub', 'waste_center'));

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services'));
ALTER TABLE farm_town_buildings
    ADD COLUMN site_code text CHECK (site_code IS NULL OR site_code ~ '^[a-z]+:[1-9][0-9]?$');
CREATE UNIQUE INDEX farm_town_buildings_unique_site ON farm_town_buildings (player_uid, site_code)
    WHERE site_code IS NOT NULL;

ALTER TABLE starter_farm_commands
    ADD COLUMN town_site text,
    ADD COLUMN city_budget_period date,
    ADD CHECK (town_site IS NULL OR action = 'build_town'),
    ADD CHECK ((city_budget_period IS NOT NULL) = (action = 'pay_city_services'));
CREATE UNIQUE INDEX farm_city_one_payment_per_week ON starter_farm_commands (player_uid, city_budget_period)
    WHERE city_budget_period IS NOT NULL;

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta
        CHECK ((reason IN ('crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund', 'factory_sale') AND coin_delta > 0)
            OR (reason IN ('parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase', 'farmhand_hire', 'tractor_purchase', 'animal_treatment', 'hatchery_purchase', 'meat_processor_purchase', 'factory_build', 'factory_operating_cost', 'factory_service', 'factory_upgrade', 'factory_maintenance', 'city_operations')
                AND coin_delta < 0));

COMMIT;
