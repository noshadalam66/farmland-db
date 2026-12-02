BEGIN;

CREATE TABLE farm_simulation_timers (
    player_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    activity text NOT NULL,
    subject text NOT NULL,
    next_due_at timestamptz NOT NULL,
    completed_at timestamptz,
    simulation_version integer NOT NULL DEFAULT 1,
    PRIMARY KEY (player_uid, activity, subject)
);

CREATE INDEX farm_simulation_pending_due ON farm_simulation_timers
    (next_due_at, player_uid, activity, subject) WHERE completed_at IS NULL;

CREATE FUNCTION sync_farm_simulation_timer() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    source jsonb;
    uid text;
    subject_id text;
    due timestamptz;
BEGIN
    source := CASE WHEN TG_OP = 'DELETE' THEN to_jsonb(OLD) ELSE to_jsonb(NEW) END;
    uid := source->>'player_uid';
    subject_id := COALESCE(source->>'animal_id', '');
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

CREATE TRIGGER sync_starter_crop_timer
AFTER INSERT OR UPDATE OF ready_at OR DELETE ON starter_farms
FOR EACH ROW EXECUTE FUNCTION sync_farm_simulation_timer('starter_crop', 'ready_at');

INSERT INTO farm_simulation_timers(player_uid, activity, subject, next_due_at)
SELECT player_uid, 'starter_crop', '', ready_at FROM starter_farms WHERE ready_at IS NOT NULL;

CREATE TRIGGER sync_expansion_crop_timer
AFTER INSERT OR UPDATE OF ready_at OR DELETE ON farm_expansion_plots
FOR EACH ROW EXECUTE FUNCTION sync_farm_simulation_timer('expansion_crop', 'ready_at');

INSERT INTO farm_simulation_timers(player_uid, activity, subject, next_due_at)
SELECT player_uid, 'expansion_crop', '', ready_at FROM farm_expansion_plots WHERE ready_at IS NOT NULL;

CREATE TRIGGER sync_animal_product_timer
AFTER INSERT OR UPDATE OF product_ready_at OR DELETE ON farm_animals
FOR EACH ROW EXECUTE FUNCTION sync_farm_simulation_timer('animal_product', 'product_ready_at');

INSERT INTO farm_simulation_timers(player_uid, activity, subject, next_due_at)
SELECT player_uid, 'animal_product', animal_id::text, product_ready_at FROM farm_animals WHERE product_ready_at IS NOT NULL;

CREATE TRIGGER sync_breeding_timer
AFTER INSERT OR UPDATE OF ready_at OR DELETE ON farm_breeding
FOR EACH ROW EXECUTE FUNCTION sync_farm_simulation_timer('breeding', 'ready_at');

INSERT INTO farm_simulation_timers(player_uid, activity, subject, next_due_at)
SELECT player_uid, 'breeding', '', ready_at FROM farm_breeding WHERE ready_at IS NOT NULL;

CREATE TRIGGER sync_mill_timer
AFTER INSERT OR UPDATE OF ready_at OR DELETE ON farm_grain_mills
FOR EACH ROW EXECUTE FUNCTION sync_farm_simulation_timer('mill', 'ready_at');

INSERT INTO farm_simulation_timers(player_uid, activity, subject, next_due_at)
SELECT player_uid, 'mill', '', ready_at FROM farm_grain_mills WHERE ready_at IS NOT NULL;

CREATE TRIGGER sync_bakery_timer
AFTER INSERT OR UPDATE OF ready_at OR DELETE ON farm_bakeries
FOR EACH ROW EXECUTE FUNCTION sync_farm_simulation_timer('bakery', 'ready_at');

INSERT INTO farm_simulation_timers(player_uid, activity, subject, next_due_at)
SELECT player_uid, 'bakery', '', ready_at FROM farm_bakeries WHERE ready_at IS NOT NULL;

CREATE TRIGGER sync_bakery_queue_timer
AFTER INSERT OR UPDATE OF queued_ready_at OR DELETE ON farm_bakeries
FOR EACH ROW EXECUTE FUNCTION sync_farm_simulation_timer('bakery_queue', 'queued_ready_at');

INSERT INTO farm_simulation_timers(player_uid, activity, subject, next_due_at)
SELECT player_uid, 'bakery_queue', '', queued_ready_at FROM farm_bakeries WHERE queued_ready_at IS NOT NULL;

COMMIT;
