BEGIN;

ALTER TABLE farm_crop_sales_day ADD COLUMN revenue bigint NOT NULL DEFAULT 0 CHECK (revenue >= 0);

UPDATE farm_crop_sales_day AS sale SET revenue = rollup.revenue
FROM (
    SELECT entry.player_uid, (entry.created_at AT TIME ZONE 'UTC')::date AS day, command.crop,
           sum(entry.coin_delta) AS revenue
    FROM farm_wallet_entries AS entry
    JOIN starter_farm_commands AS command USING (player_uid, command_id)
    WHERE entry.reason = 'crop_sale' AND command.crop IS NOT NULL
    GROUP BY 1, 2, 3
) AS rollup
WHERE sale.player_uid = rollup.player_uid AND sale.day = rollup.day AND sale.crop = rollup.crop;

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
        INSERT INTO farm_crop_sales_day (player_uid, day, crop, units, revenue)
        SELECT NEW.player_uid, transaction_day, crop, 1, NEW.coin_delta FROM starter_farm_commands
        WHERE player_uid = NEW.player_uid AND command_id = NEW.command_id AND crop IS NOT NULL
        ON CONFLICT (player_uid, day, crop) DO UPDATE SET units = farm_crop_sales_day.units + 1, revenue = farm_crop_sales_day.revenue + EXCLUDED.revenue;
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION farm_economy_metrics(uid text, observed_at timestamptz) RETURNS jsonb
LANGUAGE sql STABLE AS $$
    WITH date_bounds AS (SELECT (observed_at AT TIME ZONE 'UTC')::date AS today)
    SELECT jsonb_build_object(
        'periodEnd', today,
        'periodStart', today - 6,
        'revenue', COALESCE(sum(revenue), 0),
        'expenses', COALESCE(sum(expenses), 0),
        'refunds', COALESCE(sum(refunds), 0),
        'history', COALESCE((SELECT jsonb_agg(jsonb_build_object('day', day, 'crop', crop,
              'units', units, 'revenue', revenue) ORDER BY day DESC, crop)
              FROM farm_crop_sales_day WHERE player_uid = uid AND day BETWEEN today - 6 AND today), '[]'::jsonb),
        'sold', COALESCE((SELECT jsonb_object_agg(crop, units) FROM farm_crop_sales_day
             WHERE player_uid = uid AND day = today), '{}'::jsonb)
    )
    FROM date_bounds
    LEFT JOIN farm_finance_day ON player_uid = uid AND day BETWEEN today - 6 AND today
    GROUP BY today;
$$;

COMMIT;
