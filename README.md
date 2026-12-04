# FarmLand Empire database

PostgreSQL 17 and PostGIS migrations for the shared game backend.

Run the local database and apply the initial SQL migration.

```sh
docker compose up -d --wait
docker compose exec -T db psql -v ON_ERROR_STOP=1 -U farmland -d farmland < migrations/000001_enable_postgis.sql
docker compose exec -T db psql -U farmland -d farmland -c 'SELECT PostGIS_Version();'
```

The Compose credentials are for local development. Use a dedicated migration identity with extension permissions on production databases. Apply migrations in numeric order and add a new migration for each schema change.

Open pull requests against `main` after the initial bootstrap.

## Starter farm migration

After applying `000001_enable_postgis.sql`, apply the farm schema:

```sh
docker compose exec -T db psql -v ON_ERROR_STOP=1 -U farmland -d farmland < migrations/000002_starter_farms.sql
```

The schema holds one starter plot per Firebase UID, its wheat inventory and
revision, and successful command receipts for safe retries.

Apply `000005_crop_variety.sql` for wheat, corn, and rice. It retains existing
planted plots as wheat and starts new inventory counters at zero.

Apply `000006_crop_market.sql` for the coin balance and wallet entries. Each
sale references its successful farm command receipt.

Apply `000007_farm_expansion.sql` for the pilot expansion plot, plot-aware
command receipts, and parcel purchase debits.

Apply `000008_livestock.sql` to store individually identified goats and
chickens and track animal purchase debits.

Apply `000009_animal_production.sql` for per-animal growth timers and
milk and egg inventory.

Apply `000010_breeding.sql` to store animal sex, parent IDs, maturation,
and pending breeding reservations.

Apply `000011_grain_mill.sql` to store the mill, its active batch, flour
inventory, and mill and flour entries in the wallet ledger.

Apply `000012_harvest_leaderboard.sql` to store opt-in settings and index
successful harvest commands for ranking.

Apply `000013_starter_town.sql` for the initial road and cottage records.
Their construction timestamps are the source for server-time population.

Apply `000014_town_services.sql` to permit water towers, workshops, schools,
and clinics in the existing town and command tables.

Apply `000015_town_orders.sql` for daily settlement supply order receipts
and wallet payouts. A unique index enforces one completion per offer per UTC day.

### Phase 2 database acceptance

After applying the migrations, run
`psql "$DATABASE_URL" -f checks/phase-two.sql` against the acceptance database.
The check exercises the saved world lifecycle and verifies that duplicate
worlds, missing leases, and missing artifacts are rejected. Its writes roll
back at the end.

Migration 000016 allows milk and egg sale receipts and credits from
livestock sales in the existing wallet ledger. Apply it before deploying
the Phase 4 livestock market API.

Migration 000017 adds the bakery, bread storage and its upgrade, and the bread supply
contract to the existing farm and wallet schema. Existing farms start with
zero bread. Apply the migration before deploying the bakery API.

Migration 000018 permits road extensions, power stations, wastewater plants,
and rowhouses in the town and its command receipts. It preserves existing
settlements and should be applied before deploying the Phase 6 API.

Migration 000019 adds parks and hospitals to the existing town building and
construction receipt constraints. Apply it before the Phase 6 community API.

Migration 000020 records starter parcel ownership and preserves the land
and farm state of existing players. Older API versions can continue to
insert owned farms during rollout. The updated API explicitly initializes
new farms without a parcel.

Migration 000021 adds private player profiles keyed by Firebase UID.
Profiles can be saved before acquiring a starter parcel. The revision
guards against lost updates across devices.

Migration 000022 adds an optional custom square width to world requests.
The check constraint keeps it within 500–3000 metres and validates the
corresponding tile layout. Existing preset worlds retain their boundaries.


### Phase 3 crop care

Migration 000023 adds crop treatment flags to starter and expansion plots.
Existing crops keep their planting and maturity times and start with both
flags cleared. Empty plots cannot retain treatments. Deploy the migration
before deploying the crop-care API.


### Phase 4 livestock care

