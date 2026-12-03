BEGIN;

CREATE TABLE farm_finance_day (
    player_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    day date NOT NULL,
    revenue bigint NOT NULL CHECK (revenue >= 0),
    expenses bigint NOT NULL CHECK (expenses >= 0),
    refunds bigint NOT NULL CHECK (refunds >= 0),
    PRIMARY KEY (player_uid, day)
);

CREATE TABLE farm_crop_sales_day (
    player_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    day date NOT NULL,
    crop text NOT NULL,
    units bigint NOT NULL CHECK (units > 0),
    PRIMARY KEY (player_uid, day, crop)
);

INSERT INTO farm_finance_day
SELECT player_uid, (created_at AT TIME ZONE 'UTC')::date,
    COALESCE(sum(coin_delta) FILTER (WHERE coin_delta > 0 AND reason <> 'seed_refund'), 0),
    COALESCE(-sum(coin_delta) FILTER (WHERE coin_delta < 0), 0),
    COALESCE(sum(coin_delta) FILTER (WHERE reason = 'seed_refund'), 0)
FROM farm_wallet_entries GROUP BY 1, 2;

INSERT INTO farm_crop_sales_day
SELECT entry.player_uid, (entry.created_at AT TIME ZONE 'UTC')::date, command.crop, count(*)
FROM farm_wallet_entries AS entry
JOIN starter_farm_commands AS command USING (player_uid, command_id)
WHERE entry.reason = 'crop_sale' AND command.crop IS NOT NULL
GROUP BY 1, 2, 3;

CREATE FUNCTION roll_up_farm_wallet_entry() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    transaction_day date := (NEW.created_at AT TIME ZONE 'UTC')::date;
BEGIN
    INSERT INTO farm_finance_day VALUES (
        NEW.player_uid, transaction_day,
        CASE WHEN NEW.reason <> 'seed_refund' THEN GREATEST(0, NEW.coin_delta) ELSE 0 END,
        GREATEST(0, -NEW.coin_delta),
        CASE WHEN NEW.reason = 'seed_refund' THEN NEW.coin_delta ELSE 0 END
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

CREATE TRIGGER roll_up_farm_wallet_entry_after_insert
AFTER INSERT ON farm_wallet_entries FOR EACH ROW EXECUTE FUNCTION roll_up_farm_wallet_entry();

CREATE FUNCTION farm_economy_metrics(uid text, observed_at timestamptz) RETURNS jsonb
LANGUAGE sql STABLE AS $$
    WITH date_bounds AS (SELECT (observed_at AT TIME ZONE 'UTC')::date AS today)
    SELECT jsonb_build_object(
        'periodEnd', today,
        'periodStart', today - 6,
        'revenue', COALESCE(sum(revenue), 0),
        'expenses', COALESCE(sum(expenses), 0),
        'refunds', COALESCE(sum(refunds), 0),
        'sold', COALESCE((SELECT jsonb_object_agg(crop, units) FROM farm_crop_sales_day
             WHERE player_uid = uid AND day = today), '{}'::jsonb)
    )
    FROM date_bounds
    LEFT JOIN farm_finance_day ON player_uid = uid AND day BETWEEN today - 6 AND today
    GROUP BY today;
$$;

COMMIT;
