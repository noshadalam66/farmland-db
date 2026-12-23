-- Import after farm-layout.sql and before the API with the farm kitchen and
-- the order board. The kitchen makes cake, thread, cheese, butter and yogurt
-- from farm goods; the order board asks for goods and pays coins.
-- Farms without a kitchen or saved orders keep NULL until the player acts.
-- The import can be repeated.
SET @farmland_kitchen_ddl = IF(
    EXISTS (SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'starter_farms'
          AND COLUMN_NAME = 'farm_kitchen'),
    'SELECT 1',
    'ALTER TABLE starter_farms ADD COLUMN farm_kitchen JSON NULL');
PREPARE farmland_kitchen_stmt FROM @farmland_kitchen_ddl;
EXECUTE farmland_kitchen_stmt;
DEALLOCATE PREPARE farmland_kitchen_stmt;
SET @farmland_kitchen_ddl = IF(
    EXISTS (SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'starter_farms'
          AND COLUMN_NAME = 'farm_orders'),
    'SELECT 1',
    'ALTER TABLE starter_farms ADD COLUMN farm_orders JSON NULL');
PREPARE farmland_kitchen_stmt FROM @farmland_kitchen_ddl;
EXECUTE farmland_kitchen_stmt;
DEALLOCATE PREPARE farmland_kitchen_stmt;
SET @farmland_kitchen_ddl = NULL;

-- Kitchen and order commands keep their request (for example cook:cake or
-- deliver:7) in layout_request, added by farm-layout.sql.
-- These two lists keep everything farm-layout.sql allows.
ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check CHECK ((action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal', 'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour', 'fish_coast', 'build_shellfish_farm', 'seed_shellfish', 'harvest_shellfish', 'build_town', 'zone_town_site', 'buy_regional_adaptation', 'set_town_network', 'upgrade_town_service', 'assign_town_staff', 'release_town_staff', 'fulfil_town_order', 'cancel_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery', 'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_daily_quest', 'claim_weekly_quest', 'claim_prestige', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory', 'buy_supply', 'shape_field', 'place_farm_item', 'build_fence', 'buy_kitchen', 'cook', 'collect_kitchen', 'deliver_order', 'discard_order')));

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta CHECK ((((reason IN ('coastal_sale', 'crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund', 'factory_sale', 'season_reward', 'quest_reward', 'factory_refund', 'farm_order')) AND (coin_delta > 0)) OR ((reason IN ('coastal_investment', 'regional_investment', 'parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase', 'farmhand_hire', 'tractor_purchase', 'animal_treatment', 'hatchery_purchase', 'meat_processor_purchase', 'factory_build', 'factory_operating_cost', 'factory_service', 'factory_upgrade', 'factory_maintenance', 'city_operations', 'construction_material_purchase', 'animal_feed_purchase', 'field_expansion', 'fence_purchase', 'kitchen_purchase')) AND (coin_delta < 0))));

-- Collecting from the kitchen counts as industry and delivering an order as
-- trade, so both earn XP like the factories and town orders.
DROP FUNCTION IF EXISTS farm_progression_event;
DELIMITER //
CREATE FUNCTION farm_progression_event(action_code VARCHAR(64)) RETURNS VARCHAR(16)
DETERMINISTIC NO SQL
RETURN CASE
    WHEN action_code IN ('harvest', 'harvest_both') THEN 'farming'
    WHEN action_code IN ('collect_animal', 'collect_offspring') THEN 'livestock'
    WHEN action_code IN ('collect_flour', 'collect_bread', 'collect_factory_batch', 'collect_kitchen') THEN 'industry'
    WHEN action_code IN ('build_town', 'pay_city_services') THEN 'settlement'
    WHEN action_code IN ('fulfil_town_order', 'deliver_order') THEN 'trade'
    WHEN action_code IN ('buy_starter_parcel', 'buy_parcel', 'buy_world_parcel') THEN 'exploration'
    WHEN action_code IN ('install_irrigation', 'treat_pests', 'treat_animal') THEN 'sustainability'
END//
DELIMITER ;
