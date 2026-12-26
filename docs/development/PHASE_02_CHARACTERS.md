# Phase 2 — Realistic Characters

**Phase status:** IN PROGRESS  
**Last updated:** 2026-12-26T21:33:20+03:00  
**Working branch:** `fix/phase-2-test-failures`

## Objective
Improve the existing character presentation, movement-facing behavior, materials, retargeting, skeleton pose handling, and weapon-hand integration while preserving existing gameplay and assets.

## Completed source changes (source-integrated; not runtime-verified)
The following work is present in the retained Stage 2 integration branch. "Completed" means implemented and recorded in source, not proven by Godot execution or visual QA.

1. **Body facing and movement presentation:** separated body-facing yaw from view/aim yaw; added upper-body aim alignment, replicated body yaw, remote shortest-angle interpolation, slide facing from momentum, and complete directional gait-library population.
2. **Character materials and resource loading:** moved the active Low-tier Meshy path to shared PBR shading; corrected Low/Medium material preload dependencies and included the High mesh required by first-person arm extraction.
3. **Core-four skeleton and Skin safeguards:** added source/target mapped-bone and direct-parent topology validation, finite/non-singular rest/bind checks, mapped body-bind completeness, all 30 finger-bind checks, and setup guards. Scope is Sentinel, Vanguard, Operative, Spacer only.
4. **Retarget and animation-library integrity:** validates required clips, animation durations, mapped track paths, duplicate tracks, key counts, key times and values, pelvis position data, grip metadata, in-memory cache reuse, and baked-library structure. Both main UAL and external Mantle retargeting use full orthonormal rest-frame correction. Current source constants are RETARGET_CACHE_VERSION=3 and MANTLE_CACHE_VERSION=2.
5. **Dedicated Mantle animation:** added the CC0 Quaternius UAL2 SafetyVault source, integrated the Mantle clip for Sentinel, Vanguard, Operative and Spacer, aligned playback to the existing 18-tick mantle simulation, and integrated third-person weapon/arm handling plus first-person arm-only playback and finger release/recovery. This supersedes the earlier interim air-pose-only implementation. Source provenance is in ANIMATION_ASSET_SOURCES.md.
6. **Rig lifecycle and first-person extraction:** added a core-rig readiness contract, atomic setup rollback, safe first-person arm-mesh preflight, body-mesh restoration on extraction failure, and guards for presentation callbacks after setup failure.
7. **Weapon markers, grip and arm IK:** added recursive unique Muzzle/Grip/Support marker validation, root-local marker transforms, transactional weapon/viewmodel replacement, cached marker references, empty-hand reset, one-time IK chain validation, and parent-transform refresh during same-pass IK. Support-wrist reach now uses the actual Grip marker.
8. **First-/third-person handoff:** centralized effective view-mode ownership after scope blending; suppresses hidden first-person posing in third person; routes local third-person recoil, muzzle flash and tracer to the visible body weapon; preserves the touch view-mode selected state.
9. **Finger pose stability:** snapshots original finger rests, restores before curl, computes per-joint axes in parent rest frames, snapshots parent frames before mutation, and releases fingers during first-person Mantle before restoring weapon curls.
10. **Bake-tool and diagnostics hardening:** hardened Meshy finger/animation bake and native mesh-bake preflight/failure handling; added a read-only retarget diagnostic for the UAL source, Mantle source, core rigs and baked animation libraries.
11. **Regression source:** added/expanded unit-test source for the above contracts, including the four core characters and all seven weapon definitions. These tests are authored but have not been executed.

See FIX_REGISTER.md for exact fix IDs, files and source commits; ISSUE_HISTORY.md for immutable event records.

## Open engineering work and validation boundary
- **Imported Godot data remains unverified:** imported Skeleton3D parent indices/rest transforms, imported UAL/Mantle skeletons, and actual imported animation track paths have not been inspected in Godot 4.7.2.
- **Baked resources are not regenerated:** the checked-in core-four baked AnimationLibraries have not been rebuilt and reloaded against retarget version 3 and Mantle cache version 2. The read-only diagnostic is authored but has not been executed.
- **Tests have not run:** no Godot parser, GUT/unit test, import, retarget bake, runtime, build, export, CI, or device check was performed for this batch.
- **Visual acceptance remains pending:** A/T-pose alignment, all-direction locomotion, body turning/aim, FP↔TP transitions, weapon grip/support-hand contact, clipping, Mantle pose/timing and respawn behavior require real-scene review.
- **Platform QA remains deferred to Phase 11** as agreed. No performance/FPS claims are made.
- The legacy Mixamo user-cache work tracked by E77DJ13 remains outside the core-four Stage 2 scope; do not modify or delete secondary-character caches in this phase.
- Preserve original meshes, textures, animation sources and user assets. Do not change gameplay movement, Lobby scenes or boot flow as part of this documentation reconciliation.

## UAL Source Track Integrity Follow-up (2026-12-25)
- Static review found that _retarget_to() resolved mapped source bones from track subnames but did not check that each mapped track targeted the actual UAL Skeleton3D node path. The read-only diagnostic had a path check, but runtime retargeting did not share it.
- Added a shared preflight validator for mapped node paths, duplicate mapped rotations, duplicate pelvis position tracks, key counts, finite/in-range key times, valid rotation keys, finite pelvis position keys, and at least one mapped rotation track per required clip. Omitted static-bone tracks remain valid and fall back to rest pose.
- _retarget_to() now resolves AnimationPlayer.root_node and passes the expected relative Skeleton3D path. The read-only diagnostic invokes the same validator.
- Regression source covers valid partial tracks, no mapped rotations, wrong target path, duplicate rotations/position, missing clip, zero duration, null player, zero quaternion, non-finite pelvis position, and out-of-range key time.
- Evidence: E91QP26, EVT-20261225-153425-01, FIX-CHAR-026, QA-CHAR-038.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/tests/import/retarget/runtime/visual checks were run; no assets changed.

## Validation boundary
No tests, builds, exports, CI jobs, or target-device visual checks were run for the work recorded here. All listed changes remain **NOT VERIFIED** at runtime. Static review and commit existence do not establish visual correctness.

## Exit criteria
Phase 2 is not complete until:
- Skeleton maps and rest poses are checked for Sentinel, Vanguard, Operative, and Spacer.
- Retargeted baked animation resources are reliable for the four core characters; legacy Mixamo user-cache versioning `E77DJ13` is explicitly deferred outside this scope.
- Focused tests for the four core characters pass in the Godot 4.7.2 environment.
- In-game visual review confirms turning, locomotion, weapon aim, hand grips, and first-/third-person poses.
- Remaining defects and platform limitations are recorded.
- User explicitly approves transition to Phase 3.

## Latest Skeleton Resource Review (2026-12-25)
- Static parsing of the eight saved character `Skin` text resources found all 22 mapped body-bone bind names after the documented Mixamo renames. Every saved bind-pose transform parsed as finite and non-singular; mapped rest-segment lengths derived from inverse bind transforms were non-zero. Derived pelvis heights were within 0.8013–1.0965 resource units.
- This does not validate direct `Skeleton3D` parent-child topology, imported scene rest transforms, or the animation source skeleton. The source GLBs and Universal Animation Library GLB are Git LFS pointers in the repository view available here; imported `.godot` scenes and a Godot executable are unavailable in this environment.
- Evidence: `E91QP26`, event `EVT-20261225-134442-01`. No runtime tests or asset modifications were performed.

## Character Scope Confirmation
- Continue Phase 2 only on `Sentinel`, `Vanguard`, `Operative`, and `Spacer`.
- `Soldier`, `Medic`, `Police`, and `Hacker` are secondary and planned for later removal. Do not spend additional character audit/fix effort on them, and do not delete their assets or code now.
- This is a work-scope decision only; the current `CharacterRig.SELECTABLE` list remains unchanged until a separately approved cleanup task.
- Decision event: `EVT-20261225-134641-01`.

## Core Four Resource Review (2026-12-25)
- Scope is Sentinel, Vanguard, Operative, Spacer only. No further audit effort is allocated to Soldier, Medic, Police, or Hacker; no assets are deleted.
- Their four `*_fingers_skin.tres` resources each contain 54 binds (24 body + 30 finger). All 30 expected finger bones are present in parent-before-child bind order; all derived finger-chain segments are finite and non-degenerate.
- Their four `.glb.import` files agree on scene importer v1, root scale 1.0, named skins enabled, and animation import at 30 FPS.
- Source `.glb`, `_rig.scn`, `_anims.res`, and UAL source files are Git LFS pointers in the available GitHub view; generated `.godot/imported` scenes are not tracked. Imported skeleton topology, runtime rest transforms, and retarget appearance remain NOT VERIFIED.
- Evidence: `E91QP26`, event `EVT-20261225-134821-01`. No source, scene, or asset changes; no tests/build/CI run.

## Animation Library Validation Review (2026-12-25)
- Found that runtime cache/baked-resource acceptance checked only the resource type and `grip` metadata type, not the required clips consumed by `ArmoredRig._build_tree()` or whether the grip transform was finite and non-singular.
- `MeshyRig._animation_library_errors()` now validates every `ArmoredRig.CLIPS` entry and the `grip` transform. Invalid cached/baked libraries are rejected with a reason; generated libraries are rejected before being returned or saved when incomplete. Cache-save errors now emit a warning.
- Meshy rig-specific unit loops now target the four core characters only; `CharacterRig.SELECTABLE` and shipped character content remain unchanged.
- Evidence: `E82KM41`, event `EVT-20261225-135126-01`. Source changes are NOT VERIFIED: no tests, build, import, or runtime visual checks were run.

## Core Four Hand Frame Static Review (2026-12-25)
- Recomputed `_hand_frame()` inputs from the four core characters' inverse-bind-derived finger positions. Both hands on all four characters have valid normalized finger/thumb axes, orthogonal projected directions, unit palm normals, and non-degenerate curl axes.
- This is evidence about saved Skin bind-resource geometry only; imported Skeleton3D hierarchy, runtime transforms, and visible grip poses remain NOT VERIFIED.
- Evidence: `E51PW90` / `E64VX08`, event `EVT-20261225-135218-01`. No code/assets changed; no tests/build/import/visual checks run.

