BEGIN;

ALTER TABLE starter_farm_commands DROP CONSTRAINT starter_farm_commands_town_order_check,
    ADD CONSTRAINT starter_farm_commands_town_order_check CHECK (
        (action = 'fulfil_town_order' AND town_order_key IN ('wheat_supply', 'flour_supply', 'milk_supply',
            'bread_supply', 'retail_yogurt', 'wholesale_rice', 'export_clothing')
            AND town_order_key IS NOT NULL AND town_order_date IS NOT NULL)
        OR (action <> 'fulfil_town_order' AND town_order_key IS NULL AND town_order_date IS NULL)
    );

CREATE TABLE farm_factory_fresh_lots (
    lot_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    player_uid text NOT NULL,
    product_code text NOT NULL CHECK (product_code IN ('cheese', 'butter', 'yogurt', 'packaged_meat')),
    quantity integer NOT NULL CHECK (quantity > 0),
    expires_at timestamptz NOT NULL,
    FOREIGN KEY (player_uid, product_code) REFERENCES farm_factory_stock(player_uid, product_code) ON DELETE CASCADE
);
CREATE INDEX farm_factory_fresh_lots_expiry ON farm_factory_fresh_lots (player_uid, product_code, expires_at, lot_id);

CREATE FUNCTION expire_farm_factory_stock(uid text, as_of timestamptz) RETURNS void LANGUAGE sql AS $$
    WITH expired AS (
        DELETE FROM farm_factory_fresh_lots WHERE player_uid = uid AND expires_at <= as_of
        RETURNING product_code, quantity
    ), by_product AS (
        SELECT product_code, sum(quantity)::integer AS amount FROM expired GROUP BY product_code
    )
    UPDATE farm_factory_stock AS stock
    SET quantity = stock.quantity - by_product.amount
    FROM by_product WHERE stock.player_uid = uid AND stock.product_code = by_product.product_code;
$$;

COMMIT;
