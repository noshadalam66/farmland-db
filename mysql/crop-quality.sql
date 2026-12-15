DELIMITER //

CREATE PROCEDURE consume_crop_lots(
    IN uid VARCHAR(128), IN crop_key VARCHAR(16), IN previous_stock INT, IN current_stock INT
)
MODIFIES SQL DATA
BEGIN
    DECLARE remaining INT;
    DECLARE next_lot BIGINT;
    DECLARE lot_quantity INT;
    IF current_stock < previous_stock THEN
        SELECT previous_stock - current_stock - GREATEST(0, previous_stock - COALESCE(SUM(quantity), 0))
        INTO remaining FROM farm_crop_lots WHERE player_uid = uid AND crop = crop_key;
        WHILE remaining > 0 DO
            SELECT MIN(lot_id) INTO next_lot
            FROM farm_crop_lots WHERE player_uid = uid AND crop = crop_key;
            IF next_lot IS NULL THEN
                SET remaining = 0;
            ELSE
                SELECT quantity INTO lot_quantity FROM farm_crop_lots WHERE lot_id = next_lot;
                IF remaining < lot_quantity THEN
                    UPDATE farm_crop_lots SET quantity = quantity - remaining WHERE lot_id = next_lot;
                ELSE
                    DELETE FROM farm_crop_lots WHERE lot_id = next_lot;
                END IF;
                SET remaining = remaining - lot_quantity;
            END IF;
        END WHILE;
    END IF;
END//

CREATE TRIGGER consume_farm_crop_lots_on_stock_change
AFTER UPDATE ON starter_farms FOR EACH ROW
BEGIN
    CALL consume_crop_lots(OLD.player_uid, 'wheat', OLD.wheat, NEW.wheat);
    CALL consume_crop_lots(OLD.player_uid, 'corn', OLD.corn, NEW.corn);
    CALL consume_crop_lots(OLD.player_uid, 'rice', OLD.rice, NEW.rice);
    CALL consume_crop_lots(OLD.player_uid, 'vegetables', OLD.vegetables, NEW.vegetables);
    CALL consume_crop_lots(OLD.player_uid, 'potato', OLD.potato, NEW.potato);
    CALL consume_crop_lots(OLD.player_uid, 'barley', OLD.barley, NEW.barley);
    CALL consume_crop_lots(OLD.player_uid, 'soybean', OLD.soybean, NEW.soybean);
    CALL consume_crop_lots(OLD.player_uid, 'cotton', OLD.cotton, NEW.cotton);
    CALL consume_crop_lots(OLD.player_uid, 'sugarcane', OLD.sugarcane, NEW.sugarcane);
    CALL consume_crop_lots(OLD.player_uid, 'fruit', OLD.fruit, NEW.fruit);
END//

CREATE FUNCTION farm_next_crop_grades(uid VARCHAR(128), stock JSON) RETURNS JSON
READS SQL DATA
RETURN (
    SELECT COALESCE(JSON_OBJECTAGG(crop, grade), JSON_OBJECT())
    FROM (
        SELECT crop, ROW_NUMBER() OVER (PARTITION BY crop ORDER BY lot_id) AS position,
            CASE WHEN SUM(quantity) OVER (PARTITION BY crop) =
                CAST(JSON_UNQUOTE(JSON_EXTRACT(stock, CONCAT('$.', crop))) AS SIGNED)
                THEN quality ELSE 'standard' END AS grade
        FROM farm_crop_lots WHERE player_uid = uid
    ) AS next_lots WHERE position = 1
)//

DELIMITER ;