## Remote Player Body-Facing Interpolation (2026-12-25)
- Static review found `NetEntity` carried `body_yaw` end-to-end, but `RemoteInterpolator.sample()` omitted it from interpolation. Remote `PlayerVisual` therefore received the newer body yaw directly while view yaw and position were interpolated.
- Added shortest-angle interpolation for `body_yaw` and regression coverage for midpoint and +/- PI wrap.
- Issue `E26TR90`, event `EVT-20261225-135521-01`, fix `FIX-CHAR-010`.
- Source changes are NOT VERIFIED: the tests and live multiplayer visuals have not been run. No simulation rules, wire format, character assets, weapons, Lobby scenes, or boot flow changed.


## Slide Body-Facing Momentum Correction (2026-12-25)
- Static call-path review found that `body_yaw` followed the current movement wish during `Move.SLIDE`, although slide velocity is momentum-driven and does not use that wish for horizontal acceleration.
- Updated `PlayerMovement.step()` to face horizontal slide velocity unless the player is aiming; existing turn-rate cap and slide physics remain unchanged.
- Added `test_slide_body_facing_uses_momentum_not_reversed_input` in `tests/unit/test_movement.gd`.
- Issue E43JM72; event EVT-20261225-135812-01; fix FIX-CHAR-011. Source change is NOT VERIFIED; test and runtime visual check have not been run.


## Directional Gait Library Completeness (2026-12-25)
- Found a partial-library guard bug: `Strafe_Left` alone previously caused the directional gait generator to skip all remaining clips.
- The generator now checks all six clips, adds only missing entries, and checks resource-add errors. Regression coverage checks partial and complete libraries; the core-four rig setup test asserts all six clips exist.
- Issue E74QK20; event EVT-20261225-140025-01; fix FIX-CHAR-012. NOT VERIFIED; tests and runtime visuals not run.

## Movement Animation Transition Review (2026-12-25)
- Static review of `ArmoredRig.animate()` found that `Move.MANTLE` fell through to the default `ground` transition, so the character could play ground locomotion during a mantle movement.
- Added `_animation_state_for()` to map `AIR` and `MANTLE` to `air`, `SLIDE` to `crouch`, and grounded stance to `ground` / `crouch`. The mantle mapping is an interim fallback because the required clip set has no dedicated mantle clip.
- Added `test_animation_transition_maps_all_movement_states`.
- Issue E3M8KQ1; event EVT-20261225-140822-01; fix FIX-CHAR-013. Source and test are NOT VERIFIED; no Godot runtime is installed in the current work environment.


## User-Supplied Core GLB Review and Runtime Guards (2026-12-25)
- Inspected the four attached binary GLBs directly. All four contain 24 body joints with identical direct parent hierarchy. The mapped spine, neck/head, shoulder/arm, and leg chains match the expected target map; the clavicles branch from the chest as expected.
- Each checked-in core *_fingers_skin.tres resource contains 54 named binds: 24 body binds plus 30 finger/thumb binds. All expected 30 finger names exist for both hands in Sentinel, Vanguard, Operative, and Spacer; the bind list is parent-before-child. The earlier chat statement that the characters had no finger bones was incorrect for the runtime setup: the source GLB skeleton has 24 body joints, while the separate Skin resource supplies the 30 extra finger binds and MeshyRig adds them at setup.
- The one-sample animation embedded in each GLB is the rig-check clip, not the game's locomotion source. MeshyRig.setup() removes the source AnimationPlayer and _retarget_to() uses ArmoredRig.ANIM_SOURCE (UAL1_Standard.glb) to generate the runtime animation library. Do not regenerate character animations merely to replace the one-sample GLB clip.
- Added direct-parent validation for mapped target bones based on the observed four GLB hierarchies. Added runtime guards for rig scene / Skeleton3D / mesh counts and finger Skin bind names, parent ordering, duplicate names, and finite non-singular bind transforms. Added regression tests. Source commits: df5e110e097c04ce432f256ff1e5abd75bfbed52 and cb37ec651b4c1e827a1dbd4f30bdff5fb647cef3.
- NOT VERIFIED: Godot import, direct imported Skeleton3D rests, UAL source skeleton topology, unit tests, retargeted animation appearance, and in-game weapon/hand poses. No original GLB, Skin, mesh, scene, or baked resource was changed.
- Issues: E91QP26 remains IN PROGRESS; E6F1N92 is FIXED IN SOURCE — NOT VERIFIED. QA-CHAR-009 pending.

- GLTF hierarchy nuance: the raw GLB has a non-joint Armature wrapper above Hips. Armature is outside the 24 skin-joint set; Godot 4.7 constructs Skeleton3D bones from the skeleton's joint nodes and only sets bone parents when the parent belongs to that imported skeleton. Hips is therefore expected to be the Skeleton3D root. This importer interpretation is source-reviewed but not yet verified against the project's actual Godot 4.7.2 imported PackedScenes.

## Retarget Animation Track Integrity (2026-12-25)
- Follow-up static review found `_animation_library_errors()` accepted required clip names even when an `Animation` contained no tracks or keys. This allowed a malformed baked/cached library to pass the resource gate despite being unusable by the retargeted skeleton.
- The validator now requires a finite positive clip duration, one keyed rotation track for each of the 22 mapped target bones, and one keyed pelvis position track. It rejects empty tracks, missing/duplicate/unexpected mapped tracks, unsupported track types, and missing pelvis position data.
- Updated `test_meshy_animation_library_validation_rejects_incomplete_resources` to construct a structurally valid 23-track animation and reject a named empty clip. Commits: `e24b344285e9dc0d10b97a56baa926e2cef86dc8`, `c3eba94cf0ba6d69a7b212a56f020d637d909a0f`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser, unit tests, import, runtime, build, or visual checks were run; no original or baked assets were changed.

## Meshy Setup Failure Atomicity (2026-12-25)
- Static review found `MeshyRig.setup()` attached `_model` before confirming the selected tier mesh, material, and retargeted animation library were available. On a missing resource, it could leave an incomplete model attached to the rig.
- Setup now loads and validates those dependencies before attaching the model. On failure, it frees the unattached model and clears `_model`, `_skeleton`, and the material reference where applicable. Only after preflight succeeds does it assign the mesh/skin/material, attach the model, remove the rig-check AnimationPlayer, and build the AnimationTree.
- Commit: `facb3c7ec098680b4cd665731e31d967bf78e5c7`. Status: FIXED IN SOURCE — NOT VERIFIED. Failure injection and Godot runtime validation remain pending; no assets changed.

## Retarget Animation Track Node-Path Integrity (2026-12-25)
- Static review found the animation validator only inspected the colon-separated bone subname, not the node path portion of each track. A library could therefore have all expected bone names and keys while targeting a different Skeleton3D node path.
- `_animation_library_errors()` now accepts an optional expected rig-relative skeleton path and validates `track_get_path().get_concatenated_names()` against it. `_retarget_to()` supplies the actual `skel_path` for cached, baked, and generated libraries.
- Added a regression assertion accepting `Skeleton3D` and rejecting `Armature/Skeleton3D` for the same fixture. Commits: `d5db7d160eb4d5287628e5dde9cef801627e2879`, `abda72b1a343a47d55cf1397c32b418e4f0f1862`.
- API reference: Godot 4.7 `NodePath` and `Animation` class documentation. Status: FIXED IN SOURCE — NOT VERIFIED; no parser, tests, import, runtime, or visual validation performed.

## Retarget Animation Key Data Integrity (2026-12-25)
- Extended `_animation_library_errors()` to inspect each key, not only track counts. Key times must be finite and lie within the clip duration; rotation keys must be Quaternion values with finite components and non-zero near-unit magnitude; position keys must be finite Vector3 values.
- Added regression coverage by replacing a valid rotation key with a zero-length quaternion and asserting that the library is rejected. Commits: `5dfed0ce760bda56582188997388dd01eaf77796`, `74d3e404bb65677ba7c272a74f425b86860656fc`, `26369b7a82b2cbeff6bdcce984c1d1b81a686993`.
- Godot 4.7 `Animation` key accessors and `Quaternion.is_finite()` / `is_normalized()` API behavior were checked against official documentation. Status: FIXED IN SOURCE — NOT VERIFIED; no parser/tests/import/runtime validation performed.

## Animation Key Failure Regression Coverage (2026-12-25)
- Extended `test_meshy_animation_library_validation_rejects_incomplete_resources` to cover three corrupt-data cases: zero-length rotation quaternion, non-finite pelvis position, and a key time beyond the clip duration.
- Commit: `1bdc0406dc94b9696a8a7dc55c0cec47534de87c`. Status: FIXED IN SOURCE — NOT VERIFIED; test was authored but not run in Godot.

## In-Memory Retarget Cache Revalidation (2026-12-25)
- Static review found `_retarget_to()` returned `_libraries[character]` immediately, bypassing the expected Skeleton3D node-path validation performed for disk caches. This could reuse a process-wide AnimationLibrary after the expected rig-relative skeleton path changed.
- Added `_take_cached_library()` to run the same animation structure/path validator before reuse. Invalid entries are evicted together with `_grips`; valid entries restore the grip Transform3D from the AnimationLibrary metadata to keep the two caches coherent.
- Added `test_meshy_in_memory_animation_cache_revalidates_skeleton_path` for valid reuse, grip metadata restoration, mismatched-path rejection, and eviction. Commits: `8a623cce7eb5571e710e10e80410600c2aa9b5e9`, `bbf685f0c2bf93523d575892365acd1726c3f2d5`, `2e5a6cff1edde1700b5105693f182c5331234212`, `9ecd439a94d870415ff8fcd62e6a5f2cb9ef00ff`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser, tests, import, runtime, or visual checks were run; no assets changed.

## Read-Only Imported Skeleton and UAL Diagnostic (2026-12-25)
- Added `tools/inspect_character_retarget.gd`. It loads the imported `UAL1_Standard.glb` scene, checks the AnimationPlayer root and Skeleton3D track target path, validates required source clip presence and mapped bone tracks, then loads each core Meshy rig scene and checks target mapped parent/rest topology and finger Skin bind structure.
- The tool is read-only: it does not save resources, rewrite GLBs, alter import settings, or modify runtime scenes.
- Run from the project root with Godot 4.7.2 after project import: `godot --headless --path . --script res://tools/inspect_character_retarget.gd`. Exit code 0 means structural checks passed; 1 means at least one required resource or structural check failed. Preserve the complete output for diagnosis.
- Commit: `e33031de473712210db1bdc2e22691bad64ff949`. Status: NOT VERIFIED; no Godot executable or full project checkout is available in the current working environment, and the UAL GLB is still represented by a Git LFS pointer in the connector.


