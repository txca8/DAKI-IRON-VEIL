# Issue Register

This is the current-state index. Every issue receives one permanent ID that is never reused or changed, including after closure or reopening.

## Current issues

| Issue ID | Area | First recorded | Current status | Latest event |
| E7V4M2P | Managed online infrastructure and competitive server backend | 2027-01-01T14:24:00+03:00 | IN PROGRESS — Linux server export + launcher CI verified; backend/security/fleet open | EVT-20270101-143020-01 |
| E9K4V2R | IONFALL cloud data provider and isolated database provisioning | 2027-01-02T14:51:00+03:00 | PARTIALLY RESOLVED — existing IONFALL Supabase Free project reused and six-table schema deployed; provider quotas and availability limits remain | EVT-20270102-145100-01 |
| E9K4V2S | IONFALL player database security and initial schema | 2027-01-02T15:20:00+03:00 | PARTIALLY RESOLVED — six RLS tables, seven policies and restricted client grants deployed; trusted server writes and API remain pending | EVT-20270102-152000-01 |
| E9K4V2T | IONFALL Supabase Auth player bootstrap | 2027-01-02T15:16:30+03:00 | PARTIALLY RESOLVED — Auth trigger provisions profile/progression/wallet; rollback-only SQL checks and two-identity RLS verified; real Auth REST and client flow pending | EVT-20270102-151630-01 |
| E9K4V2U | Godot Supabase Auth and cloud profile client | 2027-01-02T15:20:44+03:00 | SOURCE ADDED — CloudAccount, main-menu UI and CI credential injection; Actions secret setup, secure session persistence and Godot/platform verification pending | EVT-20270102-153706-01 |
| E9K4V2V | Main-menu cloud account interface and player account flow | 2027-01-02T15:29:50+03:00 | SOURCE ADDED — NOT VERIFIED; Godot UI/runtime acceptance pending | EVT-20270102-153406-01 |
|---|---|---|---|---|
| E3M8KQ5 | First-person support hand misses weapon fore-end on slim core rigs | UNKNOWN; registered 2026-12-26T18:13:12+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261226-181312-02 |
| E3M8KQ4 | Support palm contact drifts off weapon fore-end during reach clamping | UNKNOWN; registered 2026-12-26T17:56:03+03:00 | CLOSED — TEST UNIT MISMATCH CORRECTED; CI #233 412/412; VISUAL QA NOT VERIFIED | EVT-20261226-213320-01 |
| E64VX11 | Core-four finger rig and skin weights | 2026-12-26T12:34:00+03:00 | FIXED IN SOURCE — NOT VERIFIED; VISUAL VALIDATION OPEN | EVT-20261226-1239-01 |
| E64VX10 | Third-person rifle low-ready weapon handling and hand pose | 2026-12-26T12:24:00+03:00 | FIXED IN SOURCE — NOT VERIFIED; VISUAL POSE OPEN | EVT-20261226-1239-02 |
| E64VX09 | Backward-run locomotion and upper/lower-body coordination | 2026-12-26T12:24:00+03:00 | FIXED IN SOURCE — NOT VERIFIED; ANIMATION QA OPEN | EVT-20261226-125116-01 |
| E3M8KQ3 | Far-LOD head leveling skipped after animation | 2026-12-26T09:34:00+03:00 | FIX COMMITTED — NOT VERIFIED | EVT-20261226-093400-01 |
| E3M8KQ2 | Weapon model tool-script autoload resolution | 2026-12-26T09:24:55+03:00 | FIX COMMITTED — NOT VERIFIED | EVT-20261226-092455-01 |
| E2P7M5Q | First-/third-person camera, body and muzzle handoff | 2026-12-25T17:21:21+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-172121-01 |
| E77DJ13 | Animation retarget cache versioning | 2026-12-25T13:19:25+03:00 (historical discovery time unknown) | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-151333-01 |
| E82KM41 | Invalid cached/baked/in-memory animation resources | Historical discovery time unknown; registered 2026-12-25T13:19:25+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-150156-01 |
| E91QP26 | Skeleton maps, rest poses, and imported retarget validation | Historical discovery time unknown; registered 2026-12-25T13:19:25+03:00 | IN PROGRESS | EVT-20261225-201801-01 |
| E64VX08 | Character turning, animation, IK and weapon-grip visual validation | Historical discovery time unknown; registered 2026-12-25T13:19:25+03:00 | IN PROGRESS | EVT-20261225-135218-01 |
| E38RN52 | Character mesh-bake tool input and geometry validation | 2026-12-25T13:29:43+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-133037-01 |
| E51PW90 | Meshy finger rest curl accumulates across perspective changes | 2026-12-25T13:32:50+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-135218-01 |
| E43JM72 | Slide body facing follows input instead of momentum | UNKNOWN; registered 2026-12-25T13:58:12+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-135855-01 |
| E26TR90 | Remote player body yaw snaps between snapshots | UNKNOWN; registered 2026-12-25T13:55:21+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-135521-01 |
| E74QK20 | Partial directional gait AnimationLibrary accepted as complete | UNKNOWN; timestamp corrected 2026-12-25T14:01:37+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-140137-01 |
| E3M8KQ1 | Mantle movement selects ground locomotion animation | UNKNOWN; registered 2026-12-25T14:08:22+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-140822-01 |
| E6F1N92 | Runtime core Meshy finger Skin validation and setup failure handling | 2026-12-25T14:48:19+03:00 | IN PROGRESS — REOPENED BY CI | EVT-20261225-201435-01 |
| E5R8N2L | Dead character weapon modifier remains active | 2026-12-25T16:23:16+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-162316-01 |
| E9L2Q4A | Character tier preload dependencies incomplete | 2026-12-25T16:32:56+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-163453-01 |
| E4R7C9P | Core Meshy rig initialization and first-person failure recovery | 2026-12-25T16:41:03+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-164103-01 |
| E6T3P9Q | Finger curl parent-frame mutation order | 2026-12-25T16:52:21+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-165829-01 |
| E4P9N31 | First-person arm mesh extraction input integrity | 2026-12-25T15:56:00+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-201801-02 |
| E7M4Q29 | Core-four dedicated Mantle animation integration | 2026-12-25T20:05:44+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-200544-01 |
| E8K4M2R | Weapon marker resolution, replacement transaction and arm IK invariants | 2026-12-25T17:06:07+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-193915-01 |
| E9H2P6T | ArmoredRig Hips cache missing from declaration and setup | 2026-12-25T19:36:50+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-194338-01 |
| E2R8V6M | Full rest-frame retarget correction for mapped bones | 2026-12-25T16:48:44+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-164844-01 |
| E5A7N2K | Same-pass arm IK reads stale parent transforms | 2026-12-25T18:18:32+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-181832-01 |
| E5A7N2M | Animation delta backlog after paused/inactive detail | 2026-12-25T18:18:32+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-181832-02 |
| E5A7N2P | First-person support wrist reach uses wrist offset instead of Grip marker | 2026-12-25T18:22:06+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-182206-01 |

## E9K4V2V — Main-menu cloud account interface
- Discovered at: 2027-01-02T15:29:50+03:00; recorded at: 2027-01-02T15:29:50+03:00.
- Severity: MEDIUM — the Supabase Auth/data client had no player-facing entry point, preventing normal players from registering or signing in through the game.
- Evidence: the main menu exposed settings/profile controls but no account flow; `core/cloud_account.gd` already provided signup, sign-in, snapshot reads, display-name updates and local-scope sign-out.
- Source change: added `ui/main_menu/account_panel.gd` and connected it to the main-menu utility bar. The panel supports email/password sign-in, email-confirmation-aware registration, cloud profile/progression/wallet/inventory summary, display-name update and sign-out. Added translation keys in `locale/strings.csv`.
- Security boundary: password is a secret LineEdit field and is cleared after submit; this UI does not persist credentials or tokens and does not add client write access to authoritative progression/economy.
- Acceptance: Godot 4.7.2 parser/import; open/close and Android back; missing-config disabled state; signup with confirmation on/off; sign-in; snapshot and RLS isolation; display-name update; local-scope sign-out; process restart re-authentication; Android ARM64, Windows, Linux and Web; offline/LAN regression.
- Verification: source read-back only. Godot parser/GUT, runtime, export and device checks NOT RUN. Status: SOURCE ADDED — NOT VERIFIED.
- Rollback: revert commits `d3edd944c7091d31e8adba0bd1e971a8ecfa8361`, `2fad3bf364bc577fc977359443c3ffc3324f7e17`, `b0e427b40bf41c147f9c7478e7613c1ce792aeb2`, `32228c7db5d3ef9f5ae048cad1a52c7d186b4147`, `489d6af2325ddf9dfa5d3d544caca4bb4646d4ff`, `e1dd545766f63a9111389f9f9e9aa73af8282acd`, `9ffe06a96f896ea08012360df364a73e6898dbdd`, `67607554df51a9d2084ecf604331b6dafa1222a3`, `c241b95b0228c77f8698e38d0054668ccdd4e58a`, `1e3c76d1f2e9bfe6f8c90d76f528cfa51b9c3300` and `c7220ff3e813b04b9aa9e23c7009294cef2a1d79` in reverse order.

