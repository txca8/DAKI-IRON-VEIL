# QA Register

Only record checks that were actually executed. Planned checks belong under “Pending validation”.

## Executed checks

| Date | Scope | Check | Environment | Result | Evidence |
| 2026-12-26 | Phase 2 animation bake pipeline | Run 51908163244: `test` job and Unit tests passed. Run 51908324602: Unit tests passed, but `build-desktop` and `build-android` both failed in the pre-export bake step with `Identifier not found: Settings` in `presentation/weapon_models.gd`; exports were skipped and no APK was produced. | GitHub Actions / Godot 4.7.2 | FAILED — BAKE GATE | [Run 122](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51908163244), [Run 123](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51908324602) |
|---|---|---|---|---|---|
| 2027-01-01 | Managed server and launcher regression on final source | CI #274 (`53131714977`): layer check passed; Python tooling suite ran 11 tests (6 manifest + 5 launcher/systemd) and passed; GUT passed 414/414 tests and 51,961 assertions. GUT reported 4 warnings, 1 deprecated helper, 7 orphan nodes, 50 ObjectDB instances and renderer RID/allocator cleanup warnings at exit. | GitHub Actions / Godot 4.7.2 / Ubuntu 24.04 | PASS — TEST GATES; CLEANUP WARNINGS OPEN | [CI #274](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53131714977) |
| 2027-01-01 | Dedicated-server and native platform final validation | Native Platform Validation #30 (`53131714960`): Linux dedicated-server export passed and 16/16 map/mode smoke tests passed; Windows x86_64 PE build passed; Android ARM64/x86_64 builds and ELF 16 KB alignment passed; Linux native/GDScript benchmark step passed. No Windows or Android dedicated-server runtime test or real device session was run. | GitHub Actions / Godot 4.7.2 / Ubuntu 24.04 + cross-builds | PASS — BUILD AND HEADLESS SMOKE ONLY | [Native #30](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53131714960) |
| 2027-01-01 | Managed Linux dedicated server export | Native Platform Validation #22 (`53130891112`): dedicated-server export produced executable, PCK and Linux native library; all four gameplay maps × FFA/TDM/CTF/Waves passed (16/16); logs confirm `native rewind on`. | GitHub Actions / Godot 4.7.2 / Ubuntu 24.04 | PASS — LINUX DEDICATED EXPORT + 16/16 SMOKE | [Run #22](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53130891112) |
| 2027-01-01 | Native cross-platform build checks | Same run: Windows x86_64 PE build passed; Android ARM64 and x86_64 native builds and ELF 16 KB LOAD alignment checks passed. No Windows/Android dedicated-server runtime test was performed. | GitHub Actions / Windows cross-build + Android NDK r29 | PASS — NATIVE BUILD/ALIGNMENT ONLY | [Run #22](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53130891112) |
| 2027-01-01 | Main CI regression suite | CI #266 (`53130891216`): layer check passed, native manifest tests 6/6, GUT 72 scripts / 414 tests / 51,961 assertions, all passing. GUT also reported 4 warnings, 1 deprecated helper, 7 orphan nodes and a renderer allocator cleanup warning. Fresh-import localization diagnostics were present in export logs but did not block export; they are already tracked as an expected import-stage condition. | GitHub Actions / Godot 4.7.2 / Ubuntu 24.04 | PASS — 414/414; WARNINGS RECORDED | [Run #266](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53130891216) |
| 2027-01-01 | Linux launcher and systemd template | Local harness: `bash -n`, `systemd-analyze verify`, unsupported map rejection, out-of-range port rejection, argument-boundary preservation (including spaces), and fake-process graceful stop. | Local Linux container; fake server process, not Godot runtime | PASS — 5/5; REAL HOST/GODOT SERVER NOT VERIFIED | `deploy/linux/daki_server.sh`, `deploy/linux/ionfall-server@.service` |
| 2026-12-26 | Phase 2 support-hand grip regression | CI run 51964747890 (run #201, attempt 2, tested SHA 5594b3b5a26f621610f6ac7c47619f11e36b743c): two test functions failed with 30 assertions — 24 in `test_both_hands_hold_the_weapon` (third-person palm-to-line) and 6 in `test_first_person_hands_reach_the_weapon` (Operative/Spacer fore-end reach). Android, Desktop and Release jobs were skipped. | GitHub Actions / Godot 4.7.2 | FAILED — UNIT TEST GATE | [Run 201](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51964747890) |
| 2026-12-25 | Stage 2 integration at `522c05aa912b1ae5893e27b3417fefc2dcfb7a4a` | GitHub Actions run 51813375695: 401 GUT tests, 344 passed and 57 failed. The log records an `ArmoredRig` parse error (`_b_hips` undeclared), duplicate Grip-marker assertions, the UAL pelvis-root assertion, and a malformed SafetyVault GLB import. Android, Desktop and Release jobs were skipped. | GitHub Actions / Godot 4.7.2 | FAILED | [Run 51813375695](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51813375695) |
| 2026-12-25 | Phase 2 character changes | No tests, builds, exports, CI jobs, or device runs were executed as part of the current work sequence. | Not run | NOT RUN | Explicitly recorded to avoid implying validation |
| 2026-12-25 | Stage 2 core-four retargeting and arm extraction regressions | GitHub Actions run 51819440861: SafetyVault preparation, Godot project import action and Layer check passed; GUT completed with 363/401 tests passing and 38 failing. Logs show the core-four finger-parent validator defect, UAL source pelvis naming mismatch, and a first-person arm test fixture rejected by ArrayMesh before the extraction function ran. | GitHub Actions / Godot 4.7.2 | FAILED | [Run 51819440861](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51819440861) |

## Pending validation

## QA-CHAR-055 — Render-frame directional BlendSpace alignment
- Regression: run `test_core_locomotion_blend_uses_rendered_body_yaw` for forward/backward, left/right and all diagonal directions on Sentinel, Vanguard, Operative and Spacer.
- Runtime follow-up: inspect backward run, strafing, diagonal changes and stopping while the rendered body yaw is interpolating between ticks.
- Status: NOT RUN. The focused Godot/GUT launch was denied because executable-path authorization was unavailable. Visual/runtime verification remains NOT VERIFIED.

## QA-CHAR-054 — Finger rig and deformation validation
- For Sentinel, Vanguard, Operative and Spacer, verify hand mesh topology and identify thumb/index/middle/ring/little vertex regions from geometry, not guessed vertex indices.
- Add 15 joints per hand (3 per digit) in derived assets; establish parent hierarchy, inverse bind matrices, JOINTS_0/WEIGHTS_0 assignments and weight normalization.
- Validate neutral pose, fist, rifle pistol-grip pose, support-hand wrap, trigger-finger extension, and transitions without mesh collapse, glove tearing or wrist seams.
- Preserve original GLBs byte-for-byte; record derived asset hashes and rollback path.
- Status: NOT RUN — GLBs structurally inspected; no Blender/Godot available and no weight/deformation preview performed.

## QA-CHAR-052 — Backward-run locomotion and body coordination
- Reproduce backward run, backward diagonals, transitions between forward/strafe/backward, and full-speed sprint with Sentinel, Vanguard, Operative and Spacer.
- Capture pelvis/hips, spine/chest and body-yaw behavior; verify the upper-body aim layer does not create a split-facing artifact. Compare animation tracks and runtime state before changing locomotion logic.
- Status: NOT RUN — user-reported visual defect; no device capture or Godot reproduction available in this work session.

## QA-CHAR-053 — Third-person low-ready rifle hold
- Validate actual imported skeleton bone names and hierarchy for all four core rigs before creating any BoneAttachment3D or IK modifier nodes.
- Fit the supplied stock/muzzle/right-palm/left-palm/elbow targets; inspect front and side views; verify finger trigger discipline, armor clearance, grip contact and weapon attachment stability through idle/walk/run/aim/fire/reload.
- Status: NOT RUN — reference and approximate coordinates received; no rig edit or visual preview performed.

| ID | Scope | Required check | Platforms | Status |
|---|---|---|---|---|
| QA-CHAR-034 | First-/third-person integration | Run the new mode-policy and touch-indicator GUT tests; inspect FP↔TP transitions, scope override, death/spectator fallback, local body recoil, muzzle flash and tracer origin with all four core characters | Android ARM64, Windows, Linux; touch mode on Android | NOT VERIFIED — Phase 11 |
| QA-CHAR-001 | Body facing and replicated yaw | Run focused simulation/network snapshot tests; verify forward, backward, left, right, and diagonal movement plus aiming transitions in-game | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-002 | Low-tier PBR character materials | Run reduced-mesh/material unit test and compare Low/Medium/High renders under equivalent lighting | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-003 | Arm IK | Run focused IK tests including parallel poles and zero-length targets; verify same-pass parent-spine transform propagation; inspect elbow/wrist stability in animation for Sentinel, Vanguard, Operative, and Spacer | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-004 | Core-four baked animation resources | Exercise valid and invalid baked `AnimationLibrary` paths; confirm required clips and finite, non-singular `grip` metadata are enforced for Sentinel, Vanguard, Operative, and Spacer | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-005 | Skeleton mapping and rest poses | Validate bone maps, mapped hierarchy, rest poses, and retargeted clips for Sentinel, Vanguard, Operative, and Spacer; inspect A-Pose/T-Pose alignment | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-006 | First-/third-person weapon grip | Run grip tests and inspect hands, wrists, support hand, Grip/Support marker alignment, palm offsets, and clipping in real scenes | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-007 | Meshy finger curl across perspective changes | Run `test_meshy_finger_curl_is_idempotent_across_view_change` for Sentinel, Vanguard, Operative, and Spacer only; inspect repeated first-/third-person transitions for stable finger rest poses | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-008 | Movement animation state transitions | Run `test_animation_transition_maps_all_movement_states`; verify ground, crouch, slide, jump, and the dedicated Mantle transition in-game for Sentinel, Vanguard, Operative and Spacer. Verify the clip is selected instead of the interim airborne fallback when the core-four Mantle library is available. | Android, Windows, Linux | NOT VERIFIED |

| QA-CHAR-009 | Core-four imported skeleton topology and finger Skin guards | Run test_meshy_target_parent_topology_is_enforced, test_meshy_fingers, and setup-failure cases in Godot 4.7.2; inspect hand curls and weapon grip in first-/third-person scenes | Android, Windows, Linux | NOT VERIFIED |

| QA-CHAR-010 | Core-four retarget animation track integrity | Run `test_meshy_animation_library_validation_rejects_incomplete_resources`; verify all required clips contain keyed rotation tracks for every mapped bone and a keyed pelvis position track in Godot 4.7.2 | Android, Windows, Linux | NOT VERIFIED |

| QA-CHAR-011 | Core-four rig setup failure atomicity | In Godot 4.7.2, inject missing tier mesh, material, and retarget-library cases; confirm setup reports the error and leaves no partial model attached for Sentinel, Vanguard, Operative, and Spacer | Android, Windows, Linux | NOT VERIFIED |

| QA-CHAR-012 | Core-four retarget track node-path integrity | Run `test_meshy_animation_library_validation_rejects_incomplete_resources`; verify cache, baked, and generated animation tracks resolve against each rig's exact relative Skeleton3D path in Godot 4.7.2 | Android, Windows, Linux | NOT VERIFIED |

| QA-CHAR-013 | Core-four retarget animation key integrity | Run `test_meshy_animation_library_validation_rejects_incomplete_resources`; inject zero-length rotation quaternions, non-finite pelvis positions, and out-of-range key times; confirm rejection in Godot 4.7.2 | Android, Windows, Linux | NOT VERIFIED |

| QA-CHAR-014 | In-memory retarget cache invalidation | Run `test_meshy_in_memory_animation_cache_revalidates_skeleton_path`; verify matching path reuses the library and restores grip metadata, mismatched path evicts both caches, and retarget rebuilds correctly in Godot 4.7.2 | Android, Windows, Linux | NOT VERIFIED |

| QA-CHAR-015 | Imported core-character and UAL retarget inspection | Run `godot --headless --path . --script res://tools/inspect_character_retarget.gd`; retain full stdout/stderr and exit code for all four core rigs and UAL source | Godot 4.7.2 project checkout with LFS assets imported | NOT RUN |

| QA-CHAR-019 | UAL source skeleton direct-parent topology | Run test_meshy_source_parent_topology_is_enforced; verify every mapped source bone follows PARENT, pelvis is root, and an intentionally incorrect clavicle parent is rejected | Godot 4.7.2 project checkout with LFS assets imported | NOT RUN |
| QA-CHAR-020 | Same-pass arm IK transform propagation | Run the Skeleton3D parent-rotation refresh regression; verify HoldWeapon updates shoulder, elbow, wrist, and weapon alignment after spine/collarbone aim changes in all four core characters | Android, Windows, Linux | NOT VERIFIED — GUT/runtime/visual checks deferred to Phase 11 |
| QA-CHAR-021 | Animation pause/resume delta | Run the modifier pause/resume regression; verify zero-detail and inactive AnimationTree states discard accumulated delta and resume without a time jump | Android, Windows, Linux | NOT VERIFIED — GUT/runtime checks deferred to Phase 11 |
| QA-CHAR-022 | First-person support-hand reach anchor | Run the Grip-anchor regression and inspect support wrist/palm placement at the weapon fore-end for Sentinel, Vanguard, Operative, and Spacer | Android, Windows, Linux | NOT VERIFIED — GUT/runtime/visual checks deferred to Phase 11 |

| QA-CHAR-035 | Arm IK and support-grip source regressions | Run the same-pass Skeleton3D parent-refresh regression, pause/inactive AnimationTree delta-reset regression, and first-person support-wrist Grip-anchor regression; then inspect elbow/wrist/weapon alignment and support-hand contact on the four core characters | Godot 4.7.2 GUT; Android ARM64, Windows, Linux visual review | NOT VERIFIED — Phase 11 |

| QA-CHAR-036 | Exhaustive mapped parent-edge regression | Run test_meshy_source_parent_topology_is_enforced and test_meshy_target_parent_topology_is_enforced; reject each mapped PARENT edge when deliberately detached, then restore it | Godot 4.7.2 with imported UAL and core-four resources | NOT RUN |
| QA-CHAR-037 | UAL source preflight | Confirm exactly one UAL AnimationPlayer and Skeleton3D are required; required clips exist with finite positive durations; missing clip, zero duration and null player are rejected before sampling | Godot 4.7.2 with UAL source imported | NOT RUN |
| QA-CHAR-038 | UAL source animation track integrity | Verify mapped track node paths resolve to the UAL Skeleton3D; duplicate mapped tracks and invalid key data are rejected; static-bone track omissions remain valid | Godot 4.7.2 with UAL source imported | NOT RUN |

## QA rules
- Include exact command, test name, device/OS, renderer, and build identifier when applicable.
- Separate PASS, FAIL, BLOCKED, and NOT RUN.
- A headless/dummy-renderer result cannot establish visual quality or GPU performance.
- Do not infer cross-platform parity from a single platform.

## QA-CHAR-016 — UAL mapped-track path diagnostic
- Scope: `tools/inspect_character_retarget.gd` only.
- Expected: mapped source-bone rotation/position tracks target the resolved UAL Skeleton3D path; unrelated non-skeleton transform tracks are ignored by this specific check.
- Status: NOT RUN. Godot 4.7.2 CLI and a complete checkout are unavailable in the current work environment.
- Evidence: issue E91QP26, event EVT-20261225-150552-01.

## QA-CHAR-017 — Retarget cache version invalidation
- Scope: `MeshyRig.RETARGET_CACHE_VERSION` and AnimationLibrary metadata validation.
- Expected: current RETARGET_CACHE_VERSION=3 is accepted; older and missing versions are rejected; `rebake=true` bypasses in-memory cache reuse without deleting the old entry. The per-user hero_anims_v3 cache applies to the legacy Mixamo roster and is outside the core-four Stage 2 scope. Core-four baked-resource version acceptance is covered separately by QA-CHAR-018.
- Status: NOT RUN. Godot 4.7.2 parser, unit tests, bake and resource reload checks unavailable in the current work environment.
- Evidence: issue E77DJ13, event EVT-20261225-150837-01.

| QA-CHAR-018 | Core-four baked AnimationLibrary version and path integrity | Run `godot --headless --path . --script res://tools/inspect_character_retarget.gd`; verify each baked `*_anims.res` loads, carries RETARGET_CACHE_VERSION=3 and MANTLE_CACHE_VERSION=2, contains valid required clips/keys/grip metadata, and targets its rig-relative Skeleton3D path | Godot 4.7.2 project checkout with LFS assets imported | NOT RUN |
| QA-CHAR-023 | Meshy Skin mapped body-bind completeness | Confirm each core character's assigned Skin contains all mapped body binds as well as the 30 finger binds; prove a finger-only Skin is rejected before mesh assignment | Godot 4.7.2 project checkout with core-four LFS assets imported | NOT RUN |

## QA-CHAR-038 — UAL source animation track integrity
- Scope: _source_animation_errors() in presentation/characters/meshy_rig.gd, its call from _retarget_to(), and tools/inspect_character_retarget.gd.
- Expected: each required clip has valid duration and at least one keyed mapped rotation track; mapped tracks target the resolved UAL Skeleton3D path; duplicate mapped rotations and duplicate pelvis position tracks are rejected; mapped key times and values are finite/valid; omitted static-bone tracks remain allowed and resolve from rest pose.
- Regression: test_meshy_source_animation_preflight_rejects_missing_and_invalid_clips (extended to cover mapped paths, duplicate tracks, malformed keys and partial static tracks).
- Status: NOT RUN. Godot 4.7.2 parser, GUT test, import, diagnostic and retarget execution are intentionally deferred until the 12-phase plan reaches final validation.
- Evidence: E91QP26, event EVT-20261225-153425-01; FIX-CHAR-026; QA-CHAR-038; branch phase-2/retarget-source-track-integrity.


## QA-CHAR-023 — Meshy Skin mapped body-bind completeness
- Scope: `MeshyRig._finger_skin_errors()` and the preflight in `MeshyRig.setup()`.
- Expected: all mapped target body names in `MeshyRig.BONE_MAP.values()` and all 30 finger/thumb binds are present; a Skin containing finger binds but missing mapped body binds is rejected.
- Regression: `test_meshy_finger_skin_validation_requires_mapped_body_binds`.
- Status: NOT RUN. Godot 4.7.2 parser and GUT execution are deferred until final validation.
- Evidence: E91QP26, event EVT-20261225-154756-01; FIX-CHAR-027; branch phase-2/finger-frame-preflight.


## QA-CHAR-024 — First-person arm mesh extraction input integrity
- Scope: `ArmoredRig.make_first_person()`, `_arms_only()`, and `_near_shoulder()`.
- Expected: valid indexed and non-indexed triangle surfaces are retained; 4/8 influence arrays have exact lengths; every bone index is within the Skin bind range; weights are finite and within 0..1; malformed input returns failure before rig mutation; degenerate shoulder segments do not divide by zero.
- Regression: `test_first_person_arm_cut_accepts_unindexed_float_bone_arrays`, `test_first_person_arm_cut_rejects_invalid_skin_arrays`, and `test_first_person_shoulder_cut_ignores_degenerate_segments`.
- Status: NOT RUN. Godot 4.7.2 parser/GUT/runtime visual checks remain deferred until final validation.
- Evidence: E4P9N31, event EVT-20261225-155600-01; FIX-CHAR-028; branch phase-2/first-person-arm-mesh-preflight.


## QA-CHAR-025 — Core-four mantle animation source, retarget, and view integration
- Source: `art/animations/sources/ual2_safety_vault_cc0.glb`; imported source must contain exactly one AnimationPlayer and Skeleton3D, valid mapped rest hierarchy, and the `SafetyVault` clip targeting that skeleton.
- Retarget: Sentinel, Vanguard, Operative, Spacer each require a non-looping `Mantle` clip with valid mapped rotation tracks, pelvis position, target Skeleton3D paths, and `mantle_version=2`. Secondary characters must retain their previous airborne fallback and cache behavior.
- Timing: source duration 22/30 s; AnimationNodeTimeScale 2.444444; expected playback approximately 0.3 s to match 18 simulation ticks at 60 Hz. No root motion is applied by the clip.
- Third person: mantle suppresses aim/weapon IK, keeps the weapon attached to the animated right hand, and allows the left arm to vault. First person: hide the weapon viewmodel, play the arm-only mantle clip, then restore IK immediately after the state exits.
- Regression tests: `test_animation_transition_maps_all_movement_states`, `test_meshy_retarget`, `test_meshy_animation_library_validation_rejects_incomplete_resources`, `test_first_person_mantle_plays_on_arm_only_rig`.
- Read-only diagnostic: `tools/inspect_character_retarget.gd`; bake path: `tools/rig_meshy_fingers.gd`.
- Status: NOT RUN. Godot 4.7.2 import/parser/GUT/retarget bake/runtime/visual validation remains deferred to final QA.
- Evidence: E7M4Q29, FIX-CHAR-029, event EVT-20261225-161708-01; branch `phase-2/mantle-animation-integration`.

- First-person finger follow-up: while mantle is active, original finger rest transforms are restored (open palm); on exit, grip/support curls are reapplied. Regression assertions are in `test_first_person_mantle_plays_on_arm_only_rig`. Follow-up event EVT-20261225-161833-01; NOT RUN.

## QA-CHAR-026 — Dead/inactive character modifier lifecycle
- Scope: `ArmoredRig.set_detail()`, `HoldWeapon.active`, and `PlayerVisual.update_from()` dead/respawn detail transitions.
- Expected: `set_detail(false, 0)` disables the modifier; far/off-screen rates (2, 3, 6) and near rate (1) keep it active; respawn restores the existing weapon attachment modifier.
- Regression: `test_weapon_modifier_pauses_at_zero_animation_detail_and_resumes`.
- Runtime acceptance: inspect a dead remote character for correct hidden state and verify the weapon remains hand-anchored after respawn. Measure only in the final performance stage; no performance gain is claimed here.
- Status: NOT RUN. Godot 4.7.2 parser/GUT/runtime checks remain deferred to Phase 11.
- Evidence: E5R8N2L, EVT-20261225-162316-01, FIX-CHAR-030; branch `phase-2/dead-character-modifier-idle`.

## QA-CHAR-027 — Character tier preload dependencies
- Scope: `MeshyRig.tier_appearance_preload_path()` and `MeshyRig.paths()`, consumed by `MatchPreload.paths()/run()`.
- Expected: Low preloads each core character's `*_albedo_1k.png` and does not preload the unused legacy `*_mat_low.tres`; Medium/High preload the matching material resource. All four core characters must resolve their required paths.
- Regression: `test_tier_preload_paths_match_runtime_materials`.
- Status: NOT RUN. Godot 4.7.2 parser/GUT/import/runtime checks remain deferred until Phase 11.
- Evidence: E9L2Q4A; FIX-CHAR-031; EVT-20261225-163256-01; branch `phase-2/low-tier-character-preload-fix`.

## QA-CHAR-028 — First-person mesh availability after tiered match preload
- Scope: `MeshyRig.tier_mesh_preload_paths()`, `MeshyRig.paths()`, and `MeshyRig.make_first_person()`.
- Expected: each core character preloads its selected body mesh; Low/Medium additionally preload the High mesh used for first-person arm extraction; High preloads its High mesh exactly once.
- Regression: extended `test_tier_preload_paths_match_runtime_materials` across Sentinel, Vanguard, Operative and Spacer and Low/Medium/High tiers.
- Status: NOT RUN. Godot 4.7.2 parser/GUT/import/runtime checks remain deferred until Phase 11.
- Evidence: E9L2Q4A; FIX-CHAR-032; EVT-20261225-163453-01; branch `phase-2/low-tier-character-preload-fix`.

## QA-CHAR-029 — Core rig initialization and first-person failure recovery
- Scope: core Meshy rig setup, readiness contract, AnimationTree/HoldWeapon commit, PlayerVisual consumers, FirstPersonView candidate selection and first-person mesh extraction.
- Expected: a core rig is not ready before setup; failed setup cannot be used by animation/detail/hit/fire/muzzle/first-person callbacks; setup becomes ready only after all required runtime components exist; failed arm extraction restores the original body mesh; FirstPersonView rejects failed rigs and only tries a distinct fallback.
- Regression: `test_meshy_uninitialized_rig_rejects_first_person_safely`, `test_meshy_failed_first_person_extraction_restores_body_mesh`, `test_player_visual_guards_failed_character_rig_callbacks`, and readiness assertions in `test_meshy_retarget_skeleton_maps_all_selectable`.
- Coverage: Sentinel, Vanguard, Operative and Spacer.
- Status: NOT RUN. Godot 4.7.2 parser/GUT/import/runtime/visual checks remain deferred until Phase 11.
- Evidence: E4R7C9P; FIX-CHAR-033; EVT-20261225-164103-01; branch `phase-2/character-initialization-recovery`.

## QA-CHAR-030 — Full bone rest-frame retarget correction
- Scope: MeshyRig._rest_frame_correction(), _retarget_to(), _retarget_external_clip(), retarget cache versioning, and weapon grip metadata for Sentinel, Vanguard, Operative and Spacer.
- Expected: each mapped target rest frame is aligned to its corresponding source rest frame on all three axes; axial roll is preserved; leaf hand bones receive their own correction rather than inheriting a forearm correction; both the main UAL and Mantle paths use the same algorithm; v2 retarget caches are rejected under v3 and v1 Mantle caches are rejected under v2.
- Regression: test_meshy_rest_frame_correction_preserves_bone_roll uses same-direction bone axes with different roll and verifies the full correction resolves the difference.
- Status: NOT RUN. Godot 4.7.2 parser/GUT/import/retarget bake/runtime/visual validation remains deferred to Phase 11. The existing baked animation resources have not been regenerated to v3 retarget / v2 Mantle cache contracts.
- Evidence: E2R8V6M; FIX-CHAR-034; EVT-20261225-164844-01; branch phase-2/full-rest-frame-retargeting.

## QA-CHAR-031 — Per-joint finger curl coordinate frames
- Scope: MeshyRig._curl(), _axis_in_hand_parent(), _thumb_axis_in_hand(), and all 30 procedural finger/thumb joints on Sentinel, Vanguard, Operative and Spacer.
- Expected: each joint receives its bend axis in its actual parent rest frame; thumb segment axes are sampled before any curl mutation; all four characters retain complete finger bones, valid Skin weights, and idempotent third-/first-person support curls.
- Regression: test_meshy_finger_curl_axis_uses_parent_rest_frame; existing test_meshy_fingers and test_meshy_finger_curl_is_idempotent_across_view_change.
- Status: NOT RUN. Godot 4.7.2 parser/GUT/import/runtime/visual validation remains deferred to Phase 11.
- Evidence: E6T3P9Q; FIX-CHAR-035; EVT-20261225-165221-01; branch phase-2/full-rest-frame-retargeting.


## QA-CHAR-032 — Finger-chain parent-frame snapshot stability
- Scope: MeshyRig._curl(), _finger_parent_rest_frames(), _axis_in_rest_frame(), and all 30 procedural finger/thumb joints on Sentinel, Vanguard, Operative and Spacer.
- Expected: all parent rest bases are captured before any curl mutation; proximal joint changes cannot alter distal joint curl axes during the same pass; results are independent of finger iteration order; existing hand-curl idempotence and first-/third-person support behavior remain intact.
- Regression: test_meshy_finger_curl_parent_frames_are_stable_during_mutation, alongside QA-CHAR-031 coverage.
- Status: NOT RUN. Godot 4.7.2 parser/GUT/import/runtime/visual validation remains deferred to Phase 11.
- Evidence: E6T3P9Q; FIX-CHAR-036; EVT-20261225-165829-01; branch phase-2/finger-chain-rest-frame-stability.


## QA-CHAR-033 — Weapon marker contract, replacement transaction and IK preflight
- Scope: WeaponModels marker resolution; ArmoredRig weapon attachment and arm-chain validation; FirstPersonView viewmodel replacement; hold-preview integration.
- Expected: exactly one finite Muzzle, Grip and Support marker resolves at any descendant depth; duplicate/missing markers are rejected; malformed replacement preserves the currently held weapon and current first-person model; two IK chains must have valid parent topology and finite positive upper/forearm lengths before solving.
- Regression: `test_weapon_markers_support_nested_transforms`; `test_weapon_marker_contract_rejects_missing_and_duplicate_markers`; `test_armored_rig_rejects_weapon_replacement_transactionally`; `test_all_weapon_models_satisfy_grip_marker_contract` (all seven weapon definitions); `test_core_characters_have_valid_weapon_ik_chains` (Sentinel, Vanguard, Operative, Spacer).
- Status: NOT RUN. Godot 4.7.2 parser/GUT/import/runtime/visual checks remain deferred to Phase 11. This source change does not prove natural-looking grip, clipping-free animation, or runtime stability.
- Evidence: E8K4M2R; FIX-CHAR-037; EVT-20261225-170607-01; branch `phase-2/weapon-grip-system-integrity`.

- Source read-back follow-up (EVT-20261225-170754-01): corrected doubled GDScript continuation characters in the two new guards and re-fetched both files. This does not change QA-CHAR-033 status; parser/GUT remain NOT RUN.

- Coverage expansion (EVT-20261225-170844-01): added source-level regressions for all seven WeaponModels definitions and all four core character arm-chain caches. NOT RUN; Phase 11 remains the execution gate.

- Out-of-tree follow-up (EVT-20261225-171015-01): nested marker regression now validates root-local transform composition before adding the weapon to the SceneTree; all seven weapon marker offsets also use the root-local helper. NOT RUN.

- Marker lookup performance follow-up (EVT-20261225-171122-01): recursive marker searches are now performed only when attaching/switching a weapon; per-frame first-person IK and muzzle queries use cached references. No performance measurement or runtime check was performed.

- Empty-hand follow-up (EVT-20261225-171237-01): transactional replacement regression now also checks that `hold_model(null)` clears the current weapon, weapon ID and cached Muzzle reference. NOT RUN.

- Assertion precision follow-up (EVT-20261225-171321-01): all-weapon support check measures the Support-to-Grip offset in weapon-root space against the configured range; it is not a shoulder-to-wrist reach or visual-contact assertion. NOT RUN.

- Arm-cache follow-up (EVT-20261225-171436-01): QA-CHAR-033 now expects one-time chain validation during `_cache_bones()`, no repeated full validation inside per-frame IK paths, and safe handling of missing chain bones. NOT RUN.


## QA-CHAR-034 — First-/third-person presentation handoff
- Scope: effective view-mode resolution after scope blending, first-person viewmodel/arm/muzzle visibility and processing, spectator fallback, local recoil, muzzle flash/tracer origin, and touch view-mode state.
- Regression: tests/unit/test_view_mode_integration.gd plus related presentation tests.
- Expected: third person does not continue hidden first-person arm/viewmodel posing; ADS/death/spectator rules resolve to the intended mode; local third-person firing effects originate from the visible body weapon; touch state matches the selected mode.
- Status: NOT RUN. No Godot parser/GUT/runtime/device/visual validation has been performed; execution is deferred to Phase 11.
- Evidence: E2P7M5Q; FIX-CHAR-038; EVT-20261225-172121-01; source/test commit c341c9922d4833f614e8bafabaa67352603433c9.

## QA-CHAR-035 — Arm IK and support-grip source regressions
- Scope: ArmoredRig same-pass parent transform propagation, pause/inactive AnimationTree delta handling, and first-person support wrist reach from the weapon Grip marker.
- Regressions: synthetic Skeleton3D parent-rotation propagation; modifier pause/resume delta reset; test_first_person_support_reach_uses_weapon_grip_anchor.
- Expected: shoulder/arm transforms are read after affected parent subtrees are refreshed; inactive/zero-detail time does not accumulate; the support wrist reach line starts at the actual Grip marker while palm-centre offset remains separate.
- Status: NOT RUN. No parser/GUT/runtime/visual checks have been executed; practical validation remains deferred to Phase 11.
- Evidence: E5A7N2K / FIX-CHAR-039 / EVT-20261225-181832-01; E5A7N2M / FIX-CHAR-040 / EVT-20261225-181832-02; E5A7N2P / FIX-CHAR-041 / EVT-20261225-182206-01.


## QA-CHAR-036 — Exhaustive mapped parent-edge regression
- Scope: every mapped PARENT edge in the UAL source and each of the four core target rigs.
- Regression: test_meshy_source_parent_topology_is_enforced and test_meshy_target_parent_topology_is_enforced.
- Expected: each mapped parent edge is individually detached, rejected by the correct validator, and restored by the test.
- Status: NOT RUN. Godot 4.7.2 parser/GUT/import checks remain deferred to Phase 11.
- Evidence: E91QP26; FIX-CHAR-024; commit b6be973a5566237fe2e5ea25d19968e55325fcb7.

## QA-CHAR-037 — UAL source preflight
- Scope: source AnimationPlayer/Skeleton3D uniqueness and required animation clip resource/duration validation before retarget sampling.
- Regression: test_meshy_source_animation_preflight_rejects_missing_and_invalid_clips.
- Expected: ambiguous source scenes, missing clips, zero-duration clips and null players fail safely before sampling.
- Status: NOT RUN. Godot 4.7.2 parser/GUT/import checks remain deferred to Phase 11.
- Evidence: E82KM41 / E91QP26; FIX-CHAR-025; commits 567b50dacd1c9ab4cdbca82a5354a67e654c2073 and 9e934b372cedba24f8828327d50e016fbc52763c.


## QA-CHAR-039 — CI regression remediation
- Scope: `ArmoredRig._cache_bones()`, weapon marker uniqueness, and UAL source pelvis/root-helper topology.
- Regressions: `test_core_characters_have_valid_weapon_ik_chains`, `test_weapon_marker_contract_rejects_missing_and_duplicate_markers`, and `test_meshy_source_parent_topology_is_enforced`.
- Expected: all four core rigs cache a valid Hips index with a null-safe assertion; duplicate `Grip` markers are constructed in separate branches (same-name siblings are invalid in Godot) and rejected as ambiguous; UAL pelvis is accepted only as a root or direct child of a root helper.
- Status: NOT RUN after the source fixes. The existing CI run predates these commits; no tests were rerun.

## QA-CHAR-040 — SafetyVault source GLB import integrity
- Scope: `res://art/animations/sources/ual2_safety_vault_cc0.glb` and core-four Mantle retargeting.
- Evidence: run 51816944105 failed in the preparation step at accessor 1 (`bufferView=40668`); Unit tests, Layer check, Android/Desktop builds and Release were skipped. Static GLB inspection found 211 accessors and 211 bufferViews; all 211 accessor references contain byte offsets and each offset maps uniquely to its corresponding bufferView index. All bufferView byte ranges fit inside the embedded BIN buffer.
- Repair: `tools/prepare_ual2_safety_vault.py` now validates the GLB chunks, embedded buffer, all bufferView ranges and the complete 211-entry offset-to-index mapping, then writes the generated derivative. The original GLB remains unchanged; the existing skip sidecar, MeshyRig generated-source path and CI preparation hook remain in place.
- Commits: `02dac3b59fa8170daa158c680157f500f2bc883e`, `696f40c6f2f9e0ca89ce159282d243d703da5b9d`.
- Status: FIXED IN SOURCE — NOT VERIFIED. Static source structure is verified; the Python generator has not been executed and Godot 4.7.2 has not imported the derivative.
- Acceptance: execute `python3 tools/prepare_ual2_safety_vault.py`; verify generated output and source hash preservation; import in Godot 4.7.2; inspect SafetyVault AnimationPlayer/Skeleton3D and clip; then verify core-four retarget/bake/save/reload and Mantle playback. Do not infer test/build success from generator success.


## QA-CHAR-009 follow-up — 2026-12-25T20:14:35+03:00
- Run 51819440861 confirmed the SafetyVault derivative preparation, Godot project import action, and Layer check all completed successfully.
- GUT: 401 tests, 363 passed, 38 failed. The core-four setup failures share the first-finger-parent validator defect recorded under E6F1N92.
- Source fix committed: `fa4ac8e0941de685b23d59161f9578726e859a37`; regression added to `test_character_rig.gd`.
- Status: NOT VERIFIED after the fix. Do not rerun CI until the user requests it.


## QA-CHAR-010 / QA-CHAR-011 follow-up — 2026-12-25T20:18:01+03:00
- Source animation preflight: run 51819440861 exposed a source/target naming mismatch for the UAL pelvis position track. Fixed in `7691213e8b8e74bbf9939b5f2f35e5c2a91f5c58`; existing test fixture covers a source-key `pelvis` position track.
- First-person arm extraction: run 51819440861 showed the fixture itself was invalid for Godot 4.7.2 `ArrayMesh` construction (float bone-index array rejected; truncated weight array rejected before extraction). Corrected fixture to use `PackedInt32Array` and valid array lengths, testing invalid values instead, in `422b9770cfab23886c1c67952f5a6657f6c9ab2e`.
- Status: NOT VERIFIED after fixes. No GUT or CI rerun has been performed.


## CI 51820940775 follow-up — 2026-12-25T20:40:16+03:00
- Exact run result: 391/402 tests passed; 11 tests failed. Import and Layer Check passed.
- Fixed in source: base ArmoredRig hip-name fallback (Hips/pelvis); refresh chest descendants before head leveling; accept valid non-indexed ArrayMesh triangle surfaces; validate raw skin weights before mesh normalization; report recoverable malformed weapon candidates as warnings.
- Corrected test fixtures: default AnimationLibrary registration, the two existing Skin helper bones, reversible topology mutation, and direct raw-weight validator coverage.
- Commits: e572c30ea4c78f2c56e5eb92f481e1a1d4119fa6, 4a91951a1d62f612b4d920805a9b561a1211b1f6, 4c287d727d28c23b77d597fe645d5eb6a40abf00, 3b70faf99b0ad5b3d1469e11d5db71d21fb3a138.
- NOT VERIFIED: no Godot parser/GUT/import/runtime/visual run after these changes. The far-LOD head orientation and parent-topology checks remain especially important to re-evaluate.


## QA-CHAR-039 — UAL source animation preflight regression
- Run 51823875561: missing clip, invalid duration, wrong target NodePath and duplicate rotation-track assertions failed.
- Corrected preflight to read the default AnimationLibrary directly and added explicit library fixture registration checks.
- Status: NOT VERIFIED. No CI or local GUT run started for this correction.

## QA-CHAR-040 — Target and source skeleton parent topology regressions
- Run 51823875561: target and UAL source direct-parent assertions failed after the previous unparent mutation.
- Validators now compare named parent edges; tests use direct set_bone_parent(..., -1) mutation and restore original parents/rests.
- Status: NOT VERIFIED. No CI or local GUT run started for this correction.

## QA-CHAR-041 — Finger Skin mapped body binds
- Run 51823875561: finger-only Skin did not satisfy the expected missing-Hips assertion.
- Validator now enumerates each BONE_MAP source/target pair; regression asserts exactly the 30 finger binds are present and Hips is absent.
- Status: NOT VERIFIED. No CI or local GUT run started for this correction.


## QA-CHAR-042 — Zero-duration source animation preflight regression
- CI run 51826612481: 401/402 tests passed; only the zero-duration source clip assertion remained failing.
- Replaced the populated animation fixture with a trackless Animation at length 0.0. The regression now verifies the zero value before registration, the add_animation() return code, retained resource identity, and the registered resource's duration before checking the validator.
- Status: NOT VERIFIED. No Godot 4.7.2/GUT run, build, export, or CI was started for this correction.


## QA-CHAR-043 — Non-finite source animation duration preflight
- Run 51828158702 exposed that Godot 4.7.2 clamps Animation.length=0.0 to 0.001. The test now assigns INF to exercise the production validator's non-finite-duration rejection, restores the required valid clip after the negative case, and cleans up AnimationPlayer.
- Status: FIXED IN TEST SOURCE — NOT VERIFIED. No post-fix GUT/CI run.

## QA-CHAR-044 — Far-LOD head orientation reference space
- Run 51828158702 reported 9.583 degrees against the 3-degree threshold.
- Corrected the test's expected rig-space up vector to include the actual Skeleton3D-to-rig transform rather than assuming a model-only PI rotation.
- Status: FIXED IN TEST SOURCE — NOT VERIFIED. No post-fix GUT/CI run.


## QA-CHAR-045 — Visible body fallback when animation setup is unavailable
- Regression coverage added: tier fallback order and the readiness contract for a valid visible skinned body with no AnimationTree/HoldWeapon.
- Production behavior: MeshyRig now keeps the skinned model visible and ready if animation retargeting or animation/modifier initialization fails; such a body remains static rather than being hidden.
- Source commit: 0ed2275a79d21c401bb0db780b577fdbf3c88322.
- NOT VERIFIED: no Godot parser/GUT, Android runtime, visual test, build, export, or CI was run after this change. Device-side appearance remains pending; Phase 2 is not complete.



## QA-CHAR-046 — Core animation resource bake preflight
- New build step runs after Godot project import and before Android/desktop/web export. It must build each of Sentinel, Vanguard, Operative and Spacer; require AnimationTree and HoldWeapon; validate all runtime clips, Mantle metadata and grip; and save each library to its existing `*_anims.res` path. A failure exits non-zero and blocks export.
- Added unit assertion locking the measured 15 m / 30 m remote-character animation LOD thresholds.
- NOT VERIFIED: the new bake script has not been run by Godot 4.7.2; no CI/GUT/build/export or Android runtime test was run in this turn. Device FPS, locomotion, first-person arms and weapon pose remain pending.

- Pre-export bake gate also validates directional locomotion clips, two-arm IK readiness, Pulse Rifle attachment and first-person arm extraction. Commit 0f672d099532fedb05a250f9bcab20f32bac29d3. NOT VERIFIED until executed by Godot 4.7.2.


## QA-CHAR-047 — @tool weapon model detail lookup
- Source change: replace compile-time `Settings.video("detail")` access in `presentation/weapon_models.gd` with a guarded runtime `SceneTree` lookup and High fallback. Commit `dea8e594faa761dd24f3ef10aacfb273087244a5`.
- Required next check: rerun CI; confirm bake script compiles, validates and saves all four core animation libraries, then confirm Android/Desktop exports proceed. Do not treat the previous passing Unit tests as bake validation.
- Status: NOT VERIFIED — no post-fix CI rerun or APK/device test.


## QA-CHAR-048 — Far-LOD head leveling regression
- Source correction: `_level_head()` now runs after scheduled far-LOD animation and after near-LOD arm IK. Commit `356ec08ed9c6988d92fb5664dcc6770d906b0606`.
- NOT VERIFIED: the correction has not been run through Godot/GUT/CI. Await user-triggered CI before claiming the regression test passes. No APK was produced by run #128.

## QA-CHAR-049 — Far-LOD head global-pose refresh follow-up
- CI run `51911709211` (#132): 404/405 tests passed; `test_far_detail_keeps_weapon_in_hand` still failed at 9.583° versus <3°. Android/Desktop/Release jobs were skipped, so no APK exists from this run.
- Follow-up source fix: `ArmoredRig._level_head()` now calls `force_update_bone_child_transform(_b_head)` after setting the head rotation, refreshing the head and descendants before global-pose consumers read them. Commit `eadb051e428d9bbb19638cafefc39dad19f6fe50`.
- Status: NOT VERIFIED. Required: user-triggered CI on the current branch; confirm the same test passes, then confirm bake and Android export complete. Do not install any APK from run #132.


## QA-CHAR-050 — Diagnostic capture for persistent far-LOD head angle
- CI #137 (`51914020687`): 404/405 tests passed; same far-LOD head-angle result 9.5832745° (expected <3°). Android/Desktop/Release skipped; no APK.
- The previous head transform refresh did not affect the result. Added test-only diagnostic output for pose/rest vectors, local and global bases, parent basis, cached rest, aim twist/pitch, AnimationTree active state, IK and animation delta. Assertion remains <3°.
- Commit: `54843b4c6d5d1d46534961d861a462dc09e0c1a0`. NOT VERIFIED: diagnostics have not yet been executed. Next required evidence is the emitted `FAR_HEAD_DIAGNOSTIC` line.

## QA-CHAR-051 — Verify head pose in final SkeletonModifier3D output
- CI #141 (`51918461552`): 404/405 passed; far-LOD head angle remained 9.5832745° vs <3°. No Android/Desktop/Release jobs ran and no APK was produced.
- Corrected the rest-space conversion in `ArmoredRig._level_head()` (source commit `c02d8b8c59b92be2af483961025256507041997e`). Test now samples the final pose from `modification_processed`, verifies the modifier ran, and includes numerical pose diagnostics on failure (test commit `49f6e8b9d1f16c8e66d9ecc6c1d03e4211b0a84d`).
- Status: NOT VERIFIED. No Godot executable available locally; no CI was triggered. Required next evidence: same test passes, then bake all four core rigs and complete Android export. Device visual/performance verification remains separate.

### QA-CHAR-054 status update — 2026-12-26T12:37:16+03:00
- Structural audit: PASS (source/resource structure only). Four uploaded GLBs match repository LFS object hashes; four existing finger Skin resources each declare 54 binds and contain all 30 finger bind names.
- Code coverage found: finger parent hierarchy and Skin validation; hand-local curl axis conversion; stable parent-frame capture; curl idempotence across view changes; first-person mantle opens/restores finger rests.
- NOT RUN: Godot test execution, neutral-pose comparison, per-finger bend preview, rifle pistol-grip/support-hand visual fit, clipping/tearing inspection, Android device validation.
- QA status remains OPEN until visual/runtime checks pass on Sentinel, Vanguard, Operative and Spacer.


## QA-CHAR-054 — Finger generator fail-closed guard follow-up (2026-12-26T12:39+03:00)
- Source review confirms empty finger-height slices can no longer produce a fabricated finite joint location; the existing chain validation rejects the resulting non-finite chain before any resource save.
- Source review confirms thumb-root fitting now aborts when fewer than three supporting vertices are found.
- Static source acceptance: PASS.
- NOT RUN: Godot 4.7.2 parser, generator execution for all four core characters, resource output diff, GUT/unit tests, neutral/low-ready/pistol-grip/support-wrap visual inspection, mesh clipping/tearing, Android device validation.
- QA remains OPEN. Do not regenerate or replace existing `*_fingers_mesh.res`, `*_fingers_skin.tres`, or baked animation resources until a Godot-capable validation pass is available.


## QA-CHAR-053 — Trigger-safe right index pose follow-up (2026-12-26T12:39+03:00)
- Source assertion added: `MeshyRig.GRIP_CURL["Index"] == [0, 0, 0]`; middle finger remains curled.
- Source/test commits: `a74dbd7b7469e347771f585542d46b89db7b953a`, `27b653a24209e61c8fa8b878d16bfa4dbae10fe7`.
- NOT RUN: Godot/GUT, front/side/back screenshots, trigger-guard clearance, grip alignment and all-four-character visual review. QA remains OPEN.

## QA-CHAR-052 — Backward locomotion decision follow-up (2026-12-26T12:39+03:00)
- Static trace confirms non-AIM backward input rotates `body_yaw` toward movement; AIM locks body yaw to view, enabling the `Jog_Back` blend-space region.
- No behavior changed. Waiting for the user's choice on non-AIM backpedal facing policy before editing `sim/player_movement.gd` or presentation blending.
- Runtime animation and body/upper-body coordination remain NOT VERIFIED.


## QA-CHAR-052 — View-facing directional locomotion (2026-12-26T12:51:16+03:00)
- Source implementation: active directional input keeps `body_yaw` aligned to `s.yaw` with or without AIM; stationary non-AIM preserves body yaw; stationary AIM aligns it; slide remains momentum-facing.
- Expected: backward input selects backpedal while torso/head remain view-facing; left/right input selects strafe without whole-body turn; forward input remains forward gait.
- Regression checks required: idle free-look, AIM idle, forward/back/left/right/diagonal at walk and sprint where permitted, slide start/end, mantle entry/exit, deterministic host/client replay.
- NOT RUN: Godot parser, unit/GUT, server/client parity, animation playback, Android device. QA remains OPEN until visual and runtime evidence exists.


## QA-CHAR-054 — Phase 2 character IK / grip regression repair (2026-12-26T17:42:00+03:00)
- Evidence: CI run 51960874166 on ea3217d62ff4d31bb599e7e03b8142b768f4029f: 401/412 passed. Logs show head error ~15–16°, arm fixture validation failures, finger mantle/curl assertion failures, palm/marker mismatches and idle blend residuals.
- Repair commit: 537beb900d63cda45a32022dbdbeeb4dfe2a4bc6. Covers absolute Bone Pose conversion, finger reset-to-rest, 11-slot fixtures, palm-centre/unit calculations, core-four scope and deterministic zero-target blend-out.
- NOT RUN: Godot 4.7.2 parser/GUT, CI, build/export, device or visual tests. No assertion thresholds changed. QA remains OPEN.
- Next: focused test_character_rig.gd, test_first_person_arms.gd and test_weapon_grip.gd; then visual front/side/back and first/third-person checks for Sentinel, Vanguard, Operative and Spacer.


### EVT-20261226-174328-01 — Final source read-back correction
- Read-back of the first repair commit found one remaining forearm IK call still passing the removed local-rest parameter, one synthetic fixture still missing its final hand-rest basis, and one secondary-character loop still present in the weapon matrix. Corrected all three in commit fb98552ccd9fa9158a8b09a7c7786acccdf9b2d9.
- Verified by repository read-back: no old helper signature/call remains; both fixtures now contain the 11th entry; both weapon test loops use MeshyRig.CORE_CHARACTERS; assertion thresholds unchanged. Whitespace scan clean. No runtime tests run.



## QA-CHAR-055 — Support palm contact after reach compensation
- Evidence: CI run 51963184209 completed 411/412 tests; only `test_both_hands_hold_the_weapon` failed. Left palm-to-weapon-line distances were 0.059–0.069 m for the four core characters across six long guns, against the unchanged <0.030 m limit.
- Root cause: reach clamping operated on the wrist target, not the palm target; the palm-centre offset was consequently lost relative to the weapon line.
- Source fix: clamp the palm target and reconstruct the wrist from the transformed palm-to-wrist offset in `presentation/characters/armored_rig.gd`.
- NOT RUN after the fix: Godot parser/GUT, CI, build/export, runtime or visual QA. Keep Phase 2 OPEN until the focused test passes and all four core rigs are visually checked.

### QA-CHAR-055 follow-up — fallback and pistol branch coverage
- Source read-back caught two path-order requirements: preserve the input support target when finger-frame metadata is absent, and capture the pistol's overridden palm target after selecting its pistol-specific offset.
- Corrected both in presentation/characters/armored_rig.gd, commit a910008af91dec04ca09ef141c3700388e798623.
- NOT RUN: Godot parser/GUT, CI, runtime or visual checks. Acceptance threshold remains unchanged.




## QA-CHAR-056 — Shared support-wrist reachable-annulus regression
- Source fix: `presentation/characters/armored_rig.gd`, commit `947a49f054be9a1011c1ab9d3d642515a47d1081`.
- Covers the third-person `test_both_hands_hold_the_weapon` palm-to-line failures and first-person `test_first_person_hands_reach_the_weapon` failures for Operative/Spacer on arc_launcher, rail_sniper and scatter_gun.
- The helper now evaluates the offset wrist against both the minimum and maximum two-bone reach limits while parameterizing the palm on the weapon line. Existing thresholds remain unchanged.
- NOT RUN after fix: Godot parser/GUT, CI, runtime, visual or device checks. Run the focused `test_weapon_grip.gd` suite once authorized; Phase 2 remains OPEN until it passes and all four core rigs receive visual acceptance.


| 2026-12-26 | Phase 2 follow-up, CI #205 full-log review | Run 51966998103 / job 160672959352: 364/365 tests passed; one function failed with 24 third-person left-palm contact assertions (0.0646–0.0685 m vs <0.030 m). First-person grip test passed. The same log exposed a parse-failed and ignored `test_character_rig.gd` script, two missing-translation startup errors, stale baked-animation cache warnings, GUT child/orphan warnings, one deprecated wait helper, and renderer/ObjectDB cleanup leaks. Test fixture and stale translation setting were corrected in commits 9d164a6 and 06fd9f0; grip diagnostics were added in 876edd3/252fc41. No post-change run yet. | GitHub Actions / Godot 4.7.2 | FAILED — THIRD-PERSON GRIP; FOLLOW-UP FIXES NOT VERIFIED | [Run 205](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51966998103) |


| 2026-12-26 | Grip diagnostic static review | Read-back aligned the test-only support target offset with production's orthonormalized weapon basis; commit 67bdcbb. This is not a runtime or test result. | Repository source read-back | STATIC REVIEW — PASS; GUT NOT RUN | `tests/unit/test_weapon_grip.gd` |


| 2026-12-26 | Phase 2 CI #206 review | Run 51968905104 / job 160679021949: 405/412 passed, seven failed functions. Six UI/match-related failures were repeated String formatting errors caused by disabled generated English CSV translation; one grip test failed from diagnostic index 3 on a three-element arm chain. Restored translation import setting (6c18d08) and corrected test diagnostic index (4c9ca5a). Third-person palm contact assertion was not reached. | GitHub Actions / Godot 4.7.2 | FAILED — FOLLOW-UP FIXES COMMITTED, NOT VERIFIED | [Run 206](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51968905104) |


| 2026-12-26 | Phase 2 CI #223 review | Run `51983906882` / job `160726464675`, tested SHA `7dd34258d6aa319d58539e15acdfc698558fb8a4`: 411/412 passed; one failing function with 24 third-person palm-contact assertions (0.0646–0.0685 m vs <0.030 m). Android/Desktop/Release skipped. Added test-only hand-basis and palm-vector instrumentation in `476a8ab`; no post-instrumentation run available. | GitHub Actions / Godot 4.7.2 | FAILED — E3M8KQ4 OPEN; INSTRUMENTATION NOT VERIFIED | [Run 223](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51983906882) |

| 2026-12-26 | CI #228 / modifier-pose sampling correction | Run `51986330472` / job `160734169668`: 411/412 passed; one failing function with 24 third-person palm-contact assertions (0.0646–0.0685 m vs <0.030 m). Corrected the test to sample `get_bone_global_pose()` during `HoldWeapon.modification_processed`, and added a sample-count guard. Production IK and thresholds unchanged. | GitHub Actions / Godot 4.7.2 | TEST HARNESS CORRECTION COMMITTED — CI PENDING | [Run 228](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51986330472) |

| 2026-12-26 | CI #230 / grip test measurement review | Run `51987524987` / job `160737953259`: 411/412 passed; 24 third-person palm-contact assertions remained failed. Modifier-window callback did not change palm distances. Review found hand/shoulder basis diagnostics were still read outside the callback; corrected them to use captured modifier-window snapshots and compare requested versus actual local/global basis. | GitHub Actions / Godot 4.7.2 | DIAGNOSTIC CORRECTION COMMITTED — CI PENDING | [Run 230](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51987524987) |

| 2026-12-26 | CI #231 / weapon-grip test collection failure | Run `51988358522` / job `160740580462`: workflow concluded success, but GUT reported 70 scripts / 408 tests and ignored `test_weapon_grip.gd` after a parse error at line 107. Therefore 408/408 is NOT a valid full-suite pass. Corrected doubled-backslash line continuations; rerun must prove the test file was loaded. | GitHub Actions / Godot 4.7.2 | FAILED — TEST FILE IGNORED; PARSER CORRECTION PENDING CI | [Run 231](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51988358522) |

| 2026-12-26 | CI #232 / mixed skeleton units in palm measurement | Run `51989020990` / job `160742685135`: 71 scripts / 412 tests, 411 passing; only the 24 palm assertions failed. Corrected diagnostics: requested-vs-actual hand basis <=0.04°, local basis <=0.00°; wrist error <=0.028 m. Root cause was applying metre-converted palm offset to a skeleton-local bone transform, under-scaling the measured palm by ~100x. Test now uses skeleton units for bone transforms and metres for reach math. | GitHub Actions / Godot 4.7.2 | ROOT CAUSE IDENTIFIED; TEST CORRECTION COMMITTED — CI PENDING | [Run 232](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51989020990) |

| 2026-12-26 | CI #233 / E3M8KQ4 corrected palm measurement | Run `51989728079` / job `160744920738`, tested SHA `bcc0301f10307ec44e4a7098af7855dbe11b7a97`: 71 scripts / 412 tests / 412 passing. Confirmed `test_weapon_grip.gd` loaded and `test_both_hands_hold_the_weapon` executed; no parse errors or failing tests. The assertion now uses skeleton-unit offsets for bone-local palm transforms and metre offsets for rig-space reach. No production IK or threshold change. | GitHub Actions / Godot 4.7.2 | VERIFIED — 412/412; E3M8KQ4 CLOSED FOR AUTOMATED REGRESSION; VISUAL QA NOT VERIFIED | [Run 233](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51989728079) |


## 2026-12-27T00:23:36+03:00 — Main-menu hero pose and rotation regression
- **E64VX11 / QA-CHAR-054:** the selected home-screen hero was lowered into the floor because the display-pose modifier reset listed bone rotations to `Quaternion.IDENTITY` and moved root `Hips` to `Vector3.ZERO`. Restored each bone's authored rest rotation and the Hips rest position. This reverses the exact regression introduced by commit `3e4fdfea0bdb43158dabb5f78bb5ea95fa15bdee`, which replaced authored rest rotations with identity and the root Hips rest position with zero. `ui/main_menu/main_menu.gd` enables `display_pose` for the home-screen hero; this is the Home preview path, not the gameplay Lobby scene. No mesh, skin, animation asset, or gameplay physics changed.
- **E64VX12 / QA-CHAR-055:** the home hero drag handler accepted only `InputEventMouseMotion`; it now also consumes `InputEventScreenDrag`, preserving mouse rotation and enabling direct touchscreen rotation.
- Regression test: `tests/unit/test_character_display_pose.gd` checks that a non-identity root Hips rest rotation and 0.94 m rest height survive the display-pose reset.
- Source status: STATIC SOURCE FIX COMMITTED; Godot parser/GUT, Android touch runtime, and rendered front/side/back visual verification remain NOT VERIFIED. Do not close either issue until runtime review.
- Scope: home-screen hero preview only; no Lobby scene, boot flow, match movement, original assets, or character source assets changed.
- Event: EVT-20261227-002336-01.


## QA-ONLINE-DATA-001 — Hybrid local/cloud persistence acceptance
- Verify local profile load/save, backup recovery, corruption handling and existing offline/LAN progression remain unchanged.
- Verify account registration/linking and cloud profile fetch on Android ARM64, Windows x86_64 and Linux x86_64.
- Verify a second device restores cloud-owned inventory, currency, XP and ranked profile without trusting local cache values.
- Verify unauthorized client writes to XP, currency, inventory and ranked statistics are rejected.
- Verify match results are accepted only from a registered dedicated server and remain idempotent under retries/replay.
- Verify primary-database transaction atomicity for wallet + inventory + progression; analytics outbox retries must not duplicate rewards.
- Simulate provider unavailability and quota boundaries. Confirm local/offline play remains available, cloud-only actions fail safely and unconfirmed rewards are not shown as permanent.
- Verify database export, backup restore, migration rollback, account export/deletion and provider migration.
- Status: PARTIALLY VERIFIED — Supabase schema and Auth bootstrap exist; local/offline regression, client API and platform integration remain NOT RUN.


## QA-SUPABASE-PLAYER-001 — Initial player database security
- Verify anonymous users cannot select or write any player table.
- Verify authenticated users can select only their own rows in all six tables.
- Verify the Auth trigger creates each new user's profile, progression and wallet rows atomically; clients cannot insert profiles directly.
- Verify authenticated users can update only their own display_name; they cannot set avatar_key or alter identity ownership.
- Verify authenticated users cannot mutate XP, level, rating, currency, wallet ledger, inventory or match results.
- Verify trusted backend can create account bootstrap rows and atomically apply validated match rewards.
- Verify duplicate idempotency keys cannot double-grant currency/rewards.
- Verify Auth user deletion cascades only that user's player data.
- Verify account export/deletion, backup restore, quota exhaustion, pause/restore and Android/Windows/Linux client flows.
- Status: PARTIALLY VERIFIED — two synthetic Auth identities in rollback-only SQL transactions verified bootstrap, display-name fallback, two-account RLS isolation, own-name update and privilege boundaries. The committed combined bootstrap regression script was adjusted after a private-schema lookup error but has NOT been rerun. The separate `supabase/tests/ionfall_auth_privileges.sql` catalog query was executed and its expected privilege matrix was confirmed. No real Auth REST signup or Godot client integration test.


## QA-SUPABASE-CLIENT-001 — Godot Auth and cloud profile client
- Verify configuration loads only a valid HTTPS project URL and an `sb_publishable_...` key.
- Verify signup with email confirmation enabled and disabled; invalid/duplicate email and weak password errors are surfaced without logging credentials.
- Verify sign-in, refresh-token rotation, local-scope logout and expired/invalid refresh behavior.
- Verify player snapshot returns only the signed-in account's profile, progression, wallet, inventory, match summaries and ledger.
- Verify profile display-name update succeeds while avatar_key, user_id, XP, rating, currency, inventory and match-result writes remain impossible from the client.
- Verify missing credentials disable cloud functions without affecting offline/LAN gameplay.
- Verify Android ARM64, Windows x86_64, Linux x86_64 and Web CORS/HTTPS behavior.
- Verify process restart requires sign-in until secure token storage is implemented.
- Status: NOT RUN — source added only; Godot parser/GUT and platform runtime unavailable in this session.


## QA-SUPABASE-ACCOUNT-UI-001 — Main-menu account interface
- Verify the account panel opens from the main menu and closes with its close control and Escape/Android Back.
- Verify missing credentials show a clear unavailable state and disable account actions without affecting offline/LAN play.
- Verify signup with email confirmation enabled and disabled; confirmation-required signup must return to sign-in without assuming an authenticated session.
- Verify sign-in, cloud snapshot display, display-name update and local-scope sign-out.
- Verify passwords are masked and cleared after submission, panel close and mode changes; inputs are locked during requests; no password or session token is written to disk or logs.
- Verify cloud snapshot rows remain scoped to the authenticated user and the client cannot modify XP, ranked rating, wallet, inventory or match results.
- Verify Android ARM64 touch/keyboard/safe-area behavior, Windows/Linux desktop input and Web HTTPS/CORS behavior.
- Verify process restart requires re-authentication while secure cross-platform token storage is not implemented; verify offline/LAN remains usable when the provider is unavailable.
- Status: NOT RUN — source added and read back; Godot parser/import, GUT, live Auth, runtime and platform/device validation pending.


## QA-SUPABASE-CI-001 — Client credential generation and export injection
- Verify the helper rejects a missing key, wrong prefix, whitespace and control characters without printing the supplied value.
- Verify the generated config contains only the fixed HTTPS project URL and the `sb_publishable_` key, is written with mode `0600`, and is not tracked by Git.
- Verify desktop/Linux, Windows, Web and Android export jobs generate the config from `${{ secrets.SUPABASE_PUBLISHABLE_KEY }}` only; dedicated-server export must remain credential-free.
- Verify logs and uploaded artifacts do not contain a standalone secret/config file; the publishable key is expected to be embedded in client exports by design.
- Verify builds fail closed when the repository secret is absent or malformed.
- Status: PARTIALLY VERIFIED — 4/4 helper unit tests passed in an isolated local run of the current source/test contents. GitHub Actions workflow/export remains NOT RUN; repository secret is not yet configured.
