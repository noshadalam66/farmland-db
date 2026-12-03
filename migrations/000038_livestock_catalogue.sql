BEGIN;

ALTER TABLE farm_animals DROP CONSTRAINT farm_animals_species_check,
    ADD CONSTRAINT farm_animals_species_check CHECK (species IN ('goat', 'chicken', 'cow', 'sheep', 'duck', 'buffalo')),
    ADD COLUMN produced_units integer NOT NULL DEFAULT 0 CHECK (produced_units >= 0);
ALTER TABLE starter_farm_commands DROP CONSTRAINT starter_farm_commands_animal_species_check,
    ADD CONSTRAINT starter_farm_commands_animal_species_check
        CHECK (animal_species IN ('goat', 'chicken', 'cow', 'sheep', 'duck', 'buffalo'));
ALTER TABLE starter_farms ADD COLUMN wool integer NOT NULL DEFAULT 0 CHECK (wool >= 0);

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue', 'plant_both', 'harvest_both', 'install_irrigation', 'hire_farmhand', 'treat_pests', 'buy_tractor', 'sell_wool'));

COMMIT;
