# Issue Register

This is the current-state index. Every issue receives one permanent ID that is never reused or changed, including after closure or reopening.

## Current issues

| Issue ID | Area | First recorded | Current status | Latest event |
|---|---|---|---|---|
| E77DJ13 | Animation retarget cache versioning | 2026-12-25T13:19:25+03:00 (historical discovery time unknown) | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-180220-01 |
| E82KM41 | Invalid cached/baked animation resources | Historical discovery time unknown; registered 2026-12-25T13:19:25+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-135126-01 |
| E91QP26 | Skeleton maps and rest-pose validation | Historical discovery time unknown; registered 2026-12-25T13:19:25+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-180613-01 |
| E64VX08 | Character turning, animation, IK and weapon-grip visual validation | Historical discovery time unknown; registered 2026-12-25T13:19:25+03:00 | IN PROGRESS | EVT-20261225-133700-01 |
| E38RN52 | Character mesh-bake tool input and geometry validation | 2026-12-25T13:29:43+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-133037-01 |
| E51PW90 | Meshy finger rest curl accumulates across perspective changes | 2026-12-25T13:32:50+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-135218-01 |
| E43JM72 | Slide body facing follows input instead of momentum | UNKNOWN; registered 2026-12-25T13:58:12+03:00 | FIXED IN SOURCE — NOT VERIFIED | EVT-20261225-135812-01 |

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

## E74QK20 — Partial directional gait library
- Severity: MEDIUM (missing locomotion clips can cause incomplete BlendSpace playback or animation errors).
- Evidence: `_ensure_directional_clips()` previously used only `Strafe_Left` as its completion sentinel although it creates six directional clips.
- Fix: validate the full directional clip set and add each missing clip independently; check `add_animation` errors.
- Acceptance: focused character-rig tests pass; verify strafe/backpedal and crouch-strife visually on Sentinel, Vanguard, Operative, and Spacer.
- Rollback: revert commit `fea1907b74b57340dd5d94f25f983e30953a9184`.
- Status: FIXED IN SOURCE — NOT VERIFIED.


## E77DJ13 — Retarget cache versioning
- Severity: MEDIUM (stale but structurally valid retarget output could preserve obsolete bone corrections or weapon-grip transforms).
- Evidence: runtime cache path used the fixed `hero_anims_v1` name; cache/baked-library acceptance validated required clips and grip metadata but did not prove the retarget algorithm version, source animation path, or destination skeleton path.
- Fix: introduced `MeshyRig.RETARGET_VERSION = 2` for the core four only; generated libraries are paired with persistent ConfigFile manifests containing retarget version, source animation path, target skeleton path, and grip transform. The manifest is restored into runtime metadata before validation; core-four cache acceptance rejects missing or mismatched manifests. Their runtime cache uses `hero_anims_v3` plus a `.cfg` manifest, allowing a legacy baked resource to be regenerated once and cached in `user://`. Secondary-character cache behavior remains unchanged.
- Legacy behavior: the four core characters no longer read `hero_anims_v1`; their baked resources without matching `.retarget.cfg` manifests are rejected and retargeted from the current source. Secondary-character cache paths and acceptance behavior remain unchanged. No baked asset was rewritten in this change.
- Acceptance: version/source/skeleton mismatch regression tests pass; inspect all four core baked resources and verify one-time regeneration followed by v2 cache reuse in Godot 4.7.2.
- Rollback: revert commits `177072fef0030bc5bf97ab6a07d3b2dfda25b859` and `a41f9c66cb61e29eef5b57e1b8c28be23411d489`; note this restores the old unversioned cache behavior.
- Status: FIXED IN SOURCE — NOT VERIFIED; no Godot import, tests, cache generation, build, or runtime execution performed.


## E91QP26 — Mapped skeleton ancestry and rest-pose preflight
- Severity: HIGH (a mismatched hierarchy can make retargeted animation use the wrong parent basis even when all named bones exist).
- Fix: both source and target validators now verify the nearest mapped ancestor for every edge in the complete MAPPED_PARENTS table, including spine-to-clavicle and pelvis-to-thigh branches. Unmapped helper/twist bones are allowed between mapped joints; a different nearest mapped ancestor is rejected before retargeting.
- Existing rest preflight remains active: mapped global rest transforms must be finite and non-singular, chain segments must be finite/non-degenerate, and pelvis height must be finite and non-zero.
- Tests added for valid mapped hierarchies, allowed unmapped twist bones, and incorrect mapped ancestry on source and target skeletons.
- Limitation: actual imported GLB Skeleton3D hierarchies and visible A-Pose/T-Pose conversion remain NOT VERIFIED because source GLBs/rig scenes are LFS assets and no Godot runtime was run in this task.
- Rollback: revert commits 650a5c2cd153f64cc0568cdb0a628b34c0cfdaa9, 162e491919a89629cb50bac82ef60a0f67d5b9c1, and d706c5b7beaa262e8e91423bc3f99067c7718af2.
- Status: FIXED IN SOURCE — NOT VERIFIED; acceptance tests and real-asset checks remain pending Phase 11.


## E91QP26 — Helper-bone-aware retarget evaluation
- Fix: leaf-bone rest corrections now inherit the declared mapped parent correction, not the immediate source parent name. Target animation tracks compute their actual parent basis by walking through unmapped helper/twist bones and multiplying each local rest basis from the nearest animated mapped ancestor.
- This aligns the retarget algorithm with the mapped-ancestry validator; intermediate helper bones are no longer accepted by validation but ignored by transform evaluation.
- Tests cover helper-bone parent-basis propagation. Real imported skeleton and visual validation remain pending.
