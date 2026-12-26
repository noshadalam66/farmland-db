-- FarmLand final table schema after migration 69 (farmland-db 1cabe3d).

-- Import into an empty MySQL 8.0.16+ or compatible MariaDB database.

-- Table structure only. PostgreSQL views, triggers, routines, and PostGIS are excluded.

-- The existing PostgreSQL FarmLand API requires a separate MySQL port.

SET NAMES utf8mb4;

SET time_zone = '+00:00';

CREATE TABLE `erased_player_accounts` (
  `account_digest` VARBINARY(32) NOT NULL,
  CONSTRAINT erased_player_accounts_account_digest_check CHECK ((octet_length(account_digest) = 32)),
  PRIMARY KEY (`account_digest`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_animal_ancestors` (
  `player_uid` VARCHAR(128) NOT NULL,
  `animal_id` CHAR(36) NOT NULL,
  `ancestor_id` CHAR(36) NOT NULL,
  PRIMARY KEY (`player_uid`, `animal_id`, `ancestor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_animals` (
  `animal_id` CHAR(36) DEFAULT (UUID()) NOT NULL,
  `player_uid` VARCHAR(128) NOT NULL,
  `species` TEXT NOT NULL,
  `acquired_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6)) NOT NULL,
  `product_ready_at` DATETIME(6),
  `sex` TEXT NOT NULL,
  `mother_id` CHAR(36),
  `father_id` CHAR(36),
  `mature_at` DATETIME(6),
  `watered` BOOLEAN DEFAULT false NOT NULL,
  `production_trait` SMALLINT DEFAULT 0 NOT NULL,
  `produced_units` INT DEFAULT 0 NOT NULL,
  `health` INT DEFAULT 80 NOT NULL,
  `purchase_price` INT,
  `born_at` DATETIME(6),
  `automated_cycle` BOOLEAN DEFAULT false NOT NULL,
  `processed_at` DATETIME(6),
  `yield_trait` SMALLINT DEFAULT 0 NOT NULL,
  `growth_trait` SMALLINT DEFAULT 0 NOT NULL,
  `resistance_trait` SMALLINT DEFAULT 0 NOT NULL,
  `temperament_trait` SMALLINT DEFAULT 0 NOT NULL,
  CONSTRAINT automated_poultry_cycle CHECK (((NOT automated_cycle) OR ((species IN ('chicken', 'duck')) AND (product_ready_at IS NOT NULL)))),
  CONSTRAINT farm_animals_check CHECK (((processed_at IS NULL) OR (product_ready_at IS NULL))),
  CONSTRAINT farm_animals_growth_trait_check CHECK (((growth_trait >= 0) AND (growth_trait <= 4))),
  CONSTRAINT farm_animals_health_check CHECK (((health >= 0) AND (health <= 100))),
  CONSTRAINT farm_animals_parent_pair CHECK ((((mother_id IS NULL) AND (father_id IS NULL)) OR ((mother_id IS NOT NULL) AND (father_id IS NOT NULL) AND (mother_id <> father_id) AND (animal_id <> mother_id) AND (animal_id <> father_id)))),
  CONSTRAINT farm_animals_produced_units_check CHECK ((produced_units >= 0)),
  CONSTRAINT farm_animals_production_trait_check CHECK (((production_trait >= 0) AND (production_trait <= 4))),
  CONSTRAINT farm_animals_purchase_price_check CHECK ((purchase_price >= 0)),
  CONSTRAINT farm_animals_resistance_trait_check CHECK (((resistance_trait >= 0) AND (resistance_trait <= 4))),
  CONSTRAINT farm_animals_sex_check CHECK ((sex IN ('female', 'male'))),
  CONSTRAINT farm_animals_species_check CHECK ((species IN ('goat', 'chicken', 'cow', 'sheep', 'duck', 'buffalo'))),
  CONSTRAINT farm_animals_temperament_trait_check CHECK (((temperament_trait >= 0) AND (temperament_trait <= 4))),
  CONSTRAINT farm_animals_water_requires_cycle CHECK (((NOT watered) OR (product_ready_at IS NOT NULL))),
  CONSTRAINT farm_animals_yield_trait_check CHECK (((yield_trait >= 0) AND (yield_trait <= 4))),
  PRIMARY KEY (`animal_id`),
  UNIQUE KEY `farm_animals_player_uid_animal_id_key` (`player_uid`, `animal_id`),
  KEY `farm_animals_player_idx` (`player_uid`, `acquired_at`, `animal_id`),
  KEY `farm_animals_recent_processed` (`player_uid`, `processed_at` DESC, `animal_id`),
  KEY `farm_automated_poultry_due` (`product_ready_at`, `player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_bakeries` (
  `player_uid` VARCHAR(128) NOT NULL,
  `ready_at` DATETIME(6),
  `queued_ready_at` DATETIME(6),
  CONSTRAINT farm_bakeries_queue_after_batch CHECK (((queued_ready_at IS NULL) OR ((ready_at IS NOT NULL) AND (queued_ready_at > ready_at)))),
  PRIMARY KEY (`player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_breeding` (
  `player_uid` VARCHAR(128) NOT NULL,
  `mother_id` CHAR(36) NOT NULL,
  `father_id` CHAR(36) NOT NULL,
  `ready_at` DATETIME(6) NOT NULL,
  `started_at` DATETIME(6),
  CONSTRAINT farm_breeding_check CHECK ((mother_id <> father_id)),
  PRIMARY KEY (`player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_crop_lots` (
  `lot_id` BIGINT NOT NULL AUTO_INCREMENT,
  `player_uid` VARCHAR(128) NOT NULL,
  `crop` VARCHAR(191) NOT NULL,
  `quantity` INT NOT NULL,
  `quality` TEXT NOT NULL,
  CONSTRAINT farm_crop_lots_crop_check CHECK ((crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit'))),
  CONSTRAINT farm_crop_lots_quality_check CHECK ((quality IN ('low', 'standard', 'high'))),
  CONSTRAINT farm_crop_lots_quantity_check CHECK ((quantity > 0)),
  PRIMARY KEY (`lot_id`),
  KEY `farm_crop_lots_fifo` (`player_uid`, `crop`, `lot_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_crop_sales_day` (
  `player_uid` VARCHAR(128) NOT NULL,
  `day` DATE NOT NULL,
  `crop` VARCHAR(191) NOT NULL,
  `units` BIGINT NOT NULL,
  `revenue` BIGINT DEFAULT 0 NOT NULL,
  CONSTRAINT farm_crop_sales_day_revenue_check CHECK ((revenue >= 0)),
  CONSTRAINT farm_crop_sales_day_units_check CHECK ((units > 0)),
  PRIMARY KEY (`player_uid`, `day`, `crop`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_expansion_plots` (
  `player_uid` VARCHAR(128) NOT NULL,
  `planted_crop` TEXT,
  `planted_at` DATETIME(6),
  `ready_at` DATETIME(6),
  `watered` BOOLEAN DEFAULT false NOT NULL,
  `fertilized` BOOLEAN DEFAULT false NOT NULL,
  `queued_crop` TEXT,
  `irrigated` BOOLEAN DEFAULT false NOT NULL,
  `last_crop` TEXT,
  `rotated` BOOLEAN DEFAULT false NOT NULL,
  `seed_batch_id` CHAR(36),
  `queued_seed_batch_id` CHAR(36),
  `reserved_seed_coins` INT DEFAULT 0 NOT NULL,
  `farmhand_used` BOOLEAN DEFAULT false NOT NULL,
  `soil_nutrients` INT DEFAULT 75 NOT NULL,
  `pests_treated` BOOLEAN DEFAULT false NOT NULL,
  CONSTRAINT farm_expansion_plots_care_requires_crop CHECK (((planted_at IS NOT NULL) OR ((NOT watered) AND (NOT fertilized)))),
  CONSTRAINT farm_expansion_plots_check CHECK ((((planted_crop IS NULL) AND (planted_at IS NULL) AND (ready_at IS NULL)) OR ((planted_crop IS NOT NULL) AND (planted_at IS NOT NULL) AND (ready_at IS NOT NULL) AND (ready_at > planted_at)))),
  CONSTRAINT farm_expansion_plots_check1 CHECK (((NOT rotated) OR (planted_crop IS NOT NULL))),
  CONSTRAINT farm_expansion_plots_check2 CHECK (((planted_crop IS NOT NULL) OR (seed_batch_id IS NULL))),
  CONSTRAINT farm_expansion_plots_check3 CHECK (((queued_crop IS NOT NULL) OR ((queued_seed_batch_id IS NULL) AND (reserved_seed_coins = 0)))),
  CONSTRAINT farm_expansion_plots_last_crop_check CHECK ((last_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit'))),
  CONSTRAINT farm_expansion_plots_planted_crop_check CHECK ((planted_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit'))),
  CONSTRAINT farm_expansion_plots_queue_requires_crop CHECK (((queued_crop IS NULL) OR ((planted_at IS NOT NULL) AND (queued_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit'))))),
  CONSTRAINT farm_expansion_plots_reserved_seed_coins_check CHECK ((reserved_seed_coins >= 0)),
  CONSTRAINT farm_expansion_plots_soil_nutrients_check CHECK (((soil_nutrients >= 0) AND (soil_nutrients <= 100))),
  PRIMARY KEY (`player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_factories` (
  `player_uid` VARCHAR(128) NOT NULL,
  `factory_code` VARCHAR(191) NOT NULL,
  `tier` INT DEFAULT 1 NOT NULL,
  `wear` INT DEFAULT 0 NOT NULL,
  CONSTRAINT farm_factories_tier_check CHECK (((tier >= 1) AND (tier <= 2))),
  CONSTRAINT farm_factories_wear_check CHECK (((wear >= 0) AND (wear <= 6))),
  PRIMARY KEY (`player_uid`, `factory_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_leaderboard_preferences` (
  `player_uid` VARCHAR(128) NOT NULL,
  `public_id` CHAR(36) DEFAULT (UUID()) NOT NULL,
  `enabled` BOOLEAN NOT NULL,
  CONSTRAINT farm_leaderboard_preferences_player_uid_check CHECK (((length(player_uid) >= 1) AND (length(player_uid) <= 128))),
  PRIMARY KEY (`player_uid`),
  UNIQUE KEY `farm_leaderboard_preferences_public_id_key` (`public_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_progression_tracks` (
  `player_uid` VARCHAR(128) NOT NULL,
  `track` VARCHAR(191) NOT NULL,
  `events` BIGINT NOT NULL,
  `xp` BIGINT NOT NULL,
  CONSTRAINT farm_progression_tracks_events_check CHECK ((events > 0)),
  CONSTRAINT farm_progression_tracks_track_check CHECK ((track IN ('farming', 'livestock', 'industry', 'settlement', 'trade', 'exploration', 'sustainability'))),
  CONSTRAINT farm_progression_tracks_xp_check CHECK ((xp >= 0)),
  PRIMARY KEY (`player_uid`, `track`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_town_buildings` (
  `building_id` CHAR(36) DEFAULT (UUID()) NOT NULL,
  `player_uid` VARCHAR(128) NOT NULL,
  `kind` TEXT NOT NULL,
  `built_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6)) NOT NULL,
  `move_in_at` DATETIME(6),
  `site_code` VARCHAR(191),
  `tier` SMALLINT DEFAULT 1 NOT NULL,
  `assigned_staff` SMALLINT DEFAULT 0 NOT NULL,
  `rotation` SMALLINT DEFAULT 0 NOT NULL,
  CONSTRAINT farm_town_buildings_assigned_staff_check CHECK ((((assigned_staff >= 0) AND (assigned_staff <= tier)) AND ((assigned_staff = 0) OR (kind IN ('school', 'college', 'clinic', 'hospital', 'pharmacy'))))),
  CONSTRAINT farm_town_buildings_check CHECK (((rotation IN (0, 90, 180, 270)) AND ((rotation = 0) OR (site_code IS NOT NULL)))),
  CONSTRAINT farm_town_buildings_kind_check CHECK ((kind IN ('road', 'cottage', 'water_tower', 'workshop', 'school', 'clinic', 'road_extension', 'power_station', 'water_treatment', 'rowhouse', 'park', 'hospital', 'apartment', 'grocery', 'restaurant', 'pharmacy', 'college', 'logistics_yard', 'fire_station', 'community_center', 'bridge', 'utility_hub', 'waste_center'))),
  CONSTRAINT farm_town_buildings_move_in_check CHECK (((move_in_at IS NULL) OR ((kind IN ('rowhouse', 'apartment')) AND (move_in_at >= built_at)))),
  CONSTRAINT farm_town_buildings_site_code_check CHECK (((site_code IS NULL) OR (site_code REGEXP '^[a-z]+:[1-9][0-9]?$'))),
  CONSTRAINT farm_town_buildings_tier_check CHECK ((tier IN (1, 2))),
  PRIMARY KEY (`building_id`),
  KEY `farm_town_buildings_player_idx` (`player_uid`, `built_at`, `building_id`),
  UNIQUE KEY `farm_town_buildings_unique_site` (`player_uid`, `site_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `starter_farms` (
  `player_uid` VARCHAR(128) NOT NULL,
  `revision` INT DEFAULT 0 NOT NULL,
  `wheat` INT DEFAULT 0 NOT NULL,
  `planted_at` DATETIME(6),
  `ready_at` DATETIME(6),
  `corn` INT DEFAULT 0 NOT NULL,
  `rice` INT DEFAULT 0 NOT NULL,
  `planted_crop` TEXT,
  `coins` INT DEFAULT 0 NOT NULL,
  `milk` INT DEFAULT 0 NOT NULL,
  `eggs` INT DEFAULT 0 NOT NULL,
  `flour` INT DEFAULT 0 NOT NULL,
  `bread` INT DEFAULT 0 NOT NULL,
  `bakery_storage_upgraded` BOOLEAN DEFAULT false NOT NULL,
  `starter_parcel_owned` BOOLEAN DEFAULT true NOT NULL,
  `watered` BOOLEAN DEFAULT false NOT NULL,
  `fertilized` BOOLEAN DEFAULT false NOT NULL,
  `queued_crop` TEXT,
  `vegetables` INT DEFAULT 0 NOT NULL,
  `potato` INT DEFAULT 0 NOT NULL,
  `barley` INT DEFAULT 0 NOT NULL,
  `soybean` INT DEFAULT 0 NOT NULL,
  `cotton` INT DEFAULT 0 NOT NULL,
  `sugarcane` INT DEFAULT 0 NOT NULL,
  `fruit` INT DEFAULT 0 NOT NULL,
  `irrigated` BOOLEAN DEFAULT false NOT NULL,
  `last_crop` TEXT,
  `rotated` BOOLEAN DEFAULT false NOT NULL,
  `seed_batch_id` CHAR(36),
  `queued_seed_batch_id` CHAR(36),
  `reserved_seed_coins` INT DEFAULT 0 NOT NULL,
  `farmhand_used` BOOLEAN DEFAULT false NOT NULL,
  `soil_nutrients` INT DEFAULT 75 NOT NULL,
  `pests_treated` BOOLEAN DEFAULT false NOT NULL,
  `tractor_owned` BOOLEAN DEFAULT false NOT NULL,
  `wool` INT DEFAULT 0 NOT NULL,
  `hatchery_owned` BOOLEAN DEFAULT false NOT NULL,
  `poultry_feed` INT DEFAULT 0 NOT NULL,
  `meat_processor_owned` BOOLEAN DEFAULT false NOT NULL,
  `meat` INT DEFAULT 0 NOT NULL,
  `hides` INT DEFAULT 0 NOT NULL,
  `progression_gates` BOOLEAN DEFAULT false NOT NULL,
  `prestige` INT DEFAULT 0 NOT NULL,
  `town_zoning` JSON DEFAULT ('{}') NOT NULL,
  `coast_fished_at` DATETIME(6),
  `shellfish_farm_owned` BOOLEAN DEFAULT false NOT NULL,
  `shellfish_ready_at` DATETIME(6),
  `town_networks` JSON DEFAULT ('{}') NOT NULL,
  `regional_adaptations` JSON DEFAULT ('[]') NOT NULL,
  `farm_layout` JSON NULL,
  `farm_kitchen` JSON NULL,
  `farm_orders` JSON NULL,
  CONSTRAINT starter_farms_barley_check CHECK ((barley >= 0)),
  CONSTRAINT starter_farms_bread_storage_check CHECK (((bread >= 0) AND (bread <= CASE WHEN bakery_storage_upgraded THEN 12 ELSE 3 END))),
  CONSTRAINT starter_farms_care_requires_crop CHECK (((planted_at IS NOT NULL) OR ((NOT watered) AND (NOT fertilized)))),
  CONSTRAINT starter_farms_check CHECK ((((planted_at IS NULL) AND (ready_at IS NULL)) OR ((planted_at IS NOT NULL) AND (ready_at IS NOT NULL) AND (ready_at > planted_at)))),
  CONSTRAINT starter_farms_check1 CHECK (((NOT rotated) OR (planted_crop IS NOT NULL))),
  CONSTRAINT starter_farms_check2 CHECK (((planted_crop IS NOT NULL) OR (seed_batch_id IS NULL))),
  CONSTRAINT starter_farms_check3 CHECK (((queued_crop IS NOT NULL) OR ((queued_seed_batch_id IS NULL) AND (reserved_seed_coins = 0)))),
  CONSTRAINT starter_farms_check4 CHECK (((shellfish_ready_at IS NULL) OR shellfish_farm_owned)),
  CONSTRAINT starter_farms_coins_check CHECK ((coins >= 0)),
  CONSTRAINT starter_farms_corn_check CHECK ((corn >= 0)),
  CONSTRAINT starter_farms_cotton_check CHECK ((cotton >= 0)),
  CONSTRAINT starter_farms_crop_matches_plot CHECK (((planted_crop IS NULL) = (planted_at IS NULL))),
  CONSTRAINT starter_farms_eggs_check CHECK ((eggs >= 0)),
  CONSTRAINT starter_farms_flour_check CHECK ((flour >= 0)),
  CONSTRAINT starter_farms_fruit_check CHECK ((fruit >= 0)),
  CONSTRAINT starter_farms_hides_check CHECK ((hides >= 0)),
  CONSTRAINT starter_farms_last_crop_check CHECK ((last_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit'))),
  CONSTRAINT starter_farms_meat_check CHECK ((meat >= 0)),
  CONSTRAINT starter_farms_milk_check CHECK ((milk >= 0)),
  CONSTRAINT starter_farms_planted_crop_check CHECK ((planted_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit'))),
  CONSTRAINT starter_farms_player_uid_check CHECK (((length(player_uid) >= 1) AND (length(player_uid) <= 128))),
  CONSTRAINT starter_farms_potato_check CHECK ((potato >= 0)),
  CONSTRAINT starter_farms_poultry_feed_check CHECK (((poultry_feed >= 0) AND (poultry_feed <= 6))),
  CONSTRAINT starter_farms_prestige_check CHECK ((prestige >= 0)),
  CONSTRAINT starter_farms_queue_requires_crop CHECK (((queued_crop IS NULL) OR ((planted_at IS NOT NULL) AND (queued_crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit'))))),
  CONSTRAINT starter_farms_regional_adaptations_check CHECK (JSON_TYPE(regional_adaptations) = 'ARRAY' AND JSON_LENGTH(regional_adaptations) <= 6 AND JSON_CONTAINS(JSON_ARRAY('windbreak','drainage','greenhouse','row_covers','frost_shelter','raised_beds'), regional_adaptations)),
  CONSTRAINT starter_farms_reserved_seed_coins_check CHECK ((reserved_seed_coins >= 0)),
  CONSTRAINT starter_farms_revision_check CHECK ((revision >= 0)),
  CONSTRAINT starter_farms_rice_check CHECK ((rice >= 0)),
  CONSTRAINT starter_farms_soil_nutrients_check CHECK (((soil_nutrients >= 0) AND (soil_nutrients <= 100))),
  CONSTRAINT starter_farms_soybean_check CHECK ((soybean >= 0)),
  CONSTRAINT starter_farms_starter_parcel_required CHECK ((starter_parcel_owned OR (planted_at IS NULL))),
  CONSTRAINT starter_farms_sugarcane_check CHECK ((sugarcane >= 0)),
  CONSTRAINT starter_farms_town_networks_check CHECK ((JSON_TYPE(town_networks) = 'OBJECT')),
  CONSTRAINT starter_farms_town_zoning_check CHECK ((JSON_TYPE(town_zoning) = 'OBJECT')),
  CONSTRAINT starter_farms_vegetables_check CHECK ((vegetables >= 0)),
  CONSTRAINT starter_farms_wheat_check CHECK ((wheat >= 0)),
  CONSTRAINT starter_farms_wool_check CHECK ((wool >= 0)),
  PRIMARY KEY (`player_uid`),
  KEY `farm_poultry_feed_pending` (`player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_factory_batches` (
  `batch_id` BIGINT NOT NULL AUTO_INCREMENT,
  `player_uid` VARCHAR(128) NOT NULL,
  `factory_code` VARCHAR(191) NOT NULL,
  `recipe_code` TEXT NOT NULL,
  `ready_at` DATETIME(6) NOT NULL,
  `outputs` JSON NOT NULL,
  `quality` TEXT DEFAULT 'standard' NOT NULL,
  `starts_at` DATETIME(6),
  `reservation` JSON,
  `paused_at` DATETIME(6),
  `boosted` BOOLEAN DEFAULT false NOT NULL,
  CONSTRAINT farm_factory_batches_outputs_check CHECK ((JSON_TYPE(outputs) = 'OBJECT')),
  CONSTRAINT farm_factory_batches_quality_check CHECK ((quality IN ('standard', 'premium'))),
  CONSTRAINT farm_factory_batches_reservation_check CHECK (((reservation IS NULL) OR (JSON_TYPE(reservation) = 'OBJECT'))),
  PRIMARY KEY (`batch_id`),
  KEY `farm_factory_batches_queue` (`player_uid`, `factory_code`, `batch_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_factory_fresh_lots` (
  `lot_id` BIGINT NOT NULL AUTO_INCREMENT,
  `player_uid` VARCHAR(128) NOT NULL,
  `product_code` VARCHAR(191) NOT NULL,
  `quantity` INT NOT NULL,
  `expires_at` DATETIME(6) NOT NULL,
  CONSTRAINT farm_factory_fresh_lots_product_code_check CHECK ((product_code IN ('cheese', 'butter', 'yogurt', 'packaged_meat'))),
  CONSTRAINT farm_factory_fresh_lots_quantity_check CHECK ((quantity > 0)),
  PRIMARY KEY (`lot_id`),
  KEY `farm_factory_fresh_lots_expiry` (`player_uid`, `product_code`, `expires_at`, `lot_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_factory_services` (
  `player_uid` VARCHAR(128) NOT NULL,
  `service_code` VARCHAR(191) NOT NULL,
  CONSTRAINT farm_factory_services_service_code_check CHECK ((service_code IN ('cold_storage', 'utilities', 'packaging', 'warehouse_upgrade'))),
  PRIMARY KEY (`player_uid`, `service_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_factory_stock` (
  `player_uid` VARCHAR(128) NOT NULL,
  `product_code` VARCHAR(191) NOT NULL,
  `quantity` INT NOT NULL,
  CONSTRAINT farm_factory_stock_quantity_check CHECK ((quantity >= 0)),
  PRIMARY KEY (`player_uid`, `product_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_finance_day` (
  `player_uid` VARCHAR(128) NOT NULL,
  `day` DATE NOT NULL,
  `revenue` BIGINT NOT NULL,
  `expenses` BIGINT NOT NULL,
  `refunds` BIGINT NOT NULL,
  CONSTRAINT farm_finance_day_expenses_check CHECK ((expenses >= 0)),
  CONSTRAINT farm_finance_day_refunds_check CHECK ((refunds >= 0)),
  CONSTRAINT farm_finance_day_revenue_check CHECK ((revenue >= 0)),
  PRIMARY KEY (`player_uid`, `day`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_grain_mills` (
  `player_uid` VARCHAR(128) NOT NULL,
  `ready_at` DATETIME(6),
  PRIMARY KEY (`player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_leaderboard_holds` (
  `player_uid` VARCHAR(128) NOT NULL,
  `reason` TEXT NOT NULL,
  `created_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6)) NOT NULL,
  CONSTRAINT farm_leaderboard_holds_reason_check CHECK (((length(reason) >= 1) AND (length(reason) <= 160))),
  PRIMARY KEY (`player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_progression_days` (
  `player_uid` VARCHAR(128) NOT NULL,
  `track` VARCHAR(191) NOT NULL,
  `day` DATE NOT NULL,
  `events` INT NOT NULL,
  CONSTRAINT farm_progression_days_events_check CHECK ((events > 0)),
  PRIMARY KEY (`player_uid`, `track`, `day`),
  KEY `farm_progression_days_by_date` (`player_uid`, `day`),
  KEY `farm_progression_suspicious_harvests` (`day`, `player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_leaderboard_publications` (
  `day` DATE NOT NULL,
  `published_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6)) NOT NULL,
  `weights` JSON NOT NULL,
  CONSTRAINT farm_leaderboard_publications_weights_check CHECK ((JSON_LENGTH(weights) = 5)),
  PRIMARY KEY (`day`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_leaderboard_reports` (
  `reporter_uid` VARCHAR(128) NOT NULL,
  `target_uid` VARCHAR(128) NOT NULL,
  `category` VARCHAR(191) NOT NULL,
  `reported_day` DATE DEFAULT (UTC_DATE()) NOT NULL,
  `reported_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6)) NOT NULL,
  CONSTRAINT farm_leaderboard_reports_category_check CHECK ((category IN ('harvests', 'empire', 'wealth', 'farming', 'livestock', 'industry', 'city', 'sustainability'))),
  CONSTRAINT farm_leaderboard_reports_check CHECK ((reporter_uid <> target_uid)),
  PRIMARY KEY (`reporter_uid`, `target_uid`, `category`, `reported_day`),
  KEY `farm_leaderboard_reports_target` (`target_uid`, `reported_at` DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_leaderboard_scores` (
  `day` DATE NOT NULL,
  `category` VARCHAR(191) NOT NULL,
  `player_uid` VARCHAR(128) NOT NULL,
  `score` BIGINT NOT NULL,
  `region_id` VARCHAR(191),
  CONSTRAINT farm_leaderboard_scores_category_check CHECK ((category IN ('empire', 'wealth', 'farming', 'livestock', 'industry', 'city', 'sustainability'))),
  CONSTRAINT farm_leaderboard_scores_score_check CHECK ((score > 0)),
  PRIMARY KEY (`day`, `category`, `player_uid`),
  KEY `farm_leaderboard_scores_order` (`day`, `category`, `score` DESC),
  KEY `farm_leaderboard_scores_region_order` (`day`, `category`, `region_id`, `score` DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_reward_offers` (
  `id` CHAR(36) NOT NULL,
  `player_uid` VARCHAR(128) NOT NULL,
  `command` JSON,
  `world_id` CHAR(36),
  `coins` INT NOT NULL,
  `required_views` INT NOT NULL,
  `expires_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6) + INTERVAL 7 DAY) NOT NULL,
  `closed` BOOLEAN DEFAULT false NOT NULL,
  `claimed_at` DATETIME(6),
  CONSTRAINT farm_reward_offers_coins_check CHECK ((coins > 0)),
  CONSTRAINT farm_reward_offers_required_views_check CHECK (((required_views >= 3) AND (required_views <= 5))),
  `active_player_uid` VARCHAR(128) GENERATED ALWAYS AS (CASE WHEN NOT closed THEN player_uid END) STORED,
  PRIMARY KEY (`id`),
  UNIQUE KEY `farm_reward_offers_active` (`active_player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_reward_views` (
  `id` CHAR(36) NOT NULL,
  `offer_id` CHAR(36) NOT NULL,
  `ad_unit` TEXT NOT NULL,
  `issued_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6)) NOT NULL,
  `expires_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6) + INTERVAL 24 HOUR) NOT NULL,
  `provider_transaction` VARCHAR(191),
  `verified_at` DATETIME(6),
  PRIMARY KEY (`id`),
  UNIQUE KEY `farm_reward_views_provider_transaction_key` (`provider_transaction`),
  KEY `farm_reward_views_offer` (`offer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_simulation_timers` (
  `player_uid` VARCHAR(128) NOT NULL,
  `activity` VARCHAR(191) NOT NULL,
  `subject` VARCHAR(191) NOT NULL,
  `next_due_at` DATETIME(6) NOT NULL,
  `completed_at` DATETIME(6),
  `simulation_version` INT DEFAULT 1 NOT NULL,
  PRIMARY KEY (`player_uid`, `activity`, `subject`),
  KEY `farm_simulation_pending_due` (`next_due_at`, `player_uid`, `activity`, `subject`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_wallet_entries` (
  `player_uid` VARCHAR(128) NOT NULL,
  `command_id` CHAR(36) NOT NULL,
  `reason` TEXT NOT NULL,
  `coin_delta` INT NOT NULL,
  `balance_after` INT NOT NULL,
  `created_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6)) NOT NULL,
  CONSTRAINT farm_wallet_entries_balance_after_check CHECK ((balance_after >= 0)),
  CONSTRAINT farm_wallet_entries_reason_matches_delta CHECK ((((reason IN ('coastal_sale', 'crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund', 'factory_sale', 'season_reward', 'quest_reward', 'factory_refund', 'farm_order', 'login_reward')) AND (coin_delta > 0)) OR ((reason IN ('coastal_investment', 'regional_investment', 'parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase', 'farmhand_hire', 'tractor_purchase', 'animal_treatment', 'hatchery_purchase', 'meat_processor_purchase', 'factory_build', 'factory_operating_cost', 'factory_service', 'factory_upgrade', 'factory_maintenance', 'city_operations', 'animal_feed_purchase', 'field_expansion', 'fence_purchase', 'kitchen_purchase')) AND (coin_delta < 0)))),
  PRIMARY KEY (`player_uid`, `command_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `farm_world_parcels` (
  `world_id` CHAR(36) NOT NULL,
  `parcel_code` VARCHAR(191) NOT NULL,
  `bought_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6)) NOT NULL,
  CONSTRAINT farm_world_parcels_parcel_code_check CHECK ((parcel_code REGEXP '^[0-3]-[0-3]$')),
  PRIMARY KEY (`world_id`, `parcel_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `native_provider_sessions` (
  `session_id` VARCHAR(191) NOT NULL,
  `challenge` TEXT NOT NULL,
  `provider` TEXT NOT NULL,
  `expires_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6) + INTERVAL 5 MINUTE) NOT NULL,
  `pairing_code` TEXT NOT NULL,
  `attempts` SMALLINT DEFAULT 0 NOT NULL,
  `verified_uid` VARCHAR(128),
  CONSTRAINT native_provider_sessions_attempts_check CHECK (((attempts >= 0) AND (attempts <= 5))),
  CONSTRAINT native_provider_sessions_challenge_check CHECK ((challenge REGEXP '^[a-f0-9]{64}$')),
  CONSTRAINT native_provider_sessions_pairing_code_check CHECK ((pairing_code REGEXP '^[a-f0-9]{8}$')),
  CONSTRAINT native_provider_sessions_provider_check CHECK ((provider IN ('google.com', 'apple.com'))),
  CONSTRAINT native_provider_sessions_session_id_check CHECK ((session_id REGEXP '^[a-f0-9]{64}$')),
  PRIMARY KEY (`session_id`),
  KEY `native_provider_sessions_expiry` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `player_email_verification` (
  `player_uid` VARCHAR(128) NOT NULL,
  `recipient_digest` VARBINARY(32) NOT NULL,
  `code_digest` VARBINARY(32),
  `expires_at` DATETIME(6) NOT NULL,
  `resent_after` DATETIME(6) NOT NULL,
  `send_day` DATE NOT NULL,
  `sends` SMALLINT NOT NULL,
  `attempts` SMALLINT DEFAULT 0 NOT NULL,
  `verified_digest` VARBINARY(32),
  CONSTRAINT player_email_verification_attempts_check CHECK (((attempts >= 0) AND (attempts <= 5))),
  CONSTRAINT player_email_verification_code_digest_check CHECK ((octet_length(code_digest) = 32)),
  CONSTRAINT player_email_verification_player_uid_check CHECK (((length(player_uid) >= 1) AND (length(player_uid) <= 128))),
  CONSTRAINT player_email_verification_recipient_digest_check CHECK ((octet_length(recipient_digest) = 32)),
  CONSTRAINT player_email_verification_sends_check CHECK (((sends >= 1) AND (sends <= 5))),
  CONSTRAINT player_email_verification_verified_digest_check CHECK ((octet_length(verified_digest) = 32)),
  PRIMARY KEY (`player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `player_profiles` (
  `player_uid` VARCHAR(128) NOT NULL,
  `display_name` TEXT NOT NULL,
  `farm_name` TEXT NOT NULL,
  `revision` INT DEFAULT 1 NOT NULL,
  `updated_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6)) NOT NULL,
  CONSTRAINT player_profiles_display_name_check CHECK (((char_length(display_name) <= 32) AND (display_name NOT REGEXP '[[:cntrl:]]'))),
  CONSTRAINT player_profiles_farm_name_check CHECK (((char_length(farm_name) <= 48) AND (farm_name NOT REGEXP '[[:cntrl:]]'))),
  CONSTRAINT player_profiles_player_uid_check CHECK (((char_length(player_uid) >= 1) AND (char_length(player_uid) <= 128))),
  CONSTRAINT player_profiles_revision_check CHECK ((revision > 0)),
  PRIMARY KEY (`player_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `starter_farm_commands` (
  `player_uid` VARCHAR(128) NOT NULL,
  `command_id` CHAR(36) NOT NULL,
  `action` VARCHAR(191) NOT NULL,
  `expected_revision` INT NOT NULL,
  `response` JSON NOT NULL,
  `crop` TEXT,
  `plot_id` TEXT,
  `animal_species` TEXT,
  `animal_id` CHAR(36),
  `partner_id` CHAR(36),
  `building_kind` TEXT,
  `town_order_key` VARCHAR(191),
  `town_order_date` DATE,
  `parcel_code` TEXT,
  `industry_code` TEXT,
  `town_site` TEXT,
  `city_budget_period` DATE,
  `progression_season` DATE,
  `quest_period` DATE,
  `town_building_id` CHAR(36),
  `town_zone` TEXT,
  `town_rotation` SMALLINT DEFAULT 0 NOT NULL,
  `town_network_key` TEXT,
  `town_network_open` BOOLEAN,
  `layout_request` VARCHAR(64) NULL,
  CONSTRAINT starter_farm_commands_action_check CHECK ((action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal', 'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour', 'fish_coast', 'build_shellfish_farm', 'seed_shellfish', 'harvest_shellfish', 'build_town', 'zone_town_site', 'buy_regional_adaptation', 'set_town_network', 'upgrade_town_service', 'assign_town_staff', 'release_town_staff', 'fulfil_town_order', 'cancel_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery', 'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_daily_quest', 'claim_weekly_quest', 'claim_prestige', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory', 'shape_field', 'place_farm_item', 'build_fence', 'buy_kitchen', 'cook', 'collect_kitchen', 'deliver_order', 'discard_order', 'claim_daily_reward', 'clear_withered'))),
  CONSTRAINT starter_farm_commands_animal_matches_action CHECK (((animal_id IS NOT NULL) = (action IN ('feed_animal', 'water_animal', 'collect_animal', 'start_breeding', 'treat_animal', 'process_animal')))),
  CONSTRAINT starter_farm_commands_animal_species_check CHECK ((animal_species IN ('goat', 'chicken', 'cow', 'sheep', 'duck', 'buffalo'))),
  CONSTRAINT starter_farm_commands_building_kind_check CHECK ((building_kind IN ('road', 'cottage', 'water_tower', 'workshop', 'school', 'clinic', 'road_extension', 'power_station', 'water_treatment', 'rowhouse', 'park', 'hospital', 'apartment', 'grocery', 'restaurant', 'pharmacy', 'college', 'logistics_yard', 'fire_station', 'community_center', 'bridge', 'utility_hub', 'waste_center'))),
  CONSTRAINT starter_farm_commands_building_matches_action CHECK (((building_kind IS NOT NULL) = (action = 'build_town'))),
  CONSTRAINT starter_farm_commands_check CHECK (((town_zone IS NOT NULL) = (action = 'zone_town_site'))),
  CONSTRAINT starter_farm_commands_check1 CHECK (((city_budget_period IS NOT NULL) = (action = 'pay_city_services'))),
  CONSTRAINT starter_farm_commands_check2 CHECK (((progression_season IS NOT NULL) = (action = 'claim_season'))),
  CONSTRAINT starter_farm_commands_check3 CHECK (((town_zone IS NULL) OR ((town_site IS NOT NULL) AND (town_zone IN ('default', 'residential', 'commercial', 'education', 'healthcare', 'industrial', 'infrastructure', 'recreation'))))),
  CONSTRAINT starter_farm_commands_check4 CHECK (((town_rotation IN (0, 90, 180, 270)) AND ((town_rotation = 0) OR ((action = 'build_town') AND (town_site IS NOT NULL))))),
  CONSTRAINT starter_farm_commands_check5 CHECK (((action = 'set_town_network') = (town_network_key IS NOT NULL))),
  CONSTRAINT starter_farm_commands_check6 CHECK (((town_network_key IS NOT NULL) = (town_network_open IS NOT NULL))),
  CONSTRAINT starter_farm_commands_crop_check CHECK ((crop IN ('wheat', 'corn', 'rice', 'vegetables', 'potato', 'barley', 'soybean', 'cotton', 'sugarcane', 'fruit'))),
  CONSTRAINT starter_farm_commands_crop_matches_action CHECK (((action = 'plant') OR ((action IN ('sell', 'queue_crop', 'plant_both')) AND (crop IS NOT NULL)) OR ((action NOT IN ('plant', 'sell', 'queue_crop', 'plant_both')) AND (crop IS NULL)))),
  CONSTRAINT starter_farm_commands_expected_revision_check CHECK ((expected_revision >= 0)),
  CONSTRAINT starter_farm_commands_industry_code_check CHECK (((industry_code IS NOT NULL) = (action IN ('build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory')))),
  CONSTRAINT starter_farm_commands_partner_matches_action CHECK (((partner_id IS NOT NULL) = (action = 'start_breeding'))),
  CONSTRAINT starter_farm_commands_plot_id_check CHECK ((plot_id IN ('starter', 'expansion'))),
  CONSTRAINT starter_farm_commands_plot_matches_action CHECK (((plot_id IS NULL) OR (action IN ('plant', 'harvest', 'water', 'fertilize', 'queue_crop', 'clear_crop_queue', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'clear_withered')))),
  CONSTRAINT starter_farm_commands_quest_period_check CHECK ((((quest_period IS NOT NULL) = (action IN ('claim_daily_quest', 'claim_weekly_quest', 'claim_daily_reward'))) AND ((action <> 'claim_weekly_quest') OR (WEEKDAY(quest_period) = 0)))),
  CONSTRAINT starter_farm_commands_species_matches_action CHECK (((animal_species IS NOT NULL) = (action = 'buy_animal'))),
  CONSTRAINT starter_farm_commands_town_building_id_check CHECK (((town_building_id IS NOT NULL) = (action IN ('upgrade_town_service', 'assign_town_staff', 'release_town_staff')))),
  CONSTRAINT starter_farm_commands_town_network_key_check CHECK (((town_network_key IS NULL) OR (town_network_key IN ('west:road', 'east:road', 'west:water', 'east:water', 'west:power', 'east:power', 'west:wastewater', 'east:wastewater')))),
  CONSTRAINT starter_farm_commands_town_order_check CHECK ((((action IN ('fulfil_town_order', 'cancel_town_order')) AND (town_order_key IN ('wheat_supply', 'flour_supply', 'milk_supply', 'bread_supply', 'retail_yogurt', 'wholesale_rice', 'export_clothing')) AND (town_order_key IS NOT NULL) AND (town_order_date IS NOT NULL)) OR ((action NOT IN ('fulfil_town_order', 'cancel_town_order')) AND (town_order_key IS NULL) AND (town_order_date IS NULL)))),
  CONSTRAINT starter_farm_commands_town_site_check CHECK (((town_site IS NULL) OR (action IN ('build_town', 'zone_town_site')))),
  CONSTRAINT starter_farm_commands_world_parcel_check CHECK ((((action = 'buy_world_parcel') AND (parcel_code IS NOT NULL) AND (parcel_code REGEXP '^[0-3]-[0-3]$')) OR ((action <> 'buy_world_parcel') AND (parcel_code IS NULL)))),
  `daily_order_key` VARCHAR(191) GENERATED ALWAYS AS (CASE WHEN action IN ('fulfil_town_order','cancel_town_order') THEN town_order_key END) STORED,
  PRIMARY KEY (`player_uid`, `command_id`),
  UNIQUE KEY `farm_city_one_payment_per_week` (`player_uid`, `city_budget_period`),
  UNIQUE KEY `farm_progression_one_quest_reward` (`player_uid`, `action`, `quest_period`),
  UNIQUE KEY `farm_progression_one_season_reward` (`player_uid`, `progression_season`),
  UNIQUE KEY `starter_farm_commands_one_daily_order` (`player_uid`, `town_order_date`, `daily_order_key`),
  KEY `starter_farm_field_harvest_receipts_idx` (`player_uid`, `action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE `world_requests` (
  `player_uid` VARCHAR(128) NOT NULL,
  `world_id` CHAR(36) DEFAULT (UUID()) NOT NULL,
  `request_id` CHAR(36) NOT NULL,
  `latitude` DOUBLE NOT NULL,
  `longitude` DOUBLE NOT NULL,
  `area_km2` INT NOT NULL,
  `status` TEXT DEFAULT 'queued' NOT NULL,
  `created_at` DATETIME(6) DEFAULT (UTC_TIMESTAMP(6)) NOT NULL,
  `lease_id` CHAR(36),
  `lease_expires_at` DATETIME(6),
  `artifact_id` CHAR(36),
  `failure_code` TEXT,
  `side_meters` INT,
  `boundary` JSON,
  CONSTRAINT world_request_artifact_state CHECK (((status = 'ready') = (artifact_id IS NOT NULL))),
  CONSTRAINT world_request_failure_state CHECK (((status = 'failed') = (failure_code IS NOT NULL))),
  CONSTRAINT world_request_lease_state CHECK ((((status = 'generating') AND (lease_id IS NOT NULL) AND (lease_expires_at IS NOT NULL)) OR ((status <> 'generating') AND (lease_id IS NULL) AND (lease_expires_at IS NULL)))),
  CONSTRAINT world_requests_area_km2_check CHECK ((area_km2 IN (1, 4, 9))),
  CONSTRAINT world_requests_check CHECK (((boundary IS NULL) OR ((side_meters IS NOT NULL) AND (JSON_TYPE(boundary) = 'ARRAY') AND ((JSON_LENGTH(boundary) >= 3) AND (JSON_LENGTH(boundary) <= 24))))),
  CONSTRAINT world_requests_latitude_check CHECK (((latitude >= (-80)) AND (latitude <= (80)))),
  CONSTRAINT world_requests_longitude_check CHECK (((longitude >= (-180)) AND (longitude < (180)))),
  CONSTRAINT world_requests_player_uid_check CHECK (((length(player_uid) >= 1) AND (length(player_uid) <= 128))),
  CONSTRAINT world_requests_side_meters_check CHECK (side_meters IS NULL OR (side_meters BETWEEN 500 AND 3000 AND area_km2 = POW(1 + ((side_meters - 1) DIV 1000), 2))),
  CONSTRAINT world_requests_status_check CHECK ((status IN ('queued', 'generating', 'ready', 'failed'))),
  PRIMARY KEY (`player_uid`),
  UNIQUE KEY `world_requests_world_id_key` (`world_id`),
  KEY `world_requests_expired_lease_idx` (`lease_expires_at`),
  KEY `world_requests_queue_idx` (`created_at`, `world_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

ALTER TABLE `farm_animal_ancestors` ADD CONSTRAINT `farm_animal_ancestors_player_uid_ancestor_id_fkey` FOREIGN KEY (`player_uid`, `ancestor_id`) REFERENCES `farm_animals` (`player_uid`, `animal_id`) ON DELETE CASCADE;

ALTER TABLE `farm_animal_ancestors` ADD CONSTRAINT `farm_animal_ancestors_player_uid_animal_id_fkey` FOREIGN KEY (`player_uid`, `animal_id`) REFERENCES `farm_animals` (`player_uid`, `animal_id`) ON DELETE CASCADE;

ALTER TABLE `farm_animals` ADD CONSTRAINT `farm_animals_player_uid_father_id_fkey` FOREIGN KEY (`player_uid`, `father_id`) REFERENCES `farm_animals` (`player_uid`, `animal_id`);

ALTER TABLE `farm_animals` ADD CONSTRAINT `farm_animals_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_animals` ADD CONSTRAINT `farm_animals_player_uid_mother_id_fkey` FOREIGN KEY (`player_uid`, `mother_id`) REFERENCES `farm_animals` (`player_uid`, `animal_id`);

ALTER TABLE `farm_bakeries` ADD CONSTRAINT `farm_bakeries_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_breeding` ADD CONSTRAINT `farm_breeding_player_uid_father_id_fkey` FOREIGN KEY (`player_uid`, `father_id`) REFERENCES `farm_animals` (`player_uid`, `animal_id`);

ALTER TABLE `farm_breeding` ADD CONSTRAINT `farm_breeding_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_breeding` ADD CONSTRAINT `farm_breeding_player_uid_mother_id_fkey` FOREIGN KEY (`player_uid`, `mother_id`) REFERENCES `farm_animals` (`player_uid`, `animal_id`);

ALTER TABLE `farm_crop_lots` ADD CONSTRAINT `farm_crop_lots_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_crop_sales_day` ADD CONSTRAINT `farm_crop_sales_day_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_expansion_plots` ADD CONSTRAINT `farm_expansion_plots_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_factories` ADD CONSTRAINT `farm_factories_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_factory_batches` ADD CONSTRAINT `farm_factory_batches_player_uid_factory_code_fkey` FOREIGN KEY (`player_uid`, `factory_code`) REFERENCES `farm_factories` (`player_uid`, `factory_code`) ON DELETE CASCADE;

ALTER TABLE `farm_factory_fresh_lots` ADD CONSTRAINT `farm_factory_fresh_lots_player_uid_product_code_fkey` FOREIGN KEY (`player_uid`, `product_code`) REFERENCES `farm_factory_stock` (`player_uid`, `product_code`) ON DELETE CASCADE;

ALTER TABLE `farm_factory_services` ADD CONSTRAINT `farm_factory_services_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_factory_stock` ADD CONSTRAINT `farm_factory_stock_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_finance_day` ADD CONSTRAINT `farm_finance_day_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_grain_mills` ADD CONSTRAINT `farm_grain_mills_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_leaderboard_holds` ADD CONSTRAINT `farm_leaderboard_holds_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_leaderboard_reports` ADD CONSTRAINT `farm_leaderboard_reports_reporter_uid_fkey` FOREIGN KEY (`reporter_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_leaderboard_reports` ADD CONSTRAINT `farm_leaderboard_reports_target_uid_fkey` FOREIGN KEY (`target_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_leaderboard_scores` ADD CONSTRAINT `farm_leaderboard_scores_day_fkey` FOREIGN KEY (`day`) REFERENCES `farm_leaderboard_publications` (`day`) ON DELETE CASCADE;

ALTER TABLE `farm_leaderboard_scores` ADD CONSTRAINT `farm_leaderboard_scores_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_progression_days` ADD CONSTRAINT `farm_progression_days_player_uid_track_fkey` FOREIGN KEY (`player_uid`, `track`) REFERENCES `farm_progression_tracks` (`player_uid`, `track`) ON DELETE CASCADE;

ALTER TABLE `farm_progression_tracks` ADD CONSTRAINT `farm_progression_tracks_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_reward_offers` ADD CONSTRAINT `farm_reward_offers_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_reward_views` ADD CONSTRAINT `farm_reward_views_offer_id_fkey` FOREIGN KEY (`offer_id`) REFERENCES `farm_reward_offers` (`id`) ON DELETE CASCADE;

ALTER TABLE `farm_simulation_timers` ADD CONSTRAINT `farm_simulation_timers_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_town_buildings` ADD CONSTRAINT `farm_town_buildings_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;

ALTER TABLE `farm_wallet_entries` ADD CONSTRAINT `farm_wallet_entries_player_uid_command_id_fkey` FOREIGN KEY (`player_uid`, `command_id`) REFERENCES `starter_farm_commands` (`player_uid`, `command_id`) ON DELETE CASCADE;

ALTER TABLE `farm_world_parcels` ADD CONSTRAINT `farm_world_parcels_world_id_fkey` FOREIGN KEY (`world_id`) REFERENCES `world_requests` (`world_id`) ON DELETE CASCADE;

ALTER TABLE `starter_farm_commands` ADD CONSTRAINT `starter_farm_commands_player_uid_fkey` FOREIGN KEY (`player_uid`) REFERENCES `starter_farms` (`player_uid`) ON DELETE CASCADE;
