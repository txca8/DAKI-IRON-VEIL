# Issue History — Append-Only Event Ledger

**Important:** This ledger is append-only. Never edit or remove an existing event. Add a correction or new lifecycle event instead.

Historical issues below were migrated from the previous audit register. Their original discovery timestamps were not recorded, so they are explicitly marked UNKNOWN. The registration timestamp is not claimed to be the original discovery time.

| Event ID | Issue ID | Event timestamp (+03:00) | Event type | Status after event | Details / evidence |
|---|---|---|---|---|---|
| EVT-20261225-131925-01 | E77DJ13 | 2026-12-25T13:19:25+03:00 | MIGRATED / REGISTERED | OPEN | AUD-CHAR-001: retarget cache key is `user://hero_anims_v1_%s.res`; explicit algorithm-version invalidation was not established. Original discovery time UNKNOWN. Investigate cache staleness before changing versioning. |
| EVT-20261225-131925-02 | E82KM41 | 2026-12-25T13:19:25+03:00 | MIGRATED / FIX COMMITTED | FIXED IN SOURCE — NOT VERIFIED | AUD-CHAR-002: cache and baked-library validation was strengthened in `presentation/characters/meshy_rig.gd`; commit `f581ad6285f02c359531b3d9c0039309b02f7037`. GitHub commit time: 2026-12-25T10:11:19Z / 2026-12-25T13:11:19+03:00. Runtime cache/rebake behavior has not been tested. Original discovery time UNKNOWN. |
| EVT-20261225-131925-03 | E91QP26 | 2026-12-25T13:19:25+03:00 | MIGRATED / REGISTERED | OPEN | AUD-CHAR-003: bone maps, skeleton hierarchy, rest poses, and A-Pose/T-Pose retarget conversion remain to be validated. Original discovery time UNKNOWN. |
| EVT-20261225-131925-04 | E64VX08 | 2026-12-25T13:19:25+03:00 | MIGRATED / REGISTERED | OPEN | AUD-CHAR-004: body yaw, upper-body aim, IK, and weapon grip changes still require visual validation in real gameplay scenes. Original discovery time UNKNOWN. |
| EVT-20261225-132717-01 | E91QP26 | 2026-12-25T13:27:17+03:00 | INVESTIGATION UPDATE / GUARD ADDED | IN PROGRESS | Static review found unchecked source/target bone indices and unvalidated rest-segment vectors in `MeshyRig._retarget_to`. Added target-map/rest validation before cache returns, source-map/rest validation before baking, graceful stop on invalid source data, and a regression test covering all eight selectable characters. Files: `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd`. Commits: `859190e20baa9a93b9a4c2d647eb719158987f29`, `f54876034b88d372c5202b08c5742353ce16a96b`, `079c80f6b257069972d10dcc33c5675faeab3c73`, `4435db9875afa4bfe259e0d947356f868508c0ac`. NOT VERIFIED: no Godot tests/build/CI or runtime rig validation performed. Next: run the focused character-rig test when authorized and investigate any concrete per-character failure. |

## New event entry format

Append one row for every lifecycle event:

| Event ID | Issue ID | Event timestamp (+03:00) | Event type | Status after event | Details / evidence |
|---|---|---|---|---|---|

Event types include:
- DISCOVERED
- INVESTIGATION UPDATE
- FIX STARTED
- FIX COMMITTED
- VERIFICATION PASSED
- VERIFICATION FAILED
- REOPENED
- BLOCKED / UNBLOCKED
- RESOLVED
- CORRECTION

Each event must identify the actor/work item, evidence, affected files, commit/test references, and next action as applicable. Do not change previous rows.

