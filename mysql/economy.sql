DELIMITER //

CREATE TRIGGER roll_up_farm_wallet_entry_after_insert
AFTER INSERT ON farm_wallet_entries FOR EACH ROW
BEGIN
    DECLARE transaction_day DATE DEFAULT DATE(NEW.created_at);
    DECLARE is_refund BOOLEAN DEFAULT NEW.reason IN ('seed_refund', 'factory_refund');
    INSERT INTO farm_finance_day (player_uid, day, revenue, expenses, refunds)
    VALUES (NEW.player_uid, transaction_day, IF(is_refund, 0, GREATEST(0, NEW.coin_delta)),
        GREATEST(0, -NEW.coin_delta), IF(is_refund, NEW.coin_delta, 0))
    ON DUPLICATE KEY UPDATE
        revenue = revenue + IF(is_refund, 0, GREATEST(0, NEW.coin_delta)),
        expenses = expenses + GREATEST(0, -NEW.coin_delta),
        refunds = refunds + IF(is_refund, NEW.coin_delta, 0);
    IF NEW.reason = 'crop_sale' THEN
        INSERT INTO farm_crop_sales_day (player_uid, day, crop, units, revenue)
        SELECT NEW.player_uid, transaction_day, command.crop, 1, NEW.coin_delta
        FROM starter_farm_commands AS command
        WHERE command.player_uid = NEW.player_uid AND command.command_id = NEW.command_id
            AND command.crop IS NOT NULL
        ON DUPLICATE KEY UPDATE units = units + 1, revenue = revenue + NEW.coin_delta;
    END IF;
END//

CREATE FUNCTION farm_progression_event(action_code VARCHAR(64)) RETURNS VARCHAR(16)
DETERMINISTIC NO SQL
RETURN CASE
    WHEN action_code IN ('harvest', 'harvest_both') THEN 'farming'
    WHEN action_code IN ('collect_animal', 'collect_offspring') THEN 'livestock'
    WHEN action_code IN ('collect_flour', 'collect_bread', 'collect_factory_batch', 'collect_kitchen') THEN 'industry'
    WHEN action_code IN ('build_town', 'pay_city_services') THEN 'settlement'
    WHEN action_code IN ('fulfil_town_order', 'deliver_order') THEN 'trade'
    WHEN action_code IN ('buy_starter_parcel', 'buy_parcel', 'buy_world_parcel') THEN 'exploration'
    WHEN action_code IN ('install_irrigation', 'treat_pests', 'treat_animal') THEN 'sustainability'
END//

CREATE FUNCTION farm_progression_xp(event_count INT) RETURNS INT
DETERMINISTIC NO SQL
RETURN 4 * LEAST(event_count, 5) + LEAST(GREATEST(event_count - 5, 0), 5)//

CREATE TRIGGER record_farm_progression_after_receipt
AFTER INSERT ON starter_farm_commands FOR EACH ROW
BEGIN
    DECLARE category VARCHAR(16) DEFAULT farm_progression_event(NEW.action);
    DECLARE observed_day DATE DEFAULT DATE(LEFT(JSON_UNQUOTE(JSON_EXTRACT(NEW.response, '$.serverTime')), 10));
    DECLARE count_today INT;
    IF category IS NOT NULL AND observed_day IS NOT NULL THEN
        INSERT INTO farm_progression_tracks (player_uid, track, events, xp)
        VALUES (NEW.player_uid, category, 1, 0)
        ON DUPLICATE KEY UPDATE events = events + 1;
        INSERT INTO farm_progression_days (player_uid, track, day, events)
        VALUES (NEW.player_uid, category, observed_day, 1)
        ON DUPLICATE KEY UPDATE events = events + 1;
        SELECT events INTO count_today FROM farm_progression_days
        WHERE player_uid = NEW.player_uid AND track = category AND day = observed_day;
        UPDATE farm_progression_tracks
        SET xp = xp + farm_progression_xp(count_today) - farm_progression_xp(count_today - 1)
        WHERE player_uid = NEW.player_uid AND track = category;
    END IF;
END//

DELIMITER ;
