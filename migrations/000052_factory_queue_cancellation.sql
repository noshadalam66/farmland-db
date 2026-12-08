BEGIN;

ALTER TABLE farm_factory_batches ADD COLUMN starts_at timestamptz,
    ADD COLUMN reservation jsonb CHECK (reservation IS NULL OR jsonb_typeof(reservation) = 'object');

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_prestige', 'cancel_factory_batch'));
ALTER TABLE starter_farm_commands DROP CONSTRAINT starter_farm_commands_industry_code_check,
    ADD CONSTRAINT starter_farm_commands_industry_code_check CHECK ((industry_code IS NOT NULL) =
        (action IN ('build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product',
          'build_factory_service', 'upgrade_factory', 'service_factory', 'cancel_factory_batch')));

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta
        CHECK ((reason IN ('crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund', 'factory_sale', 'season_reward', 'factory_refund') AND coin_delta > 0)
            OR (reason IN ('parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase', 'farmhand_hire', 'tractor_purchase', 'animal_treatment', 'hatchery_purchase', 'meat_processor_purchase', 'factory_build', 'factory_operating_cost', 'factory_service', 'factory_upgrade', 'factory_maintenance', 'city_operations')
                AND coin_delta < 0));

CREATE OR REPLACE FUNCTION roll_up_farm_wallet_entry() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    transaction_day date := (NEW.created_at AT TIME ZONE 'UTC')::date;
BEGIN
    INSERT INTO farm_finance_day VALUES (
        NEW.player_uid, transaction_day,
        CASE WHEN NEW.reason NOT IN ('seed_refund', 'factory_refund') THEN GREATEST(0, NEW.coin_delta) ELSE 0 END,
        GREATEST(0, -NEW.coin_delta),
        CASE WHEN NEW.reason IN ('seed_refund', 'factory_refund') THEN NEW.coin_delta ELSE 0 END
    ) ON CONFLICT (player_uid, day) DO UPDATE
    SET revenue = farm_finance_day.revenue + EXCLUDED.revenue,
        expenses = farm_finance_day.expenses + EXCLUDED.expenses,
        refunds = farm_finance_day.refunds + EXCLUDED.refunds;

    IF NEW.reason = 'crop_sale' THEN
        INSERT INTO farm_crop_sales_day
        SELECT NEW.player_uid, transaction_day, crop, 1 FROM starter_farm_commands
        WHERE player_uid = NEW.player_uid AND command_id = NEW.command_id AND crop IS NOT NULL
        ON CONFLICT (player_uid, day, crop) DO UPDATE SET units = farm_crop_sales_day.units + 1;
    END IF;
    RETURN NEW;
END;
$$;

COMMIT;
