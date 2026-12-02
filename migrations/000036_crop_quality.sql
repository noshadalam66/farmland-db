BEGIN;

CREATE TABLE farm_crop_lots (
    lot_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    player_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    crop text NOT NULL CHECK (crop IN ('wheat','corn','rice','vegetables','potato','barley','soybean','cotton','sugarcane','fruit')),
    quantity integer NOT NULL CHECK (quantity > 0),
    quality text NOT NULL CHECK (quality IN ('low','standard','high'))
);
CREATE INDEX farm_crop_lots_fifo ON farm_crop_lots (player_uid, crop, lot_id);

-- Existing and otherwise ungraded inventory precedes explicitly graded lots.
CREATE FUNCTION consume_farm_crop_lots() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    crop_key text;
    previous_stock integer;
    consumed integer;
    lot record;
BEGIN
    FOREACH crop_key IN ARRAY ARRAY['wheat','corn','rice','vegetables','potato','barley','soybean','cotton','sugarcane','fruit']
    LOOP
        previous_stock := (to_jsonb(OLD)->>crop_key)::integer;
        consumed := previous_stock - (to_jsonb(NEW)->>crop_key)::integer;
        IF consumed <= 0 THEN CONTINUE; END IF;
        SELECT consumed - GREATEST(0, previous_stock - COALESCE(sum(quantity), 0))
          INTO consumed FROM farm_crop_lots WHERE player_uid = OLD.player_uid AND crop = crop_key;
        FOR lot IN SELECT lot_id, quantity FROM farm_crop_lots
                   WHERE player_uid = OLD.player_uid AND crop = crop_key ORDER BY lot_id
        LOOP
            EXIT WHEN consumed <= 0;
            IF consumed < lot.quantity THEN
                UPDATE farm_crop_lots SET quantity = quantity - consumed WHERE lot_id = lot.lot_id;
            ELSE
                DELETE FROM farm_crop_lots WHERE lot_id = lot.lot_id;
            END IF;
            consumed := consumed - lot.quantity;
        END LOOP;
    END LOOP;
    RETURN NEW;
END;
$$;

CREATE TRIGGER consume_farm_crop_lots_on_stock_change
AFTER UPDATE OF wheat,corn,rice,vegetables,potato,barley,soybean,cotton,sugarcane,fruit ON starter_farms
FOR EACH ROW EXECUTE FUNCTION consume_farm_crop_lots();

CREATE FUNCTION farm_next_crop_grades(uid text, stock jsonb) RETURNS jsonb
LANGUAGE sql STABLE AS $$
    SELECT COALESCE(jsonb_object_agg(crop, grade), '{}'::jsonb)
    FROM (
        SELECT DISTINCT ON (crop) crop,
            CASE WHEN sum(quantity) OVER (PARTITION BY crop) = (stock->>crop)::integer
                 THEN quality ELSE 'standard' END AS grade
        FROM farm_crop_lots WHERE player_uid = uid ORDER BY crop, lot_id
    ) AS next_lots;
$$;

COMMIT;