### Diagnostic false-positive guard (2026-12-25)
- Refined `tools/inspect_character_retarget.gd` so its UAL path check applies only to mapped source-bone tracks. Unrelated 3D transform tracks on non-skeleton nodes are ignored; mapped bones still must target the resolved Skeleton3D path.
- This is diagnostic-only and does not change runtime retargeting or any asset.
- NOT VERIFIED: the script has not been parsed or run in Godot 4.7.2. QA-CHAR-016 remains NOT RUN; E91QP26 remains IN PROGRESS.

## Retarget Cache Versioning (2026-12-25)
- Added `MeshyRig.RETARGET_CACHE_VERSION = 2`. Newly generated retarget AnimationLibraries carry integer `retarget_version` metadata; validation rejects unversioned or older resources before reuse.
- Bumped the legacy per-user cache key from `hero_anims_v1` to `hero_anims_v2`. Existing v1 user cache files are left untouched.
- The four core baked `*_anims.res` resources have not been regenerated or overwritten. The existing `tools/rig_meshy_fingers.gd` bake workflow saves the version-stamped library returned by `MeshyRig._retarget_to()`; run it for Sentinel, Vanguard, Operative, and Spacer before final packaging. Explicit `rebake=true` now bypasses the in-memory cache too, preserving the old entry until successful regeneration.
- Issue E77DJ13; fix FIX-CHAR-022; QA-CHAR-017. Status: FIXED IN SOURCE — NOT VERIFIED; no parser/tests/bake/save/reload/runtime checks.


## Read-Only Baked Animation Library Validation (2026-12-25)
- Extended `tools/inspect_character_retarget.gd` to load each core character's checked-in `*_anims.res` and run the same structural validator used by runtime cache acceptance.
- The diagnostic now reports the baked resource path, `retarget_version`, and rig-relative Skeleton3D track path; it fails on missing resources, outdated/unversioned metadata, incomplete clips/keys/grip data, or a mismatched skeleton path.
- This check is read-only. It does not invoke the bake tool, save resources, or modify any model, Skin, animation, or scene asset.
- Godot 4.7.2 `ResourceLoader.exists()` and `load()` APIs are documented for this resource lookup. Source change is NOT VERIFIED; QA-CHAR-018 remains NOT RUN.


## Source Completion Batch — 2026-12-25
- Closed the remaining identified source-side gap in E91QP26: _source_skeleton_errors() now validates each mapped source bone's exact direct parent against PARENT, and requires the mapped pelvis to be a root. Existing chain-segment, finite-rest, and pelvis-height checks remain in place.
- Added test_meshy_source_parent_topology_is_enforced, which deliberately corrupts the UAL left-clavicle parent, verifies rejection, restores the original hierarchy, and frees the temporary source scene.
- Source commit: e4ff2acc53b3528f6f4e60264d4bb8a7f26692af; regression-test commit: 2d0c2e99ebaca9480822eb00e6c32d7a4110d429; branch: phase-2/character-source-hardening.
- Scope remains Sentinel, Vanguard, Operative, and Spacer. No original assets, generated resources, scenes, gameplay, Lobby, or boot files were changed.
- NOT VERIFIED: Godot 4.7.2 parser, test execution, import, diagnostic, retarget bake, and visual checks were not run at this point in the work history. The dedicated Mantle clip was integrated later in the Core-Four Mantle Animation Integration entry below; imported-resource and visual acceptance remain deferred to Phase 11.

## Topology regression coverage update (2026-12-25T15:26:22+03:00)
- Expanded source skeleton topology regression to exercise every mapped direct-parent edge in `MeshyRig.PARENT`, not only the left clavicle.
- Expanded target skeleton topology regression across Sentinel, Vanguard, Operative, and Spacer for every mapped edge; each temporary unparent is restored before continuing.
- QA reference: QA-CHAR-036; issue E91QP26; commit `b6be973a5566237fe2e5ea25d19968e55325fcb7`.
- Status: SOURCE UPDATED — NOT VERIFIED. No Godot parser/tests/import/retarget/runtime/visual checks were run. No assets or scenes changed.

## Retarget source preflight hardening (2026-12-25T15:28:11+03:00)
- _retarget_to() now rejects UAL scenes unless they contain exactly one AnimationPlayer and one Skeleton3D; ambiguous index-zero selection is no longer allowed.
- Added _source_animation_errors() to require every MeshyRig.CLIPS source animation and validate a non-null resource with finite positive duration before frame-count calculation or sampling. Missing clips are no longer silently skipped.
- Added test_meshy_source_animation_preflight_rejects_missing_and_invalid_clips for complete source library, missing required clip, zero-duration clip, and null player.
- Issue E82KM41 / E91QP26; FIX-CHAR-025; QA-CHAR-037. Commits: 567b50dacd1c9ab4cdbca82a5354a67e654c2073, 9e934b372cedba24f8828327d50e016fbc52763c on phase-2/retarget-source-preflight.
- Status: SOURCE UPDATED — NOT VERIFIED. No Godot parser/test/import/retarget/runtime/visual checks run. No assets or scenes changed.


## Core Meshy Skin body-bind completeness (EVT-20261225-154756-01)
- Added a setup preflight requirement for all mapped body-bone Skin binds, in addition to the 30 finger/thumb binds. This prevents a finger-only Skin from passing validation before it is assigned to the full skinned character mesh.
- Added `test_meshy_finger_skin_validation_requires_mapped_body_binds`.
- Source/test commits: 3e333e95714870dbf67c661b8df135469237b88c; d008c6932297bb465b57bb5f43b715d4289e7ec7; branch `phase-2/finger-frame-preflight`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/retarget/runtime/visual checks were run. No assets or scenes changed.


## First-Person Arm Mesh Extraction Preflight (2026-12-25)
- First-person arm extraction now preflights all visible skinned surfaces before mutating the rig. It validates triangle topology, vertex/index bounds, 4/8 influence array lengths, finite normalized-range weights, and Skin bind indices; it accepts both documented integer/float bone-index arrays and Float32/Float64 weight arrays, generates indices for valid non-indexed triangles, and rejects incomplete cuts so the caller can fall back to its next rig. Degenerate shoulder segments are ignored safely.
- Added regression coverage for non-indexed float-bone surfaces, out-of-range bind indices, truncated weights, and zero-length shoulder segments.
- Scope: existing first-person character presentation only. No source assets, GLBs, meshes, skins, animations, gameplay, Lobby, or boot files changed.
- Issue E4P9N31; FIX-CHAR-028; QA-CHAR-024; event EVT-20261225-155600-01. Source commits c372975752355ec132c3d1cfaa5c338253354eea and 6a922a38011736a74b2a6a8ea36e08d93ee27adb; test commit d7b53ded028f18a60d8431064231e0f3c927f935; branch phase-2/first-person-arm-mesh-preflight.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser, GUT tests, import, runtime, build, CI, or visual checks were run. Rollback: revert these three commits on this branch.


## Core-Four Mantle Animation Integration (2026-12-25)
- Added the actual CC0 Quaternius UAL2 `SafetyVault` animation source as `art/animations/sources/ual2_safety_vault_cc0.glb` (721,064 bytes, one extracted clip, original keyframe data preserved). Kept the separately fetched `Soldier_Climb` source unchanged; it was not selected for the short mantle because its `Climb_Top` is a 3.933-second ladder exit.
- Static GLB inspection: UAL1 and UAL2 both contain 65 joints; all 22 mapped body bones have identical rest transforms and direct-parent relationships in the two source files. `SafetyVault` is 23 frames at 30 FPS (0.733333 s), has no root motion, and moves the mapped body through rotation tracks plus pelvis translation. This is raw GLB metadata inspection, not Godot-import verification.
- Added isolated retargeting for the four core characters only: Sentinel, Vanguard, Operative, Spacer. The clip is stored as `Mantle`, validated with a separate `mantle_version` cache contract, and added to the existing animation library. The global retarget cache version was not changed, so secondary character caches are not invalidated.
- AnimationTree now has an optional mantle input. The existing 18-tick mantle duration at 60 Hz is matched by a 2.444444 AnimationNodeTimeScale. Characters without the new clip retain the previous airborne fallback.
- Third-person mantle disables aim/weapon IK overrides, keeps the weapon attached to the animated right hand, and leaves the left arm free for the vault. First-person mantle hides the weapon viewmodel, plays the same clip on the arm-only rig, then restores first-person weapon IK on exit.
- Updated the character bake tool to require the mantle clip for the core four and extended the read-only retarget diagnostic to inspect the mantle source and baked libraries. Added regression tests for the mantle state, clip/version validation, retarget result, and first-person mode transition.
- Asset provenance and license details are recorded in `docs/development/ANIMATION_ASSET_SOURCES.md`.
- No gameplay movement, mantle collision, mantle tick count, Lobby, boot flow, original character meshes, or original source asset bytes were modified.
- Issue E7M4Q29; FIX-CHAR-029; QA-CHAR-025; event EVT-20261225-161708-01. asset e1c4cedc2088b0a91f8a0a71b6068ae8452dc02b; asset-source-doc 6a973b7924c11cc7e8b19be66d4fef31aad7bb44; source c00d26c48e15fec51e26534d82ccdbbc217b3574, 68f5102fa7fabdd308d4ab63c96247055635acef, a7343d212cfd28716e9330347f332d071a2d3eb1, dd0737cb723f2dbe72078e1a3641568d7bb16113, 33b0bc6738b0b4de0484cfcdcaf7a84f472e7e43, 91fc5a4ed18e24d8a61dfa9e52587778e53552bf, a3c826f7483edddb80f8bf802300c50fada9bfd2, de6ad8fbc2b0aa137d8a9962b09706e6bea66c69; bake/diagnostic 113d053b62f4b126fb8b01b5236f26e55b7d49ca, c4cabb3abdd4bea06fe0ff809740fa1deb7cdd8f; tests f37f35807c3f4286871a8beb2e2caab210801891, c5cf99fab2d2e774015b0dbd16d1b4eef47f1977. Branch `phase-2/mantle-animation-integration`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot 4.7.2 import, parser, GUT tests, retarget bake, runtime, visual checks, build, or CI were run. Final QA must verify imported source skeletons, clip track paths, four character retargets, weapon alignment, first-person viewmodel transition, and the 18-tick timing. Rollback: revert the code/test/tool commits on this branch; preserve source assets unless separately approved for removal.


