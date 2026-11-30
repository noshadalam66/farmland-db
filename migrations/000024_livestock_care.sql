BEGIN;

ALTER TABLE farm_animals
    ADD COLUMN watered boolean NOT NULL DEFAULT false,
    ADD COLUMN production_trait smallint NOT NULL DEFAULT 0 CHECK (production_trait BETWEEN 0 AND 4),
    ADD CONSTRAINT farm_animals_water_requires_cycle CHECK (NOT watered OR product_ready_at IS NOT NULL);

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal')),
    DROP CONSTRAINT starter_farm_commands_animal_matches_action,
    ADD CONSTRAINT starter_farm_commands_animal_matches_action
        CHECK ((animal_id IS NOT NULL) = (action IN ('feed_animal', 'water_animal', 'collect_animal', 'start_breeding')));

COMMIT;