## E77DJ13 — Animation retarget cache versioning
- Severity: MEDIUM (stale animation/grip data can survive algorithm changes while remaining structurally valid).
- Evidence: per-user cache used a fixed `hero_anims_v1` filename and AnimationLibrary validation had no algorithm-version contract; baked resources likewise could be reused after retarget math changed.
- Fix: the current source defines `MeshyRig.RETARGET_CACHE_VERSION = 3`; generated libraries store integer `retarget_version` metadata; cached/baked/generated resources must match the current algorithm version. The legacy Mixamo per-user cache filename is `hero_anims_v3`. Core-four Meshy characters consume checked-in baked libraries rather than this per-user Mixamo cache. An explicit `rebake=true` bypasses in-memory reuse and preserves the old disk entry until successful regeneration.
- Acceptance: `test_meshy_animation_library_validation_rejects_incomplete_resources` and the in-memory cache rebake-bypass regression pass; run the four-character bake workflow and confirm saved core-four `*_anims.res` resources retain version 3 (and Mantle version 2) and are accepted after reload.
- Rollback: revert commits `eb3a2a76c93fc50be381f1eda28bb559fd5cee1d` and `5d2c30a9087a94100a6eca9f1dcbda597ee9ef88`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot execution or resource save/reload check was run; old baked resources are intentionally rejected until rebaked.



## E91QP26 — Source and target skeleton topology / retargeting
- Source and target validators now enforce every mapped direct parent relationship defined by PARENT; the source validator also requires the mapped pelvis to be a root. Existing finite rest-transform, non-degenerate chain, and pelvis-height checks remain active.
- Regression test: test_meshy_source_parent_topology_is_enforced deliberately changes the UAL left clavicle parent and confirms the validator rejects it, then restores the source skeleton.
- Fix: FIX-CHAR-024. Source commit e4ff2acc53b3528f6f4e60264d4bb8a7f26692af; test commit 2d0c2e99ebaca9480822eb00e6c32d7a4110d429 on phase-2/character-source-hardening.
- Acceptance still pending: Godot 4.7.2 parser/tests, imported UAL and core rig scenes, read-only retarget diagnostic, baked-resource acceptance, and A-Pose/T-Pose visual review. Status remains IN PROGRESS; this source change is NOT VERIFIED.

## Status definitions

- **OPEN** — issue identified; no accepted fix yet.
- **IN PROGRESS** — investigation or implementation is active.
- **FIXED IN SOURCE — NOT VERIFIED** — code was changed, but the relevant validation has not passed or has not been run.
- **RESOLVED — VERIFIED** — the agreed verification criteria passed and evidence is linked.
- **REOPENED** — a previously resolved issue was found to persist or recur; keep the same issue ID.
- **BLOCKED** — work cannot proceed until a named dependency is available.
- **WONT FIX** — only with an explicit documented technical decision and user approval where project scope requires it.

## Mandatory lifecycle rules

1. Create one permanent ID per distinct root issue, e.g. `E77DJ13`. Never recycle IDs.
2. Record all timestamps as ISO 8601 with an explicit UTC offset. Project-local timestamps use `+03:00` (Iraq); also include UTC when available.
3. Record both `discovered_at` and `recorded_at`. If the original discovery time is unknown, write `UNKNOWN`; never invent or backdate a time. The migration/registration time is recorded separately.
4. Every state change, attempted fix, verification, failed verification, reopening, and closure gets a new immutable event row in [ISSUE_HISTORY.md](ISSUE_HISTORY.md).
5. Never delete or overwrite old events. Correct mistakes by appending a correction event that references the erroneous event.
6. A code change alone cannot resolve an issue. Use `FIXED IN SOURCE — NOT VERIFIED` until the exact acceptance checks pass.
7. If a fix fails or is incomplete, append a failed-verification/reopen event under the same ID. Do not create a duplicate issue for the same root cause.
8. A reopened issue keeps its original ID and history; update only its current-state row and append the new event.
9. Every issue must include evidence, affected files/systems, severity, acceptance criteria, fix commits, verification evidence, and rollback information when applicable.
10. Record all relevant findings, including rejected hypotheses and negative results, without presenting assumptions as facts.

## Character scope

Phase 2 character investigation and improvement work is limited to the four core characters: `sentinel`, `vanguard`, `operative`, and `spacer`. `soldier`, `medic`, `police`, and `hacker` are secondary characters planned for later removal; do not spend further audit/fix effort on them and do not delete them without explicit user approval. This scope does not itself change `CharacterRig.SELECTABLE` or any shipped content.

## Timestamp format

`2026-12-25T13:19:25+03:00`

For an event where UTC is also known, record both local and UTC timestamps. Use the actual time of the event, not the time a report is later edited.

## Links

- [Immutable Issue Event History](ISSUE_HISTORY.md)
- [Audit Register](AUDIT_REGISTER.md)
- [Fix Register](FIX_REGISTER.md)
- [QA Register](QA_REGISTER.md)
- [Issue template](templates/ISSUE_TEMPLATE.md)
| E26TR90 | Remote player body yaw snaps between snapshots | UNKNOWN; registered 2026-12-25T13:55:21+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-135521-01 |

## E26TR90 — Remote body-facing interpolation
- Severity: MEDIUM (visible multiplayer presentation discontinuity; simulation and snapshot serialization already carry `body_yaw`).
- Evidence: `net/remote_interpolator.gd` interpolated `position`, `yaw`, and `pitch` but not `body_yaw`; `NetEntity.to_render_state()` and `PlayerVisual.update_from()` use `body_yaw` for the rendered body orientation.
- Fix: shortest-angle interpolation of `body_yaw` alongside view `yaw`; regression tests cover midpoint and +/- PI wrap.
- Acceptance: `tests/unit/test_remote_interpolator.gd` passes; verify remote players turn smoothly in a real multiplayer session.
- Rollback: revert commits `29efe1320cad6c339a204ba32452ae46e17caf82` and `4de4dbcba1180782bdd3530740dae840b32192a2`.
- Status: FIXED IN SOURCE — NOT VERIFIED; no tests/build/CI/runtime visual checks run.

## E43JM72 — Slide body-facing follows momentum
- Severity: MEDIUM (visible character/body alignment during slide; slide physics are unaffected).
- Evidence: `PlayerMovement.step()` previously used `wish_dir` for `body_yaw` regardless of move state, while `Move.SLIDE` updates horizontal velocity through friction and slope acceleration without using `wish_dir` for movement.
- Fix: while sliding, derive body-facing target from horizontal velocity; retain view-facing behavior while aiming and retain the existing 540 deg/s turn cap.
- Acceptance: focused movement test passes and runtime slide reversal confirms body remains aligned with momentum. NOT VERIFIED.
- Rollback: revert commit `f8ecb7df03c5a3a8540e71d41c9fc96a6440a9e1`.
- Status: FIXED IN SOURCE — NOT VERIFIED.

| E74QK20 | Partial directional gait AnimationLibrary accepted as complete | UNKNOWN; timestamp corrected 2026-12-25T14:01:37+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-140025-01 |
| E3M8KQ1 | Mantle movement selects ground locomotion animation | UNKNOWN; registered 2026-12-25T14:08:22+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-140822-01 |

## E74QK20 — Partial directional gait library
- Severity: MEDIUM (missing locomotion clips can cause incomplete BlendSpace playback or animation errors).
- Evidence: `_ensure_directional_clips()` previously used only `Strafe_Left` as its completion sentinel although it creates six directional clips.
- Fix: validate the full directional clip set and add each missing clip independently; check `add_animation` errors.
- Acceptance: focused character-rig tests pass; verify strafe/backpedal and crouch-strife visually on Sentinel, Vanguard, Operative, and Spacer.
- Rollback: revert commit `fea1907b74b57340dd5d94f25f983e30953a9184`.
- Status: FIXED IN SOURCE — NOT VERIFIED.


## E3M8KQ1 — Mantle animation state falls through to ground (initial defect; source fix superseded by dedicated clip)
- Severity: MEDIUM (visible mismatch during mantle traversal; movement simulation is unaffected).
- Evidence: `PlayerSimState.Move` includes `MANTLE`, but `ArmoredRig.animate()` previously selected `air` only for `AIR`; `MANTLE` therefore retained the default `ground` transition. At initial discovery, the required clip list contained no dedicated Mantle clip; the interim source fix mapped MANTLE to the airborne state.
- Fix: centralize movement-state mapping in `_animation_state_for()`; map `MANTLE` to the existing `air` pose as an interim fallback, `SLIDE` to `crouch`, and grounded stance to the corresponding locomotion blend. Add state-mapping regression coverage.
- Acceptance: `test_animation_transition_maps_all_movement_states` passes; the four core characters select the dedicated Mantle clip when the current baked library is valid, with the airborne fallback retained only for characters/resources without that clip.
- Rollback: revert commits `7faf26d475df465cd0a2e59ab103262778cb5315` and `205a38774b470ad82af91f0a1d49e735f8f1d531`.
- Status: FIXED IN SOURCE — NOT VERIFIED. The dedicated core-four Mantle clip is integrated in source; Godot import, bake, runtime and visual acceptance remain unverified.


## E6F1N92 — Runtime finger Skin validation and setup failure handling
- Severity: MEDIUM (a missing/corrupt baked Skin or rig scene could interrupt character setup or leave an incomplete finger hierarchy).
- Evidence: MeshyRig.setup() previously indexed the first Skeleton3D directly and called _add_finger_bones() without validating the loaded Skin's bind names, parent chain, or bind-pose transforms.
- Fix: validate rig scene, Skeleton3D and mesh counts; validate all 30 expected finger/thumb binds for both hands, duplicate/unexpected binds, finite non-singular poses, and parent-before-child ordering; guard bone creation and stop setup cleanly on failure.
- Acceptance: test_meshy_fingers and the new invalid-Skin checks pass for Sentinel, Vanguard, Operative, and Spacer; verify first-/third-person hand pose visually.
- Rollback: revert df5e110e097c04ce432f256ff1e5abd75bfbed52 and cb37ec651b4c1e827a1dbd4f30bdff5fb647cef3.
- Status: FIXED IN SOURCE — NOT VERIFIED; no Godot execution or visual validation.