### EVT-20261225-161833-01 — First-person mantle finger pose
- Follow-up: first-person mantle now restores the original finger rest poses while the vault clip is active, then reapplies the right-hand grip and left-hand support curls when IK resumes. Added assertions for open fingers during the mantle and restored curls after exit.
- Follow-up commits: source `4c815c0d79e135373cb03eb816e5f33382f47fda`; test `3994a7ca0d1b74f020f3f91d18ae290b72658f1d`. Event EVT-20261225-161833-01. Status remains FIXED IN SOURCE — NOT VERIFIED; no Godot execution was performed.


## Dead remote character modifier lifecycle (2026-12-25T16:23:16+03:00)
- `PlayerVisual.update_from()` hides dead remote visuals and calls `set_detail(false, 0)`; the rig's weapon modifier was nevertheless kept active unconditionally.
- `ArmoredRig.set_detail()` now sets `HoldWeapon.active = anim_every > 0`. Near, far and off-screen animation rates keep the modifier active so the weapon remains attached; zero-rate dead/inactive state disables it, and the existing respawn detail update re-enables it.
- Added `test_weapon_modifier_pauses_at_zero_animation_detail_and_resumes`.
- Issue E5R8N2L; FIX-CHAR-030; QA-CHAR-026; event EVT-20261225-162316-01. Source e8173a2db1da8dacce2d64fb82181b1fa22065ba; test 352aefe2805f162f39fca8838a5728ee76caa5e6; branch `phase-2/dead-character-modifier-idle`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/runtime/performance/build/CI checks were run. Phase 2 remains IN PROGRESS.

## Low-tier preload correction — 2026-12-25T16:32:56+03:00
- Low-tier match preload now requests the exact `*_albedo_1k.png` used by `make_tier_material()` instead of the unused legacy `*_mat_low.tres`; Medium/High continue to preload their material resources.
- Regression added for Sentinel, Vanguard, Operative and Spacer: `test_tier_preload_paths_match_runtime_materials`.
- Issue E9L2Q4A; FIX-CHAR-031; QA-CHAR-027; EVT-20261225-163256-01. Source `0021892f5ad2ebb918de57efc87a28c8329d536b`; test `ddf9feb926d2825dd4009f9b6663dce0c974043c`. FIXED IN SOURCE — NOT VERIFIED; practical checks remain deferred to Phase 11.


## First-person mesh preload follow-up — 2026-12-25T16:34:53+03:00
- Low/Medium match preloads now include the selected body mesh and the High mesh required by `MeshyRig.make_first_person()`; High tier includes the High mesh only once.
- Regression coverage extended across Sentinel, Vanguard, Operative, Spacer and Low/Medium/High.
- E9L2Q4A; FIX-CHAR-032; QA-CHAR-028; EVT-20261225-163453-01. Source `77eae9abf98dff405a5e7033a307ea18b034f62a`; test `e278e67779eb72207b3b0468ad9d199bab16bcdc`. FIXED IN SOURCE — NOT VERIFIED; practical validation remains deferred to Phase 11.


## Core Meshy rig lifecycle repair — 2026-12-25T16:41:03+03:00
- Root cause: rig setup could fail without communicating readiness; first-person conversion and PlayerVisual consumers still proceeded, allowing null runtime references. First-person extraction also replaced the selected body mesh before confirming the cut could be completed.
- Added an explicit readiness contract and atomic setup rollback for Sentinel, Vanguard, Operative and Spacer. Readiness is committed only after model, Skin, tier resources, retarget library, AnimationTree and HoldWeapon are valid.
- First-person conversion now preflights the High mesh and restores the original body mesh on extraction failure. FirstPersonView checks readiness and uses only a distinct fallback. PlayerVisual and ArmoredRig runtime paths guard failed setup state.
- Added regression tests for uninitialized rig rejection, failed extraction restoration, PlayerVisual callback suppression and all-four readiness.
- E4R7C9P; FIX-CHAR-033; QA-CHAR-029; EVT-20261225-164103-01. Source commits: 553a498a5cc7d366af567a718e4a56aec48c508d, 146c9dfdee223ba6a11b5665e623fe8ff660895f, 236c843b3ac73613b769a1777fb4858793925449, 4759f110d33c6e93a031aa8afd92ca2365e1e83f, ed1611d8c7c5a336106c511dc5aa9ae9c09b8e88, b67be6cb73d254daea6c4c1ceabf5f2aabd1f687, 4dd0f795bff7414734669ffc91c2abb4fa5b05dd. Test commits: 56196a763ddd8af48af5cbce703247da19fcf88f, 6cf0bcc361ed7c42942edcec8de4d715cc6567d8. Branch `phase-2/character-initialization-recovery`.
- FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/retarget/runtime/visual/performance/build/CI checks were run. Phase 2 remains IN PROGRESS.

## Full rest-frame retarget correction — 2026-12-25T16:48:44+03:00
- Static audit traced the core UAL and Mantle retargeters to the same underconstrained correction: a shortest-arc quaternion aligning only the next-bone direction. Axial roll remained unresolved, and the main path propagated the lower-arm correction to the hand because it has no CHAIN child.
- Both paths now use the shared _rest_frame_correction() to align the complete orthonormal source/target rest frames independently for every mapped bone. The v3 retarget cache and v2 Mantle cache contracts prevent older direction-only results from being reused.
- Added the roll-specific regression test_meshy_rest_frame_correction_preserves_bone_roll.
- Issue E2R8V6M; FIX-CHAR-034; QA-CHAR-030; EVT-20261225-164844-01. Source commits 34f7f57e2700da92753bfe9eab515e9fc8a8c62d and 9cde3b8f33671d31d49ef6a6cb0fc42bf69e5298; test commit 7faadc3fe5ff1d3959d4f6561aebbe5aa7b92a99; branch phase-2/full-rest-frame-retargeting.
- FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/retarget bake/runtime/visual/performance/build/CI validation was run. Existing v2 baked resources were left untouched; regeneration and imported-pose verification remain scheduled for Phase 11. Phase 2 remains IN PROGRESS.

## Finger curl coordinate correction — 2026-12-25T16:52:21+03:00
- Static review found the procedural curl axis was calculated in hand space but applied unchanged to all finger joints, despite later joints using rotated parent-local frames. Thumb axes also mixed child-local rest offsets with the hand-space palm normal and were sampled after earlier joints had already been modified.
- The curl now transforms each hand-space bend axis into the current parent rest frame. Thumb segment directions are derived from global rest positions and snapshotted before mutation.
- Added test_meshy_finger_curl_axis_uses_parent_rest_frame. Existing all-four finger Skin and idempotence tests remain.
- Issue E6T3P9Q; FIX-CHAR-035; QA-CHAR-031; EVT-20261225-165221-01. Source commits c5a9a9ded9e1a00c139988b3d1b95eefccfc975c and 952ead6bbf10ccd31d70f7261468cc86f719c21f; test commit 3bbb67c2a68f4cd1ab3836c29cd8695b38491ef; branch phase-2/full-rest-frame-retargeting.
- FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/visual validation was run. Phase 2 remains IN PROGRESS.


## 2026-12-25T16:58:29+03:00 — Finger-chain rest-frame snapshot correction
- Follow-up audit of FIX-CHAR-035 found an incomplete coordinate-frame fix: _axis_in_hand_parent() recomputed the parent's global rest frame inside the mutation loop. Curling proximal joints changes descendant global rest frames, so distal curl axes could still depend on finger iteration order.
- Added _finger_parent_rest_frames() to snapshot all relevant parent frames before any joint mutation, plus _axis_in_rest_frame() to calculate each axis from the immutable snapshot. _curl() now uses the original hand and parent frames for the entire operation.
- Added test_meshy_finger_curl_parent_frames_are_stable_during_mutation. It captures the proximal frame, simulates its curl, and checks that the distal axis remains derived from the original frame rather than the mutated one.
- This is a completion of the same E6T3P9Q root issue, not a duplicate issue. FIX-CHAR-036; QA-CHAR-032; EVT-20261225-165829-01. Source and test changes are on branch phase-2/finger-chain-rest-frame-stability.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/visual checks were run. No GLB, Skin, baked animation, mesh, scene, gameplay, Lobby, or boot assets were modified. Existing v3 retarget and v2 Mantle cache resources remain pending regeneration in Phase 11.


## Weapon grip and arm-IK integrity — 2026-12-25T17:06:07+03:00
- Closed the source-level marker/replacement integrity gap for the four core character presentation path: recursive unique Muzzle/Grip/Support lookup now supports nested weapon subassemblies; malformed marker hierarchies are rejected before they can replace the current weapon.
- Third-person and first-person weapon switching now preserve the last valid weapon if a replacement is invalid. First-person pose lookup uses the same marker resolver.
- Added a preflight for both arm chains, direct parent topology and finite positive rest lengths before running IK.
- Updated the hold-preview tool and added marker/transaction regression coverage.
- Issue E8K4M2R; fix FIX-CHAR-037; QA QA-CHAR-033; event EVT-20261225-170607-01; branch `phase-2/weapon-grip-system-integrity`.
- FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/visual checks were run. Natural pose, clipping and animation behavior still require visual validation in Phase 11. Phase 2 remains IN PROGRESS.


### Source read-back correction — 2026-12-25T17:07:54+03:00
- Corrected doubled trailing continuation characters in the weapon marker and arm-chain guards after source read-back; both files were re-fetched. This is not a parser run or visual verification.
- Event EVT-20261225-170754-01; corrective commits b93a88591fc5322626c4a33dc07b5ab2fded388f and cc355e700667c16e40d09db28db16df4932f8e04. Phase 2 remains IN PROGRESS.


### Cross-weapon and four-character source coverage — 2026-12-25T17:08:44+03:00
- Added regression source for all seven weapon definitions and all four core characters' cached arm IK chains. No Godot tests or runtime checks were run; Phase 2 remains IN PROGRESS pending later validation and visual acceptance.
- Event EVT-20261225-170844-01; test commit 71ffafbe26bef17f3f579525b71a672d25563728.


