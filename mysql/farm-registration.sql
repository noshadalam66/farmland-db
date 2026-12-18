CREATE TABLE IF NOT EXISTS farm_registrations (
    farm_id VARCHAR(48) COLLATE utf8mb4_bin PRIMARY KEY,
    player_uid VARCHAR(128) COLLATE utf8mb4_bin NOT NULL,
    registered_at DATETIME(6) NOT NULL DEFAULT (UTC_TIMESTAMP(6)),
    UNIQUE KEY farm_registrations_player (player_uid),
    CONSTRAINT farm_registrations_profile FOREIGN KEY (player_uid)
        REFERENCES player_profiles (player_uid) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
