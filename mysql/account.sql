CREATE TABLE account_write_locks (
    account_digest BINARY(32) PRIMARY KEY
) ENGINE=InnoDB;

DELIMITER //

CREATE PROCEDURE lock_live_account(IN uid VARCHAR(128))
MODIFIES SQL DATA
BEGIN
    DECLARE digest BINARY(32) DEFAULT UNHEX(SHA2(CONVERT(uid USING utf8mb4), 256));
    DECLARE erased BOOLEAN DEFAULT FALSE;
    INSERT INTO account_write_locks VALUES (digest)
        ON DUPLICATE KEY UPDATE account_digest = digest;
    -- Use a locking read so a transaction with an older snapshot sees erasure.
    SELECT TRUE INTO erased FROM erased_player_accounts
    WHERE account_digest = digest FOR UPDATE;
    IF erased THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account data has been erased';
    END IF;
END//

CREATE TRIGGER erased_account_farm BEFORE INSERT ON starter_farms
FOR EACH ROW CALL lock_live_account(NEW.player_uid)//

CREATE TRIGGER erased_account_profile BEFORE INSERT ON player_profiles
FOR EACH ROW CALL lock_live_account(NEW.player_uid)//

CREATE TRIGGER erased_account_world BEFORE INSERT ON world_requests
FOR EACH ROW CALL lock_live_account(NEW.player_uid)//

CREATE TRIGGER erased_account_leaderboard BEFORE INSERT ON farm_leaderboard_preferences
FOR EACH ROW CALL lock_live_account(NEW.player_uid)//

DELIMITER ;