### Root-local weapon marker transform correction — 2026-12-25T17:10:15+03:00
- Weapon marker validation and grip-shift now compose local transforms up to the weapon root, so they work before candidate attachment to the SceneTree. This follows the Godot 4.7 Node3D global-transform contract. Updated nested-marker and all-weapon regression source accordingly.
- Event EVT-20261225-171015-01; commits 101b5c9b245ae5c5779d206842aa8eaa2c646e54; b186bf759d459a502aa8ad12ad97f90e5cb77cf4; f11efdc98be60d59ef4209e9daa7c560fdd217c6; ca16c154efa7f259c8f946a9441e41e328a8264f. No tests run; Phase 2 remains IN PROGRESS.


### Cached weapon marker references — 2026-12-25T17:11:22+03:00
- Cached Muzzle/Grip/Support references at weapon attach/switch time, removing recursive marker lookup from per-frame IK and muzzle query paths. This follows Godot 4.7 Node.find_children() guidance; no performance measurements or runtime checks were performed.
- Event EVT-20261225-171122-01; commits 9312807402fe0465ce6bec1b7023b7ad618adc0d and 0cf456f11c3364c3701eb267d1b7ff2ff7360c75. Phase 2 remains IN PROGRESS.


### Empty-hand state reset — 2026-12-25T17:12:37+03:00
- The null-model path now clears the held weapon ID and transition state, allowing the same weapon ID to be selected again after empty hands. Added source regression; not run.
- Event EVT-20261225-171237-01; commits 5ab5ecbc952b2db9a5210aea76351c3ed34663e7 and 79d8773af0f64752382a5bb7240a40a640972690.


### Regression assertion wording — 2026-12-25T17:13:21+03:00
- The all-weapon test now explicitly labels its Support-to-Grip offset range as weapon-local geometry, not a proof of arm reach or visual contact. Test commit d0b227aa4e9ee473d0d72916f15a769b3599e5aa. Not run.


### One-time arm IK validation — 2026-12-25T17:14:36+03:00
- Arm-chain topology and rest geometry are now validated once during bone-cache creation; per-frame weapon/IK methods only check the cached validity flag. Missing chain bones no longer reach rest-transform lookups.
- Event EVT-20261225-171436-01; commits de0c0eb9c5a5d8a5a941efcac4a9bda3420be79a and 7aace230bae62c88d1fb42430adf5b85c7fca061. Not run; Phase 2 remains IN PROGRESS.

## First-/Third-Person Presentation Integration — 2026-12-25T17:21:21+03:00
- Root cause: camera mode was computed in `game/match.gd`, while FirstPersonView continued to animate and pose its hidden viewmodel/arms before Match hid them. The local firing event also sourced the tracer from the first-person muzzle even when the third-person body weapon was visible.
- Added an explicit requested/effective view-mode contract to `FirstPersonView`. Effective third person is resolved after the current scope blend and requires the player to be alive; ADS and death force first person.
- FirstPersonView now owns visibility of the viewmodel, arms and its local muzzle light. It skips first-person arm animation/IK while third person is active and resets the camera's shoulder offset before the next view update.
- Match now supplies the requested mode for host/client players, explicitly forces first person for both spectator paths, and no longer reaches into private FirstPersonView nodes to hide them.
- Local third-person firing now applies recoil to the visible body rig and sources muzzle flash/tracer from that rig's cached Muzzle marker. First-person fire retains the viewmodel muzzle path.
- The touch view button now remains visually highlighted while third person is selected.
- Added `tests/unit/test_view_mode_integration.gd` for mode policy and persistent touch-button state.
- Source/test commit: `c341c9922d4833f614e8bafabaa67352603433c9`; branch: `phase-2/first-third-person-integration`.
- No GUT, parser, import, runtime, device, or visual test was executed. Status: FIXED IN SOURCE — NOT VERIFIED. Practical testing remains deferred to Phase 11.
- Rollback: revert source/test commit `c341c9922d4833f614e8bafabaa67352603433c9` and this documentation commit on `phase-2/first-third-person-integration`; do not touch `main`.


## Animation and IK Source Fixes (2026-12-25)
- Corrected same-pass IK transform propagation: after changing each spine bone, the affected child subtree is refreshed before the next child reads its parent basis; collarbone and display-pose changes also refresh the required subtree before shoulder/arm globals are read.
- Removed `force_update_all_bone_transforms()` from `_advance()` and removed duplicate far-LOD weapon/head pose work there. `HoldWeapon` remains the single SkeletonModifier3D pass after AnimationMixer; the Skeleton3D `skeleton_updated` signal places the weapon after modifiers finish.
- Added setup validation for the Hips and Spine indices required by the modifier.
- Fixed animation pause/resume backlog by clearing `_anim_dt` whenever the tree/skeleton is unavailable, the AnimationTree is inactive, or animation detail is zero.
- Added regressions for Skeleton3D child-transform propagation and delta reset across paused/inactive detail states.
- Issues: E5A7N2K, E5A7N2M. Fixes: FIX-CHAR-039, FIX-CHAR-040. Commits: 9c19519c5cdd0fc4b39877d9726fd8b77be2db72; 7b4736586fa278e981123d2369e76b2a7c0b8442; fe58b9c1d26d2a5cfb793fad60953e35a0947c83; 050a1790b204c5a769a2c520d56d439d96cad56e; 414fd72593e7e90f28691be2f6c28ac7b4d6cd0d; cdb909758bf2ac9d63dbdea83a715b395b58d595; 449fc7cbb008a876014c3dce1dffa43b4303625d.
- Source and tests are NOT VERIFIED. No parser, GUT, runtime, build, or visual checks were run; all practical validation remains in Phase 11.


## Hand, Finger, and Weapon-Grip Source Fixes (2026-12-25)
- Corrected the first-person support-hand reach line: the support wrist is now clamped from the actual weapon Grip marker, not the right wrist after its palm-centre/grip offset. The support palm-centre correction remains applied separately.
- Added a synthetic regression for Grip-anchor reach math. Existing core-four checks cover finger skin binds/weights, finger curl axes in parent rest frames, curl idempotence across first-/third-person changes, complete weapon markers, and valid two-bone IK chains.
- Scope remains Sentinel, Vanguard, Operative, and Spacer only; no Soldier/Medic/Police/Hacker assets or data were changed.
- Issue E5A7N2P; fix FIX-CHAR-041; commits `bead524e715b8e26271c8ed615c7129596713ce6`, `cf610ba8afd59ff94a8400d2754b85e7fa8fcc11`, `242ea2189002a186c59d8b3c6de2366e12502a71`.
- Source and tests are NOT VERIFIED. No parser, GUT, runtime, build, or visual checks were run; practical hand/weapon pose review remains in Phase 11.

  
## Stage 2 Branch Consolidation Review (2026-12-25)
- Single working branch retained: `phase-2/first-third-person-integration` (current head before this record: `ad9d8824436e2b9502b03cb2161db79f5312fd70`). It is a descendant of `phase-2/weapon-grip-system-integrity`; all 14 other `phase-2/*` task branches compare as ancestors of the retained branch. Their commits are therefore already included.
- `fix/movement-body-facing`: body-yaw/network/simulation changes are already present in the retained branch; final `player_visual.gd` and `character_rig.gd` versions are more complete. Its separate E77/E91 experiments were not merged: E77 is outside the core-four scope, while the retained branch already has direct-parent topology validation for the supplied core rigs.
- `fix/realistic-character-low-tier`: not merged because its legacy `*_mat_low.tres` resources are explicitly outside the live runtime path; the retained `MeshyRig` builds the Low-tier PBR material from the 1K albedo. Its older rig/tool changes would regress the retained implementation.
- `fix/weapon-grip-ci`: not merged because its older `ArmoredRig` implementation is superseded by the retained weapon marker validation, transactional switching, and IK implementation.
- Four unrelated branches (`audit/high-detail-realistic-direction`, `didactic-enigma`, `docs/v1-0-01-project-direction`, `integration/sentry-godot`) were preserved because they contain separate audit, UI/CI, documentation, and Sentry work.
- Repository currently exposes 23 branches. The connected GitHub actions available in this session do not expose branch deletion. No branches were deleted, no PR was merged to `main`, and `main` remains untouched. Practical validation remains deferred to Phase 11.

## CI failure triage — 2026-12-25T19:36:50+03:00
- Reviewed GitHub Actions run [51813375695](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/51813375695), commit `522c05aa912b1ae5893e27b3417fefc2dcfb7a4a`: 344/401 tests passed, 57 failed; Android/Desktop/Release jobs were skipped.
- Root compile failure: `ArmoredRig` referenced undeclared `_b_hips`. Added the cached Hips member and setup-time lookup; added a core-four cache assertion. FIX-CHAR-042 / E9H2P6T.
- Weapon marker regression fixture correction: the test attempted to add duplicate same-name siblings, contrary to Godot 4.7 Node naming rules. The second Grip is now nested under a separate branch; production recursive lookup is unchanged. FIX-CHAR-043 / E8K4M2R.
- UAL topology test over-constrained the pelvis to be a root. The source validator now permits a pelvis directly below one root helper and rejects deeper helper chains. FIX-CHAR-044 / E91QP26.
- Mantle import source repair is now committed: `tools/prepare_ual2_safety_vault.py` validates the source and creates an ignored derivative with accessor 14 corrected to bufferView 14. A `skip` sidecar prevents Godot from importing the malformed original; the original asset remains unchanged. The CI project action prepares the derivative before import. Actual script execution, Godot import, bake and playback remain NOT VERIFIED.
- Code commits: `b8ea98a0e852968a877b49f4c783dfcfd942f36a`, `4f989872e2ff35ab6cdaad5f220bcc169dccce94`, `bc4e2c7dd285467494c8b7de76a903f5b837e6dd`, `babdc04a57a51dc09e172b563a71f7a8cf4d535d`, `c4895a6c914841e16815790905fffccb323c386c`.
- Status: source changes are NOT VERIFIED; no post-fix tests, imports, bake, runtime, build or CI were run. See QA-CHAR-039 and QA-CHAR-040.
## SafetyVault non-destructive import preparation — 2026-12-25T19:41:57+03:00
- The original `art/animations/sources/ual2_safety_vault_cc0.glb` remains unchanged. Static inspection identified accessor 14 as a 65-element MAT4 accessor whose invalid `bufferView=595224` equals the byteOffset of bufferView 14; that view is 4160 bytes, exactly the expected matrix payload.
- Added `tools/prepare_ual2_safety_vault.py`, which checks the GLB header/chunks, the accessor contract and buffer-view bounds before generating `art/animations/generated/ual2_safety_vault_cc0_importfix.glb`. The generated directory is ignored by Git.
- Added `ual2_safety_vault_cc0.glb.import` with `importer="skip"`, redirected `MeshyRig.MANTLE_SOURCE` to the generated copy, and added preparation to `.github/actions/godot-project/action.yml` before the editor import.
- Local workflow: run `python3 tools/prepare_ual2_safety_vault.py` before opening Godot or invoking a manual import.
- NOT VERIFIED: no script execution, Godot import, retarget bake, resource save/reload, runtime playback, visual check, test, build or CI run was performed.


