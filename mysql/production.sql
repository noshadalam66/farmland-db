DELIMITER //

CREATE TRIGGER record_farm_animal_ancestors_after_insert
AFTER INSERT ON farm_animals FOR EACH ROW
BEGIN
    INSERT INTO farm_animal_ancestors (player_uid, animal_id, ancestor_id)
    SELECT NEW.player_uid, NEW.animal_id, NEW.animal_id
    UNION
    SELECT NEW.player_uid, NEW.animal_id, ancestor_id FROM farm_animal_ancestors
    WHERE player_uid = NEW.player_uid AND animal_id IN (NEW.mother_id, NEW.father_id);
END//

-- Invoke within the farm transaction, after acquiring the farm row lock.
CREATE PROCEDURE expire_farm_factory_stock(IN uid VARCHAR(128), IN observed_at DATETIME(6))
MODIFIES SQL DATA
BEGIN
    UPDATE farm_factory_stock AS stock
    JOIN (
        SELECT product_code, SUM(quantity) AS amount
        FROM farm_factory_fresh_lots
        WHERE player_uid = uid AND expires_at <= observed_at
        GROUP BY product_code
    ) AS expired ON expired.product_code = stock.product_code
    SET stock.quantity = stock.quantity - expired.amount
    WHERE stock.player_uid = uid;

    DELETE FROM farm_factory_fresh_lots WHERE player_uid = uid AND expires_at <= observed_at;
END//

CREATE FUNCTION farm_economy_metrics(uid VARCHAR(128), observed_at DATETIME(6)) RETURNS JSON
READS SQL DATA
BEGIN
    DECLARE today DATE DEFAULT DATE(observed_at);
    DECLARE period_start DATE DEFAULT today - INTERVAL 6 DAY;
    DECLARE revenue_total BIGINT;
    DECLARE expense_total BIGINT;
    DECLARE refund_total BIGINT;
    DECLARE history JSON DEFAULT JSON_ARRAY();
    DECLARE sold JSON;
    DECLARE sale_day DATE;
    DECLARE sale_crop VARCHAR(16);
    DECLARE sale_units INT;
    DECLARE sale_revenue BIGINT;
    DECLARE done BOOLEAN DEFAULT FALSE;
    DECLARE sales CURSOR FOR SELECT day, crop, units, revenue FROM farm_crop_sales_day
        WHERE player_uid = uid AND day BETWEEN period_start AND today ORDER BY day DESC, crop;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SELECT COALESCE(SUM(revenue), 0), COALESCE(SUM(expenses), 0), COALESCE(SUM(refunds), 0)
    INTO revenue_total, expense_total, refund_total FROM farm_finance_day
    WHERE player_uid = uid AND day BETWEEN period_start AND today;

    SELECT COALESCE(JSON_OBJECTAGG(crop, units), JSON_OBJECT()) INTO sold
    FROM farm_crop_sales_day WHERE player_uid = uid AND day = today;

    OPEN sales;
    read_sales: LOOP
        FETCH sales INTO sale_day, sale_crop, sale_units, sale_revenue;
        IF done THEN LEAVE read_sales; END IF;
        SET history = JSON_ARRAY_APPEND(history, '$', JSON_OBJECT(
            'day', DATE_FORMAT(sale_day, '%Y-%m-%d'), 'crop', sale_crop, 'units', CAST(sale_units AS SIGNED), 'revenue', CAST(sale_revenue AS SIGNED)
        ));
    END LOOP;
    CLOSE sales;

    RETURN JSON_OBJECT('periodEnd', DATE_FORMAT(today, '%Y-%m-%d'),
        'periodStart', DATE_FORMAT(period_start, '%Y-%m-%d'),
        'revenue', CAST(revenue_total AS SIGNED), 'expenses', CAST(expense_total AS SIGNED), 'refunds', CAST(refund_total AS SIGNED),
        'history', JSON_EXTRACT(history, '$'), 'sold', JSON_EXTRACT(sold, '$'));
END//

DELIMITER ;