### E91QP26 follow-up — exhaustive topology regression (2026-12-25T15:26:22+03:00)
- Expanded `test_meshy_source_parent_topology_is_enforced` to test every source edge in `MeshyRig.PARENT`; expanded `test_meshy_target_parent_topology_is_enforced` across all four core characters and every mapped edge.
- Each test records the original parent, temporarily unparents the mapped bone, asserts validator rejection, and restores the original parent.
- QA: QA-CHAR-036. Commit: `b6be973a5566237fe2e5ea25d19968e55325fcb7` on `phase-2/character-topology-regression`.
- NOT VERIFIED: test code has not been parsed or executed in Godot 4.7.2. E91QP26 remains IN PROGRESS pending imported-resource and runtime acceptance.

### E82KM41 / E91QP26 follow-up — UAL source preflight (2026-12-25T15:28:11+03:00)
- _retarget_to() now requires exactly one source AnimationPlayer and one Skeleton3D rather than selecting the first match from ambiguous scenes.
- _source_animation_errors() validates every required retarget clip before sampling: presence, non-null resource, finite positive duration. This prevents invalid lengths from reaching the frame-count calculation and removes the silent skip for missing required clips.
- Regression: test_meshy_source_animation_preflight_rejects_missing_and_invalid_clips covers valid library, missing clip, zero duration, and null player.
- FIX-CHAR-025; QA-CHAR-037; commits 567b50dacd1c9ab4cdbca82a5354a67e654c2073 and 9e934b372cedba24f8828327d50e016fbc52763c on phase-2/retarget-source-preflight.
- NOT VERIFIED: Godot 4.7.2 parser/test/import/runtime/visual checks remain deferred. E91QP26 and E82KM41 remain IN PROGRESS pending actual imported-resource validation.

### E91QP26 follow-up — UAL source animation track integrity (phase-2/retarget-source-track-integrity)
- Static review found runtime retargeting did not validate the node-path portion of mapped source animation tracks, even though the read-only diagnostic checked it.
- Preflight now validates mapped source track paths against AnimationPlayer.root_node -> Skeleton3D, rejects duplicate mapped rotation/pelvis-position tracks, malformed keys, and clips with no mapped rotation tracks. Static-bone omissions remain valid and resolve from rest pose.
- FIX-CHAR-026; QA-CHAR-038; event EVT-20261225-153425-01.
- NOT VERIFIED: Godot parser/tests/import/retarget/runtime/visual checks deferred; no assets changed.


### E91QP26 follow-up — mapped body Skin bind completeness (EVT-20261225-154756-01)
- Static review found the finger Skin preflight required all 30 finger/thumb binds but did not require mapped body binds for the full skinned character mesh.
- Added validation for every `MeshyRig.BONE_MAP` target bind and a finger-only Skin regression fixture that must be rejected.
- FIX-CHAR-027; QA-CHAR-023; source 3e333e95714870dbf67c661b8df135469237b88c; test d008c6932297bb465b57bb5f43b715d4289e7ec7; branch phase-2/finger-frame-preflight.
- FIXED IN SOURCE — NOT VERIFIED. Godot parser/tests/import/runtime/visual checks remain deferred; no assets changed.


### E4P9N31 — First-person arm mesh extraction accepts malformed skin arrays
- First-person arm extraction now preflights all visible skinned surfaces before mutating the rig. It validates triangle topology, vertex/index bounds, 4/8 influence array lengths, finite normalized-range weights, and Skin bind indices; it accepts both documented integer/float bone-index arrays and Float32/Float64 weight arrays, generates indices for valid non-indexed triangles, and rejects incomplete cuts so the caller can fall back to its next rig. Degenerate shoulder segments are ignored safely.
- Added regression coverage for non-indexed float-bone surfaces, out-of-range bind indices, truncated weights, and zero-length shoulder segments.
- Scope: existing first-person character presentation only. No source assets, GLBs, meshes, skins, animations, gameplay, Lobby, or boot files changed.
- Issue E4P9N31; FIX-CHAR-028; QA-CHAR-024; event EVT-20261225-155600-01. Source commits c372975752355ec132c3d1cfaa5c338253354eea and 6a922a38011736a74b2a6a8ea36e08d93ee27adb; test commit d7b53ded028f18a60d8431064231e0f3c927f935; branch phase-2/first-person-arm-mesh-preflight.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser, GUT tests, import, runtime, build, CI, or visual checks were run. Rollback: revert these three commits on this branch.


### E7M4Q29 — Core-four dedicated Mantle animation integration (initially missing)
- Added the actual CC0 Quaternius UAL2 `SafetyVault` animation source as `art/animations/sources/ual2_safety_vault_cc0.glb` (721,064 bytes, one extracted clip, original keyframe data preserved). Kept the separately fetched `Soldier_Climb` source unchanged; it was not selected for the short mantle because its `Climb_Top` is a 3.933-second ladder exit.
- Static GLB inspection: UAL1 and UAL2 both contain 65 joints; all 22 mapped body bones have identical rest transforms and direct-parent relationships in the two source files. `SafetyVault` is 23 frames at 30 FPS (0.733333 s), has no root motion, and moves the mapped body through rotation tracks plus pelvis translation. This is raw GLB metadata inspection, not Godot-import verification.
- Added isolated retargeting for the four core characters only: Sentinel, Vanguard, Operative, Spacer. The clip is stored as `Mantle`, validated with a separate `mantle_version` cache contract, and added to the existing animation library. The global retarget cache version was not changed, so secondary character caches are not invalidated.
- AnimationTree now has an optional mantle input. The existing 18-tick mantle duration at 60 Hz is matched by a 2.444444 AnimationNodeTimeScale. Characters without the new clip retain the previous airborne fallback.
- Third-person mantle disables aim/weapon IK overrides, keeps the weapon attached to the animated right hand, and leaves the left arm free for the vault. First-person mantle hides the weapon viewmodel, plays the same clip on the arm-only rig, then restores first-person weapon IK on exit.
- Updated the character bake tool to require the mantle clip for the core four and extended the read-only retarget diagnostic to inspect the mantle source and baked libraries. Added regression tests for the mantle state, clip/version validation, retarget result, and first-person mode transition.
- Asset provenance and license details are recorded in `docs/development/ANIMATION_ASSET_SOURCES.md`.
- No gameplay movement, mantle collision, mantle tick count, Lobby, boot flow, original character meshes, or original source asset bytes were modified.
- Issue E7M4Q29; FIX-CHAR-029; QA-CHAR-025; event EVT-20261225-161708-01. asset e1c4cedc2088b0a91f8a0a71b6068ae8452dc02b; asset-source-doc 6a973b7924c11cc7e8b19be66d4fef31aad7bb44; source c00d26c48e15fec51e26534d82ccdbbc217b3574, 68f5102fa7fabdd308d4ab63c96247055635acef, a7343d212cfd28716e9330347f332d071a2d3eb1, dd0737cb723f2dbe72078e1a3641568d7bb16113, 33b0bc6738b0b4de0484cfcdcaf7a84f472e7e43, 91fc5a4ed18e24d8a61dfa9e52587778e53552bf, a3c826f7483edddb80f8bf802300c50fada9bfd2, de6ad8fbc2b0aa137d8a9962b09706e6bea66c69; bake/diagnostic 113d053b62f4b126fb8b01b5236f26e55b7d49ca, c4cabb3abdd4bea06fe0ff809740fa1deb7cdd8f; tests f37f35807c3f4286871a8beb2e2caab210801891, c5cf99fab2d2e774015b0dbd16d1b4eef47f1977. Branch `phase-2/mantle-animation-integration`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot 4.7.2 import, parser, GUT tests, retarget bake, runtime, visual checks, build, or CI were run.
- Current source contract: MeshyRig.MANTLE_CACHE_VERSION=2; QA-CHAR-025 is the pending verification record. The old mantle_version=1 expectation is obsolete. Final QA must verify imported source skeletons, clip track paths, four character retargets, weapon alignment, first-person viewmodel transition, and the 18-tick timing. Rollback: revert the code/test/tool commits on this branch; preserve source assets unless separately approved for removal.


#### EVT-20261225-161833-01 — First-person vault hand pose follow-up
- Follow-up: first-person mantle now restores the original finger rest poses while the vault clip is active, then reapplies the right-hand grip and left-hand support curls when IK resumes. Added assertions for open fingers during the mantle and restored curls after exit.
- Follow-up commits: source `4c815c0d79e135373cb03eb816e5f33382f47fda`; test `3994a7ca0d1b74f020f3f91d18ae290b72658f1d`. Event EVT-20261225-161833-01. Status remains FIXED IN SOURCE — NOT VERIFIED; no Godot execution was performed.


## E5R8N2L — Inactive character weapon modifier
- Severity: LOW (unnecessary per-skeleton modifier processing while a remote character is dead and hidden).
- Evidence: `PlayerVisual.update_from()` sets the visual invisible and calls `set_detail(false, 0)` for dead states. `ArmoredRig.set_detail()` previously kept `HoldWeapon.active = true` unconditionally. Godot 4.7 documents that an active `SkeletonModifier3D` processes; therefore the modifier remained eligible for skeleton updates even though animation detail was paused.
- Fix: set `HoldWeapon.active = anim_every > 0`. Far/off-screen LOD rates (2, 3, 6) remain active so the weapon stays attached; zero detail disables the modifier. Respawn/detail restoration re-enables it through the existing `set_detail()` path.
- Regression: `test_weapon_modifier_pauses_at_zero_animation_detail_and_resumes` checks zero-rate disable and far/near re-enable.
- Acceptance: run the regression in Godot 4.7.2; inspect dead remote characters and respawn to confirm no modifier work while dead and normal hand-weapon attachment after respawn.
- Rollback: revert source commit `e8173a2db1da8dacce2d64fb82181b1fa22065ba` and test commit `352aefe2805f162f39fca8838a5728ee76caa5e6` on `phase-2/dead-character-modifier-idle`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No parser, GUT, runtime, performance measurement, build, or CI was run.