## SafetyVault source repair follow-up — 2026-12-25T20:05:44+03:00
- Run 51816944105 revealed the first non-destructive repair still failed at accessor 1 because the source GLB's defect is systemic: all 211 accessor `bufferView` values are byte offsets, not indices.
- Static inspection confirmed a one-to-one mapping for all 211 offsets to the 211 bufferViews and confirmed every bufferView range is within the embedded BIN buffer.
- Updated the preparation script to remap all references and reject missing/ambiguous mappings or invalid view ranges before producing the derivative. The original GLB remains unchanged.
- Commits: `02dac3b59fa8170daa158c680157f500f2bc883e`, `696f40c6f2f9e0ca89ce159282d243d703da5b9d`.
- NOT VERIFIED: the script has not been executed; Godot import, retarget bake/save/reload, Mantle runtime/visual acceptance, GUT, build and CI remain pending.


## CI failure follow-up — 2026-12-25T20:14:35+03:00
- Run 51819440861 successfully prepared the SafetyVault derivative (211 references remapped), completed the Godot project import action, and passed the simulation/presentation Layer check.
- Unit tests then failed (363/401 passed; 38 failed). The shared core-four setup blocker was an incorrect validator assumption: the first finger phalanx is parented directly to the existing hand bone, not to a nonexistent unnumbered finger bone.
- Corrected `MeshyRig._finger_skin_errors()` and added a focused pre-build Sentinel Skin/hierarchy regression. Commit: `fa4ac8e0941de685b23d59161f9578726e859a37`.
- NOT VERIFIED: no test or CI rerun after this source correction; runtime/visual character acceptance remains pending.


## CI failure follow-up — 2026-12-25T20:18:01+03:00
- In addition to the core-four finger-parent validator defect, run 51819440861 exposed a source animation validation defect: source track `pelvis` was compared with target name `Hips`. Corrected source-name comparisons in `MeshyRig._source_animation_errors()` (commit `7691213e8b8e74bbf9939b5f2f35e5c2a91f5c58`).
- The same run exposed a first-person arm extraction test fixture that Godot rejected before the target method ran. Rebuilt it with valid `PackedInt32Array` bone indices and complete weight arrays, while testing invalid values through structurally valid surfaces (commit `422b9770cfab23886c1c67952f5a6657f6c9ab2e`).
- No secondary character assets or data were changed. No gameplay, Lobby, boot flow, or original character assets were modified.
- NOT VERIFIED: no GUT/CI rerun after these fixes; do not mark Stage 2 complete.


## CI follow-up — 2026-12-25T20:40:16+03:00
- Reviewed run 51820940775 (391/402 passed, 11 failed) and committed targeted source/test corrections on the existing branch.
- Corrected the base ArmoredRig pelvis lookup, non-indexed first-person arm mesh handling, raw weight validation, AnimationPlayer/Skin fixtures, topology test mutation/restore, malformed weapon rejection severity, and head-parent transform refresh.
- No assets or scenes were modified. No gameplay, Lobby, boot flow, or secondary character assets were touched.
- The changes are source/test-only and remain NOT VERIFIED pending Godot 4.7.2 GUT and runtime checks. Stage 2 remains open.


## Four remaining validator regressions — 2026-12-25T21:01:13+03:00
- Reviewed run 51823875561: 398/402 passed; the four failing test cases were source animation preflight, target parent topology, UAL source parent topology, and finger Skin body binds.
- Corrected the source validator and regression fixtures without changing the four core character assets or any secondary character data.
- Changed files: presentation/characters/meshy_rig.gd and tests/unit/test_character_rig.gd, plus the development/QA registers.
- NOT VERIFIED: no local Godot/GUT/parser/import/runtime/visual checks and no CI/build/export were run. Stage 2 remains open.


## Character visibility mitigation — 2026-12-26T01:52:56+03:00
- User reports that the selected menu operator and all player/bot bodies are absent in the run-110 Android APK.
- Source-level failure path addressed: core MeshyRig readiness previously depended on AnimationTree and HoldWeapon, and a failure in animation setup destroyed the otherwise prepared body. PlayerVisual then hid it.
- Added mesh/material tier fallback and kept the skinned body visible/ready independently of optional animation setup; animation failure now degrades to a static body. Added regression tests.
- Commits: 0ed2275a79d21c401bb0db780b577fdbf3c88322 (code/tests), 2ed2090aa2c0a73dac399b435d1ce66d7dad92a0 (registers).
- NOT VERIFIED: no local Godot parser/GUT or Android device test was run. The exact device-side trigger and visible result remain unconfirmed. Phase 2 remains open.



## Animation export regression — 2026-12-26T09:10:00+03:00
- Run 51860620000 logs proved the four core baked animation libraries were stale and rejected. Android excludes the UAL source GLB that runtime fallback requires; the build jobs previously did not regenerate current `*_anims.res` files.
- Added a pre-export build tool that reconstructs and validates all four core character animation libraries, including Mantle and HoldWeapon readiness, then saves them to the existing resource paths. The source GLB remains build-time only.
- Restored the previously measured 15 m / 30 m remote-character IK/animation LOD thresholds and added a regression assertion.
- Core characters covered: Sentinel, Vanguard, Operative, Spacer. Secondary character assets remain untouched.
- Commits: 82ec225, e9888fc, 3edee0f, 429433e.
- NOT VERIFIED: no Godot run, CI, APK export, or device test has been performed after these changes. Phase 2 remains open until the new APK confirms full locomotion, weapon hold, first-person arms, bot animation and acceptable measured FPS.

- Bake preflight hardening: all directional clips, two-arm IK, Pulse Rifle attachment and first-person arm extraction are now required before a core animation library is saved. Commit: 0f672d099532fedb05a250f9bcab20f32bac29d3. NOT VERIFIED.


### CI bake-gate regression — 2026-12-26T09:24:55+03:00
- Run 51908163244 passed the Unit tests, but did not build Android/Desktop because it was a pull-request validation run.
- Run 51908324602 passed Unit tests but failed both export jobs in the new animation bake step. Godot reported `Identifier not found: Settings` from `presentation/weapon_models.gd`, which is an `@tool` script. `WeaponModels.has()` then failed because the script had not compiled.
- Replaced the compile-time autoload reference with a guarded SceneTree lookup and a High-detail fallback. Commit: `dea8e594faa761dd24f3ef10aacfb273087244a5`.
- NOT VERIFIED: no CI rerun after this correction; no libraries, APK or export have yet been produced by the updated pipeline. Phase 2 remains open.


### Far-LOD head pose regression — 2026-12-26T09:34:00+03:00
- CI #128 (`51909341809`) completed 405 tests: 404 passed, 1 failed. The sole failure was `test_far_detail_keeps_weapon_in_hand`, reporting 9.583° head-up error against a <3° limit.
- Root cause found in `ArmoredRig._hold_weapon()`: the far-LOD branch returned after placing the weapon at the right hand without calling `_level_head()`.
- Added head leveling after each scheduled far-LOD animation and after near-LOD arm IK. Commit `356ec08ed9c6988d92fb5664dcc6770d906b0606`.
- NOT VERIFIED: no CI rerun, no export and no APK. Phase 2 remains open.


### Repeated far-LOD head pose regression — 2026-12-26T10:07:23+03:00
- CI #132 (`51911709211`) repeated the sole test failure: 404/405 passed; `test_far_detail_keeps_weapon_in_hand` measured 9.583° against the <3° limit. Android/Desktop/Release jobs were skipped; no APK was generated.
- Re-inspection showed the previous correction already invoked `_level_head()` in both far and near paths. The missing step was refreshing the head bone's cached transform after changing its local pose rotation.
- Added `_skeleton.force_update_bone_child_transform(_b_head)` immediately after the head rotation setter. Commit: `eadb051e428d9bbb19638cafefc39dad19f6fe50`.
- NOT VERIFIED: no CI/GUT rerun after this follow-up. Phase 2 remains open. Do not install an APK from run #132; no APK was produced.


### Persistent far-LOD head-angle regression — 2026-12-26T10:48:00+03:00
- CI #137 (`51914020687`) repeated the exact 9.5832745° result; 404/405 passed. Export jobs skipped; no APK.
- The explicit head child-transform refresh did not change the test result. After two ineffective production-side attempts, no further speculative pose change is accepted.
- Added test-only `FAR_HEAD_DIAGNOSTIC` output to expose head/rest vectors, local and global bases, parent basis, cached rest basis and aim/animation state. Commit: `54843b4c6d5d1d46534961d861a462dc09e0c1a0`.
- NOT VERIFIED: diagnostic run pending. Keep Phase 2 open until the actual coordinate-space defect is identified, all tests pass, bake/export succeeds, and the new APK is checked on device.

### Far-LOD head rest-space conversion correction — 2026-12-26T11:40:16+03:00
- Run #141 (`51918461552`) again failed only `test_far_detail_keeps_weapon_in_hand`: 404/405 passed; head error 9.5832745° vs <3°. Export jobs skipped; no APK.
- Traced the path through AnimationTree, Skeleton3D, HoldWeapon modifier, `_level_head()`, and the test. The desired orientation was transformed into parent space but not through the head bone's local rest basis before calling `set_bone_pose_rotation()`.
- Corrected the pose conversion in `presentation/characters/armored_rig.gd`. Commit: `c02d8b8c59b92be2af483961025256507041997e`.
- Updated the regression test to sample the final `modification_processed` pose and include actionable values in failure output. Commit: `49f6e8b9d1f16c8e66d9ecc6c1d03e4211b0a84d`.
- NOT VERIFIED: no Godot/GUT/CI execution after the fix. Phase 2 remains open; do not claim the angle regression is resolved until the unchanged <3° test passes. Bake/export and real-device animation/FPS checks remain outstanding.

