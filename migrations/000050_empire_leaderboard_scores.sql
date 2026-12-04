BEGIN;

CREATE VIEW farm_empire_leaderboard_scores AS
SELECT farm.player_uid,
    farm.coins + 3::bigint * farm.wheat + 5::bigint * farm.corn + 7::bigint * farm.rice
      + 2::bigint * farm.vegetables + 4::bigint * farm.potato + 6::bigint * farm.barley
      + 8::bigint * farm.soybean + 9::bigint * farm.cotton + 10::bigint * farm.sugarcane
      + 11::bigint * farm.fruit + 5::bigint * farm.milk + 3::bigint * farm.eggs
      + 9::bigint * farm.flour + 12::bigint * farm.bread + 6::bigint * farm.wool + 7::bigint * farm.meat
      + herd.value + buildings.assets + factories.assets AS wealth,
    4 * track.farming + 2 * diversity.crops + farm.soil_nutrients / 10
      + COALESCE(expansion.soil_nutrients / 10, 0) AS farming,
    herd.value + 4 * track.livestock + 6 * herd.offspring AS livestock,
    5 * track.industry + 4 * track.trade + 4 * factories.count AS industry,
    4 * buildings.residents + 3 * buildings.count + 2 * track.settlement AS city,
    4 * track.sustainability + 4 * (farm.irrigated::int + COALESCE(expansion.irrigated::int, 0))
      + herd.welfare + 4 * buildings.green_space AS sustainability
FROM farm_leaderboard_preferences AS preference
JOIN starter_farms AS farm ON farm.player_uid = preference.player_uid
LEFT JOIN farm_expansion_plots AS expansion ON expansion.player_uid = farm.player_uid
CROSS JOIN LATERAL (
    SELECT COALESCE(sum(events) FILTER (WHERE track = 'farming'), 0)::bigint AS farming,
           COALESCE(sum(events) FILTER (WHERE track = 'livestock'), 0)::bigint AS livestock,
           COALESCE(sum(events) FILTER (WHERE track = 'industry'), 0)::bigint AS industry,
           COALESCE(sum(events) FILTER (WHERE track = 'trade'), 0)::bigint AS trade,
           COALESCE(sum(events) FILTER (WHERE track = 'settlement'), 0)::bigint AS settlement,
           COALESCE(sum(events) FILTER (WHERE track = 'sustainability'), 0)::bigint AS sustainability
    FROM farm_progression_tracks WHERE player_uid = farm.player_uid
) AS track
CROSS JOIN LATERAL (
    SELECT COALESCE(sum((CASE species WHEN 'goat' THEN 12 WHEN 'chicken' THEN 6 WHEN 'cow' THEN 24
        WHEN 'sheep' THEN 16 WHEN 'duck' THEN 10 WHEN 'buffalo' THEN 32 END) * health / 100), 0) AS value,
        COALESCE(avg(health)::integer / 10, 0) AS welfare,
        count(*) FILTER (WHERE mother_id IS NOT NULL) AS offspring
    FROM farm_animals WHERE player_uid = farm.player_uid AND processed_at IS NULL
) AS herd
CROSS JOIN LATERAL (
    SELECT count(*) AS count, count(*) * 8 AS assets, count(*) FILTER (WHERE kind IN ('park', 'community_center')) AS green_space,
        COALESCE(sum(CASE
          WHEN kind = 'cottage' THEN LEAST(3, GREATEST(0, floor(extract(epoch FROM statement_timestamp() - built_at) / 60)))
          WHEN kind IN ('rowhouse', 'apartment') AND move_in_at IS NOT NULL THEN
            LEAST(CASE kind WHEN 'rowhouse' THEN 6 ELSE 8 END,
                GREATEST(0, floor(extract(epoch FROM statement_timestamp() - move_in_at) / 60)))
          ELSE 0 END), 0)::bigint AS residents
    FROM farm_town_buildings WHERE player_uid = farm.player_uid
) AS buildings
CROSS JOIN LATERAL (
    SELECT count(*) AS count, COALESCE(sum(10 + 6 * (tier - 1)), 0) AS assets
    FROM farm_factories WHERE player_uid = farm.player_uid
) AS factories
CROSS JOIN LATERAL (
    SELECT count(DISTINCT crop) AS crops FROM farm_crop_sales_day WHERE player_uid = farm.player_uid
) AS diversity
WHERE preference.enabled;

COMMIT;