## E9L2Q4A — Low-tier character preload mismatch
- Severity: LOW (the Low tier preloaded a legacy stylized material that runtime never uses, while omitting the actual 1K albedo used to construct its PBR material).
- Evidence: `MeshyRig.paths()` appended `tier_material_path(c, "low")`; `MatchPreload.paths()` includes `MeshyRig.paths()`, and `MatchPreload.run()` loads each returned path. `MeshyRig.make_tier_material()` explicitly builds Low from `*_albedo_1k.png` and does not load `*_mat_low.tres`. All four core low material resources reference the legacy stylized shader and `*_flat.png`.
- Fix: preload the 1K albedo for Low; retain material-resource preloading for Medium and High. No source art or legacy resource was deleted or replaced.
- Regression: `test_tier_preload_paths_match_runtime_materials`.
- Rollback: revert source commit and test commit on `phase-2/low-tier-character-preload-fix`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/performance/build/CI checks were run.


### E9L2Q4A — First-person High mesh omitted from Low/Medium preload (2026-12-25T16:34:53+03:00)
- Follow-up evidence: `MeshyRig.make_first_person()` replaces the body mesh with `tier_mesh_path(character, "high")` for all Meshy core characters. When the selected body tier is Low or Medium, `MeshyRig.paths()` previously returned only the selected tier mesh, so the full mesh required for first-person arm extraction was not part of `MatchPreload`.
- Added `tier_mesh_preload_paths()`: preload the selected body mesh and also the High mesh when the selected tier is Low/Medium. High is included only once for High tier.
- Regression extended to all four core characters and all three tiers.
- Follow-up commits: source `77eae9abf98dff405a5e7033a307ea18b034f62a`; test `e278e67779eb72207b3b0468ad9d199bab16bcdc`; event `EVT-20261225-163453-01`; FIX-CHAR-032; QA-CHAR-028.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/performance/build/CI checks were run; no assets were changed.


## E4R7C9P — Core Meshy rig initialization and first-person failure recovery
- Severity: HIGH (a failed core rig resource/setup path could cascade into null model/skeleton/AnimationTree access during first-person conversion or later presentation callbacks).
- Evidence: `MeshyRig.setup()` returned void across multiple resource/retarget failure paths; `FirstPersonView.set_character()` immediately called `make_first_person()`; the Meshy override accessed `_model.find_children()` before checking whether setup succeeded. `PlayerVisual` also forwarded animation, detail, hit and fire callbacks without a setup-state contract. `ArmoredRig.animate()` and `_advance()` assumed a valid AnimationTree/Skeleton.
- Root cause: no shared readiness contract between rig construction and its presentation consumers, plus first-person mesh replacement occurred before extraction success was known.
- Fix: added `CharacterRig.is_setup_ready()`; core Meshy rigs become ready only after rig, Skin, tier mesh/material, retarget library, AnimationTree and HoldWeapon modifier are committed. Centralized setup rollback in `MeshyRig._fail_setup()`. First-person conversion preflights the High mesh and restores the selected body mesh if arm extraction fails. `FirstPersonView` now rejects failed candidates and tries its distinct fallback once. `PlayerVisual` suppresses callbacks for a failed core rig. Animation/detail processing now guards missing runtime nodes.
- Regression: uninitialized core rig rejection, first-person extraction rollback for all four core characters, PlayerVisual failed-rig callback guards, and successful readiness assertions across the core four.
- Rollback: revert the source/test commits on `phase-2/character-initialization-recovery`; no assets were changed.
- Tracking: FIX-CHAR-033; QA-CHAR-029; event EVT-20261225-164103-01.
- Status: FIXED IN SOURCE — NOT VERIFIED. Godot parser/GUT/import/runtime/visual validation has not been run and remains deferred to Phase 11.

## E2R8V6M — Core-character retarget loses full rest-frame roll
- Severity: HIGH (the same direction-only correction is used by the main UAL retargeter and the separate Mantle retargeter; it leaves axial roll unresolved and propagates the lower-arm correction to the hand).
- Evidence: _retarget_to() and _retarget_external_clip() built fix with Quaternion(target_child_direction, source_child_direction). This aligns one vector only and cannot align the full three-axis bone rest frame. For bones without a CHAIN child, including hand_r, the primary path copied the parent's correction. _grip_local() consumes the resulting hand correction, so a hand-frame roll mismatch can propagate directly into weapon placement.
- Root cause: rest-frame correction was underconstrained to a single child direction and was duplicated in two retargeting paths.
- Fix: both paths now use one shared full-frame correction, source_rest_basis * target_rest_basis.inverse(), after orthonormalization. Each mapped bone, including both hands and leaf bones, receives its own correction. The retarget cache version and user cache filename were advanced from v2 to v3; MANTLE_CACHE_VERSION was advanced from v1 to v2 because the external Mantle retarget path uses the same changed algorithm so old baked/user caches cannot silently reuse the direction-only result.
- Regression: test_meshy_rest_frame_correction_preserves_bone_roll demonstrates that equal child directions with different axial roll defeat direction-only correction and are resolved by full-frame correction.
- Scope: Sentinel, Vanguard, Operative, Spacer; shared UAL clips and the separate SafetyVault/Mantle retarget path. No secondary character internals or source assets changed.
- Rollback: revert retarget source commits 34f7f57e2700da92753bfe9eab515e9fc8a8c62d and 9cde3b8f33671d31d49ef6a6cb0fc42bf69e5298, plus regression commit 7faadc3fe5ff1d3959d4f6561aebbe5aa7b92a99 on phase-2/full-rest-frame-retargeting; retain existing v2 cache/resource files unchanged.
- Tracking: FIX-CHAR-034; QA-CHAR-030; event EVT-20261225-164844-01.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/retarget bake/runtime/visual checks were run. Existing baked *_anims.res resources remain unchanged and must be regenerated during the planned bake/validation stage.

