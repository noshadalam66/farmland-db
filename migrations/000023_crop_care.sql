BEGIN;

ALTER TABLE starter_farms
    ADD COLUMN watered boolean NOT NULL DEFAULT false,
    ADD COLUMN fertilized boolean NOT NULL DEFAULT false,
    ADD CONSTRAINT starter_farms_care_requires_crop
        CHECK (planted_at IS NOT NULL OR (NOT watered AND NOT fertilized));

ALTER TABLE farm_expansion_plots
    ADD COLUMN watered boolean NOT NULL DEFAULT false,
    ADD COLUMN fertilized boolean NOT NULL DEFAULT false,
    ADD CONSTRAINT farm_expansion_plots_care_requires_crop
        CHECK (planted_at IS NOT NULL OR (NOT watered AND NOT fertilized));

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize')),
    DROP CONSTRAINT starter_farm_commands_plot_matches_action,
    ADD CONSTRAINT starter_farm_commands_plot_matches_action
        CHECK (plot_id IS NULL OR action IN ('plant', 'harvest', 'water', 'fertilize'));

COMMIT;
