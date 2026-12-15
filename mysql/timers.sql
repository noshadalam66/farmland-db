DELIMITER //

CREATE PROCEDURE sync_farm_timer(
    IN uid VARCHAR(128), IN timer_activity VARCHAR(191),
    IN timer_subject VARCHAR(191), IN due_at DATETIME(6)
)
MODIFIES SQL DATA
BEGIN
    IF due_at IS NULL THEN
        DELETE FROM farm_simulation_timers
        WHERE player_uid = uid AND activity = timer_activity AND subject = timer_subject;
    ELSE
        INSERT INTO farm_simulation_timers (player_uid, activity, subject, next_due_at)
        VALUES (uid, timer_activity, timer_subject, due_at)
        ON DUPLICATE KEY UPDATE
            completed_at = IF(next_due_at = due_at, completed_at, NULL),
            next_due_at = due_at;
    END IF;
END//

CREATE TRIGGER sync_starter_crop_insert
AFTER INSERT ON starter_farms FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'starter_crop', '', NEW.ready_at)//

CREATE TRIGGER sync_starter_crop_update
AFTER UPDATE ON starter_farms FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'starter_crop', '', NEW.ready_at)//

CREATE TRIGGER sync_starter_crop_delete
AFTER DELETE ON starter_farms FOR EACH ROW
CALL sync_farm_timer(OLD.player_uid, 'starter_crop', '', NULL)//

CREATE TRIGGER sync_expansion_crop_insert
AFTER INSERT ON farm_expansion_plots FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'expansion_crop', '', NEW.ready_at)//

CREATE TRIGGER sync_expansion_crop_update
AFTER UPDATE ON farm_expansion_plots FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'expansion_crop', '', NEW.ready_at)//

CREATE TRIGGER sync_expansion_crop_delete
AFTER DELETE ON farm_expansion_plots FOR EACH ROW
CALL sync_farm_timer(OLD.player_uid, 'expansion_crop', '', NULL)//

CREATE TRIGGER sync_animal_product_insert
AFTER INSERT ON farm_animals FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'animal_product', NEW.animal_id, NEW.product_ready_at)//

CREATE TRIGGER sync_animal_product_update
AFTER UPDATE ON farm_animals FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'animal_product', NEW.animal_id, NEW.product_ready_at)//

CREATE TRIGGER sync_animal_product_delete
AFTER DELETE ON farm_animals FOR EACH ROW
CALL sync_farm_timer(OLD.player_uid, 'animal_product', OLD.animal_id, NULL)//

CREATE TRIGGER sync_breeding_insert
AFTER INSERT ON farm_breeding FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'breeding', '', NEW.ready_at)//

CREATE TRIGGER sync_breeding_update
AFTER UPDATE ON farm_breeding FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'breeding', '', NEW.ready_at)//

CREATE TRIGGER sync_breeding_delete
AFTER DELETE ON farm_breeding FOR EACH ROW
CALL sync_farm_timer(OLD.player_uid, 'breeding', '', NULL)//

CREATE TRIGGER sync_mill_insert
AFTER INSERT ON farm_grain_mills FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'mill', '', NEW.ready_at)//

CREATE TRIGGER sync_mill_update
AFTER UPDATE ON farm_grain_mills FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'mill', '', NEW.ready_at)//

CREATE TRIGGER sync_mill_delete
AFTER DELETE ON farm_grain_mills FOR EACH ROW
CALL sync_farm_timer(OLD.player_uid, 'mill', '', NULL)//

CREATE TRIGGER sync_bakery_insert
AFTER INSERT ON farm_bakeries FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'bakery', '', NEW.ready_at)//

CREATE TRIGGER sync_bakery_update
AFTER UPDATE ON farm_bakeries FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'bakery', '', NEW.ready_at)//

CREATE TRIGGER sync_bakery_delete
AFTER DELETE ON farm_bakeries FOR EACH ROW
CALL sync_farm_timer(OLD.player_uid, 'bakery', '', NULL)//

CREATE TRIGGER sync_bakery_queue_insert
AFTER INSERT ON farm_bakeries FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'bakery_queue', '', NEW.queued_ready_at)//

CREATE TRIGGER sync_bakery_queue_update
AFTER UPDATE ON farm_bakeries FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'bakery_queue', '', NEW.queued_ready_at)//

CREATE TRIGGER sync_bakery_queue_delete
AFTER DELETE ON farm_bakeries FOR EACH ROW
CALL sync_farm_timer(OLD.player_uid, 'bakery_queue', '', NULL)//

CREATE TRIGGER sync_factory_batch_insert
AFTER INSERT ON farm_factory_batches FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'factory_batch', NEW.batch_id, IF(NEW.paused_at IS NULL, NEW.ready_at, NULL))//

CREATE TRIGGER sync_factory_batch_update
AFTER UPDATE ON farm_factory_batches FOR EACH ROW
CALL sync_farm_timer(NEW.player_uid, 'factory_batch', NEW.batch_id, IF(NEW.paused_at IS NULL, NEW.ready_at, NULL))//

CREATE TRIGGER sync_factory_batch_delete
AFTER DELETE ON farm_factory_batches FOR EACH ROW
CALL sync_farm_timer(OLD.player_uid, 'factory_batch', OLD.batch_id, NULL)//

DELIMITER ;
