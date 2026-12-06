BEGIN;

CREATE TABLE erased_player_accounts (
    account_digest bytea PRIMARY KEY CHECK (octet_length(account_digest) = 32)
);

CREATE FUNCTION prevent_erased_account_insert() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    PERFORM pg_advisory_xact_lock(hashtextextended(NEW.player_uid, 402));
    IF EXISTS (SELECT 1 FROM erased_player_accounts
               WHERE account_digest = sha256(convert_to(NEW.player_uid, 'UTF8'))) THEN
        RAISE EXCEPTION 'Account data has been erased' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER erased_account_farm BEFORE INSERT ON starter_farms
    FOR EACH ROW EXECUTE FUNCTION prevent_erased_account_insert();
CREATE TRIGGER erased_account_profile BEFORE INSERT ON player_profiles
    FOR EACH ROW EXECUTE FUNCTION prevent_erased_account_insert();
CREATE TRIGGER erased_account_world BEFORE INSERT ON world_requests
    FOR EACH ROW EXECUTE FUNCTION prevent_erased_account_insert();

CREATE TRIGGER erased_account_leaderboard BEFORE INSERT ON farm_leaderboard_preferences
    FOR EACH ROW EXECUTE FUNCTION prevent_erased_account_insert();

COMMIT;
