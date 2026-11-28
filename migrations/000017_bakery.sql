BEGIN;

ALTER TABLE starter_farms
    ADD COLUMN bread integer NOT NULL DEFAULT 0,
    ADD COLUMN bakery_storage_upgraded boolean NOT NULL DEFAULT false,
    ADD CONSTRAINT starter_farms_bread_storage_check
        CHECK (bread BETWEEN 0 AND CASE WHEN bakery_storage_upgraded THEN 12 ELSE 3 END);

CREATE TABLE farm_bakeries (
    player_uid text PRIMARY KEY REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    ready_at timestamptz
);

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    DROP CONSTRAINT starter_farm_commands_town_order_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage')),
    ADD CONSTRAINT starter_farm_commands_town_order_check CHECK (
        (action = 'fulfil_town_order' AND town_order_key IN ('wheat_supply', 'flour_supply', 'milk_supply', 'bread_supply')
            AND town_order_key IS NOT NULL AND town_order_date IS NOT NULL)
        OR (action <> 'fulfil_town_order' AND town_order_key IS NULL AND town_order_date IS NULL)
    );

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta
        CHECK ((reason IN ('crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale') AND coin_delta > 0)
            OR (reason IN ('parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase')
                AND coin_delta < 0));

COMMIT;
