-- Apply after schema.sql on new installations and before the matching API deploy.
CREATE TABLE IF NOT EXISTS player_avatars (
    player_uid VARCHAR(128) COLLATE utf8mb4_bin NOT NULL PRIMARY KEY,
    pixels VARCHAR(256) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    visible BOOLEAN NOT NULL DEFAULT FALSE,
    revision INT NOT NULL DEFAULT 1,
    CONSTRAINT player_avatars_pixels CHECK (pixels REGEXP '^[0-9a-f]{256}$'),
    CONSTRAINT player_avatars_revision CHECK (revision > 0),
    CONSTRAINT player_avatars_profile FOREIGN KEY (player_uid)
        REFERENCES player_profiles (player_uid) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS world_town_routes (
    world_id CHAR(36) COLLATE utf8mb4_bin NOT NULL,
    kind VARCHAR(10) COLLATE utf8mb4_bin NOT NULL,
    points JSON NOT NULL,
    revision INT NOT NULL DEFAULT 1,
    PRIMARY KEY (world_id, kind),
    CONSTRAINT world_town_routes_kind CHECK (kind IN ('road', 'water', 'power', 'wastewater')),
    CONSTRAINT world_town_routes_points CHECK (JSON_TYPE(points) = 'ARRAY' AND JSON_LENGTH(points) BETWEEN 0 AND 24),
    CONSTRAINT world_town_routes_revision CHECK (revision > 0),
    CONSTRAINT world_town_routes_world FOREIGN KEY (world_id)
        REFERENCES world_requests (world_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
