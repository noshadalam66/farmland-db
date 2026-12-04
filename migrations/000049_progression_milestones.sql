BEGIN;

ALTER TABLE starter_farms
    ADD COLUMN progression_gates boolean NOT NULL DEFAULT false,
    ADD COLUMN prestige integer NOT NULL DEFAULT 0 CHECK (prestige >= 0);

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_prestige'));
ALTER TABLE starter_farm_commands ADD COLUMN progression_season date,
    ADD CHECK ((progression_season IS NOT NULL) = (action = 'claim_season'));
CREATE UNIQUE INDEX farm_progression_one_season_reward ON starter_farm_commands (player_uid, progression_season)
    WHERE progression_season IS NOT NULL;
CREATE INDEX farm_progression_days_by_date ON farm_progression_days (player_uid, day);

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta
        CHECK ((reason IN ('crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund', 'factory_sale', 'season_reward') AND coin_delta > 0)
            OR (reason IN ('parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase', 'farmhand_hire', 'tractor_purchase', 'animal_treatment', 'hatchery_purchase', 'meat_processor_purchase', 'factory_build', 'factory_operating_cost', 'factory_service', 'factory_upgrade', 'factory_maintenance', 'city_operations')
                AND coin_delta < 0));

COMMIT;
