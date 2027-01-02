# IONFALL Data Storage Design

**Status:** Hybrid storage design documented; existing IONFALL Supabase Free project and six-table player schema provisioned; Auth-trigger bootstrap deployed. Backend API, trusted match-result ingestion, Godot client integration and external object storage remain unimplemented.
**Date:** 2027-01-02
**Working branch:** \`fix/phase-2-test-failures\`
**Budget:** USD 0 mandatory monthly spend.

## 1. Existing source baseline

- \`core/profile.gd\` loads and saves \`user://profile.save\` through \`AtomicFile\`.
- \`core/atomic_file.gd\` writes a temporary file, keeps a backup and falls back to that backup when the primary save is unreadable.
- \`core/profile_data.gd\` currently uses profile schema v1 and stores local XP, statistics, applied result IDs and unconfirmed-result count.
- The checksum detects accidental corruption only. It is not authentication or anti-cheat.
- \`Profile.apply_results()\` applies results locally. This is suitable for offline/LAN progression, but cannot be the authority for ranked online rewards.
- \`core/online.gd\` and \`net/online/eos_backend.gd\` currently use EOS device-ID identity, EOS lobbies and EOS P2P. No durable cross-device DAKI account or cloud-profile API was found in the inspected source.

## 2. Data ownership

| Data | Device-local | Primary cloud DB | Dedicated server | Secondary store |
|---|---:|---:|---:|---:|
| Maps, meshes, textures, audio, shaders | Installed/cache | No | Server build only | Content origin later |
| Graphics, audio, input, HUD settings | Authoritative | Optional sync | No | No |
| Shader/resource/download cache | Yes | No | No | No |
| Offline/LAN progression | Authoritative | No | Match-local only | No |
| Account identity and provider links | Display cache | Authoritative | Validated identity snapshot | No |
| Online XP, level, ranked stats | Display cache | Authoritative | Validated match result source | Analytics copy |
| Inventory, entitlements, currency | Display cache | Authoritative | Loadout snapshot/checks | Analytics copy |
| Live position, health, ammo, score | Temporary display | No | Authoritative during match | No |
| Match result | Pending display only | Authoritative after validation | Trusted source | Append-only copy |
| Telemetry and aggregate analytics | Optional buffer | Not in player transaction DB | Bounded events | Analytics DB |
| Replays and large binary files | Optional local cache | No | Temporary capture | Object storage later |

Client copies of XP, inventory, currency, ranked rating and match results are display caches only. Clients must never write these values directly to a database or decide rewards.

## 3. Multi-database boundaries

Multiple databases are allowed, but split them by consistency boundary, not arbitrarily.

### Primary player database
Keep records that must change atomically for one player together:
- internal account and identity links;
- player profile and progression;
- currency wallet and immutable ledger;
- inventory and entitlements;
- ranked profile and sanctions;
- accepted match-result idempotency records.

Wallet, item grants and progression updates must commit in one transaction. Do not split wallet and inventory across unrelated free databases.

### Secondary event/analytics database
Use a separate database for append-oriented telemetry, aggregate counters, match analytics and delayed audit projections. The primary transaction writes an outbox event in the same transaction as the authoritative change. A worker forwards it using an idempotency key. Analytics failure must never roll back a valid reward.

### Optional history/archive
Add only when measured growth justifies it. Keep a compact authoritative match summary in the primary DB; move verbose timelines, replay metadata and old analytics to an archive with explicit retention. Do not store game assets, video or replay binaries in relational player tables.

### Sharding
If a primary database reaches its per-database limit, shard by stable internal account ID so one player's authoritative aggregate remains in one shard. Keep a protected account-directory mapping. Cross-shard workflows need explicit saga/outbox handling; separate databases do not share ACID transactions.

Adding databases does not necessarily increase account-wide quotas. Some providers aggregate storage, reads, writes or compute across every database in the account. Never create accounts/databases to evade provider terms.

## 4. Synchronization contract

1. Local settings and cache remain usable offline.
2. Offline/LAN progression remains in the existing local profile and is explicitly labelled local/offline.
3. Online profile data is fetched from the authenticated API and cached with a server revision.
4. The client may request changes only for user-editable settings. It cannot submit XP, currency, inventory ownership, ranked stats or authoritative results.
5. A successful cloud mutation returns the new server revision; update the cache only after that response.
6. Retries use idempotency keys; repeating a request cannot grant an item or reward twice.
7. Settings conflicts use an explicit version policy. Competitive data is never resolved by client last-write-wins.
8. If a cloud write fails or a quota is reached, preserve the last confirmed cache and do not display an unconfirmed reward as permanently earned.
9. Never queue client-originated currency, inventory, XP or ranked-stat mutations for blind replay.
10. A match server may retry its authenticated result submission with the same result ID until it receives a durable acknowledgement.

## 5. Connected Cloudflare account — read-only inventory

Inventory performed on 2027-01-02:
- Cloudflare authentication succeeded.
- One D1 database was listed: \`daki-studios-db\`.
- Read-only schema inspection found project/task automation tables (\`projects\`, \`tasks\`, \`task_events\`, \`task_reports\`, \`users\`, \`integrations\`, \`approvals\`, \`audit_logs\` and related tables). This is not an IONFALL player database and was not modified.
- The database reported 172,032 bytes and 12 application tables.
- No Worker scripts were listed.
- R2 bucket listing returned error 10042 because R2 must first be enabled in the dashboard. No bucket was created.
- No IONFALL database or Worker was created. No cloud writes were made.

## 6. Cloudflare D1 Free limits checked on 2027-01-02

Official D1 documentation states:
- 10 databases per Free account;
- 500 MB maximum per database;
- 5 GB total D1 storage per account;
- 5 million rows read per day;
- 100,000 rows written per day;
- daily row limits reset at 00:00 UTC;
- queries fail after daily read/write limits are exceeded until reset, while stored data remains;
- each individual D1 database processes queries single-threaded.

Multiple D1 databases provide separate per-database capacity boundaries, but do not remove the 5 GB account-wide storage ceiling or shared daily read/write quotas. D1 is a possible prototype option, not an unlimited production backend.

Official references:
- https://developers.cloudflare.com/d1/platform/pricing/
- https://developers.cloudflare.com/d1/platform/limits/
- https://developers.cloudflare.com/d1/reference/faq/
- https://developers.cloudflare.com/changelog/post/2026-09-01-d1-free-tier-limit-enforcement/

No IONFALL provider is selected yet. The connected D1 resource belongs to another DAKI data domain. Any PostgreSQL provider (including Supabase or Neon) must be checked against its current official limits, inactivity policy, export/restore support and account-wide quotas before selection.

## 7. Zero-budget policy

- Do not enable a paid plan/add-on, paid storage class or paid compute.
- Do not attach a payment method or accept an upgrade prompt on the owner's behalf.
- Alert before 70% and 85% of known quotas where metrics are available.
- At 90% of a hard storage limit, stop nonessential telemetry/archive writes and preserve authoritative player data.
- On daily quota failure, stop retry storms; keep the last confirmed cache and expose cloud-service unavailability.
- Keep exportable migrations and independent logical backups. Provider Time Travel is not a substitute for an independent backup.
- If a free service cannot meet demand, reduce nonessential data/traffic, migrate to another independently approved free provider, or pause cloud-dependent features. Never silently incur charges.

USD 0 mandatory spend cannot guarantee always-on public API availability, unlimited database throughput/storage or a persistent dedicated-server fleet. Local gameplay and offline/LAN profile storage must remain available when cloud services are unavailable.

## 8. Security requirements

- Database credentials and privileged keys exist only in backend secrets, never in the client export or repository.
- The game client calls a narrow authenticated API; it never connects with a database-owner key.
- Use a reviewed authentication implementation; do not invent password hashing or cryptography.
- Enforce server-side authorization and per-account ownership checks.
- Use transactional ledger entries for currency and item grants; never trust client balances.
- Redact tokens and personal data from logs.
- Define account export, deletion, retention and recovery before public account rollout.

## 9. Implementation gates

| Gate | Deliverable | Status |
|---|---|---|
| D0 | Inspect local profile and online identity boundary | VERIFIED by source inspection |
| D1 | Define ownership, transaction boundaries and quota behavior | DOCUMENTED |
| D2 | Select IONFALL provider and confirm free-plan terms | VERIFIED — existing IONFALL Supabase Free project reused; no paid upgrade |
| D3 | Provision a dedicated IONFALL database isolated from other DAKI projects | VERIFIED — existing IONFALL project reused; player schema deployed |
| D4 | Implement API, migrations, authentication, authorization and outbox | PARTIAL — migrations, Auth bootstrap trigger and RLS authorization deployed; API/outbox pending |
| D5 | Add client profile read/cache and settings sync without changing offline behavior | PARTIAL — CloudAccount Auth/snapshot service source added; no UI, cache, settings sync or runtime verification |
| D6 | Integrate trusted server-result submission and idempotent rewards | NOT IMPLEMENTED |
| D7 | Verify quota exhaustion, restore, export, deletion and platform runtime | NOT RUN |

## 10. Rollback

No local save, EOS P2P, LAN path, gameplay system or asset is removed by this design. Cloud account data is additive and versioned. If the cloud API is unavailable, disable cloud-only operations and preserve offline play. No production data migration occurs without a verified backup, checksum/row-count reconciliation and an owner-approved cutover.


## Supabase project inspection and initial schema deployment

**Project:** \`vfihcububjccjuqlkoci\` in organization \`IONFALL\`, region \`eu-west-1\`, PostgreSQL 17.12, status \`ACTIVE_HEALTHY\`, organization plan \`Free\`.
**Before migration:** 11 MB database, zero public application tables, no project migrations and no Edge Functions.
**Applied migrations:** \`20270102120704_ionfall_player_data_v1\` and \`20270102120714_secure_rls_event_trigger_function\`.
**Tables created:** \`player_profiles\`, \`player_progression\`, \`player_wallets\`, \`wallet_ledger\`, \`player_inventory\`, \`match_results\`.
**Access policy:** RLS enabled on all six tables. Authenticated clients can select only rows with their own \`auth.uid()\`. Clients may create their own profile and update only \`display_name\`. Clients have no direct INSERT/UPDATE/DELETE grants on progression, wallet, ledger, inventory or match results. Trusted server-side service role is required for authoritative writes and must never be exposed to clients.
**Verification:** Supabase reports six public tables, six RLS-enabled tables, eight policies and zero authenticated INSERT/UPDATE/DELETE grants. The existing \`ensure_rls\` event trigger remains enabled. Two SECURITY DEFINER execution warnings for \`public.rls_auto_enable()\` cleared after revoking execute from \`PUBLIC\`, \`anon\` and \`authenticated\`. Three unused-index notices remain expected before query traffic.
**No player accounts or sample player data were inserted.** Registration/bootstrap, Edge Functions, match-server result authentication, economy transaction functions and game-client integration are not implemented.

### Supabase Free plan operational constraints checked on 2027-01-02

- 500 MB database-size quota per project; the Free project disk is 2 GB (a separate metric including WAL/system usage).
- 50,000 monthly active users, 5 GB egress, 1 GB Storage, 500,000 Edge Function invocations, 2 million Realtime messages and 200 peak Realtime connections.
- Free projects may be paused after seven days of low activity; the documented restore window is one year.
- Free plan does not include automatic database backups; independent logical exports/backups are required.
- Some usage quotas aggregate across projects at organization level. Additional projects do not multiply every allowance.
- Current database size reported 11 MB. This single value does not establish exact remaining quota for every usage dimension.

Official references:
- https://supabase.com/docs/guides/platform/billing-on-supabase
- https://supabase.com/docs/guides/platform/free-project-pausing
- https://supabase.com/docs/guides/platform/database-size
- https://supabase.com/docs/guides/platform/backups


## 11. Supabase Auth bootstrap deployment and verification

**Event:** EVT-20270102-151630-01  
**Issue:** E9K4V2T  
**Migrations:** `20270102121438_ionfall_auth_user_bootstrap`; `20270102121539_ionfall_profile_bootstrap_comments`.

- Added a private-schema `SECURITY DEFINER` trigger function with an empty search path. It creates the profile, progression and wallet rows in the same transaction as an `auth.users` insert.
- The cosmetic display name is read from user metadata only; values outside 2–24 characters fall back to `Operator`. User metadata is not used for authorization.
- Revoked client access to the `private` schema and direct execution of the trigger function. Removed direct authenticated profile INSERT permission/policy; the Auth trigger owns profile creation.
- Added a profile timestamp trigger for display-name updates.
- Backfill statements are idempotent. The project had zero Auth users at deployment, so no existing accounts were changed.
- Verified with rollback-only SQL transactions using two synthetic Auth identities: bootstrap created all three rows per identity; valid display name was preserved; invalid short name fell back to `Operator`; each identity saw exactly its own profile/progression/wallet rows; own display-name update succeeded.
- A separate catalog query verified authenticated can update only `display_name`, cannot update `avatar_key` or `user_id`, cannot insert a profile, cannot update progression/wallet, cannot execute the bootstrap function, and has no `private` schema usage.
- All synthetic test rows were rolled back. Final Auth user and player table counts remain zero.
- The combined regression SQL file is committed but its first execution failed inside a PL/pgSQL test block while resolving a private-schema privilege signature. The test script was adjusted; the adjusted file has NOT been rerun. The independent SQL checks above returned successful results.
- Real Supabase Auth REST signup/confirmation, client sessions, Godot integration, and platform runtime remain NOT VERIFIED.


## 12. Godot client service source

- Added `core/cloud_account.gd` as the `CloudAccount` autoload. It supports Supabase email/password signup and sign-in, rotating refresh tokens, local-scope logout, RLS-scoped snapshot reads and display-name update.
- Uses the project's publishable key loaded from ignored `res://supabase_credentials.cfg`; no secret/service-role key is included in the client.
- Added `supabase_credentials.example.cfg`; the actual config is ignored by Git and must be supplied to each client export. CI does not yet inject it.
- Session tokens are memory-only; persistent session storage is deferred until a secure cross-platform keystore solution is approved.
- No UI, local cloud cache, profile migration, account recovery, email deep-link callback or trusted server result API is present.
- GDScript source and input-validation test added, but Godot CLI/parser and GUT are unavailable in this session. Status: SOURCE ADDED — NOT VERIFIED.
