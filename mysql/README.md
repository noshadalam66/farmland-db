# FarmLand database for cPanel

The schema reflects PostgreSQL migrations through 000069. The SQL has been tested on MariaDB 11.8.9. Check the database server version in phpMyAdmin before importing.

## Existing cPanel database

If you already imported the FarmLand table-only MySQL file, back up that database and select it in phpMyAdmin. Import each file below once, in order:

1. `views.sql`
2. `account.sql`
3. `economy.sql`
4. `crop-quality.sql`
5. `timers.sql`
6. `production.sql`

These files install views, account locking, and game routines and triggers. Existing player rows are preserved. Installing triggers does not replay earlier writes. The upgrade assumes the database has had no gameplay since the table-only import.

## Empty database

Create and select an empty database. Import `schema.sql` once, then import the six files above in the same order. The importing account needs privileges to create tables, views, routines and triggers. For shared hosting, consult the provider if those privileges are unavailable.

This is a schema installation. Moving existing PostgreSQL player data requires a separate export and import.

## Farm-name onboarding

Import `farm-registration.sql` into the existing FarmLand database before
deploying the farm-name onboarding API. It adds a table for unique public
farm IDs. Existing saves and their authenticated owner IDs stay intact.

## Geographic town routes and public avatars

Import `town-routes-public-avatars.sql` before deploying the matching API.
It can run on an existing database or after a fresh schema installation. The
import adds two tables and preserves existing profiles, saves, and town sites.
Deleting the corresponding world or profile also removes its routes or avatar.

## Seed and construction supplies

Import `production-inventory.sql` before deploying the supply-inventory API.
It creates stock, queue-reservation and purchase-detail tables and extends the
existing command and wallet constraints. Existing harvests and receipts are
preserved. Existing farms start with empty new supply stock and their existing
coin-funded crop queues continue to work.

## Terrain worker progress

Import `terrain-generation-stage.sql` before deploying the API and terrain
worker that publish generation milestones. The nullable field preserves
existing worlds and can be imported again safely.

## Bought animal feed

Import `animal-feed.sql` after `production-inventory.sql` and before deploying
the API that lets players pay coins to feed an animal. It adds the
`animal_feed_purchase` wallet category. Existing wallet entries are unchanged,
and the file can be imported again safely.

## Farm layout

Import `farm-layout.sql` after `animal-feed.sql` and before deploying the API
that lets players reshape fields, move buildings and pastures, and build
wooden fences. It adds the nullable `starter_farms.farm_layout` and
`starter_farm_commands.layout_request` columns, the `shape_field`,
`place_farm_item` and `build_fence` commands, and the `field_expansion` and
`fence_purchase` wallet categories. Existing farms keep the default layout, and
the file can be imported again safely.

## Farm kitchen and order board

Import `kitchen-orders.sql` after `farm-layout.sql` and before deploying the API
with the farm kitchen and the order board. It adds the nullable
`starter_farms.farm_kitchen` and `starter_farms.farm_orders` columns, the
`buy_kitchen`, `cook`, `collect_kitchen`, `deliver_order` and `discard_order`
commands, the `kitchen_purchase` and `farm_order` wallet categories, and counts
`collect_kitchen` as industry and `deliver_order` as trade for XP. Kitchen and
order commands keep their request in `starter_farm_commands.layout_request`.
The file can be imported again safely.

## Daily login reward

Import `daily-reward.sql` after `kitchen-orders.sql` and before deploying the
API with the daily login reward. It allows the `claim_daily_reward` command,
which records the UTC day it was claimed for, and the `login_reward` wallet
category. Existing commands and wallet entries are unchanged, and the file
can be imported again safely.

## Withering crops

Import `withering-crops.sql` after `daily-reward.sql` and before deploying the
API with withering crops. It allows the `clear_withered` field command, which
empties a field whose crop withered before it was harvested. It earns no XP.
The file can be imported again safely.
