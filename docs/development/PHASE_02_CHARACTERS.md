# Phase 2 — Realistic Characters

**Phase status:** IN PROGRESS  
**Last updated:** 2026-12-25  
**Working branch:** `fix/movement-body-facing`

## Objective
Improve the existing character presentation, movement-facing behavior, materials, retargeting, skeleton pose handling, and weapon-hand integration while preserving existing gameplay and assets.

## Completed source changes (not runtime-verified)
1. Added a body-facing yaw separate from view/aim yaw and connected it to character presentation and network snapshot state.
2. Added upper-body aim alignment while the body turns.
3. Added replication assertions for body yaw.
4. Replaced the runtime Low-tier Meshy stylized material path with the shared PBR shader and fallback material parameters.
5. Added focused IK robustness handling for parallel pole vectors and near-zero target vectors.
6. Added validation for cached/baked animation library type and `grip` metadata type.
7. Made Meshy finger curl idempotent across perspective changes by restoring cached original finger rests before applying the right-hand grip and perspective-specific left-hand support curl; added a core-four regression test. Source updated, NOT VERIFIED.

See [Fix Register](FIX_REGISTER.md) for exact commits and file lists.

## Open engineering work
- Validate actual imported bone maps, hierarchy, and rest poses for the four core character rigs only: Sentinel, Vanguard, Operative, and Spacer. Source preflight now verifies nearest mapped ancestry, but imported rig validation remains pending.
- Static review confirmed the active selectable roster uses `MeshyRig` and its `ArmoredRig` first-person path; `AstronautRig`, `PartsRig`, and `SkinnedRig` are currently fallback/legacy/bench paths, not selectable first-person IK implementations. Source and target validators now check nearest mapped ancestry for all 21 mapped parent edges while allowing unmapped helper/twist bones. See `E91QP26` / `EVT-20261225-180513-01`.
- Inspect rest-pose transforms and retarget mapping, including A-Pose/T-Pose conversion. Source/target map preflight and core-four regression coverage is now in source, but have NOT been run; actual bone/rest data and visual conversion remain unverified.
- Verify the new core-four versioned cache in Godot 4.7.2: execute the bake tool to generate four `.retarget.cfg` files, then verify legacy baked-resource rejection, successful retarget fallback, v2 cache persistence, and subsequent cache reuse. The source fix is committed but NOT VERIFIED; do not delete any existing user cache. The ANIM_SOURCE GLB is excluded from current export presets, so do not export before the manifests are generated and committed.
- Review source animation import/bake scripts and failure paths. The Meshy finger-bake tool now has source-side input/geometry/weight guards and explicit animation-bake failure handling; it has NOT been executed, and no generated assets were rewritten. The native Mixamo mesh-bake tool also validates its ArrayMesh surface and skin arrays before LOD processing; that tool has NOT been run either.
- Verify first-person and third-person grip/hand poses in real scenes. A source defect that compounded finger curls during the first-person transition is fixed in source; its regression test and visual result remain unverified.
- Check turning and locomotion animation transitions in all directions.
- Preserve original meshes, textures, animation sources, and user assets.

## Validation boundary
No tests, builds, exports, CI jobs, or target-device visual checks were run for the work recorded here. All listed changes remain **NOT VERIFIED** at runtime. Static review and commit existence do not establish visual correctness.

## Exit criteria
Phase 2 is not complete until:
- Skeleton maps and rest poses are checked for Sentinel, Vanguard, Operative, and Spacer.
- Retarget/cache behavior is reliable and stale-cache handling is explicitly addressed.
- Focused tests for the four core characters pass when authorized to run.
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


## Retarget Cache Versioning (2026-12-25)
- Added explicit `MeshyRig.RETARGET_VERSION = 2`; the version must be incremented when the source animation, bone mapping, rest correction, sampling, or output semantics change.
- Generated retarget libraries are accompanied by persistent ConfigFile manifests storing version, source animation path, target skeleton path, and grip Transform3D. For the core four, runtime user caches and checked-in baked libraries are rejected when their sidecar manifest is absent or mismatched; values are restored into in-memory metadata before use.
- The core four no longer load `hero_anims_v1` or the interim `hero_anims_v2` cache; each can persist a validated `hero_anims_v3` resource plus `.cfg` manifest. The bake tool also writes `.retarget.cfg` beside each baked `.res`. Existing LFS baked resources/manifests have not yet been regenerated, so exported builds must remain blocked until this step is completed. Secondary-character cache paths and acceptance behavior remain unchanged.
- Commits: `177072fef0030bc5bf97ab6a07d3b2dfda25b859`, `a41f9c66cb61e29eef5b57e1b8c28be23411d489`, `8a9ade799747dafc27bdb43e7ff8121853211597`, `3d280aedf49d87b853cb1f026ddbeaf7d44c64c5`, `191a85de88e26c0225db3641f7eabcdabd56b408`, `762a294543271cb9453f37e91ed3da188e2585a3`, `d31f46474618d540606ccce2c15561a6d2a46bd8`, `6857f6ea4bdf7ac6f60376b0697172384a175a9d`. Issue E77DJ13 / latest event EVT-20261225-180220-01.
- Source and regression tests are NOT VERIFIED: no Godot tests, import, cache generation, build, CI, or runtime execution. LFS baked resources were not modified.


## Mapped Skeleton Ancestry Guard (2026-12-25)
- Added `_mapped_parent_errors()` and wired it into both source and target skeleton preflight. For each of the 21 `MAPPED_PARENTS` edges, including torso-to-clavicle and pelvis-to-thigh branches, the nearest mapped ancestor of the child must be the declared mapped parent. Retarget evaluation propagates the animated parent basis through unmapped helper/twist bones and uses the mapped parent correction for leaf bones. Unmapped helper/twist bones between mapped joints are allowed; an unexpected mapped ancestor is rejected.
- Existing finite/non-singular global rest transforms, non-degenerate chain directions, finite/non-zero pelvis height checks, and local rest checks for unmapped helper/twist bones remain in place.
- Added synthetic tests for valid source/target hierarchies, intermediate unmapped twist bones, and incorrect mapped ancestry.
- Commits: `650a5c2cd153f64cc0568cdb0a628b34c0cfdaa9`, `162e491919a89629cb50bac82ef60a0f67d5b9c1`, `d706c5b7beaa262e8e91423bc3f99067c7718af2`, `44640c1af01874c4235f6557227bfe7a9a2fbf02`, `bc2a859251c0b824f0f4053c2fbc5d3f221028b4`.
- Source and tests are NOT VERIFIED. Actual imported GLB/rig-scene hierarchy and visible A-Pose/T-Pose conversion remain pending; source assets are LFS pointers in the current repository view.
