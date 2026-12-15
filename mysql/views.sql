CREATE VIEW farm_empire_leaderboard_scores AS
SELECT farm.player_uid,
    farm.coins + 3 * farm.wheat + 5 * farm.corn + 7 * farm.rice
      + 2 * farm.vegetables + 4 * farm.potato + 6 * farm.barley
      + 8 * farm.soybean + 9 * farm.cotton + 10 * farm.sugarcane
      + 11 * farm.fruit + 5 * farm.milk + 3 * farm.eggs
      + 9 * farm.flour + 12 * farm.bread + 6 * farm.wool + 7 * farm.meat
      + COALESCE(herd.value, 0) + COALESCE(buildings.assets, 0) + COALESCE(factories.assets, 0) AS wealth,
    4 * COALESCE(track.farming, 0) + 2 * COALESCE(diversity.crops, 0) + farm.soil_nutrients DIV 10
      + COALESCE(expansion.soil_nutrients DIV 10, 0) AS farming,
    COALESCE(herd.value, 0) + 4 * COALESCE(track.livestock, 0) + 6 * COALESCE(herd.offspring, 0) AS livestock,
    5 * COALESCE(track.industry, 0) + 4 * COALESCE(track.trade, 0) + 4 * COALESCE(factories.count, 0) AS industry,
    4 * COALESCE(buildings.residents, 0) + 3 * COALESCE(buildings.count, 0) + 2 * COALESCE(track.settlement, 0) AS city,
    4 * COALESCE(track.sustainability, 0) + 4 * (farm.irrigated + COALESCE(expansion.irrigated, 0))
      + COALESCE(herd.welfare, 0) + 4 * COALESCE(buildings.green_space, 0) AS sustainability
FROM farm_leaderboard_preferences AS preference
JOIN starter_farms AS farm ON farm.player_uid = preference.player_uid
LEFT JOIN farm_expansion_plots AS expansion ON expansion.player_uid = farm.player_uid
LEFT JOIN (
    SELECT player_uid, COALESCE(SUM(CASE WHEN track = 'farming' THEN events ELSE 0 END), 0) AS farming,
           COALESCE(SUM(CASE WHEN track = 'livestock' THEN events ELSE 0 END), 0) AS livestock,
           COALESCE(SUM(CASE WHEN track = 'industry' THEN events ELSE 0 END), 0) AS industry,
           COALESCE(SUM(CASE WHEN track = 'trade' THEN events ELSE 0 END), 0) AS trade,
           COALESCE(SUM(CASE WHEN track = 'settlement' THEN events ELSE 0 END), 0) AS settlement,
           COALESCE(SUM(CASE WHEN track = 'sustainability' THEN events ELSE 0 END), 0) AS sustainability
    FROM farm_progression_tracks
    GROUP BY player_uid
) AS track ON track.player_uid = farm.player_uid
LEFT JOIN (
    SELECT player_uid, COALESCE(sum((CASE species WHEN 'goat' THEN 12 WHEN 'chicken' THEN 6 WHEN 'cow' THEN 24
        WHEN 'sheep' THEN 16 WHEN 'duck' THEN 10 WHEN 'buffalo' THEN 32 END) * health DIV 100), 0) AS value,
        COALESCE(ROUND(AVG(health)) DIV 10, 0) AS welfare,
        COUNT(mother_id) AS offspring
    FROM farm_animals WHERE processed_at IS NULL
    GROUP BY player_uid
) AS herd ON herd.player_uid = farm.player_uid
LEFT JOIN (
    SELECT player_uid, count(*) AS count, count(*) * 8 AS assets, SUM(CASE WHEN kind IN ('park', 'community_center') THEN 1 ELSE 0 END) AS green_space,
        COALESCE(sum(CASE
          WHEN kind = 'cottage' THEN LEAST(3, GREATEST(0, floor(TIMESTAMPDIFF(MICROSECOND, built_at, UTC_TIMESTAMP(6)) / 60000000)))
          WHEN kind IN ('rowhouse', 'apartment') AND move_in_at IS NOT NULL THEN
            LEAST(CASE kind WHEN 'rowhouse' THEN 6 ELSE 8 END,
                GREATEST(0, floor(TIMESTAMPDIFF(MICROSECOND, move_in_at, UTC_TIMESTAMP(6)) / 60000000)))
          ELSE 0 END), 0) AS residents
    FROM farm_town_buildings
    GROUP BY player_uid
) AS buildings ON buildings.player_uid = farm.player_uid
LEFT JOIN (
    SELECT player_uid, count(*) AS count, COALESCE(sum(10 + 6 * (tier - 1)), 0) AS assets
    FROM farm_factories
    GROUP BY player_uid
) AS factories ON factories.player_uid = farm.player_uid
LEFT JOIN (
    SELECT player_uid, count(DISTINCT crop) AS crops FROM farm_crop_sales_day
    GROUP BY player_uid
) AS diversity ON diversity.player_uid = farm.player_uid
WHERE preference.enabled = TRUE;

CREATE VIEW farm_leaderboard_exclusions AS
SELECT player_uid FROM farm_leaderboard_holds
UNION
SELECT player_uid FROM farm_progression_days
WHERE track = 'farming' AND events > 5000
  AND day BETWEEN UTC_DATE() - INTERVAL 7 DAY AND UTC_DATE();