### User-reported locomotion and low-ready weapon-pose requirements — 2026-12-26T12:24:00+03:00

Two additional Phase 2 issues have been registered; neither is closed and neither has a confirmed root cause yet.

- **E64VX09 / QA-CHAR-052 — Backward-run locomotion:** the user reports that the upper and lower body do not turn coherently while running backward and that the overall run cycle remains awkward. CharacterRig.create() routes the four selectable core characters through MeshyRig, which extends ArmoredRig. They inherit its Jog_Back BlendSpace point and synthesized _make_gait_clip(); MeshyRig supplies the Mixamo-style Hips/leg mapping. The generator writes hips/leg tracks and copies reference upper-body tracks. This is a candidate path, not a proven cause. Required: inspect the live core-four rigs, reproduce the movement, trace root/body yaw and animation layers, then design a complete locomotion improvement.
- **E64VX10 / QA-CHAR-053 — Low-ready rifle hold:** the supplied reference defines a diagonal rifle across the chest, stock near the right shoulder, muzzle down toward character-left, right hand on pistol grip with trigger finger straight, left palm supporting the handguard, and elbows down/out. Supplied UpperChest-relative coordinates are estimates and must be exported as tunables. Core-four MeshyRig inherits weapon Grip/Support markers, rig-space weapon placement and custom _reach() two-bone IK from ArmoredRig. MeshyRig overrides the core-four bone contract: Spine is the chest, with RightArm/RightForeArm/RightHand and LeftArm/LeftForeArm/LeftHand chains; its PARENT map records the expected hierarchy for the supplied GLBs. Evaluate the proposed BoneAttachment3D, TwoBoneIK3D and CopyTransformModifier3D pipeline against the current modifier stack before adoption; do not run a second IK solution over the existing one. Direct imported-scene verification and fit of estimates remain pending.
- **Scope:** Sentinel, Vanguard, Operative and Spacer only. No secondary-rig work. No gameplay, Lobby, boot, original asset replacement, or weapon firing logic changes.
- **Status:** documented and under investigation; no production files changed and no Godot/GUT/CI/build/device checks run for these reports.

### Audit correction — core-four rig inheritance — 2026-12-26T12:25:00+03:00
- CharacterRig.create() returns MeshyRig for Sentinel, Vanguard, Operative and Spacer; MeshyRig extends ArmoredRig. They inherit the locomotion BlendSpace, synthesized directional gait, weapon placement and custom IK, but override skeleton contracts to Mixamo names.
- Core-four arm chains: RightArm / RightForeArm / RightHand and LeftArm / LeftForeArm / LeftHand. Chest bone: Spine. MeshyRig.PARENT records the expected hierarchy from the four supplied GLBs. Do not apply fallback ArmoredRig names (spine_03 / upperarm_r etc.) to the core four.
- Documentation corrected. No production source changed. Direct imported-scene verification and runtime reproduction remain NOT VERIFIED.

### Low-ready implementation architecture — 2026-12-26T12:30:35+03:00
- User approved the more advanced architecture direction.
- Source evidence: ArmoredRig already has a single HoldWeapon SkeletonModifier3D with custom _reach() two-bone solving, cached rest/segment lengths, reach clamping, pole-driven elbow bend, hand-basis assignment and MAX_FOREARM_TWIST limiting. MeshyRig supplies the core-four Mixamo bone chains and finger pose/curl system.
- Decision: upgrade this existing single modifier into a data-driven low-ready rig. Expose the reference pose targets as @export tuning values; convert palm targets into wrist targets using each MeshyRig hand frame/palm centre; use separate right/left elbow poles; derive the weapon transform from the grip/stock/muzzle markers and the chest-space pose; preserve existing mantle, weapon switching, LOD, recoil, first-person and firing behavior. Right index finger must remain extended/off-trigger; left hand wraps/supports the handguard.
- Do not run two IK solvers over the same arm chains. Do not add CopyTransformModifier3D as a second writer to the same hand bones. BoneAttachment3D is conditional, not mandatory: adopt it only if its transform ownership is compatible with the existing skeleton modifier and lifecycle paths.
- Implementation is NOT STARTED. Imported rig GLBs/scenes are Git LFS objects and the available GitHub file reader returned pointer files, not the model bytes; actual per-character front/side fit and armor clearance therefore remain unverified. No source edits or tests in this decision event.

### Finger-rig expansion — 2026-12-26T12:34:00+03:00
- User approved adding articulated fingers to Sentinel, Vanguard, Operative and Spacer.
- Direct binary audit of uploaded characters.zip: four original GLBs, each with 1 skin, 1 skinned mesh, 24 joints and JOINTS_0/WEIGHTS_0 attributes. All four share the same 24-joint hierarchy; no finger joints exist. Existing LeftHand/RightHand are weighted, but finger-specific geometry regions and weight distribution still need inspection.
- Target: 15 new joints per hand (Thumb, Index, Middle, Ring, Little × 3 joints), 30 new joints per character, 54 total joints. This is a target hierarchy, not yet implemented or verified.
- Required asset workflow: never overwrite originals; create derived GLBs, preserve source hashes, map actual finger vertex regions from topology, generate normalized skin weights and inverse bind matrices, then validate deformation in neutral, low-ready, pistol-grip, support-wrap and trigger-safe poses.
- Current environment has no Blender or Godot executable; no production asset/code changes, no previews or tests. Finger-rig implementation remains NOT STARTED pending a reliable topology/weight pipeline.

### Finger rig — repository implementation audit (2026-12-26T12:37:16+03:00)
The earlier entry saying implementation was not started is superseded: the current branch already contains the finger-generation pipeline and runtime integration.
- Generator: tools/rig_meshy_fingers.gd.
- Runtime: presentation/characters/meshy_rig.gd validates the finger Skin, adds missing finger bones, applies the derived skinned mesh and runs right-hand grip / left-hand support curls.
- Resources: each of Sentinel, Vanguard, Operative and Spacer has a *_fingers_mesh.res and *_fingers_skin.tres.
- Verified structurally: uploaded source GLBs exactly match repository LFS objects; all four Skin resources have 54 binds and all 30 finger binds; tests exist for finger hierarchy/skin validation, curl axes, stable parent frames, curl idempotence and first-person mantle open/restore.
- Not verified: executing Godot tests, actual per-finger deformation, visible hand shape, glove/weapon clipping, or Android performance. Do not regenerate or overwrite existing resources without a defect demonstrated by runtime inspection.


## Finger generator fail-closed guard (2026-12-26T12:39+03:00)
- Static review found two cases where missing geometry samples were silently replaced by plausible coordinates: empty finger-height slices returned `Vector3(0, y, 0)`, and an empty thumb-root sample set was divided by `maxi(n, 1)` and treated as `Vector3.ZERO`.
- Updated `tools/rig_meshy_fingers.gd` to reject thumb-root fitting with fewer than three samples and to return a non-finite slice result when no vertices support the requested joint height. Existing chain validation rejects non-finite/degenerate segments before resource generation.
- Commit: `e2eef339cfcd38244420e27c70a7141d07505e12` on `fix/phase-2-test-failures`.
- No generated finger meshes, Skin resources, baked animations, GLBs, scenes, gameplay, Lobby, or boot files were changed.
- Static source review: VERIFIED. Godot 4.7.2 parser, generator execution, resource regeneration, unit tests, visual pose/deformation, and Android validation: NOT VERIFIED. Equal-width finger-band segmentation remains heuristic and is not accepted as visually validated.


## Weapon grip index pose and backward locomotion (2026-12-26T12:39+03:00)
- Right index: `MeshyRig.GRIP_CURL["Index"]` is now [0°, 0°, 0°], preserving the finger's authored extended rest pose and keeping it away from the trigger. Other right-hand fingers remain curled. Source/test commits: `a74dbd7b7469e347771f585542d46b89db7b953a`, `27b653a24209e61c8fa8b878d16bfa4dbae10fe7`.
- Backward facing diagnosis: non-AIM movement rotates `body_yaw` toward `wish_dir`; AIM holds body yaw at view yaw, so only aimed backward input selects a true `Jog_Back` gait. No simulation source changed. Await user decision on whether non-AIM backward input should preserve view-facing orientation.
- NOT VERIFIED: Godot parser/GUT, in-game index clearance, front/side pose, all-four-character weapon grip, backward gait, body/upper-body coordination, Android device appearance.


## View-facing directional locomotion (2026-12-26T12:51:16+03:00)
- Approved behavior: while directional movement is active, body/torso facing follows view yaw in both AIM and non-AIM. Backward and lateral inputs therefore use directional gait rather than turning the full character toward travel. Stationary non-AIM retains free-look body orientation; stationary AIM aligns to view. Slides remain momentum-facing.
- Implementation: `sim/player_movement.gd`; source commit `0515cb2f0ad55361cc9bcb861383db6d64754c05`.
- Movement velocity, acceleration, speed caps, input mapping, collision, and slide physics were not changed.
- Status: FIXED IN SOURCE — NOT VERIFIED. Runtime animation, server/client replay parity, Godot tests and Android visual validation remain open.


## 2026-12-26T17:42:00+03:00 — CI #186 root-cause repair (runtime verification pending)
- Fixed Godot 4 absolute Bone Pose conversion through parent global pose only; removed duplicate local-rest inversion across head, spine, leg and arm IK.
- Reset curled fingers to their modified rest pose; mantle test probes the middle finger while separately preserving the straight trigger index.
- Completed both 11-slot synthetic arm fixtures; corrected palm-centre calculations and unit conversion; restricted weapon/FP acceptance tests to the core four.
- Made zero-target movement/crouch/sprint/slide blend-out deterministic while preserving eased blend-in.
- Commit 537beb900d63cda45a32022dbdbeeb4dfe2a4bc6; files: presentation/characters/armored_rig.gd, presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd, tests/unit/test_first_person_arms.gd, tests/unit/test_weapon_grip.gd.
- NOT VERIFIED: no Godot/GUT/CI/build/export/visual/device checks after commit. Phase 2 remains OPEN.