| EVT-20261225-132827-01 | E77DJ13 | 2026-12-25T13:28:27+03:00 | INVESTIGATION UPDATE | OPEN | Reviewed `presentation/characters/meshy_rig.gd`, `tools/rig_meshy_fingers.gd`, and the checked-in `sentinel_anims.res` history. The baked animation resource was committed on 2026-12-19; later `meshy_rig.gd` commits on 2026-12-24 changed weapon reach, support-palm alignment and leg mapping, and their diffs contain no `_retarget_to`, `BONE_MAP`, `CHAIN`, or cache-key changes. No evidence currently proves that the existing retarget output is stale. Decision: do not bump `hero_anims_v1`, invalidate or delete any user cache, or force a runtime rebake. Keep E77DJ13 OPEN until the retarget algorithm's exact version and cache/bake provenance are established. No files changed for this investigation. |
| EVT-20261225-132943-01 | E38RN52 | 2026-12-25T13:29:43+03:00 | DISCOVERED | OPEN | Static review of `tools/rig_meshy_fingers.gd` found unchecked CLI arguments, scene/mesh/skeleton lookups, missing hand binds, fixed-width skin arrays, and empty/degenerate finger point sets that could cause invalid indexing or division by zero before a useful error was reported. No asset-generation tool was run. |
| EVT-20261225-132959-01 | E38RN52 | 2026-12-25T13:29:59+03:00 | FIX COMMITTED | FIXED IN SOURCE — NOT VERIFIED | Added fail-fast validation for character arguments, source scene, mesh/surface/skin data, hand binds, skin array sizes, and generated finger chains; guarded zero-length segment distance and invalid weight totals; hardened animation bake loading, skeleton lookup, retarget failure and required clip checks. File: `tools/rig_meshy_fingers.gd`. Commits: `fdb1e330ed293fd931180916c8c8cbf610e8189c`, `f943f4a2f5715571fb6072701e6915f63276321b`, `73f74edb59bb711869c93aa2e1c1c0e3ea315a4a`. NOT VERIFIED: tool not run; no generated mesh, skin, animation resource or original asset was modified. |
| EVT-20261225-133037-01 | E38RN52 | 2026-12-25T13:30:37+03:00 | FIX COMMITTED | FIXED IN SOURCE — NOT VERIFIED | Extended character bake-tool validation to `tools/bake_native_character_meshes.gd`: reject non-ArrayMesh inputs, unexpected surface counts, empty/inconsistent vertex and skin arrays, and unsupported 4/8 influence layouts before LOD processing or saving. Commit: `dc24ad33c2735a0252aff990cfee24178fe48dbc`. NOT VERIFIED: native bake tool not run; no mesh/skin resources were regenerated. |
| EVT-20261225-133250-01 | E51PW90 | 2026-12-25T13:32:50+03:00 | DISCOVERED | OPEN | Static call-path review found `_curl_hands()` modifies finger `Bone Rest` transforms during `setup()`, then runs again from `make_first_person()` after the AnimationTree is disabled without restoring the original rests. This compounds the right-hand grip curl and changes the left-hand support curl on top of the previous third-person curl. Affected file: `presentation/characters/meshy_rig.gd`. Runtime appearance not yet inspected. |
| EVT-20261225-133324-01 | E51PW90 | 2026-12-25T13:33:24+03:00 | FIX COMMITTED | FIXED IN SOURCE — NOT VERIFIED | Added per-rig snapshots of original finger rest transforms and restore-before-curl behavior, making right-hand and left-hand curls repeatable when switching perspectives. Added `test_meshy_finger_curl_is_idempotent_across_view_change` for all eight selectable characters, including the first-person left support curl. Files: `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd`. Commits: `5dd58ebea9b57dc65ddb81a22bd006a530db3841`, `1e7a830866e011fbb086a192f486ea2f89368c20`. NOT VERIFIED: test not run; no in-game visual or device validation. Rollback: revert these two commits on `fix/movement-body-facing`; no assets or generated resources changed. |
| EVT-20261225-133700-01 | E64VX08 | 2026-12-25T13:37:00+03:00 | INVESTIGATION UPDATE / NEGATIVE FINDING | IN PROGRESS | Static review of `presentation/characters/armored_rig.gd`, `presentation/characters/character_rig.gd`, `presentation/characters/meshy_rig.gd`, `presentation/characters/skinned_rig.gd`, `presentation/first_person_view.gd`, and `presentation/weapon_models.gd`. Traced first-person weapon marker conversion (weapon global -> rig local), rig/skeleton conversion in `_pose_arms`, support wrist reach clamping, and two-bone elbow/wrist solving. Also checked Meshy hand-frame construction and Mixamo centimetre-to-metre palm-centre conversion. No concrete coordinate-space or solver defect was proven from source alone; do not alter IK constants or hand offsets without visual evidence. Weapon markers are cached in weapon-root space and converted through the current transforms. NOT VERIFIED: no runtime pose inspection or tests run. Next: inspect other selectable rig-specific first-person paths and use real in-game captures before any pose tuning. No gameplay, scenes, or assets changed. |