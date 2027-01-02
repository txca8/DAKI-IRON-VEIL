# Online Infrastructure Workstream

This workstream defines the managed online architecture for IONFALL while preserving the existing Godot game and current LAN/EOS multiplayer paths.

## Documents
- [Target architecture](ARCHITECTURE.md) — current baseline, target topology, technology boundaries and acceptance criteria.
- [Security and trust model](SECURITY_MODEL.md) — identity, tickets, DTLS, authoritative results, abuse controls and security tests.
- [Data storage design](DATA_STORAGE_DESIGN.md) — local/cloud ownership, multi-database boundaries, synchronization and verified free-tier limits.
- [Supabase deployment record](SUPABASE_DEPLOYMENT_RECORD.md) — database migrations, RLS, Auth bootstrap and SQL verification.
- [Godot Supabase client](SUPABASE_GODOT_CLIENT.md) — client configuration, Auth API and session-storage limitations.
- [Implementation roadmap](IMPLEMENTATION_ROADMAP.md) — staged delivery and gates.

## Status
- Architecture specification: WRITTEN.
- Current project baseline: INSPECTED FROM SOURCE.
- Linux dedicated-server export: VERIFIED in CI (4 maps × 4 modes, 16/16).
- Linux systemd deployment template and launcher: SOURCE ADDED; CI #274 launcher/systemd tests 5/5; NOT DEPLOYED.
- Main CI #274: 414/414 GUT tests, 51,961 assertions and 11/11 Python tooling tests passed.
- Production backend services and managed server fleet: NOT IMPLEMENTED / NOT DEPLOYED.
- Signed match-ticket admission and DTLS provisioning: NOT IMPLEMENTED.
- Hosting provider and budget: NOT SELECTED.
- Cloudflare account: authenticated; one unrelated D1 database inspected read-only; left untouched. IONFALL player data uses the existing Supabase project.
- Data ownership and multi-database policy: DOCUMENTED.
- Supabase Free project: VERIFIED; six-table player schema and RLS deployed.
- Supabase Auth bootstrap: VERIFIED by rollback-only SQL checks; profile, progression and wallet rows are provisioned on Auth user creation.
- Godot CloudAccount Auth REST client and main-menu login/register UI source: ADDED but NOT VERIFIED; real Auth REST/runtime and UI/device checks remain pending.
- GitHub Actions client credential injection: SOURCE ADDED; repository secret setup and export verification remain pending.
- Backend API, trusted match-result ingestion and cloud cache/sync: NOT IMPLEMENTED.
- No new runtime dependencies or paid services added.

## Public technical references
- PUBG MOBILE / Level Infinite: https://www.levelinfinite.com/game/pubg-mobile/
- LIGHTSPEED STUDIOS — PUBG MOBILE: https://www.lightspeed-studios.com/gamedetail/pubg-mobile.html
- Activision — Call of Duty: Mobile uses Unity: https://investor.activision.com/node/32341
- Tencent GCloud development services: https://intl.gcloud.tencent.com/pages/development/index.html
- Godot 4.7 GDExtension and C++: https://docs.godotengine.org/en/4.7/getting_started/step_by_step/scripting_languages.html
- Godot 4.7 ENetConnection DTLS: https://docs.godotengine.org/en/4.7/classes/class_enetconnection.html
- Godot dedicated server export: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html
- Unreal authoritative dedicated-server model (reference pattern): https://dev.epicgames.com/documentation/unreal-engine/setting-up-dedicated-servers-in-unreal-engine

Public sources establish only the facts they disclose. They do not expose the proprietary internal source code or complete backend topology of PUBG MOBILE or Call of Duty: Mobile.
