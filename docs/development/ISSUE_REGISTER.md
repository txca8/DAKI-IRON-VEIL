# Issue Register

This is the current-state index. Every issue receives one permanent ID that is never reused or changed, including after closure or reopening.

## Current issues

| Issue ID | Area | First recorded | Current status | Latest event |
|---|---|---|---|---|
| E77DJ13 | Animation retarget cache versioning | 2026-12-25T13:19:25+03:00 (historical discovery time unknown) | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-151333-01 |
| E82KM41 | Invalid cached/baked/in-memory animation resources | Historical discovery time unknown; registered 2026-12-25T13:19:25+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-150156-01 |
| E91QP26 | Skeleton maps, rest poses, and imported retarget validation | Historical discovery time unknown; registered 2026-12-25T13:19:25+03:00 | IN PROGRESS | EVT-20261225-154756-01 |
| E64VX08 | Character turning, animation, IK and weapon-grip visual validation | Historical discovery time unknown; registered 2026-12-25T13:19:25+03:00 | IN PROGRESS | EVT-20261225-135218-01 |
| E38RN52 | Character mesh-bake tool input and geometry validation | 2026-12-25T13:29:43+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-133037-01 |
| E51PW90 | Meshy finger rest curl accumulates across perspective changes | 2026-12-25T13:32:50+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-135218-01 |
| E43JM72 | Slide body facing follows input instead of momentum | UNKNOWN; registered 2026-12-25T13:58:12+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-135855-01 |
| E26TR90 | Remote player body yaw snaps between snapshots | UNKNOWN; registered 2026-12-25T13:55:21+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-135521-01 |
| E74QK20 | Partial directional gait AnimationLibrary accepted as complete | UNKNOWN; timestamp corrected 2026-12-25T14:01:37+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-140137-01 |
| E3M8KQ1 | Mantle movement selects ground locomotion animation | UNKNOWN; registered 2026-12-25T14:08:22+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-140822-01 |
| E6F1N92 | Runtime core Meshy finger Skin validation and setup failure handling | 2026-12-25T14:48:19+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-145514-01 |

## E77DJ13 — Animation retarget cache versioning
- Severity: MEDIUM (stale animation/grip data can survive algorithm changes while remaining structurally valid).
- Evidence: per-user cache used a fixed `hero_anims_v1` filename and AnimationLibrary validation had no algorithm-version contract; baked resources likewise could be reused after retarget math changed.
- Fix: add `MeshyRig.RETARGET_CACHE_VERSION = 2`; generated libraries store integer `retarget_version` metadata; all cached/baked/generated resources must match it. Bump the per-user cache filename to `hero_anims_v2`. The existing `tools/rig_meshy_fingers.gd` bake path saves the returned version-stamped library. An explicit `rebake=true` now bypasses the in-memory cache as well as disk caches, without deleting the old entry before regeneration succeeds.
- Acceptance: `test_meshy_animation_library_validation_rejects_incomplete_resources` and the in-memory cache rebake-bypass regression pass; run the four-character bake workflow and confirm saved `*_anims.res` resources retain version 2 and are accepted after reload.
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


## E3M8KQ1 — Mantle animation state falls through to ground
- Severity: MEDIUM (visible mismatch during mantle traversal; movement simulation is unaffected).
- Evidence: `PlayerSimState.Move` includes `MANTLE`, but `ArmoredRig.animate()` previously selected `air` only for `AIR`; `MANTLE` therefore retained the default `ground` transition. The current required clip list contains no dedicated mantle clip.
- Fix: centralize movement-state mapping in `_animation_state_for()`; map `MANTLE` to the existing `air` pose as an interim fallback, `SLIDE` to `crouch`, and grounded stance to the corresponding locomotion blend. Add state-mapping regression coverage.
- Acceptance: `test_animation_transition_maps_all_movement_states` passes; in-game mantle traversal no longer plays ground gait and the interim pose is visually accepted or replaced by an approved mantle clip.
- Rollback: revert commits `7faf26d475df465cd0a2e59ab103262778cb5315` and `205a38774b470ad82af91f0a1d49e735f8f1d531`.
- Status: FIXED IN SOURCE — NOT VERIFIED. The dedicated mantle animation remains a visual acceptance limitation.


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
- QA: QA-CHAR-020. Commit: `b6be973a5566237fe2e5ea25d19968e55325fcb7` on `phase-2/character-topology-regression`.
- NOT VERIFIED: test code has not been parsed or executed in Godot 4.7.2. E91QP26 remains IN PROGRESS pending imported-resource and runtime acceptance.

### E82KM41 / E91QP26 follow-up — UAL source preflight (2026-12-25T15:28:11+03:00)
- _retarget_to() now requires exactly one source AnimationPlayer and one Skeleton3D rather than selecting the first match from ambiguous scenes.
- _source_animation_errors() validates every required retarget clip before sampling: presence, non-null resource, finite positive duration. This prevents invalid lengths from reaching the frame-count calculation and removes the silent skip for missing required clips.
- Regression: test_meshy_source_animation_preflight_rejects_missing_and_invalid_clips covers valid library, missing clip, zero duration, and null player.
- FIX-CHAR-025; QA-CHAR-021; commits 567b50dacd1c9ab4cdbca82a5354a67e654c2073 and 9e934b372cedba24f8828327d50e016fbc52763c on phase-2/retarget-source-preflight.
- NOT VERIFIED: Godot 4.7.2 parser/test/import/runtime/visual checks remain deferred. E91QP26 and E82KM41 remain IN PROGRESS pending actual imported-resource validation.

### E91QP26 follow-up — UAL source animation track integrity (phase-2/retarget-source-track-integrity)
- Static review found runtime retargeting did not validate the node-path portion of mapped source animation tracks, even though the read-only diagnostic checked it.
- Preflight now validates mapped source track paths against AnimationPlayer.root_node -> Skeleton3D, rejects duplicate mapped rotation/pelvis-position tracks, malformed keys, and clips with no mapped rotation tracks. Static-bone omissions remain valid and resolve from rest pose.
- FIX-CHAR-026; QA-CHAR-022; event EVT-20261225-153425-01.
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
