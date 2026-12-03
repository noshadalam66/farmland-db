BEGIN;

CREATE TABLE farm_progression_tracks (
    player_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    track text NOT NULL CHECK (track IN ('farming', 'livestock', 'industry', 'settlement', 'trade', 'exploration', 'sustainability')),
    events bigint NOT NULL CHECK (events > 0),
    xp bigint NOT NULL CHECK (xp >= 0),
    PRIMARY KEY (player_uid, track)
);
CREATE TABLE farm_progression_days (
    player_uid text NOT NULL,
    track text NOT NULL,
    day date NOT NULL,
    events integer NOT NULL CHECK (events > 0),
    PRIMARY KEY (player_uid, track, day),
    FOREIGN KEY (player_uid, track) REFERENCES farm_progression_tracks(player_uid, track) ON DELETE CASCADE
);

CREATE FUNCTION farm_progression_event(action text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
    SELECT CASE
        WHEN action IN ('harvest', 'harvest_both') THEN 'farming'
        WHEN action IN ('collect_animal', 'collect_offspring') THEN 'livestock'
        WHEN action IN ('collect_flour', 'collect_bread', 'collect_factory_batch') THEN 'industry'
        WHEN action IN ('build_town', 'pay_city_services') THEN 'settlement'
        WHEN action = 'fulfil_town_order' THEN 'trade'
        WHEN action IN ('buy_starter_parcel', 'buy_parcel', 'buy_world_parcel') THEN 'exploration'
        WHEN action IN ('install_irrigation', 'treat_pests', 'treat_animal') THEN 'sustainability'
    END;
$$;

-- The first five events in each track earn full XP each UTC day; the
-- next five earn one XP. Later events still count toward achievements.
CREATE FUNCTION farm_progression_xp(events integer) RETURNS integer LANGUAGE sql IMMUTABLE AS $$
    SELECT 4 * LEAST(events, 5) + LEAST(GREATEST(events - 5, 0), 5);
$$;

CREATE TEMP TABLE progression_backfill ON COMMIT DROP AS
SELECT player_uid, farm_progression_event(action) AS track,
       (response->>'serverTime')::timestamptz AT TIME ZONE 'UTC' AS recorded_at
FROM starter_farm_commands
WHERE farm_progression_event(action) IS NOT NULL
    AND response->>'serverTime' ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T';

INSERT INTO farm_progression_tracks
SELECT player_uid, track, sum(events), sum(farm_progression_xp(events))
FROM (SELECT player_uid, track, recorded_at::date, count(*)::integer AS events
      FROM progression_backfill GROUP BY 1, 2, 3) AS days GROUP BY 1, 2;
INSERT INTO farm_progression_days
SELECT player_uid, track, recorded_at::date, count(*) FROM progression_backfill GROUP BY 1, 2, 3;

CREATE FUNCTION record_farm_progression() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    category text := farm_progression_event(NEW.action);
    observed_day date;
    count_today integer;
BEGIN
    IF category IS NULL THEN RETURN NEW; END IF;
    observed_day := ((NEW.response->>'serverTime')::timestamptz AT TIME ZONE 'UTC')::date;
    IF observed_day IS NULL THEN RETURN NEW; END IF;
    INSERT INTO farm_progression_tracks (player_uid, track, events, xp)
    VALUES (NEW.player_uid, category, 1, 0)
    ON CONFLICT (player_uid, track) DO UPDATE SET events = farm_progression_tracks.events + 1;

    INSERT INTO farm_progression_days (player_uid, track, day, events)
    VALUES (NEW.player_uid, category, observed_day, 1)
    ON CONFLICT (player_uid, track, day) DO UPDATE SET events = farm_progression_days.events + 1
    RETURNING events INTO count_today;

    UPDATE farm_progression_tracks SET xp = xp + farm_progression_xp(count_today) - farm_progression_xp(count_today - 1)
    WHERE player_uid = NEW.player_uid AND track = category;
    RETURN NEW;
END;
$$;

CREATE TRIGGER record_farm_progression_after_receipt
AFTER INSERT ON starter_farm_commands FOR EACH ROW EXECUTE FUNCTION record_farm_progression();

COMMIT;
