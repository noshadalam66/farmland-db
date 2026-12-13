BEGIN;

CREATE TABLE farm_reward_offers (
    id uuid PRIMARY KEY,
    player_uid text NOT NULL REFERENCES starter_farms(player_uid) ON DELETE CASCADE,
    command jsonb,
    world_id uuid,
    coins integer NOT NULL CHECK (coins > 0),
    required_views integer NOT NULL CHECK (required_views BETWEEN 3 AND 5),
    expires_at timestamptz NOT NULL DEFAULT (now() + interval '7 days'),
    closed boolean NOT NULL DEFAULT false,
    claimed_at timestamptz
);

CREATE UNIQUE INDEX farm_reward_offers_active ON farm_reward_offers(player_uid) WHERE NOT closed;

CREATE TABLE farm_reward_views (
    id uuid PRIMARY KEY,
    offer_id uuid NOT NULL REFERENCES farm_reward_offers(id) ON DELETE CASCADE,
    ad_unit text NOT NULL,
    issued_at timestamptz NOT NULL DEFAULT now(),
    expires_at timestamptz NOT NULL DEFAULT (now() + interval '24 hours'),
    provider_transaction text UNIQUE,
    verified_at timestamptz
);

CREATE INDEX farm_reward_views_offer ON farm_reward_views(offer_id);

COMMIT;
