-- Import after kitchen-orders.sql and before the API with the daily login
-- reward. A player claims the reward once per UTC day; claims on consecutive
-- days build a seven-day streak that pays more each day.
-- The claim is a farm command whose quest_period holds the day it was
-- claimed for, so the existing unique key on (player_uid, action,
-- quest_period) allows one claim a day. Its coins are login_reward entries.
-- These lists keep everything kitchen-orders.sql allows.
-- The import can be repeated.
ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check CHECK ((action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal', 'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour', 'fish_coast', 'build_shellfish_farm', 'seed_shellfish', 'harvest_shellfish', 'build_town', 'zone_town_site', 'buy_regional_adaptation', 'set_town_network', 'upgrade_town_service', 'assign_town_staff', 'release_town_staff', 'fulfil_town_order', 'cancel_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery', 'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_daily_quest', 'claim_weekly_quest', 'claim_prestige', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory', 'buy_supply', 'shape_field', 'place_farm_item', 'build_fence', 'buy_kitchen', 'cook', 'collect_kitchen', 'deliver_order', 'discard_order', 'claim_daily_reward')));

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_quest_period_check,
    ADD CONSTRAINT starter_farm_commands_quest_period_check CHECK ((((quest_period IS NOT NULL) = (action IN ('claim_daily_quest', 'claim_weekly_quest', 'claim_daily_reward'))) AND ((action <> 'claim_weekly_quest') OR (WEEKDAY(quest_period) = 0))));

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta CHECK ((((reason IN ('coastal_sale', 'crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund', 'factory_sale', 'season_reward', 'quest_reward', 'factory_refund', 'farm_order', 'login_reward')) AND (coin_delta > 0)) OR ((reason IN ('coastal_investment', 'regional_investment', 'parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase', 'farmhand_hire', 'tractor_purchase', 'animal_treatment', 'hatchery_purchase', 'meat_processor_purchase', 'factory_build', 'factory_operating_cost', 'factory_service', 'factory_upgrade', 'factory_maintenance', 'city_operations', 'construction_material_purchase', 'animal_feed_purchase', 'field_expansion', 'fence_purchase', 'kitchen_purchase')) AND (coin_delta < 0))));
