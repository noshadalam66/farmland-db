BEGIN;

ALTER TABLE starter_farms
    ADD COLUMN meat_processor_owned boolean NOT NULL DEFAULT false,
    ADD COLUMN meat integer NOT NULL DEFAULT 0 CHECK (meat >= 0);
ALTER TABLE farm_animals
    ADD COLUMN processed_at timestamptz,
    ADD COLUMN yield_trait smallint NOT NULL DEFAULT 0 CHECK (yield_trait BETWEEN 0 AND 4),
    ADD COLUMN growth_trait smallint NOT NULL DEFAULT 0 CHECK (growth_trait BETWEEN 0 AND 4),
    ADD COLUMN resistance_trait smallint NOT NULL DEFAULT 0 CHECK (resistance_trait BETWEEN 0 AND 4),
    ADD COLUMN temperament_trait smallint NOT NULL DEFAULT 0 CHECK (temperament_trait BETWEEN 0 AND 4),
    ADD CHECK (processed_at IS NULL OR product_ready_at IS NULL);
CREATE INDEX farm_animals_recent_processed ON farm_animals (player_uid, processed_at DESC, animal_id)
    WHERE processed_at IS NOT NULL;

CREATE TABLE farm_animal_ancestors (
    player_uid text NOT NULL,
    animal_id uuid NOT NULL,
    ancestor_id uuid NOT NULL,
    PRIMARY KEY (player_uid, animal_id, ancestor_id),
    FOREIGN KEY (player_uid, animal_id) REFERENCES farm_animals (player_uid, animal_id) ON DELETE CASCADE,
    FOREIGN KEY (player_uid, ancestor_id) REFERENCES farm_animals (player_uid, animal_id) ON DELETE CASCADE
);

WITH RECURSIVE lineage AS (
    SELECT player_uid, animal_id, animal_id AS ancestor_id FROM farm_animals
    UNION
    SELECT lineage.player_uid, lineage.animal_id, parent.id
    FROM lineage
    JOIN farm_animals AS animal ON animal.player_uid = lineage.player_uid AND animal.animal_id = lineage.ancestor_id
    CROSS JOIN LATERAL (VALUES (animal.mother_id), (animal.father_id)) AS parent(id)
    WHERE parent.id IS NOT NULL
)
INSERT INTO farm_animal_ancestors SELECT * FROM lineage;

CREATE FUNCTION record_farm_animal_ancestors() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO farm_animal_ancestors (player_uid, animal_id, ancestor_id)
    SELECT NEW.player_uid, NEW.animal_id, NEW.animal_id
    UNION
    SELECT NEW.player_uid, NEW.animal_id, ancestor_id FROM farm_animal_ancestors
    WHERE player_uid = NEW.player_uid AND animal_id IN (NEW.mother_id, NEW.father_id);
    RETURN NEW;
END;
$$;
CREATE TRIGGER record_farm_animal_ancestors_after_insert
AFTER INSERT ON farm_animals FOR EACH ROW EXECUTE FUNCTION record_farm_animal_ancestors();

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool', 'treat_animal', 'build_hatchery', 'queue_poultry_feed', 'build_meat_processor', 'process_animal', 'sell_meat')),
    DROP CONSTRAINT starter_farm_commands_animal_matches_action,
    ADD CONSTRAINT starter_farm_commands_animal_matches_action
        CHECK ((animal_id IS NOT NULL) = (action IN ('feed_animal', 'water_animal', 'collect_animal', 'start_breeding', 'treat_animal', 'process_animal')));

ALTER TABLE farm_wallet_entries
    DROP CONSTRAINT farm_wallet_entries_reason_matches_delta,
    ADD CONSTRAINT farm_wallet_entries_reason_matches_delta
        CHECK ((reason IN ('crop_sale', 'flour_sale', 'town_order', 'livestock_sale', 'bread_sale', 'seed_refund') AND coin_delta > 0)
            OR (reason IN ('parcel_purchase', 'animal_purchase', 'mill_purchase', 'town_construction', 'bakery_purchase', 'bakery_storage_purchase', 'irrigation_purchase', 'seed_purchase', 'farmhand_hire', 'tractor_purchase', 'animal_treatment', 'hatchery_purchase', 'meat_processor_purchase')
                AND coin_delta < 0));

COMMIT;