## E6T3P9Q — Finger curl axes applied in the wrong parent frames
- Severity: HIGH (later finger joints use different local parent frames, so a shared hand-space curl axis was applied as if every joint shared the hand's coordinate system; thumb segment directions were also read from child-local offsets).
- Evidence: MeshyRig._curl() wrote the same hand-space axis into each joint's local rest/pose rotation. For joints 2 and 3, the parent is a preceding finger bone with its own rest orientation. The thumb branch read get_bone_rest(next).origin, which is in the current bone's parent-local frame, then crossed it with the hand-space palm normal. During the same loop, parent thumb rests were already modified before later thumb segment directions were read.
- Root cause: hand-space axes and per-joint parent-local axes were mixed; thumb geometry was sampled from mutable local rest data.
- Fix: added _axis_in_hand_parent() to transform the desired hand-space curl axis into each joint's current parent rest frame. Thumb segment directions are now derived from global rest positions, converted to hand space, and snapshotted before any joint rest is changed. Existing curl angles and finger Skin weights are unchanged.
- Regression: test_meshy_finger_curl_axis_uses_parent_rest_frame checks that a rotated finger parent receives the correctly converted axis. Existing four-character finger presence, Skin-weight and curl-idempotence coverage remains in place.
- Scope: Sentinel, Vanguard, Operative, Spacer only. No finger meshes, Skin resources, GLBs, source art, secondary characters, gameplay, Lobby or boot files changed.
- Rollback: revert source commits c5a9a9ded9e1a00c139988b3d1b95eefccfc975c and 952ead6bbf10ccd31d70f7261468cc86f719c21f, plus test commit 3bbb67c2a68f4cd1ab3836c29cd8695b38491ef on phase-2/full-rest-frame-retargeting.
- Tracking: FIX-CHAR-035; QA-CHAR-031; event EVT-20261225-165221-01.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/visual checks were run.


## 2026-12-25T16:58:29+03:00 — Finger-chain rest-frame snapshot correction
- Follow-up audit of FIX-CHAR-035 found an incomplete coordinate-frame fix: _axis_in_hand_parent() recomputed the parent's global rest frame inside the mutation loop. Curling proximal joints changes descendant global rest frames, so distal curl axes could still depend on finger iteration order.
- Added _finger_parent_rest_frames() to snapshot all relevant parent frames before any joint mutation, plus _axis_in_rest_frame() to calculate each axis from the immutable snapshot. _curl() now uses the original hand and parent frames for the entire operation.
- Added test_meshy_finger_curl_parent_frames_are_stable_during_mutation. It captures the proximal frame, simulates its curl, and checks that the distal axis remains derived from the original frame rather than the mutated one.
- This is a completion of the same E6T3P9Q root issue, not a duplicate issue. FIX-CHAR-036; QA-CHAR-032; EVT-20261225-165829-01. Source and test changes are on branch phase-2/finger-chain-rest-frame-stability.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/visual checks were run. No GLB, Skin, baked animation, mesh, scene, gameplay, Lobby, or boot assets were modified. Existing v3 retarget and v2 Mantle cache resources remain pending regeneration in Phase 11.
\n### E6T3P9Q — Finger curl parent-frame mutation order\n- Severity: MEDIUM (procedural grip curl may twist distal finger joints differently depending on iteration order).\n- Evidence: `_curl()` updates each joint's rest before processing later joints; `get_bone_global_rest(parent)` was re-read inside the loop, so a distal joint could use a parent frame already altered by the proximal curl.\n- Fix: snapshot every affected parent global-rest basis and the hand frame before any mutation; compute every curl axis from those immutable frames.\n- Regression: `test_meshy_finger_curl_parent_frames_are_stable_during_mutation`.\n- Rollback: revert the source and test commits recorded in FIX-CHAR-036 on the task branch.\n- Status: FIXED IN SOURCE — NOT VERIFIED. Godot validation remains deferred to Phase 11.\n

## E8K4M2R — Weapon marker resolution and replacement integrity
- Severity: HIGH (an incomplete weapon marker hierarchy could raise a node lookup error after the current weapon had already been queued for deletion; first-person switching also hid the previous weapon before validating its replacement).
- Evidence: `ArmoredRig.hold_model()` used direct `get_node("Grip")` / `get_node("Support")` lookups after deleting the held weapon, despite its comment describing nested marker support. `FirstPersonView._show_weapon()` changed `_current_id` and hid all existing models before checking that the replacement could be instantiated and had usable markers. The two-arm IK paths indexed cached arm/rest arrays without validating their topology or geometry.
- Root cause: weapon presentation had no shared marker contract and replacement was not transactional; IK trusted setup caches without a final structural invariant.
- Fix: add unique recursive Muzzle/Grip/Support marker resolution with finite-transform validation; validate a candidate before committing it; retain the last valid weapon on failure; validate both arm chains, their parent relationships, and finite positive segment lengths before IK.
- Regression: nested transformed markers, missing/duplicate markers, and rejection of a malformed replacement while preserving the current weapon.
- Scope: four core characters and the existing WeaponModels/FirstPersonView presentation path. No weapon/character assets, scenes, gameplay, Lobby or boot files changed.
- Tracking: FIX-CHAR-037; QA-CHAR-033; EVT-20261225-170607-01.
- Status: FIXED IN SOURCE — NOT VERIFIED. Godot parser/GUT/import/runtime/visual checks remain deferred to Phase 11.


### EVT-20261225-170754-01 — Weapon marker / arm-IK source read-back
- Static read-back caught doubled GDScript continuation characters in two new guards. Both were corrected and re-fetched; the source now contains single continuation characters. No Godot parser/GUT/runtime verification was run.
- Corrective commits: b93a88591fc5322626c4a33dc07b5ab2fded388f; cc355e700667c16e40d09db28db16df4932f8e04. Status remains FIXED IN SOURCE — NOT VERIFIED.


### EVT-20261225-170844-01 — Cross-weapon regression coverage
- Expanded the regression source to cover all seven WeaponModels definitions and the two cached IK chains on each of Sentinel, Vanguard, Operative and Spacer. No test was executed.
- Test commit: 71ffafbe26bef17f3f579525b71a672d25563728. Status remains FIXED IN SOURCE — NOT VERIFIED.


### EVT-20261225-171015-01 — Out-of-tree marker transform correction
- Follow-up review against Godot 4.7 Node3D docs found that global transform/position are not usable for pre-tree weapon candidates. Replaced those preflight calculations with explicit composition of local transforms from marker to weapon root; updated grip-shift and arm marker caching to use the same coordinate contract.
- Regressions now check nested transforms before SceneTree attachment and all weapon marker offsets using root-local transforms. Commits: 101b5c9b245ae5c5779d206842aa8eaa2c646e54; b186bf759d459a502aa8ad12ad97f90e5cb77cf4; f11efdc98be60d59ef4209e9daa7c560fdd217c6; ca16c154efa7f259c8f946a9441e41e328a8264f. No Godot parser/GUT/runtime checks were run.


### EVT-20261225-171122-01 — Cache marker references outside frame loops
- Removed repeated recursive `find_children()` traversals from first-person per-frame weapon posing and third-person muzzle queries. Markers are resolved once at weapon attachment/switch and cached as Node3D references.
- Commits: 9312807402fe0465ce6bec1b7023b7ad618adc0d; 0cf456f11c3364c3701eb267d1b7ff2ff7360c75. No Godot parser/GUT/runtime/performance checks were run.


### EVT-20261225-171237-01 — Empty-hand state correction
- The documented null-model path now clears the weapon ID and cached marker/transition state as well as the model reference, so selecting the same weapon again is not blocked by a stale ID. Regression source added; not executed.
- Commits: 5ab5ecbc952b2db9a5210aea76351c3ed34663e7; 79d8773af0f64752382a5bb7240a40a640972690.


### EVT-20261225-171321-01 — Regression assertion wording
- Clarified that the all-weapon support assertion checks configured weapon-local marker spacing only, not the arm's reach envelope. Test commit d0b227aa4e9ee473d0d72916f15a769b3599e5aa; not run.


### EVT-20261225-171436-01 — Arm IK validation moved out of frame loop
- Static review found the initial safety guard repeated full topology/rest validation from multiple IK functions per frame. It now runs once when arm bones are cached; runtime pose paths read the cached result. Missing chain bones are recorded before rest access.
- Commits: de0c0eb9c5a5d8a5a941efcac4a9bda3420be79a; 7aace230bae62c88d1fb42430adf5b85c7fca061. Not run.

## E2P7M5Q — First-/third-person presentation handoff
- Evidence: `game/match.gd` delegated camera/body selection but directly hid private FirstPersonView nodes after their per-frame update; local tracer and flash remained sourced from the first-person muzzle in third person.
- Source correction: FirstPersonView now owns effective mode state after scope blending; third-person suppresses first-person arms, viewmodel and muzzle light; Match uses the body rig muzzle for local third-person flash/tracer and applies body recoil.
- Scope: Sentinel, Vanguard, Operative and Spacer presentation path. No simulation rules, movement, Lobby, boot, scenes, or original assets changed.
- Status: FIXED IN SOURCE — NOT VERIFIED. Practical validation deferred to Phase 11.


## E5A7N2K — Same-pass arm IK parent transform propagation
- Root cause: the HoldWeapon SkeletonModifier3D changed spine and collarbone rotations, then read shoulder and arm global poses before the modified parent transforms had been refreshed. The IK target could therefore be solved against stale parent transforms.
- Fix: refresh only the affected bone subtree with `force_update_bone_child_transform()` after each changed spine parent, after collarbone resets, and after display-pose/weapon-attach resets. Validate cached Hips and Spine indices before these calls. Remove the deprecated full-skeleton update and keep pose/weapon work in the single SkeletonModifier3D pass after AnimationMixer.
- Regression: synthetic parent-rotation propagation test; existing parallel-pole and zero-length IK tests remain.
- Status: FIXED IN SOURCE — NOT VERIFIED. No GUT, parser, runtime, or visual checks run.
- Rollback: revert commits `9c19519c5cdd0fc4b39877d9726fd8b77be2db72`, `7b4736586fa278e981123d2369e76b2a7c0b8442`, `fe58b9c1d26d2a5cfb793fad60953e35a0947c83`, and `449fc7cbb008a876014c3dce1dffa43b4303625d`.

## E5A7N2M — Animation delta backlog across pause/LOD states
- Root cause: `_advance()` accumulated `delta` before checking whether the AnimationTree was inactive or animation detail was zero. A later resume could advance the tree with time accumulated while paused/dead.
- Fix: clear `_anim_dt` immediately when the tree/skeleton is unavailable, the AnimationTree is inactive, or `_anim_every <= 0`; only accumulate time while animation is active.
- Regression: extend the modifier pause/resume test to assert that zero-detail and inactive-tree states discard the backlog.
- Status: FIXED IN SOURCE — NOT VERIFIED. No GUT, parser, runtime, or visual checks run.
- Rollback: revert commits `050a1790b204c5a769a2c520d56d439d96cad56e`, `414fd72593e7e90f28691be2f6c28ac7b4d6cd0d`, and `cdb909758bf2ac9d63dbdea83a715b395b58d595`.


## E5A7N2P — First-person support-hand reach anchor
- Root cause: `_pose_arms()` passed the right wrist target (`hand_pos`) as the origin of `_within_reach()`'s weapon-line clamp. The function's contract is to clamp the support wrist along the line beginning at the weapon's actual Grip marker. The right wrist is offset from Grip by the palm centre and grip transform, so using it shifts the left-hand reach line.
- Fix: introduced `_support_wrist_in_reach()` and pass the actual `handle`/Grip marker through the rig-to-skeleton transform. The right wrist target remains independent.
- Regression: synthetic two-arm rig verifies the support wrist is clamped from Grip and differs from the incorrect right-wrist anchor.
- Scope: this is shared arm IK used by the four core characters; no secondary character assets or data were modified.
- Status: FIXED IN SOURCE — NOT VERIFIED. No GUT/runtime/visual tests run.
- Rollback: revert commits `bead524e715b8e26271c8ed615c7129596713ce6` and `cf610ba8afd59ff94a8400d2754b85e7fa8fcc11`.


## E7V4M2A — Base ArmoredRig weapon attachment rejected
- Evidence: CI run 51820940775 reported incomplete cached arm chains/rest data, followed by null weapon-node access in the base armored rig tests.
- Root cause: cached hip lookup assumed Hips; the base skeleton uses pelvis.
- Fix: add a name fallback and refresh the chest subtree before head-parent basis sampling.
- Status: FIXED IN SOURCE — NOT VERIFIED. Recheck the four core rigs and the base fallback rig after Godot tests.

## E7V4M2B — First-person arm extraction rejected valid unindexed mesh
- Evidence: CI run 51820940775 reported Nil-to-PackedInt32Array assignment and a null surface access.
- Root cause: _arms_only() assumed ARRAY_INDEX was always populated.
- Fix: handle an absent index array as a non-indexed triangle surface and synthesize sequential indices; validate raw influence weights before mesh construction normalizes them.
- Status: FIXED IN SOURCE — NOT VERIFIED.

## E7V4M2C — Character test fixtures did not exercise intended validation
- Evidence: CI run 51820940775 reported a null AnimationLibrary, missing helper bones in a synthetic Skin fixture, and topology mutations that were not asserted as applied.
- Fix: register the animation library, include head_end and headfront in the test skeleton, and use explicit unparent/restore operations in topology tests.
- Status: TEST FIX COMMITTED — NOT VERIFIED.

## E7V4M2D — Malformed weapon test reported an expected rejection as an error
- Evidence: CI run 51820940775 counted the deliberate malformed Support-marker rejection as an unexpected push_error.
- Fix: change this recoverable invalid-candidate report to push_warning without changing the transactional rejection behavior.
- Status: FIXED IN SOURCE — NOT VERIFIED.


## E7V4M2E — Source animation preflight did not inspect the live default library
- Evidence: CI run 51823875561 showed missing-clip, zero-duration, wrong-node-path and duplicate-rotation regressions were not detected.
- Root cause: preflight used AnimationPlayer name lookup instead of directly inspecting the default AnimationLibrary resource that owns the clips.
- Fix: validate the default library's own keys and Animation resources. NOT VERIFIED pending Godot 4.7.2 GUT.

## E7V4M2F — Parent-topology regression mutations were not reliably rejected
- Evidence: CI run 51823875561 showed target and source parent-edge assertions failing after the test fixture attempted to unparent mapped bones.
- Fix: compare actual parent names against required mapped parent names; use direct parent-index mutation in regression fixtures and restore the original hierarchy. NOT VERIFIED pending Godot 4.7.2 GUT.

## E7V4M2G — Finger-only Skin regression did not prove body-bind rejection
- Evidence: CI run 51823875561 showed the missing-Hips assertion failing.
- Fix: enumerate mapped body bind requirements explicitly from BONE_MAP and assert the fixture contains only the 30 finger binds before validating it. NOT VERIFIED pending Godot 4.7.2 GUT.


## E7V4M2H — Zero-duration source animation regression fixture was not isolated
- Evidence: CI run 51826612481 reported one remaining failure (401/402 passing), at the zero-duration source-clip assertion.
- Read-back: the production preflight already rejects non-finite and non-positive Animation.length values before track processing.
- Correction: make the fixture a new trackless Animation with length 0.0 and explicitly assert the value and resource identity before and after AnimationLibrary registration.
- Status: FIXED IN TEST SOURCE — NOT VERIFIED pending Godot 4.7.2 GUT execution.


## E7V4M2I — Zero-duration test used an impossible Animation.length value and removed a clip twice
- Evidence: run 51828158702 reported Animation.length as 0.001 after assigning 0.0; it also logged Animation not found during a second remove_animation() call and later failed the static-bone assertion because the required clip remained absent.
- Root cause: Godot 4.7.2 clamps Animation.length to ANIM_MIN_LENGTH=0.001; the fixture's second removal was invalid.
- Fix: use INF to cover the non-finite guard, remove once, restore a valid clip, and autofree AnimationPlayer. Commit 2525f856d66a5bbd4e21cc25b9e470dd50e553d1. NOT VERIFIED.

## E7V4M2J — Far-LOD head test used an incomplete rig-space reference transform
- Evidence: run 51828158702 failed with 9.583 degrees against 3 degrees.
- Root cause: expected direction omitted the imported Skeleton3D node transform and assumed the model PI rotation was the entire skeleton-to-rig transform.
- Fix: derive expected direction using the actual skeleton-to-rig basis. Production code unchanged. Commit 2525f856d66a5bbd4e21cc25b9e470dd50e553d1. NOT VERIFIED.


## E7V4M2K — Character bodies disappear when animation setup does not complete
- Evidence: user reports the menu operator and all player/bot bodies are absent in the run-110 Android APK. The CI job proves export and unit tests only; it does not reproduce the app on the user's phone.
- Source-level failure path: MeshyRig required both AnimationTree and HoldWeapon for setup readiness. If retargeting or animation/modifier initialization failed after body preparation, _fail_setup() freed the model and PlayerVisual hid the rig.
- Mitigation: preserve a valid skinned body independently of optional animation setup; select an available mesh/material tier and retain a static visible body when animation setup fails. Added regression coverage for tier fallback and readiness without animation nodes.
- Files/commit: presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd — 0ed2275a79d21c401bb0db780b577fdbf3c88322.
- Status: MITIGATION COMMITTED — NOT VERIFIED ON ANDROID. The precise runtime trigger and successful device-side appearance are still unverified.



## E7V4M2L — Core character animation libraries are stale in exported builds
- Evidence: workflow run 51860620000 Unit Tests log rejected `sentinel_anims.res`, `vanguard_anims.res`, `operative_anims.res`, and `spacer_anims.res`: expected retarget cache version 3, expected mantle version 2, missing `Mantle`.
- Export mismatch: Android excludes `art/characters/ual/*`; runtime fallback needs `res://art/characters/ual/UAL1_Standard.glb`. Build jobs imported the project but did not save freshly retargeted core libraries before export.
- Runtime effect: `MeshyRig.setup()` returns with visible body but no AnimationTree/HoldWeapon; first-person arm extraction requires AnimationTree; weapon placement relies on the HoldWeapon modifier. This matches the user's static/odd character, missing weapon hold and absent FP arms.
- Fix: regenerate, validate and save all four core animation libraries in a dedicated build-time tool before each export. Do not include the source GLB in Android runtime.
- Status: FIX COMMITTED — WAITING FOR CI AND DEVICE VERIFICATION. Do not close until new APK confirms locomotion, weapon hold, first-person arms and bot animation.

## E7V4M2N — Remote character IK budget drifted above measured mobile range
- Evidence: project performance note documents full IK within 15 m and reduced animation beyond 15/30 m; current code had 35/45 m thresholds.
- Fix: restore 15/30 m and add a unit assertion. Device FPS impact is NOT VERIFIED.
- Status: COMMITTED — WAITING FOR CI AND DEVICE PERFORMANCE MEASUREMENT.


## E3M8KQ2 — Weapon model tool-script autoload resolution
- Severity: HIGH for export pipeline; weapon models could not compile during the new pre-export character bake.
- Evidence: run 51908324602 (both desktop and Android jobs) reported `Identifier not found: Settings` in `presentation/weapon_models.gd`, an `@tool` script. The later `WeaponModels.has()` call failure was a cascade after the script failed compilation.
- Fix: guarded runtime lookup of the `Settings` node through `SceneTree`; editor/headless fallback is High detail. Commit `dea8e594faa761dd24f3ef10aacfb273087244a5`.
- Status: FIX COMMITTED — NOT VERIFIED. Keep open until bake succeeds in CI and exports are produced.


## E3M8KQ3 — Far-LOD head leveling skipped after animation
- Severity: HIGH for visible remote-character pose correctness.
- Evidence: CI #128 (`51909341809`), `test_far_detail_keeps_weapon_in_hand`: 9.583° head-up error, expected <3°; 404/405 tests passed.
- Root cause: `_hold_weapon()` returned early from the far-LOD branch before `_level_head()` could correct the head after the AnimationTree update.
- Fix: apply `_level_head()` after scheduled far-LOD animation and after near-LOD arm IK. Commit `356ec08ed9c6988d92fb5664dcc6770d906b0606`.
- Status: FIX COMMITTED — NOT VERIFIED. Keep open until CI passes and the APK is visually checked.

- Follow-up evidence (run `51911709211`, CI #132): the previous fix did not resolve the regression; the same test still measured 9.583° and 404/405 tests passed. Re-diagnosis found that `_level_head()` was already called, but the head bone's child transform cache was not force-refreshed after `set_bone_pose_rotation()`. Added `force_update_bone_child_transform(_b_head)` in commit `eadb051e428d9bbb19638cafefc39dad19f6fe50`. Status remains OPEN — NOT VERIFIED until CI passes and a new APK is visually tested.


- Follow-up CI #137 (`51914020687`) confirmed the same failure after the bone-transform refresh: 9.5832745°, 404/405 passed; no export jobs ran. Two production-side attempts have not changed the value. Keep issue open; stop speculative changes. Test-only diagnostic instrumentation added in commit `54843b4c6d5d1d46534961d861a462dc09e0c1a0` to capture all relevant head/rest/parent basis and aim-state values. Await diagnostic output before selecting another production fix.

### E3M8KQ3 follow-up — local rest basis omitted from head pose conversion
- Run 51918461552 (#141) still measured 9.5832745° (404/405 passed). Prior head-call placement and explicit transform-refresh changes did not address the invariant offset.
- New traced cause: `_level_head()` computed a parent-relative desired basis but passed it directly to `set_bone_pose_rotation()`, omitting the head bone's own local rest basis. Corrected by converting desired skeleton-space orientation through `get_bone_rest(_b_head).basis.inverse()` and the current parent global pose.
- Source commit `c02d8b8c59b92be2af483961025256507041997e`; final-modifier regression-test commit `49f6e8b9d1f16c8e66d9ecc6c1d03e4211b0a84d`.
- Status: OPEN — FIX NOT VERIFIED. Keep open until the test passes in CI and the character animations are validated in a device APK.

### E64VX11 status update — 2026-12-26T12:37:16+03:00
Existing finger-rig implementation is present in the current branch; this issue is now OPEN — VISUAL / RUNTIME VALIDATION, not implementation-not-started. Four source GLBs match repository LFS objects; all four Skin resources have 54 binds including all 30 finger joints. Existing generator, runtime bone creation/curl code and unit-test coverage are confirmed by source inspection. No Godot runtime test or visual deformation check was possible. Do not regenerate or replace the existing resources until the visual validation identifies a concrete defect.


### Follow-up EVT-20261226-174200-01 — CI #186 root-cause repairs committed
- CI run 51960874166 tested HEAD ea3217d62ff4d31bb599e7e03b8142b768f4029f and reported 401/412 passing. Failure clusters included ~15° head orientation deviation, failed two-arm fixture validation, finger mantle/curl assertions, grip/hand-to-marker assertions, and residual idle blends.
- Root cause: the shared absolute-pose conversion removed the local Bone Rest a second time. Godot 4 Bone Pose includes Bone Rest, so targets must be converted through the current parent global pose only. This affected head, spine, leg and two-bone arm IK.
- Additional causes: finger curl changed Bone Rest then forced identity pose; two synthetic arm fixtures omitted the 11th cached hand-rest basis; tests compared wrist origins with palm markers and multiplied palm offsets by units-per-metre instead of using hand-scale divided by units-per-metre; mantle test used the intentionally extended trigger index as its curled-finger probe; weapon tests included secondary character classes despite the core-four scope; zero-target blend lerp left residuals.
- Source/test repair commit 537beb900d63cda45a32022dbdbeeb4dfe2a4bc6 pushed to fix/phase-2-test-failures. Files: ArmoredRig, MeshyRig, test_character_rig, test_first_person_arms, test_weapon_grip.
- Verification boundary: source write/readback and whitespace scan only. No Godot/GUT/CI/build/export/visual/device verification after this commit. Keep all findings OPEN until focused tests and four-character visual QA pass.


### EVT-20261226-174328-01 — Final source read-back correction
- Read-back of the first repair commit found one remaining forearm IK call still passing the removed local-rest parameter, one synthetic fixture still missing its final hand-rest basis, and one secondary-character loop still present in the weapon matrix. Corrected all three in commit fb98552ccd9fa9158a8b09a7c7786acccdf9b2d9.
- Verified by repository read-back: no old helper signature/call remains; both fixtures now contain the 11th entry; both weapon test loops use MeshyRig.CORE_CHARACTERS; assertion thresholds unchanged. Whitespace scan clean. No runtime tests run.



## E3M8KQ4 — Support palm drifts off weapon fore-end during reach clamping
- Evidence: CI run 51963184209 on `c1a6702761916e44206a3ad0b3d42f082d313a6b`: 411/412 tests passed; the only failing case was `test_both_hands_hold_the_weapon`. Across Sentinel, Vanguard, Operative and Spacer, all six long guns placed the measured left palm 0.059–0.069 m from the Grip-to-Support segment (acceptance <0.030 m).
- Root cause: `_support_wrist_in_reach()` passed the wrist target to `_within_reach()`, which clamped the wrist onto the weapon line. The palm is offset from the wrist by the hand's palm-centre vector; its perpendicular component therefore remained as a systematic palm-to-weapon gap.
- Fix: clamp the palm target to the reachable weapon line, then reconstruct the wrist target by subtracting the transformed palm-to-wrist offset. The solver now preserves the palm contact point when reach clamping occurs.
- File: `presentation/characters/armored_rig.gd`. No test threshold was changed.
- Status: SOURCE FIX COMMITTED — NOT VERIFIED until the focused Godot 4.7.2 test passes.

### E3M8KQ4 follow-up — fallback and pistol target preservation
- Source read-back caught two branch-specific requirements: rigs without finger-frame metadata must retain the incoming support point, and the pistol-specific support override must be applied before recording the palm target.
- Initialized the fallback palm target from the incoming support argument and moved target capture after the pistol override.
- Source correction commit: a910008af91dec04ca09ef141c3700388e798623. Static source review only; Godot/GUT remains NOT VERIFIED.


## E3M8KQ4 follow-up — Support wrist reachable-annulus correction (2026-12-26T18:13:12+03:00)
- Evidence: CI run 51964747890 on tested SHA 5594b3b5a26f621610f6ac7c47619f11e36b743c failed 24 left-palm contact assertions in `test_both_hands_hold_the_weapon` (0.0639–0.0668 m against <0.030 m) across the four core characters and six long guns.
- Revised static root-cause trace: the two-bone solver constrains the wrist to an annulus (minimum elbow-fold distance through maximum arm reach). The prior palm-only maximum clamp did not constrain the offset wrist to that same annulus; `_reach()` then clamped the wrist independently and moved the palm off the weapon line.
- Fix: parameterize the palm along the Grip-to-Support line and choose the closest point whose corresponding offset wrist lies within the solver's reachable annulus. No test threshold changed.
- Source commit: 947a49f054be9a1011c1ab9d3d642515a47d1081. Static read-back only; Godot/GUT/CI after this commit NOT RUN.

## E3M8KQ5 — First-person support hand cannot reach the fore-end on Operative and Spacer
- Evidence: CI run 51964747890 on tested SHA 5594b3b5a26f621610f6ac7c47619f11e36b743c failed six assertions in `test_first_person_hands_reach_the_weapon`: Operative and Spacer on arc_launcher, rail_sniper and scatter_gun measured 0.094–0.127 m from the Support marker (required <0.080 m).
- Static root-cause trace: the same shared support-wrist helper clamped the palm without accounting for the palm-to-wrist offset against both minimum and maximum wrist reach. The IK solver then independently clamped the wrist, so the measured palm no longer followed the weapon marker.
- Fix: shared reachable-annulus solution in `ArmoredRig._support_wrist_in_reach()`, preserving the palm line while keeping the offset wrist within the two-bone solver's reachable range where the weapon line permits it.
- Source commit: 947a49f054be9a1011c1ab9d3d642515a47d1081. Static read-back only; Godot/GUT/CI after this commit NOT RUN.


## E3M8KQ6 — Core character regression test was silently excluded
- Evidence: CI run 51966998103 reported parse errors in `tests/unit/test_character_rig.gd`: stale three-argument call to `_support_wrist_in_reach()`, a `Transform3D` passed where `Vector3` is required, and two uninferrable local types. GUT then ignored this script because it did not extend `GutTest` after parse failure.
- Root cause: the regression fixture was not updated when the production helper signature changed to four arguments.
- Fix: updated the fixture to the current helper contract, explicit `Vector3` result types, and an exact reachable-annulus expectation.
- Commit: `9d164a69106e2d0d86db65a105a4e05bcf965b37`.
- Status: TEST SOURCE FIX COMMITTED — NOT VERIFIED by a post-fix Godot/GUT run.

## E3M8KQ7 — Project references a missing English translation resource
- Evidence: CI run 51966998103 logged `Cannot open file 'res://locale/strings.en.translation'` twice. Repository read-back returned 404 for that resource and for the expected `.po`, `.csv`, and import sidecar files.
- Root cause: `project.godot` listed a translation resource that is not present in the repository.
- Fix: clear only the stale translation resource entry; no translation files or other assets were created or removed.
- Commit: `06fd9f047d4a809432bd4d7eac9a8b01214d6552`.
- Status: CONFIG FIX COMMITTED — NOT VERIFIED by a post-fix project import.

### E3M8KQ4 follow-up — latest third-person failure remains open
- CI run 51966998103 still reports 24 assertions in `test_both_hands_hold_the_weapon`, with 0.0646–0.0685 m palm-to-line error against 0.030 m. The earlier shared reach-annulus change did not resolve third-person contact.
- Added post-modifier wrist/palm/target reach diagnostics in `tests/unit/test_weapon_grip.gd`; commits `876edd3c12005d17d5532a52be0ffc8207922501` and `252fc41430c4e7f25858f86c53f4d7737cf2f2fa`.
- Status: OPEN — ROOT CAUSE NOT YET CONFIRMED; diagnostics await a new CI run. First-person assertions remain passing in run 51966998103.


### E3M8KQ4 diagnostic correction — weapon marker offset basis
- Read-back found the diagnostic had multiplied `TP_SUPPORT_AT` by the weapon's scaled global basis, while production first orthonormalizes the weapon basis. Corrected the test diagnostic to use `w.global_basis.orthonormalized()`; this changes diagnostic math only, not runtime IK or acceptance thresholds.
- Commit: `67bdcbb92aba6bb4fee1af5b8973f3d784cb24ff`. NOT VERIFIED until the diagnostic test runs.


## E3M8KQ8 — English CSV translation import was disabled in project settings
- Evidence: CI run 51968905104 produced repeated `String formatting error: not all arguments converted` in HUD, SettingsMenu, and Match paths. Repository inspection confirmed `locale/strings.csv` contains the required format strings (e.g. `HUD_SCORE,Score %d`, `HUD_STATS_FPS,%d FPS`, `ABOUT_VERSION,Version %s`) and `locale/strings.csv.import` generates `res://locale/strings.en.translation`. The generated translation is an ignored import artifact, not a committed source file.
- Root cause: the previous change incorrectly cleared `locale/translations`, disabling the CSV translation generated by Godot and making `tr("HUD_SCORE")` return the raw key without its format placeholder.
- Fix: restored `locale/translations=PackedStringArray("res://locale/strings.en.translation")` in `project.godot`.
- Commit: `6c18d080589be085b8fee85654780119595349c4`.
- Status: CONFIG RESTORED — NOT VERIFIED by a new Godot import/CI run.

## E3M8KQ9 — Grip diagnostic accessed a non-existent chain element
- Evidence: CI run 51968905104 raised `Invalid access of index '3' on a base object of type: 'Array'` at `tests/unit/test_weapon_grip.gd:90`. `_arm_chains()` returns three entries per arm: upper arm, lower arm, hand.
- Root cause: the test-only diagnostic incorrectly read `chains[1][3]` as the shoulder bone.
- Fix: resolve the upper-arm bone through `chains[1][0]`; no production IK code or thresholds changed.
- Commit: `4c9ca5abbf67a2b3c8a290f51bfde0e34f3057fc`.
- Status: TEST DIAGNOSTIC FIX COMMITTED — NOT VERIFIED by a new GUT run.

### CI #206 follow-up
- Run `51968905104`: 405/412 tests passed; seven test functions failed. Six failures across CTF, match-scene, and spectator tests cascade from the disabled translation import; one failure is the diagnostic array-index error above.
- The original third-person palm-distance assertions were not reached in this run because the diagnostic crashed first. The underlying third-person IK issue therefore remains OPEN and unmeasured.


### E3M8KQ4 follow-up — CI #223 and hand-frame instrumentation (2026-12-26T20:53:37+03:00)
- CI run `51983906882` on `7dd34258d6aa319d58539e15acdfc698558fb8a4`: 411/412 tests passed; `test_both_hands_hold_the_weapon` remains the sole failing test with 24 palm-contact assertions (0.0646–0.0685 m vs <0.030 m). Platform build/release jobs were skipped.
- The run's wrist diagnostics show the actual wrist differs from the un-clamped expected wrist by 0.0235–0.0719 m, while the palm-to-segment error is larger. The existing diagnostic does not yet separate requested-vs-final hand orientation from reach-clamp displacement.
- Added test-only measurements for requested versus final post-modifier support-hand basis, palm-to-target distance, actual palm and closest segment point in commit `476a8abd5cfdfc95c01728f3954f5106e1c54ebd`.
- No production IK behavior or acceptance thresholds changed. No post-instrumentation GUT/CI run is available yet; root cause remains OPEN and no fix is claimed.


## E3M8KQ4 follow-up — CI #228 and modifier-pose sampling correction (2026-12-26T21:07:29+03:00)
- CI run `51986330472`, job `160734169668`: 411/412 tests passed; the sole failing function was `test_both_hands_hold_the_weapon`, with 24 palm-contact assertions still failing at approximately 0.0646–0.0685 m against the unchanged <0.030 m limit. Android/Desktop/Release jobs were skipped.
- The diagnostic showed the same final-basis values repeated across different character rigs while requested support-hand bases differed substantially. This prompted a re-check of the exact Godot 4.7 sampling contract.
- Godot 4.7 `Skeleton3D.get_bone_global_pose()` explicitly directs callers who need the modifier-produced pose to read it during `SkeletonModifier3D.modification_processed`. The test instead sampled from `Skeleton3D.skeleton_updated`, which is not the documented accessor window for reading the transient modifier pose.
- Corrected the regression test to sample at `rig._hold.modification_processed` and added a guard proving the modifier emitted a sample. This is a test-measurement correction only; no production IK, thresholds, character assets, or gameplay code changed.
- Status: TEST HARNESS CORRECTION COMMITTED — CI VERIFICATION PENDING. E3M8KQ4 remains OPEN until the focused assertion passes; if it still fails with modifier-window measurements, continue into the production solver with those valid measurements.


## E3M8KQ4 follow-up — CI #230 and complete modifier-window diagnostics (2026-12-26T21:14:30+03:00)
- CI run `51987524987`, job `160737953259`, on `3b64a9103ab2f9bb39291cd0c9cd1851e8e77180`: 411/412 tests passed; the same 24 third-person palm-contact assertions failed (0.0646–0.0685 m vs <0.030 m). Import/setup and layer check passed; platform builds were skipped.
- Moving the callback to `HoldWeapon.modification_processed` did not change the palm distances. Review found that the diagnostic still read `left_hand_pose` and `shoulder_pose` again outside that callback, so the requested-vs-actual basis comparison remained invalid even though the palm point itself was captured inside the callback.
- Corrected the diagnostic to snapshot the left hand, forearm, shoulder, and local hand rotation inside the modifier signal; derive the expected wrist from the requested hand frame; and report both global and local basis deltas.
- This is diagnostic-only. The production IK root cause remains OPEN until the new measurements identify the failing transform and a production change passes CI.


## E3M8KQ4 follow-up — CI #231 exposed ignored grip test (2026-12-26T21:20:18+03:00)
- CI run `51988358522`, job `160740580462`, on `22b8472edcaf3ee80674941d572faa1c8575ce49`: workflow job reported success, but GUT loaded only 70 scripts / 408 tests. Godot reported a parse error in `tests/unit/test_weapon_grip.gd:107` and GUT ignored the script because it did not extend `GutTest` after parse failure.
- Root cause: the generated diagnostic contained doubled trailing backslashes in two GDScript line continuations. The 408/408 result is therefore NOT a valid verification of the weapon-grip test.
- Replaced both continued expressions with single-line expressions. The corrected test must appear in the next GUT run and execute `test_both_hands_hold_the_weapon` before any success is accepted.
- Production IK and thresholds remain unchanged; E3M8KQ4 remains OPEN.


## E3M8KQ4 follow-up — CI #232 isolates a skeleton-unit mismatch in the test (2026-12-26T21:26:11+03:00)
- CI run `51989020990`, job `160742685135`: GUT correctly loaded 71 scripts / 412 tests; 411 passed and only `test_both_hands_hold_the_weapon` failed with 24 palm-contact assertions.
- Corrected diagnostics show requested and actual support-hand basis agree within 0.04 degrees; local hand basis agrees within 0.00 degrees. Wrist error is 0 for most cases and at most approximately 0.028 m for the reach-limited heavy-weapon cases.
- Root cause of the repeated 0.0646–0.0685 m palm error: the test converted the palm offset from skeleton units to metres, then incorrectly applied that metre vector to `Skeleton3D.get_bone_global_pose()` (whose bone-local coordinates are skeleton units). This under-scaled the measured palm offset by the rig's units-per-metre factor (about 100), while the expected wrist calculation correctly required metres.
- Corrected the test to maintain separate values: raw skeleton-unit offsets for `left_pose * local_offset` when measuring the rendered palm, and metre offsets for rig-space reach calculations. Production IK, assets, and the 0.030 m acceptance threshold remain unchanged.
- Status: TEST MEASUREMENT ROOT CAUSE CORRECTED; CI #233 must confirm all 412 tests pass and the target function executes. E3M8KQ4 remains OPEN pending that run.


## E3M8KQ4 resolution — CI #233 confirms the corrected palm measurement (2026-12-26T21:33:20+03:00)
- CI #233 `51989728079`, job `160744920738`, tested commit `bcc0301f10307ec44e4a7098af7855dbe11b7a97`: GUT loaded 71 scripts / 412 tests; all 412 passed. The log confirms `res://tests/unit/test_weapon_grip.gd` loaded and `test_both_hands_hold_the_weapon` executed. No parse errors and no failing tests.
- The failing assertion was a test unit-conversion bug, not a demonstrated production IK defect: a metre-converted palm offset was incorrectly applied to a skeleton-local bone transform. Godot 4.7 documents `get_bone_global_pose()` as a transform relative to the Skeleton3D frame; its final modifier-produced pose is read during `SkeletonModifier3D.modification_processed`.
- Commit `bcc0301f10307ec44e4a7098af7855dbe11b7a97` separates skeleton-unit offsets for bone-local palm measurement from metre offsets for rig-space reach calculations. Production IK and the `<0.030 m` threshold were not changed.
- E3M8KQ4 is CLOSED for the automated palm-contact regression. In-game visual inspection remains NOT VERIFIED; if the weapon still appears misaligned in a live build, register a separate visual issue rather than reopening this corrected assertion without new evidence.


## 2026-12-27T00:23:36+03:00 — Main-menu hero pose and rotation regression
- **E64VX11 / QA-CHAR-054:** the selected home-screen hero was lowered into the floor because the display-pose modifier reset listed bone rotations to `Quaternion.IDENTITY` and moved root `Hips` to `Vector3.ZERO`. Restored each bone's authored rest rotation and the Hips rest position. This reverses the exact regression introduced by commit `3e4fdfea0bdb43158dabb5f78bb5ea95fa15bdee`, which replaced authored rest rotations with identity and the root Hips rest position with zero. `ui/main_menu/main_menu.gd` enables `display_pose` for the home-screen hero; this is the Home preview path, not the gameplay Lobby scene. No mesh, skin, animation asset, or gameplay physics changed.
- **E64VX12 / QA-CHAR-055:** the home hero drag handler accepted only `InputEventMouseMotion`; it now also consumes `InputEventScreenDrag`, preserving mouse rotation and enabling direct touchscreen rotation.
- Regression test: `tests/unit/test_character_display_pose.gd` checks that a non-identity root Hips rest rotation and 0.94 m rest height survive the display-pose reset.
- Source status: STATIC SOURCE FIX COMMITTED; Godot parser/GUT, Android touch runtime, and rendered front/side/back visual verification remain NOT VERIFIED. Do not close either issue until runtime review.
- Scope: home-screen hero preview only; no Lobby scene, boot flow, match movement, original assets, or character source assets changed.
- Event: EVT-20261227-002336-01.

## E7V4M2P — Managed online infrastructure and competitive server backend
- Owner direction: build a managed, authoritative online architecture using public production patterns comparable to large mobile FPS games; preserve Godot and existing EOS/LAN compatibility.
- Current verified foundation: Linux dedicated-server export and 16/16 map/mode CI smoke matrix; Windows/Android native build checks; Linux systemd deployment template and local launcher tests.
- Still required: backend API, identity/account model, party/matchmaking, server registration/leases/allocation, signed match tickets, replay protection, ENet DTLS certificate lifecycle, trusted match results/progression, telemetry/LiveOps/admin, load/soak tests and real deployment.
- Security gate: the current HELLO path is not sufficient for public competitive dedicated servers. Do not expose the current server to public matchmaking before signed-ticket and DTLS implementation and verification.
- External gate: provider, region, monthly budget and approval for Go/PostgreSQL/Redis/Docker/observability dependencies remain undecided. No paid service or new runtime dependency is authorized yet.
- Compatibility: keep EOS P2P and LAN until managed matches pass Android, Windows and Linux runtime parity and the owner approves migration.

