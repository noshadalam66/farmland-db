BEGIN;

CREATE TABLE farm_factories (
    player_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    factory_code text NOT NULL,
    PRIMARY KEY (player_uid, factory_code)
);

CREATE TABLE farm_factory_batches (
    batch_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    player_uid text NOT NULL,
    factory_code text NOT NULL,
    recipe_code text NOT NULL,
    ready_at timestamptz NOT NULL,
    outputs jsonb NOT NULL CHECK (jsonb_typeof(outputs) = 'object'),
    FOREIGN KEY (player_uid, factory_code) REFERENCES farm_factories(player_uid, factory_code) ON DELETE CASCADE
);
CREATE INDEX farm_factory_batches_queue ON farm_factory_batches (player_uid, factory_code, batch_id);

CREATE TABLE farm_factory_stock (
    player_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    product_code text NOT NULL,
    quantity integer NOT NULL CHECK (quantity >= 0),
    PRIMARY KEY (player_uid, product_code)
);

CREATE OR REPLACE FUNCTION sync_farm_simulation_timer() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    source jsonb;
    uid text;
    subject_id text;
    due timestamptz;
BEGIN
    source := CASE WHEN TG_OP = 'DELETE' THEN to_jsonb(OLD) ELSE to_jsonb(NEW) END;
    uid := source->>'player_uid';
    subject_id := COALESCE(source->>COALESCE(TG_ARGV[2], 'animal_id'), '');
    IF TG_OP <> 'DELETE' THEN
        due := (source->>TG_ARGV[1])::timestamptz;
    END IF;
    IF due IS NULL THEN
        DELETE FROM farm_simulation_timers
        WHERE player_uid = uid AND activity = TG_ARGV[0] AND subject = subject_id;
    ELSE
        INSERT INTO farm_simulation_timers(player_uid, activity, subject, next_due_at)
        VALUES (uid, TG_ARGV[0], subject_id, due)
        ON CONFLICT (player_uid, activity, subject) DO UPDATE
        SET next_due_at = EXCLUDED.next_due_at, completed_at = NULL
        WHERE farm_simulation_timers.next_due_at IS DISTINCT FROM EXCLUDED.next_due_at;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER sync_factory_batch_timer
AFTER INSERT OR UPDATE OF ready_at OR DELETE ON farm_factory_batches
FOR EACH ROW EXECUTE FUNCTION sync_farm_simulation_timer('factory_batch', 'ready_at', 'batch_id');

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product'));
ALTER TABLE starter_farm_commands
    ADD COLUMN industry_code text,
    ADD CHECK ((industry_code IS NOT NULL) =
        (action IN ('build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product')));

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta
        CHECK ((reason IN ('crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund', 'factory_sale') AND coin_delta > 0)
            OR (reason IN ('parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase', 'farmhand_hire', 'tractor_purchase', 'animal_treatment', 'hatchery_purchase', 'meat_processor_purchase', 'factory_build', 'factory_operating_cost')
                AND coin_delta < 0));

COMMIT;
