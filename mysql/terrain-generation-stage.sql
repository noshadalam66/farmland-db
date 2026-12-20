-- Adds a live progress field for the current terrain lease.
-- Existing worlds and queued jobs keep their current state.
SET @farmland_terrain_stage_ddl = IF(
    EXISTS (SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'world_requests'
          AND COLUMN_NAME = 'generation_stage'),
    'SELECT 1',
    'ALTER TABLE world_requests ADD COLUMN generation_stage VARCHAR(32) NULL
       CHECK (generation_stage IN (''validating_boundary'', ''fetching_datasets'',
         ''generating_heightmap'', ''building_chunks'', ''placing_starter_farm''))');
PREPARE farmland_terrain_stage_stmt FROM @farmland_terrain_stage_ddl;
EXECUTE farmland_terrain_stage_stmt;
DEALLOCATE PREPARE farmland_terrain_stage_stmt;
SET @farmland_terrain_stage_ddl = NULL;
