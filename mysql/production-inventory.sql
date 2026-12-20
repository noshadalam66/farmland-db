-- Import before the matching API deploy. Existing farms start with empty supply stock.
CREATE TABLE IF NOT EXISTS farm_production_stock (
    player_uid VARCHAR(128) COLLATE utf8mb4_bin NOT NULL,
    supply_code VARCHAR(16) COLLATE utf8mb4_bin NOT NULL,
    quantity INT NOT NULL,
    PRIMARY KEY (player_uid, supply_code),
    CONSTRAINT farm_production_stock_quantity CHECK (quantity BETWEEN 1 AND 9999),
    CONSTRAINT farm_production_stock_code CHECK (supply_code IN (
      'wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean',
      'cotton', 'sugarcane', 'fruit', 'timber', 'stone', 'brick')),
    CONSTRAINT farm_production_stock_farm FOREIGN KEY (player_uid)
        REFERENCES starter_farms (player_uid) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS farm_queued_seed_stock (
    player_uid VARCHAR(128) COLLATE utf8mb4_bin NOT NULL,
    plot_id VARCHAR(9) COLLATE utf8mb4_bin NOT NULL,
    crop VARCHAR(16) COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (player_uid, plot_id),
    CONSTRAINT farm_queued_seed_stock_plot CHECK (plot_id IN ('starter', 'expansion')),
    CONSTRAINT farm_queued_seed_stock_crop CHECK (crop IN (
      'wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean',
      'cotton', 'sugarcane', 'fruit')),
    CONSTRAINT farm_queued_seed_stock_farm FOREIGN KEY (player_uid)
        REFERENCES starter_farms (player_uid) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS farm_supply_purchase_details (
    player_uid VARCHAR(128) COLLATE utf8mb4_bin NOT NULL,
    command_id CHAR(36) COLLATE utf8mb4_bin NOT NULL,
    supply_code VARCHAR(16) COLLATE utf8mb4_bin NOT NULL,
    quantity INT NOT NULL,
    PRIMARY KEY (player_uid, command_id),
    CONSTRAINT farm_supply_purchase_details_quantity CHECK (quantity BETWEEN 1 AND 99),
    CONSTRAINT farm_supply_purchase_details_receipt FOREIGN KEY (player_uid, command_id)
        REFERENCES starter_farm_commands (player_uid, command_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- Preserve existing command and ledger categories while admitting supply purchases.
ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check CHECK ((action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal', 'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour', 'fish_coast', 'build_shellfish_farm', 'seed_shellfish', 'harvest_shellfish', 'build_town', 'zone_town_site', 'buy_regional_adaptation', 'set_town_network', 'upgrade_town_service', 'assign_town_staff', 'release_town_staff', 'fulfil_town_order', 'cancel_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery', 'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_daily_quest', 'claim_weekly_quest', 'claim_prestige', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory', 'buy_supply')));

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta CHECK ((((reason IN ('coastal_sale', 'crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund', 'factory_sale', 'season_reward', 'quest_reward', 'factory_refund')) AND (coin_delta > 0)) OR ((reason IN ('coastal_investment', 'regional_investment', 'parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase', 'construction_material_purchase', 'farmhand_hire', 'tractor_purchase', 'animal_treatment', 'hatchery_purchase', 'meat_processor_purchase', 'factory_build', 'factory_operating_cost', 'factory_service', 'factory_upgrade', 'factory_maintenance', 'city_operations')) AND (coin_delta < 0))));
