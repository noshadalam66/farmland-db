BEGIN;

ALTER TABLE starter_farms
    ADD COLUMN hatchery_owned boolean NOT NULL DEFAULT false,
    ADD COLUMN poultry_feed integer NOT NULL DEFAULT 0 CHECK (poultry_feed BETWEEN 0 AND 6);
ALTER TABLE farm_animals
    ADD COLUMN purchase_price integer CHECK (purchase_price >= 0),
    ADD COLUMN born_at timestamptz,
    ADD COLUMN automated_cycle boolean NOT NULL DEFAULT false,
    ADD CONSTRAINT automated_poultry_cycle CHECK (
        NOT automated_cycle OR (species IN ('chicken', 'duck') AND product_ready_at IS NOT NULL)
    );
UPDATE farm_animals SET born_at = acquired_at WHERE mother_id IS NOT NULL;
ALTER TABLE farm_breeding ADD COLUMN started_at timestamptz;
CREATE INDEX farm_poultry_feed_pending ON starter_farms (player_uid) WHERE poultry_feed > 0;
CREATE INDEX farm_automated_poultry_due ON farm_animals (product_ready_at, player_uid) WHERE automated_cycle;

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed')),
    DROP CONSTRAINT starter_farm_commands_animal_matches_action,
    ADD CONSTRAINT starter_farm_commands_animal_matches_action
        CHECK ((animal_id IS NOT NULL) = (action IN ('feed_animal', 'water_animal', 'collect_animal', 'start_breeding', 'treat_animal')));

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta
        CHECK ((reason IN ('crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund') AND coin_delta > 0)
            OR (reason IN ('parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase', 'farmhand_hire', 'tractor_purchase', 'animal_treatment', 'hatchery_purchase')
                AND coin_delta < 0));

COMMIT;
