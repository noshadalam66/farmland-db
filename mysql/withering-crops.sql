-- Import after daily-reward.sql and before the API with withering crops.
-- A ripe crop that is not harvested in time withers. A withered field gives
-- no harvest: the player clears it with clear_withered, a field command
-- (with plot_id) that earns no XP, so farm_progression_event, which has no
-- track for it, stays as it is.
-- These lists keep everything daily-reward.sql allows.
-- The import can be repeated.
ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check CHECK ((action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal', 'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour', 'fish_coast', 'build_shellfish_farm', 'seed_shellfish', 'harvest_shellfish', 'build_town', 'zone_town_site', 'buy_regional_adaptation', 'set_town_network', 'upgrade_town_service', 'assign_town_staff', 'release_town_staff', 'fulfil_town_order', 'cancel_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery', 'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_daily_quest', 'claim_weekly_quest', 'claim_prestige', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory', 'buy_supply', 'shape_field', 'place_farm_item', 'build_fence', 'buy_kitchen', 'cook', 'collect_kitchen', 'deliver_order', 'discard_order', 'claim_daily_reward', 'clear_withered')));

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_plot_matches_action,
    ADD CONSTRAINT starter_farm_commands_plot_matches_action CHECK (((plot_id IS NULL) OR (action IN ('plant', 'harvest', 'water', 'fertilize', 'queue_crop', 'clear_crop_queue', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'clear_withered'))));
