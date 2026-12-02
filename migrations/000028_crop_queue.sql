BEGIN;

ALTER TABLE starter_farms
    ADD COLUMN queued_crop text,
    ADD CONSTRAINT starter_farms_queue_requires_crop
        CHECK (queued_crop IS NULL OR (planted_at IS NOT NULL AND queued_crop IN ('wheat', 'corn', 'rice')));

ALTER TABLE farm_expansion_plots
    ADD COLUMN queued_crop text,
    ADD CONSTRAINT farm_expansion_plots_queue_requires_crop
        CHECK (queued_crop IS NULL OR (planted_at IS NOT NULL AND queued_crop IN ('wheat', 'corn', 'rice')));

ALTER TABLE starter_farm_commands
    DROP CONSTRAINT starter_farm_commands_action_check,
    ADD CONSTRAINT starter_farm_commands_action_check
        CHECK (action IN ('plant', 'harvest', 'sell', 'buy_parcel', 'buy_animal', 'feed_animal', 'collect_animal',
            'start_breeding', 'collect_offspring', 'buy_mill', 'start_milling', 'collect_flour', 'sell_flour',
            'build_town', 'fulfil_town_order', 'sell_milk', 'sell_eggs', 'buy_bakery',
            'start_baking', 'collect_bread', 'sell_bread', 'upgrade_bakery_storage', 'buy_starter_parcel', 'water', 'fertilize', 'water_animal', 'queue_baking', 'buy_world_parcel', 'queue_crop', 'clear_crop_queue')),
    DROP CONSTRAINT starter_farm_commands_crop_matches_action,
    ADD CONSTRAINT starter_farm_commands_crop_matches_action CHECK (
        action = 'plant'
        OR (action IN ('sell', 'queue_crop') AND crop IS NOT NULL)
        OR (action NOT IN ('plant', 'sell', 'queue_crop') AND crop IS NULL)
    ),
    DROP CONSTRAINT starter_farm_commands_plot_matches_action,
    ADD CONSTRAINT starter_farm_commands_plot_matches_action CHECK (
        plot_id IS NULL OR action IN ('plant', 'harvest', 'water', 'fertilize', 'queue_crop', 'clear_crop_queue')
    );

COMMIT;