### EVT-20261226-174328-01 — Final source read-back correction
- Read-back of the first repair commit found one remaining forearm IK call still passing the removed local-rest parameter, one synthetic fixture still missing its final hand-rest basis, and one secondary-character loop still present in the weapon matrix. Corrected all three in commit fb98552ccd9fa9158a8b09a7c7786acccdf9b2d9.
- Verified by repository read-back: no old helper signature/call remains; both fixtures now contain the 11th entry; both weapon test loops use MeshyRig.CORE_CHARACTERS; assertion thresholds unchanged. Whitespace scan clean. No runtime tests run.



## Support-hand palm contact correction (2026-12-26T17:56:03+03:00)
- CI run `51963184209` passed 411/412 tests. The remaining failure was the support palm being 0.059–0.069 m from the weapon line across the four core characters and six long guns.
- Corrected `ArmoredRig._support_wrist_in_reach()`: reach clamping now acts on the palm target, then reconstructs the wrist while preserving the palm-to-wrist offset. This prevents the palm's perpendicular offset from being mistaken for a grip-position error.
- Acceptance threshold remains <0.030 m. No character/weapon assets or unrelated systems changed.
- Source fix: `presentation/characters/armored_rig.gd`. Status: FIXED IN SOURCE — NOT VERIFIED pending focused Godot/GUT and CI.

### Support palm target branch-safety follow-up (2026-12-26T17:57:02+03:00)
- Preserved the incoming support point for rigs without finger-frame metadata and moved palm-target capture after the pistol-specific support target override.
- This keeps the palm-centre correction valid for fallback ArmoredRig and pistol paths as well as the four Meshy core characters.
- Source commit a910008af91dec04ca09ef141c3700388e798623. Static source review only; Godot/GUT/CI and visual checks NOT VERIFIED.


## Shared support-hand reach correction (2026-12-26T18:13:12+03:00)
- CI run `51964747890` on SHA `5594b3b5a26f621610f6ac7c47619f11e36b743c` exposed two failing test functions (30 assertions): 24 third-person palm-to-line failures across Sentinel, Vanguard, Operative and Spacer; six first-person fore-end reach failures for Operative and Spacer on arc_launcher, rail_sniper and scatter_gun.
- Static path trace: `WeaponModels` markers feed third-person `ArmoredRig._hold_weapon()` or first-person `FirstPersonView.update_view()`; both call `_pose_arms()`, then `_support_wrist_in_reach()`, then the shared two-bone `_reach()`. The prior helper considered only the palm's maximum radius, while `_reach()` clamps the offset wrist to both minimum and maximum reach.
- Updated `_support_wrist_in_reach()` to parameterize the palm along the weapon line and solve for a corresponding wrist point inside the two-bone reachable annulus. Existing acceptance thresholds remain unchanged.
- Commit: `947a49f054be9a1011c1ab9d3d642515a47d1081`; source file: `presentation/characters/armored_rig.gd`.
- NOT VERIFIED: no Godot/GUT/CI run after the fix and no visual/runtime/device checks. The focused weapon-grip suite remains pending; Phase 2 is not complete.


## 2026-12-26 follow-up — CI #205
- Latest run `51966998103` still fails the third-person support-palm contact test: 24 assertions, 0.0646–0.0685 m against the unchanged 0.030 m threshold. First-person reach passes.
- The full log also revealed `test_character_rig.gd` was excluded by parse errors from a stale helper call. The fixture was updated to the current helper signature in commit `9d164a69106e2d0d86db65a105a4e05bcf965b37`; this restoration is NOT VERIFIED until GUT runs again.
- The missing English translation reference was cleared from `project.godot` in `06fd9f047d4a809432bd4d7eac9a8b01214d6552`; import verification is pending.
- Added wrist-target diagnostics to the grip test; no IK production source or thresholds were changed in this diagnostic pass. The third-person source defect remains OPEN pending those measurements.


### Grip diagnostic read-back correction
- Test-only target offset now uses the orthonormalized weapon basis, matching `ArmoredRig._pose_arms()`; commit `67bdcbb92aba6bb4fee1af5b8973f3d784cb24ff`. The production IK issue remains open and unverified.


## CI #206 follow-up — 2026-12-26
- Run `51968905104`: 405/412 tests passed. The grip test aborted inside the added diagnostic due to invalid `chains[1][3]`; corrected to the upper-arm chain entry `chains[1][0]` in commit `4c9ca5abbf67a2b3c8a290f51bfde0e34f3057fc`.
- Six additional failures were cascading UI/match String formatting errors. Root cause was the previous edit clearing the generated English translation resource list even though `locale/strings.csv.import` creates the referenced `.translation` file. Restored the import reference in `6c18d080589be085b8fee85654780119595349c4`.
- The Third Person palm-contact assertion did not run; the IK defect is still OPEN. No runtime character code or source assets were changed in this correction.
- Stale baked retarget/mantle cache warnings for Sentinel, Operative and Spacer remain to investigate separately.


## 2026-12-26 follow-up — CI #223 and IK measurement refinement
- CI run `51983906882`: 411/412 tests passed; the only failure remains 24 Third-Person support-palm contact assertions across Sentinel, Vanguard, Operative and Spacer. Measured distance remains 0.0646–0.0685 m against <0.030 m. Platform builds were skipped.
- Existing wrist diagnostics were insufficient to identify whether final hand orientation diverges from the requested support frame or whether the wrist is displaced by reach clamping. Added test-only basis-angle and palm-vector diagnostics in commit `476a8abd5cfdfc95c01728f3954f5106e1c54ebd`.
- No production IK fix is claimed. No threshold was weakened. Phase 2 remains OPEN pending a verified root-cause correction and four-character visual acceptance.


## 2026-12-26 follow-up — CI #228: correct final modifier-pose sampling
- CI #228 `51986330472` / job `160734169668`: 411/412 tests passed; the only failure remained the 24 third-person support-palm assertions in `test_both_hands_hold_the_weapon`.
- The test's diagnostic read `get_bone_global_pose()` from `skeleton_updated`. Godot 4.7 documents `SkeletonModifier3D.modification_processed` as the signal window for reading the pose produced by a modifier. Changed the test to sample at `rig._hold.modification_processed` and assert that a sample was received.
- This corrects the measurement contract; it is not yet evidence of a production IK fix. No production rig code or thresholds changed.
- NOT VERIFIED: corrected GUT/CI, four-character visual grip, animation-state coverage and device behavior. Phase 2 remains OPEN.


## 2026-12-26 follow-up — CI #230 and diagnostic capture correction
- CI #230 `51987524987`: 411/412 tests passed; the 24 third-person support-palm assertions still fail at 0.0646–0.0685 m vs <0.030 m.
- The first modifier-signal correction was insufficient: only wrist/palm values were captured inside the signal; hand/shoulder transforms used by the orientation and reach diagnostics were still read afterward. Updated the test to snapshot all required bone transforms during `HoldWeapon.modification_processed` and calculate the expected wrist from the requested hand frame.
- No production IK fix is claimed. Corrected diagnostic CI and subsequent production correction remain pending; Phase 2 stays OPEN.


## 2026-12-26 follow-up — CI #231 test file parse failure
- CI #231 `51988358522` showed 408/408 passing but also reported that `test_weapon_grip.gd` failed parsing and was ignored by GUT. Do not count this run as a weapon-grip test pass.
- Replaced the two invalid doubled-backslash continuations in the test diagnostics with single-line expressions. Corrected GUT collection and the target test execution remain pending.
- No production IK fix is claimed; Phase 2 remains OPEN.


## 2026-12-26 follow-up — CI #232 identifies the palm measurement unit bug
- CI #232: 411/412 tests passed; the target grip test executed and exposed 24 palm-contact assertion failures.
- Diagnostics prove the requested and actual hand orientation agree within 0.04° and local basis within 0.00°. The palm point was under-offset because the test applied a metre-converted vector to a skeleton-local bone transform, which expects skeleton units.
- Corrected the test to use raw skeleton units for the actual palm point and metres for rig-space reach math. No production solver change. Phase 2 remains OPEN pending CI #233.


## 2026-12-26 — Third-person support palm regression test closed
- CI #233 `51989728079` / commit `bcc0301f10307ec44e4a7098af7855dbe11b7a97`: 71 scripts / 412 tests / 412 passing. The target grip test was collected and executed.
- Corrected the test's unit contract: skeleton-local bone transforms receive skeleton-unit offsets; rig-space reach calculations receive metre offsets. The prior assertion under-measured the palm offset by approximately the rig's units-per-metre factor.
- No production IK or threshold changes. E3M8KQ4 closed for automated regression. Visual inspection of a live build remains NOT VERIFIED. Phase 2 remains IN PROGRESS.


## 2026-12-27T00:23:36+03:00 — Main-menu hero pose and rotation regression
- **E64VX11 / QA-CHAR-054:** the selected home-screen hero was lowered into the floor because the display-pose modifier reset listed bone rotations to `Quaternion.IDENTITY` and moved root `Hips` to `Vector3.ZERO`. Restored each bone's authored rest rotation and the Hips rest position. This reverses the exact regression introduced by commit `3e4fdfea0bdb43158dabb5f78bb5ea95fa15bdee`, which replaced authored rest rotations with identity and the root Hips rest position with zero. `ui/main_menu/main_menu.gd` enables `display_pose` for the home-screen hero; this is the Home preview path, not the gameplay Lobby scene. No mesh, skin, animation asset, or gameplay physics changed.
- **E64VX12 / QA-CHAR-055:** the home hero drag handler accepted only `InputEventMouseMotion`; it now also consumes `InputEventScreenDrag`, preserving mouse rotation and enabling direct touchscreen rotation.
- Regression test: `tests/unit/test_character_display_pose.gd` checks that a non-identity root Hips rest rotation and 0.94 m rest height survive the display-pose reset.
- Source status: STATIC SOURCE FIX COMMITTED; Godot parser/GUT, Android touch runtime, and rendered front/side/back visual verification remain NOT VERIFIED. Do not close either issue until runtime review.
- Scope: home-screen hero preview only; no Lobby scene, boot flow, match movement, original assets, or character source assets changed.
- Event: EVT-20261227-002336-01.
