BEGIN;

ALTER TABLE farm_factory_batches ADD COLUMN paused_at timestamptz,
    ADD COLUMN boosted boolean NOT NULL DEFAULT false;

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat', 'build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product', 'build_factory_service', 'upgrade_factory', 'service_factory', 'pay_city_services', 'claim_season', 'claim_prestige', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory'));
ALTER TABLE starter_farm_commands DROP CONSTRAINT starter_farm_commands_industry_code_check,
    ADD CONSTRAINT starter_farm_commands_industry_code_check CHECK ((industry_code IS NOT NULL) =
        (action IN ('build_factory', 'queue_factory_batch', 'collect_factory_batch', 'sell_factory_product',
          'build_factory_service', 'upgrade_factory', 'service_factory', 'cancel_factory_batch', 'pause_factory', 'resume_factory', 'boost_factory')));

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
    IF TG_OP <> 'DELETE' AND source->>'paused_at' IS NULL THEN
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

DROP TRIGGER sync_factory_batch_timer ON farm_factory_batches;
CREATE TRIGGER sync_factory_batch_timer
AFTER INSERT OR UPDATE OF ready_at, paused_at OR DELETE ON farm_factory_batches
FOR EACH ROW EXECUTE FUNCTION sync_farm_simulation_timer('factory_batch', 'ready_at', 'batch_id');

COMMIT;