Migration 000024 adds a per-cycle watering flag and a bounded production
trait. Existing animals start unwatered with a neutral trait. The migration
keeps animal identities, ancestry, active production timers, and pending
breedings. Apply it before deploying the Phase 4 API.


### Phase 5 bakery queue

Migration 000025 adds a second bakery completion time. Existing active
batches keep their timer and start with an empty queue. Apply the
migration before deploying the Phase 5 API.


### Phase 6 rowhouse move-in

Migration 000026 backfills existing rowhouse move-in times from construction
timestamps. A new rowhouse can wait for essential services without starting
its occupancy clock. Apply the migration before deploying the Phase 6 API.

### Phase 9 parcel ownership

Migration 000027 adds one ownership row per purchased parcel and world.
The corresponding farm command uses the existing wallet ledger and replay
rules. Apply the migration before deploying the parcel API.

### Phase 10 field queue

Migration 000028 adds one optional next crop to each existing plot.
Already planted crops keep their dates and treatments. The queued crop
starts in the same transaction as the current crop's successful harvest.

### Phase 10 bulk field commands

Migration 000029 accepts bulk planting and harvest receipts and indexes
both forms of harvest for leaderboard scoring. Apply it before deploying
the bulk-field API. Existing crop data and receipts are preserved.

Migrations 000030 and 000031 extend the crop catalogue and persist
per-field irrigation and previous-crop history. They preserve existing
inventory, planting timers, and queued crops.

Migration 000032 records seed batches and prepaid queues on both plots and
adds ledger reasons for seed purchases and refunds. Existing queues start
with a zero reservation and can still be harvested into the next crop.
Migration 000033 records whether a farmhand was used on the current crop
and permits farmhand commands and wallet debits.

Migration 000034 adds plot nutrients and pest treatment. Existing fields
start with 75% nutrients. Migration 000035 adds farm-wide tractor ownership
and the corresponding purchase command and wallet reason.

Migration 000036 stores crop-quality lots and consumes the oldest stock on
every inventory decrease, including sales, milling and orders. Existing
stock remains standard grade. Migration 000037 registers current crop,
animal, breeding, mill and bakery timers, including the queued bakery slot,
and backfills timers already present when the migration runs.

Phase 11 migrations 000038–000040 expand the livestock catalogue, add
wool and veterinary care, and persist hatchery ownership, prepared feed,
automated cycles and breeding timestamps. Existing animals start at 80%
health. Known offspring dates are backfilled from their acquisition records.

Migration 000041 adds the meat processor, livestock retirement timestamps
and four bounded trait scores. Its ancestry index is backfilled for existing
animals and updated when offspring records are created. Processed animals
keep their permanent identities and family relationships.

Migration 000042 adds owned factories, ordered production batches, factory
stock and receipt keys. Factory batches register with the existing
simulation timer queue and remove their timer when collected.

Migration 000043 adds facility services, factory tier and wear, a batch
quality marker, and hides from livestock processing. Existing factories
start at tier one with zero wear. Existing queued batches retain their
outputs and deadlines.

Migration 000044 backfills UTC-day financial totals and crop sale counts
from the existing wallet ledger. New wallet entries update their rollups
within the same transaction.

Migration 000045 adds retail, wholesale and export entries to the existing
daily order keys and adds perishable factory lots. Existing stock keeps
its quantities and has no assigned expiry.

Migration 000046 extends settlement construction receipts and buildings
with the city catalogue. Apartments share the delayed move-in column
with rowhouses. Existing buildings keep their recorded move-in dates.

Migration 000047 adds construction sites and one city operating payment
per UTC week. Existing starter buildings keep their move-in records and
have no assigned site. Construction receipts record the selected site.

Migration 000048 backfills progression from successful command receipts that
include a server timestamp. New successful receipts record progression
within the command transaction. Retries replay the receipt without awarding XP again.

Migration 000049 adds prestige, new-account progression gates and a unique
reward receipt per UTC season. Existing farms retain access to features
available before the progression gates were introduced.

Migration 000050 adds the opt-in empire leaderboard score view. Public
API entries expose generated aliases instead of account identifiers.

Migration 000051 records one UTC publication per day and its category
scores. The exclusion view combines review holds with recent impossible
harvest counts. Both live and historical reads apply current visibility.
