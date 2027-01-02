# Audit Register

This is the audit view of issues. Permanent lifecycle IDs are authoritative; see [Issue Register](ISSUE_REGISTER.md) and [Issue History](ISSUE_HISTORY.md) for current state and timestamped events.

| Issue ID | Legacy audit ID | Area | Finding / evidence | Severity | Current status |
| E7V4M2P | AUD-ONLINE-001 | Online infrastructure | Managed online services and fleet absent; Linux dedicated-server export and single-node deployment foundation now established. | High | IN PROGRESS — export verified; backend, ticket security, hosting and fleet remain open |
| E9K4V2R | AUD-ONLINE-003 | Cloud player-data provider and database isolation | Existing IONFALL Supabase Free project is reused; six player tables, RLS and Auth bootstrap are deployed. Current EOS identity remains device-ID based; a CloudAccount Auth/Data API client source now exists but has no login UI, persistent session or runtime verification; trusted backend API remains absent. | High | IN PROGRESS — database and client source deployed; UI, secure session, runtime tests and trusted backend integration pending |
|---|---|---|---|---|---|
| E64VX11 | AUD-CHAR-013 | Core-four finger rig and skin weights | Uploaded GLB binary audit confirms all four core models share one 24-joint skin and one skinned mesh; JOINTS_0/WEIGHTS_0 exist and no finger joints are present. LeftHand/RightHand have influences, but finger-level vertex regions, topology and deform weights are not yet validated. User approved adding 15 joints per hand (30 new joints; target 54 total). Must preserve originals, create derived assets, and verify weights/deformation per character. | High | OPEN — TOPOLOGY / WEIGHT AUDIT REQUIRED |
| E64VX09 | AUD-CHAR-011 | Backward-run locomotion | Confirmed frame mismatch: PlayerVisual interpolates the visible rig yaw between simulation ticks, but ArmoredRig.animate() derived locomotion and aim twist from the latest state.body_yaw. During turns this rotated world velocity into a stale frame and skewed backward, strafe and diagonal BlendSpace selection. ArmoredRig now uses its rendered global yaw for both calculations; a regression covers eight movement directions across Sentinel, Vanguard, Operative and Spacer. | High | FIXED IN SOURCE — NOT VERIFIED; static and visual/runtime checks remain open |
| E64VX10 | AUD-CHAR-012 | Third-person rifle low-ready weapon handling | User supplied a low-ready reference and target wrist/palm/elbow positions. Core-four MeshyRig inherits ArmoredRig's rig-child weapon transform, Grip/Support markers and custom _reach() two-bone solver. MeshyRig overrides the arm chains to Mixamo names RightArm/RightForeArm/RightHand and LeftArm/LeftForeArm/LeftHand, and maps chest to Spine. It does not currently use the requested BoneAttachment3D + TwoBoneIK3D + CopyTransformModifier3D chain. MeshyRig.PARENT records the expected hierarchy; direct per-asset inspection and fit of estimates remain pending. | High | OPEN — IMPLEMENTATION PENDING; SINGLE-MODIFIER ARCHITECTURE SELECTED |
| E3M8KQ4 | AUD-CHAR-022 | Support wrist reachable-annulus and third-person palm contact | Final CI #233 passed 412/412 with the target weapon-grip test executed. The earlier palm-contact failures came from the test applying a metre-converted palm offset to a skeleton-local bone transform. Corrected test units; production IK and acceptance threshold unchanged. | Medium | CLOSED — AUTOMATED REGRESSION VERIFIED; VISUAL QA NOT VERIFIED |
| E3M8KQ5 | AUD-CHAR-023 | First-person support-hand fore-end reach | CI run 51964747890 showed six Operative/Spacer first-person fore-end failures on arc_launcher, rail_sniper and scatter_gun; the same palm/wrist reach mismatch affected the shared first-person path. Shared helper correction committed; focused retest pending. | High | FIXED IN SOURCE — NOT VERIFIED |
| E3M8KQ3 | AUD-CHAR-010 | Far-LOD head leveling | `_hold_weapon()` returned from the far-LOD branch before applying `_level_head()`. CI #128 measured 9.583° head-up error in the far-LOD regression test. Added head leveling after animation and after near-LOD IK. Commit `356ec08ed9c6988d92fb5664dcc6770d906b0606`. | High | FIXED IN SOURCE — NOT VERIFIED |
| E3M8KQ2 | AUD-CHAR-009 | Weapon model tool-script settings access | `presentation/weapon_models.gd` (`@tool`) referenced the `Settings` autoload as a compile-time global. Run 51908324602 failed both export jobs at bake; the later `WeaponModels.has()` error cascaded from script compilation failure. Replaced with guarded SceneTree lookup and High fallback. Commit `dea8e594faa761dd24f3ef10aacfb273087244a5`. | High | FIXED IN SOURCE — NOT VERIFIED |
| E5A7N2P | AUD-CHAR-008 | First-person weapon support IK | Support wrist reach was clamped from the offset right wrist instead of the weapon Grip marker, shifting the left hand off the intended weapon line. | High | FIXED IN SOURCE — NOT VERIFIED |
| E5A7N2K | AUD-CHAR-006 | Arm IK modifier | Parent spine/collarbone rotations were changed inside HoldWeapon, then shoulder/arm globals were read before the affected subtree was refreshed. Replaced deprecated full-skeleton update with targeted child-transform refreshes and kept IK in the single post-AnimationMixer modifier pass. | High | FIXED IN SOURCE — NOT VERIFIED |
| E5A7N2M | AUD-CHAR-007 | Animation pause/resume | Animation delta accumulated while AnimationTree was inactive or animation detail was zero, creating a large resume step. `_advance()` now clears the accumulator in paused/uninitialized states. | Medium | FIXED IN SOURCE — NOT VERIFIED |
| E2P7M5Q | AUD-CHAR-005 | First-/third-person presentation handoff | Effective camera mode was split between TouchControls and Match; Match hid private viewmodel/arm nodes only after FirstPersonView had updated them, while local firing effects always used the FP muzzle. This left hidden FP processing active in TPS and could desync visible muzzle, flash and tracer. Centralized mode resolution in FirstPersonView after scope blending, moved visibility/processing ownership there, and routed local TPS recoil/flash/tracer through the body rig muzzle. | Medium | FIXED IN SOURCE — NOT VERIFIED |
| E77DJ13 | AUD-CHAR-001 | Animation cache | Added `RETARGET_CACHE_VERSION=3` metadata validation to generated/cached/baked AnimationLibraries, bumped the per-user cache key to v3, and made forced rebakes bypass memory and disk caches; outdated or unversioned resources are rejected. The read-only diagnostic now validates all four baked resources; regeneration and save/reload verification remain pending. | Medium | FIXED IN SOURCE — NOT VERIFIED |
| E82KM41 | AUD-CHAR-002 | Animation resources | Cache and baked-library paths previously accepted resources based on limited metadata checks. Validation for AnimationLibrary type and Transform3D `grip` metadata was added in commit `f581ad6285f02c359531b3d9c0039309b02f7037`. | Medium | FIXED IN SOURCE — NOT VERIFIED |
| E91QP26 | AUD-CHAR-003 | Skeleton / retargeting | Source and target validators enforce mapped parent topology and rest data. CI also exposed a source/target naming mix-up for the UAL pelvis position track; the source validator now compares against source key `pelvis` rather than target bone `Hips`. Imported topology, retarget bake and regression remain unverified. | High | IN PROGRESS — FIXED IN SOURCE, NOT VERIFIED |
| E64VX08 | AUD-CHAR-004 | Character presentation | Body yaw, upper-body aim twist, arm IK, and weapon grip changes have not received visual validation in actual gameplay scenes for the four core characters. | High | IN PROGRESS |
| E3M8KQ1 | — | Movement animation | `Move.MANTLE` previously fell through to ground locomotion; initially mapped to the airborne fallback; E7M4Q29 later added a dedicated core-four Mantle clip. | Medium | FIXED IN SOURCE — NOT VERIFIED |

| E6F1N92 | — | Runtime finger Skin setup | CI run 51819440861 showed the validator rejected all four core rigs because it expected nonexistent unnumbered finger-parent bones. Corrected the first phalanx parent contract to the existing hand bone and added a pre-build hierarchy regression. | High | IN PROGRESS — FIXED IN SOURCE, NOT VERIFIED |
| E4P9N31 | — | First-person arm extraction | Added complete mesh/surface/skin-array preflight and safe rejection before rig mutation. CI exposed invalid ArrayMesh test fixtures; tests now use valid PackedInt32Array bone indices and complete weight arrays while testing invalid values without malformed surfaces. | High | FIXED IN SOURCE — NOT VERIFIED |
| E7M4Q29 | — | Core-four Mantle animation | CI follow-up found all 211 accessor bufferView references were byte offsets, not indices. The preparation script now maps every reference to its unique bufferView index after validating all view ranges and the embedded BIN length; it writes only the generated derivative and preserves the original source. Python execution, Godot import, bake and playback remain unverified. | High | FIXED IN SOURCE — NOT VERIFIED |
| E8K4M2R | — | Weapon markers and IK | Transactional replacement and arm-chain preflight remain in source. CI exposed an invalid duplicate-marker test fixture using same-name siblings; the test now places the second marker in a separate branch. Production recursive lookup is unchanged. Post-fix regression remains unverified. | High | FIXED IN SOURCE — NOT VERIFIED |
| E2R8V6M | — | Retarget rest-frame correction | Main UAL and Mantle retarget paths use full orthonormal rest-frame correction; baked resources still need regeneration. | High | FIXED IN SOURCE — NOT VERIFIED |
| E9L2Q4A | — | Character preload dependencies | Low PBR albedo and selected/High mesh preload dependencies are aligned with runtime paths. | Medium | FIXED IN SOURCE — NOT VERIFIED |
| E4R7C9P | — | Core rig lifecycle | Core-four readiness, atomic setup rollback and first-person failure recovery are in source. | High | FIXED IN SOURCE — NOT VERIFIED |
| E9H2P6T | AUD-CHAR-009 | ArmoredRig Hips cache | CI exposed an undeclared `_b_hips` identifier used by IK validation and Skeleton3D refresh. Member declaration and `_cache_bones()` assignment are now in source; parser/GUT/runtime verification remains pending. | High | FIXED IN SOURCE — NOT VERIFIED |
| E6T3P9Q | — | Finger curl rest frames | Parent rest frames are snapshotted before curl mutation to avoid iteration-order drift. | Medium | FIXED IN SOURCE — NOT VERIFIED |

## Severity guide
- Critical: data loss, security exposure, or game-blocking failure.
- High: major gameplay/presentation failure or broad character/platform impact.
- Medium: localized correctness or reliability risk.
- Low: limited polish, maintainability, or non-blocking issue.

Do not mark an issue resolved solely because code was edited. Every status transition must be appended to [Issue History](ISSUE_HISTORY.md) using the same permanent issue ID.

## 2026-12-25T15:26:22+03:00 — Phase 2 topology regression review
- Static review of the UAL source validator, target validator, retarget-cache acceptance, and read-only diagnostic found no further production-code defect that can be safely proven without imported Godot resources or runtime evidence.
- Improved regression coverage instead: all mapped parent edges are now individually tested for validator rejection, including all four core target rigs. QA-CHAR-036; commit `b6be973a5566237fe2e5ea25d19968e55325fcb7`.
- Negative finding: no additional hand/weapon pose tuning or dedicated Mantle implementation is justified from static source alone; the dedicated clip was subsequently integrated under E7M4Q29; only imported-resource and visual acceptance remain pending.
- NOT VERIFIED: no Godot parser, tests, imports, bake, runtime, or visual inspection executed.

## 2026-12-25T15:28:11+03:00 — Retarget source preflight
- Static finding: _retarget_to() previously accepted multiple source AnimationPlayers/Skeleton3Ds by selecting element zero and could skip missing required clips; invalid clip durations were not rejected until after generation, despite being used in the sampling frame-count calculation.
- Added exact-one node validation and pre-sampling clip presence/resource/duration validation. Added source-preflight regression coverage (QA-CHAR-037; FIX-CHAR-025; commits 567b50dacd1c9ab4cdbca82a5354a67e654c2073, 9e934b372cedba24f8828327d50e016fbc52763c).
- NOT VERIFIED: no Godot parser/tests/import/retarget/runtime/visual checks. E82KM41/E91QP26 remain open pending imported source data and runtime acceptance.

## 2026-12-25T15:32:34+03:00 — UAL source animation track-path integrity
- Static call-path review found _retarget_to() extracted mapped bone names from NodePath subnames but did not ensure the node-path portion resolved to the actual UAL Skeleton3D. This could accept a mapped track aimed at another node with the same bone name.
- Added pre-sampling validation for mapped node paths, duplicate mapped tracks, key counts/times/values, and non-empty mapped rotation data. Static source bones remain optional by design; no requirement was added for all 22 bones to animate in every clip.
- Regression source and read-only diagnostic updated. FIX-CHAR-026; QA-CHAR-038; event EVT-20261225-153425-01.
- NOT VERIFIED: no Godot parser/tests/import/retarget/runtime/visual execution. No original or generated assets changed.


## 2026-12-25T15:47:56+03:00 — Core Meshy Skin body-bind completeness
- Static finding: `_finger_skin_errors()` required all 30 finger/thumb binds but did not require the mapped body-bone binds used by the full character mesh. A Skin could pass while missing mapped body binds.
- Added a required bind check for every `MeshyRig.BONE_MAP` target, plus regression coverage using a Skin that retains every finger bind while omitting body binds.
- Scope: Sentinel, Vanguard, Operative, Spacer. No original or generated assets changed.
- E91QP26; FIX-CHAR-027; QA-CHAR-023; event EVT-20261225-154756-01; commits 3e333e95714870dbf67c661b8df135469237b88c, d008c6932297bb465b57bb5f43b715d4289e7ec7.
- NOT VERIFIED: no Godot parser, GUT test, import, retarget, runtime, build, CI, or visual validation.


## 2026-12-25T15:56:00+03:00 — First-person arm mesh extraction integrity
- First-person arm extraction now preflights all visible skinned surfaces before mutating the rig. It validates triangle topology, vertex/index bounds, 4/8 influence array lengths, finite normalized-range weights, and Skin bind indices; it accepts both documented integer/float bone-index arrays and Float32/Float64 weight arrays, generates indices for valid non-indexed triangles, and rejects incomplete cuts so the caller can fall back to its next rig. Degenerate shoulder segments are ignored safely.
- Added regression coverage for non-indexed float-bone surfaces, out-of-range bind indices, truncated weights, and zero-length shoulder segments.
- Scope: existing first-person character presentation only. No source assets, GLBs, meshes, skins, animations, gameplay, Lobby, or boot files changed.
- Issue E4P9N31; FIX-CHAR-028; QA-CHAR-024; event EVT-20261225-155600-01. Source commits c372975752355ec132c3d1cfaa5c338253354eea and 6a922a38011736a74b2a6a8ea36e08d93ee27adb; test commit d7b53ded028f18a60d8431064231e0f3c927f935; branch phase-2/first-person-arm-mesh-preflight.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser, GUT tests, import, runtime, build, CI, or visual checks were run. Rollback: revert these three commits on this branch.


## 2026-12-25T16:17:08+03:00 — Mantle animation source and integration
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


## 2026-12-25T16:23:16+03:00 — Dead remote character modifier lifecycle
- Static call-path review traced `PlayerVisual.update_from()` dead-state handling to `_set_detail(false, 0)`, and `PlayerVisual._set_detail()` forwards changed detail to `rig.set_detail()`.
- `ArmoredRig.set_detail()` previously kept `HoldWeapon.active` true for every detail value. The official Godot 4.7 `SkeletonModifier3D` reference states that an active modifier processes, so the dead/hidden rig still retained the modifier's processing eligibility.
- Changed activation to `anim_every > 0`. This preserves the modifier for near, far and off-screen animation rates; only the zero-rate paused/dead state disables it. Existing detail restoration on respawn re-enables it.
- Added regression source for zero-rate disable and far/near re-enable. This is a source-level lifecycle fix, not a measured performance result.
- Issue E5R8N2L; FIX-CHAR-030; QA-CHAR-026; event EVT-20261225-162316-01. Source e8173a2db1da8dacce2d64fb82181b1fa22065ba; test 352aefe2805f162f39fca8838a5728ee76caa5e6; branch `phase-2/dead-character-modifier-idle`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser, GUT, runtime, frame-time, memory, build, or CI validation was run.

## 2026-12-25T16:32:56+03:00 — Low-tier character preload dependency correction
- Static call-path evidence: `MatchPreload.paths()` appends `MeshyRig.paths()`, then `MatchPreload.run()` loads every path. The Low tier's returned appearance path was the legacy `*_mat_low.tres` (stylized shader and `*_flat.png`), but `MeshyRig.make_tier_material()` creates the actual runtime PBR material from `*_albedo_1k.png` and never uses that legacy material.
- Fixed `MeshyRig.paths()` to select one tier once and use `tier_appearance_preload_path()`: Low returns the actual 1K albedo; Medium/High return their material resources.
- Added `test_tier_preload_paths_match_runtime_materials` for Sentinel, Vanguard, Operative and Spacer, including resource existence assertions.
- All four albedo import sidecars were read from the current branch and expose S3TC/ETC2 imported outputs. Binary texture payloads and Godot imports were not opened or executed in this work session.
- No original or generated asset, scene, gameplay, Lobby or boot file was modified; legacy low-tier materials were retained.
- Issue E9L2Q4A; FIX-CHAR-031; QA-CHAR-027; event EVT-20261225-163256-01. Source commit 0021892f5ad2ebb918de57efc87a28c8329d536b; test commit ddf9feb926d2825dd4009f9b6663dce0c974043c; branch `phase-2/low-tier-character-preload-fix`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser, GUT, import, runtime, performance, build, CI or visual checks were run.


## 2026-12-25T16:34:53+03:00 — First-person High mesh preload dependency
- Static evidence: `MeshyRig.make_first_person()` replaces the Meshy body mesh with the High tier mesh, but Low/Medium `MeshyRig.paths()` previously returned only the selected body mesh. The High mesh needed for the first-person arm cut was therefore absent from the match preload list.
- Added selected-tier + High mesh dependency selection for Low/Medium; High is not duplicated. Regression covers all four core characters and all three tiers.
- E9L2Q4A; FIX-CHAR-032; QA-CHAR-028; EVT-20261225-163453-01. Source 77eae9abf98dff405a5e7033a307ea18b034f62a; test e278e67779eb72207b3b0468ad9d199bab16bcdc.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/build/CI was run; no assets were changed.


## 2026-12-25T16:41:03+03:00 — Core character initialization and first-person recovery audit
- Static call-path evidence: setup failures were not communicated to consumers. Core `MeshyRig.setup()` returned void and could leave `_model` null; `FirstPersonView.set_character()` immediately invoked `make_first_person()`, whose Meshy override dereferenced the null model. PlayerVisual continued sending render/hit/fire callbacks, while ArmoredRig animation and detail methods assumed valid runtime nodes. First-person conversion also swapped to High mesh before cut success was known.
- Root cause addressed as a lifecycle contract, not a single null check: `CharacterRig.is_setup_ready()`; core Meshy setup readiness only after all required resources and runtime nodes are committed; centralized rollback; safe first-person preflight/mesh restoration; consumer guards and distinct fallback handling.
- Regression coverage added for uninitialized rigs, failed extraction rollback across four characters, PlayerVisual failed-rig callback suppression and successful core readiness.
- No art assets, gameplay simulation, Lobby scenes, or `boot.gd` changed. Secondary Soldier/Medic/Police/Hacker rig internals were not audited or modified; only the base readiness contract defaults to the historical ready state for existing non-core rigs.
- E4R7C9P; FIX-CHAR-033; QA-CHAR-029; EVT-20261225-164103-01. Source commits: 553a498a5cc7d366af567a718e4a56aec48c508d, 146c9dfdee223ba6a11b5665e623fe8ff660895f, 236c843b3ac73613b769a1777fb4858793925449, 4759f110d33c6e93a031aa8afd92ca2365e1e83f, ed1611d8c7c5a336106c511dc5aa9ae9c09b8e88, b67be6cb73d254daea6c4c1ceabf5f2aabd1f687, 4dd0f795bff7414734669ffc91c2abb4fa5b05dd. Test commits: 56196a763ddd8af48af5cbce703247da19fcf88f, 6cf0bcc361ed7c42942edcec8de4d715cc6567d8. Branch `phase-2/character-initialization-recovery`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser, GUT, import, retarget bake, runtime, visual, performance, build or CI checks were run.

## 2026-12-25T16:48:44+03:00 — Core retarget rest-frame audit and correction
- Read the current branch source for the main retargeter, external Mantle retargeter, source/target skeleton validators, bone-rest sampling, weapon grip conversion, arm IK, first-person pose flow and finger-bone generation.
- Root cause: the two retarget paths used a shortest-arc quaternion aligning one child direction. This constrains only one axis and cannot preserve the remaining roll/twist orientation. The main path then copied the parent's correction to bones without a chain child; hand_r therefore did not receive a hand-specific frame correction. This is a code-path finding; imported skeletons and final poses have not been inspected in Godot in this session.
- Replaced the duplicated direction-only logic with a shared full orthonormal rest-frame correction for every mapped bone in both paths. Increased the retarget cache contract to v3 and the separate Mantle cache contract to v2 so older cached results cannot be reused silently.
- Added a regression fixture that holds the child direction constant while rotating the rest frame around that axis; the test verifies the direction-only correction fails and the full-frame correction aligns all axes.
- Godot 4.7 official retargeting documentation states that shared animation tracks alone are insufficient when skeleton bone rests differ, and the Skeleton3D documentation distinguishes bone rest and bone pose. This supports treating full rest-frame compatibility as a required retarget concern; it does not replace runtime visual QA.
- Issue E2R8V6M; FIX-CHAR-034; QA-CHAR-030; event EVT-20261225-164844-01. Source commits 34f7f57e2700da92753bfe9eab515e9fc8a8c62d and 9cde3b8f33671d31d49ef6a6cb0fc42bf69e5298; test commit 7faadc3fe5ff1d3959d4f6561aebbe5aa7b92a99; branch phase-2/full-rest-frame-retargeting.
- NOT VERIFIED: no Godot 4.7.2 parser, GUT, import, retarget bake, runtime, visual, performance, build, or CI checks were run. The UAL and core GLB files are Git LFS pointers in the connector; no binary assets were downloaded or modified. Existing v2 baked *_anims.res resources remain unchanged and must be regenerated during the planned bake stage.

## 2026-12-25T16:52:21+03:00 — Finger curl coordinate-frame audit
- Read MeshyRig._hand_frame() and _curl(), the generated finger-bone hierarchy, existing Skin validation, and current four-character finger regression coverage.
- Root cause: the same hand-space curl axis was passed directly to set_bone_rest()/set_bone_pose_rotation() for every joint, even though the second and third joints are expressed relative to their rotated finger parents. The thumb path also used get_bone_rest(next).origin (child-local coordinates) together with the hand-space palm normal. Because the loop mutated earlier thumb parent rests before calculating later axes, thumb directions were not sampled from a stable rest pose.
- Added conversion from hand space to each joint's parent rest frame. Thumb axes are calculated from global rest positions, converted into hand space, and cached locally before any rest mutation. No curl angles, Skin weights, or assets changed.
- Added a synthetic regression with a rotated finger parent; existing four-character finger and curl-idempotence tests remain.
- Issue E6T3P9Q; FIX-CHAR-035; QA-CHAR-031; event EVT-20261225-165221-01. Source commits c5a9a9ded9e1a00c139988b3d1b95eefccfc975c and 952ead6bbf10ccd31d70f7261468cc86f719c21f; test commit 3bbb67c2a68f4cd1ab3836c29cd8695b38491ef; branch phase-2/full-rest-frame-retargeting.
- NOT VERIFIED: no Godot 4.7.2 parser, GUT, import, runtime or visual checks were run.


## 2026-12-25T16:58:29+03:00 — Finger-chain rest-frame snapshot correction
- Follow-up audit of FIX-CHAR-035 found an incomplete coordinate-frame fix: _axis_in_hand_parent() recomputed the parent's global rest frame inside the mutation loop. Curling proximal joints changes descendant global rest frames, so distal curl axes could still depend on finger iteration order.
- Added _finger_parent_rest_frames() to snapshot all relevant parent frames before any joint mutation, plus _axis_in_rest_frame() to calculate each axis from the immutable snapshot. _curl() now uses the original hand and parent frames for the entire operation.
- Added test_meshy_finger_curl_parent_frames_are_stable_during_mutation. It captures the proximal frame, simulates its curl, and checks that the distal axis remains derived from the original frame rather than the mutated one.
- This is a completion of the same E6T3P9Q root issue, not a duplicate issue. FIX-CHAR-036; QA-CHAR-032; EVT-20261225-165829-01. Source and test changes are on branch phase-2/finger-chain-rest-frame-stability.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/visual checks were run. No GLB, Skin, baked animation, mesh, scene, gameplay, Lobby, or boot assets were modified. Existing v3 retarget and v2 Mantle cache resources remain pending regeneration in Phase 11.


## 2026-12-25T17:06:07+03:00 — Weapon marker and arm-IK contract audit
- Inspected `ArmoredRig._cache_bones()`, `_hold_weapon()`, `hold_model()`, `_pose_arms()`, `_pull_back()`, `_within_reach()`, `_reach()`; `MeshyRig._grip_local()` / `_fp_hand()`; `FirstPersonView._show_weapon()` / `update_view()`; `WeaponModels.instantiate_with()`; and the hold-preview editor tool.
- Root cause: `hold_model()` used direct child lookups for Grip/Support despite its documented nested-marker contract, and queued the old weapon for deletion before validating the new model. FirstPersonView similarly changed the current ID and hid all existing weapons before validating a replacement. Both paths trusted marker presence. Arm IK assumed both cached chains and rest lengths were valid before indexing/solving.
- Implemented one shared recursive unique-marker contract for Muzzle/Grip/Support, finite/non-singular transform checks, transactional replacement in third- and first-person presentation, recursive marker use in muzzle/grip paths, and arm-chain topology/rest-geometry preflight.
- Added regressions for nested marker transforms, missing/duplicate markers, and preservation of the previous held weapon when a candidate is invalid.
- Files: `presentation/weapon_models.gd`, `presentation/characters/armored_rig.gd`, `presentation/first_person_view.gd`, `tools/hold_preview/hold_preview.gd`, `tests/unit/test_character_rig.gd`.
- Issue E8K4M2R; fix FIX-CHAR-037; QA QA-CHAR-033; event EVT-20261225-170607-01. Commits: d0f02e0a0a69f94dd29911e26923227125dfa5ac; 19f703a7ff903e2bdfdfe9dfd64977820125506f; 242ca9cd58794d32bfc4732ac57ded10b54a3556; 452473ebe651c3e3243ce39494c822e5d2e40dc2; 6afb347d7a5ed93db5922399cf77c936628c5123; 2b523fd22517f868d7a1affe495a3401ec99be79; f0f378e611e3a50cee6fc31946378c73b979f9ed.
- NOT VERIFIED: no Godot parser/GUT/import/runtime/visual checks were run; no character/weapon assets, scenes, gameplay, Lobby or boot files were modified.


## 2026-12-25T17:07:54+03:00 — Weapon grip source read-back correction
- Read back the newly edited `ArmoredRig._weapon_arm_setup_valid()` and `WeaponModels.marker_errors()` implementations. Detected two literal trailing backslashes on six arm-validation continuation lines and two weapon-transform continuation lines, which would not be valid GDScript continuation syntax.
- Corrected each to one trailing continuation character and re-fetched both source files. This was a source-text correction only; no parser or tests were run.
- Event EVT-20261225-170754-01; corrective commits b93a88591fc5322626c4a33dc07b5ab2fded388f and cc355e700667c16e40d09db28db16df4932f8e04.


## 2026-12-25T17:08:44+03:00 — Cross-weapon and core-character coverage
- Added regression source iterating all seven entries in `WeaponModels.MODELS`, checking marker contract and non-degenerate muzzle/support offsets. Added a four-character setup regression checking both cached IK chains for Sentinel, Vanguard, Operative and Spacer.
- Test commit 71ffafbe26bef17f3f579525b71a672d25563728; event EVT-20261225-170844-01. No tests were run.


## 2026-12-25T17:10:15+03:00 — Pre-tree weapon marker transform correction
- Checked Godot 4.7 Node3D docs: `global_transform` fails to identity and `global_position` to zero outside the SceneTree. Weapon candidate validation occurs before attachment, so the earlier use of those properties would have made marker transform validation ineffective and would have broken unparented `grip_shift()` calculations.
- Added `marker_transform_in_root()` that composes Node3D local transforms from the marker up to the weapon root. Updated marker preflight, grip shift, ArmoredRig marker caching, and regressions to use this root-local transform independent of tree membership.
- Event EVT-20261225-171015-01; commits 101b5c9b245ae5c5779d206842aa8eaa2c646e54; b186bf759d459a502aa8ad12ad97f90e5cb77cf4; f11efdc98be60d59ef4209e9daa7c560fdd217c6; ca16c154efa7f259c8f946a9441e41e328a8264f. NOT VERIFIED: no Godot parser/GUT/runtime/visual execution.


## 2026-12-25T17:11:22+03:00 — Cache resolved weapon markers
- Godot 4.7 Node.find_children() docs warn descendant searches can be slow. Static review found FirstPersonView would otherwise resolve Grip and Support recursively on every view update, and ArmoredRig muzzle queries also searched repeatedly.
- Added cached Muzzle/Grip/Support references at weapon attach/switch time. Per-frame first-person posing and muzzle access now reuse references. No performance measurement was made.
- Event EVT-20261225-171122-01; commits 9312807402fe0465ce6bec1b7023b7ad618adc0d and 0cf456f11c3364c3701eb267d1b7ff2ff7360c75. No parser/GUT/runtime checks.


## 2026-12-25T17:12:37+03:00 — Empty-hand weapon state audit
- Static review of the documented `hold_model(null)` contract found that the model and marker refs were cleared but `_weapon_id` and hold-transition state remained stale. This could make a later selection of the same ID return early.
- Clear now resets the ID, hold-ready state and switch timer; regression checks the empty-hand contract. Event EVT-20261225-171237-01; source 5ab5ecbc952b2db9a5210aea76351c3ed34663e7; test 79d8773af0f64752382a5bb7240a40a640972690. Not run.


## 2026-12-25T17:13:21+03:00 — Support marker assertion scope correction
- Clarified the all-weapon test's assertion message so it describes only the Support-to-Grip weapon-local offset range. It does not claim that the marker is reachable from a character's shoulder or that the hand visually contacts it.
- Event EVT-20261225-171321-01; test commit d0b227aa4e9ee473d0d72916f15a769b3599e5aa. Not run.


## 2026-12-25T17:14:36+03:00 — Cache arm IK preflight outside frame loops
- Review found the first implementation called the full topology/rest validation from `_hold_weapon`, `_pose_arms`, `_pull_back`, `_within_reach` and `_reach`. This duplicated skeleton queries and finite checks across one frame.
- Moved full validation to `_cache_bones()`; runtime paths now read a cached boolean. Missing arm bones are recorded with empty rest data before any invalid bone rest access. Updated synthetic regression to run the same one-time validator.
- Event EVT-20261225-171436-01; source de0c0eb9c5a5d8a5a941efcac4a9bda3420be79a; test 7aace230bae62c88d1fb42430adf5b85c7fca061. No parser/GUT/performance measurements.


## 2026-12-25T18:38:31+03:00 — Documentation reconciliation audit
- Reconciled the current-state audit index with source fixes already present in the Stage 2 integration branch: first-person arm extraction, dedicated core-four Mantle integration, weapon marker/IK integrity, full rest-frame retarget correction, preload dependencies, rig lifecycle recovery and finger parent-frame stability.
- Corrected the retarget and Mantle cache contracts to versions 3 and 2 respectively. The core-four baked resources have not yet been regenerated or validated; this remains a Phase 11 task.
- The earlier "no dedicated Mantle clip" finding is retained as historical discovery, not as current state. The dedicated clip is now integrated in source.
- No source code, scenes, gameplay, Lobby, boot flow or assets were changed by this documentation correction. No tests/build/CI/runtime checks were run.
- Working documentation branch: phase-2/documentation-reconciliation; based on phase-2/first-third-person-integration.


## 2026-12-25T20:05:44+03:00 — SafetyVault complete bufferView reference correction
- CI run 51816944105 exposed accessor 1 still pointing to byte offset 40668 after the previous script corrected only accessor 14.
- Static inspection of the original GLB found 211 accessors and 211 bufferViews; all 211 accessor references uniquely equal a bufferView byteOffset. Every bufferView byte range fits within the embedded BIN buffer (659276 bytes).
- Updated `tools/prepare_ual2_safety_vault.py` to map all accessor references from byte offsets to actual bufferView indices and validate the complete mapping before writing the derivative. Original GLB remains unchanged.
- Commits: `02dac3b59fa8170daa158c680157f500f2bc883e`; literal GLB chunk-marker correction `696f40c6f2f9e0ca89ce159282d243d703da5b9d`.
- Static structure verified only. The Python script, Godot import, retarget bake, runtime, tests and CI have not been run.


## 2026-12-25T20:40:16+03:00 — CI 51820940775 follow-up source and fixture fixes
- Reviewed the complete Unit Test job log: 391/402 passed, 11 failed. Import and Layer Check passed.
- Source changes: base rig hip cache falls back from Hips to pelvis; head leveling refreshes the chest subtree before reading the head parent; _arms_only() accepts absent index arrays for valid non-indexed triangle surfaces; raw weight ranges are validated before ArrayMesh normalization; malformed candidate weapon rejection is a warning rather than an engine error.
- Test changes: register the default AnimationLibrary before adding clips; include existing head_end/headfront helper binds in the synthetic Sentinel Skin skeleton; use unparent_bone_and_rest() with an explicit mutation assertion and restore original local rest; test raw out-of-range weights directly.
- Source commit e572c30ea4c78f2c56e5eb92f481e1a1d4119fa6. Test commits 4a91951a1d62f612b4d920805a9b561a1211b1f6, 4c287d727d28c23b77d597fe645d5eb6a40abf00, and 3b70faf99b0ad5b3d1469e11d5db71d21fb3a138.
- Verification boundary: source read-back only. Godot is not installed in the current execution environment; no local GUT/parser/import/build/export was run. The available GitHub Actions connector does not expose workflow_dispatch; no new run against the new SHA could be launched. Previous CI run tested dc6a92c, not these fixes.
- Remaining: verify far-LOD head angle, all parent-topology regressions, the four core character setup paths, and weapon grip tests in Godot 4.7.2. No original assets/scenes/gameplay/Lobby/boot files changed.


## 2026-12-25T21:01:13+03:00 — Four remaining Meshy validation regressions
- Reviewed the exact Unit Test job for run 51823875561 (commit 858c63898dd4ff52a34bf22aee2a6b5a80c9a672): 398/402 tests passed; four test cases failed.
- The failing cases were grouped into default-library source animation preflight, target skeleton parent topology, UAL source skeleton parent topology, and finger Skin mapped-body binds.
- Changed presentation/characters/meshy_rig.gd to inspect the live default AnimationLibrary, compare named parent edges, and enumerate all mapped body binds from BONE_MAP. Changed tests/unit/test_character_rig.gd to use direct reversible parent mutations and explicit fixture/error assertions.
- No character GLBs, Skin resources, meshes, scenes, gameplay, Lobby, or boot files were changed.
- No Godot executable is installed in this environment. No parser, GUT, import, runtime, visual check, build, export, or CI was run after the changes. Status: FIXED IN SOURCE — NOT VERIFIED.


## 2026-12-25T21:15:38+03:00 — Final remaining zero-duration animation test isolation
- Source evidence: CI run 51826612481 tested a265ab99d70c64dcaa568d90fbe753a4c034ea21 and reported 401/402 passing, with only test_meshy_source_animation_preflight_rejects_missing_and_invalid_clips failing at the zero-duration assertion.
- Read-back confirmed MeshyRig._source_animation_errors() already checks !is_finite(animation.length) or animation.length <= 0.0 before examining tracks.
- Replaced the ambiguous populated-animation fixture with a new trackless Animation whose length is explicitly 0.0; the test now asserts the pre-registration value, add_animation() result, resource identity, and post-registration length.
- Scope: tests/unit/test_character_rig.gd only; no runtime/production code or original assets changed.
- Verification: GitHub source write succeeded and commit was created. Godot 4.7.2/GUT not available here; no test, build, export, or CI was run. Status: FIXED IN TEST SOURCE — NOT VERIFIED.


## 2026-12-25T21:25:28+03:00 — CI 51828158702: correction of two character test failures
- Evidence: GitHub Actions run 51828158702, job 160230514084, 400/402 passing; test_character_rig.gd reported two failing cases.
- Animation duration: Godot 4.7.2 source scene/resources/animation.h defines ANIM_MIN_LENGTH 0.001; Animation::set_length() clamps lower values to this minimum. The prior zero-duration test assumption was invalid. The test also called remove_animation() on an already removed clip, generating an unexpected error and leaving the clip absent for later assertions. Fixture now uses INF to test the validator's non-finite guard, restores a valid clip, and frees AnimationPlayer through GUT.
- Far LOD head: test used a hard-coded PI-only model transform for expected rig-space up, ignoring Skeleton3D's imported local transform. Expected vector now uses the actual skeleton-to-rig basis.
- Scope is tests/unit/test_character_rig.gd only; production code and assets unchanged. Commit 2525f856d66a5bbd4e21cc25b9e470dd50e553d1.
- No rerun or local verification. Status: FIXED IN TEST SOURCE — NOT VERIFIED.


## 2026-12-26T01:52:56+03:00 — Character body visibility failure-path mitigation
- Reviewed the exact current branch sources for PlayerVisual, MeshyRig, CharacterRig, ArmoredRig, RenderLayers, FirstPersonView, match rendering, menu hero setup, Android export filters, and the relevant character tests.
- Confirmed the source had a destructive failure path: MeshyRig only considered the core character ready when its AnimationTree and HoldWeapon modifier existed; a failure after constructing the skinned body freed the model, and PlayerVisual hid the rig. Android CI logs do not include runtime execution on the user's device, so this path is a credible source-level failure mode, not a confirmed explanation of the device report.
- Implemented a defensive mitigation: mesh/material tier fallback; explicit mesh/model visibility; body readiness committed before optional animation setup; static-body retention when retargeting or animation/modifier setup fails. Added focused regression tests.
- Files: presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd. Development/QA records updated. Commits: 0ed2275a79d21c401bb0db780b577fdbf3c88322; docs commit 2ed2090aa2c0a73dac399b435d1ce66d7dad92a0.
- No assets, gameplay simulation, Lobby scenes, boot.gd, or scene files changed. No Godot executable/device runtime available; no parser/GUT/build/export/CI was run. Status: SOURCE MITIGATION COMMITTED — NOT VERIFIED ON ANDROID; exact runtime trigger remains open.



## 2026-12-26T09:10:00+03:00 — Root-cause audit: static core characters and missing weapon/FP arms
- Re-read the live branch sources and run 51860620000 logs. The test log showed all four baked Meshy animation resources were rejected for outdated retarget/mantle metadata and missing Mantle. The runtime source fallback points to `art/characters/ual/UAL1_Standard.glb`, which Android's export preset excludes. The build action imported assets but had no step to regenerate the four core `*_anims.res` libraries.
- Confirmed dependency chain: failed library -> no `AnimationTree` / `HoldWeapon` -> no locomotion or procedural weapon placement; first-person extraction returns false when `_tree` is null. This is a source/build-pipeline explanation strongly matching the user's report; the exact APK contents and runtime branch were not directly inspected on device.
- Implemented a build-time rebake and validation tool, wired into Android and desktop/web export jobs. Restored 15 m / 30 m IK/animation LOD distances documented by the existing character main-thread benchmark.
- Files changed: `tools/bake_meshy_animations.gd` (new), `.github/workflows/ci.yml`, `presentation/player_visual.gd`, `tests/unit/test_character_rig.gd`.
- No original assets, scenes, gameplay, Lobby, or boot files changed. No CI/GUT/build/export/device verification was run. Status: SOURCE FIX COMMITTED — NOT VERIFIED.

- Follow-up hardening of the bake gate: the script now fails export preparation if any directional clip is absent, the two-arm IK chain is invalid, the Pulse Rifle cannot attach, or first-person arm extraction fails. Commit 0f672d099532fedb05a250f9bcab20f32bac29d3. No Godot execution performed.


- E3M8KQ3: far-LOD head leveling was skipped because the hand-anchored weapon branch returned before the head correction. Run 51909341809 had 404/405 passing tests; the sole failure measured 9.583° against a <3° limit. Source fix `356ec08ed9c6988d92fb5664dcc6770d906b0606` applies head leveling after scheduled animation. NOT VERIFIED.


## 2026-12-26T10:07:23+03:00 — Repeat CI failure / head pose cache refresh
- Inspected run `51911709211` and its Unit Tests job logs. The run used branch `fix/phase-2-test-failures` at `a73c0eec7be7097b027a8811a481b2bf9e9ede9a`; 404/405 tests passed and the same far-LOD head-angle assertion failed at 9.583°. Android, desktop and release jobs were skipped.
- Re-read `ArmoredRig._level_head()`: the earlier fix had already added calls in far and near paths, so the prior root-cause statement (missing call) was incomplete. The helper set the local head pose rotation but did not force-update the head bone's child transform cache afterward.
- Added `_skeleton.force_update_bone_child_transform(_b_head)` immediately after the rotation setter. Commit `eadb051e428d9bbb19638cafefc39dad19f6fe50`.
- No tests or CI were run after this change. Status: SOURCE FIX COMMITTED — NOT VERIFIED. No APK from run #132. No assets, scenes, gameplay, Lobby, or boot files changed.


## 2026-12-26T10:48:00+03:00 — CI #137 confirms unchanged far-head angle; switch to instrumentation
- Run `51914020687` tested `efbba330aff92caa3e185b52178608dd3b361d4a`; unit job failed only `test_far_detail_keeps_weapon_in_hand`, with 9.5832745° vs <3° (404/405 passed). Export jobs skipped.
- The production change adding `force_update_bone_child_transform(_b_head)` had no effect on the measured angle. This rules out treating stale child-transform refresh as a sufficient root-cause fix. Combined with the prior failed call-placement change, stop speculative production edits.
- Added test-only diagnostics to expose head/rest vectors and local/global/parent bases plus aim/animation state. Commit `54843b4c6d5d1d46534961d861a462dc09e0c1a0`. No execution after this instrumentation.

## 2026-12-26T11:40:16+03:00 — Trace and correct far-LOD head rest-space conversion
- Run 51918461552 (#141) repeated the exact 9.5832745° head-angle failure (404/405 passed). This disproved the prior assumption that the issue was only a missing helper call or stale child transform.
- Traced the runtime path from `ArmoredRig.animate()` through manual AnimationTree advance, Skeleton3D bone pose evaluation, `HoldWeapon` modifier, `_level_head()`, and the test assertion.
- Found that the desired head basis was converted into parent space but not into the head bone's pose space: the bone's local rest basis was missing from the `set_bone_pose_rotation()` conversion. Applied `head_rest_local.inverse() * parent_global.inverse() * upright`.
- Added final-modifier sampling through `modification_processed` to avoid reading an intermediate pose. Commits: source `c02d8b8c59b92be2af483961025256507041997e`; test `49f6e8b9d1f16c8e66d9ecc6c1d03e4211b0a84d`.
- NOT VERIFIED: no Godot/GUT/CI execution after changes. No APK. No unrelated files/assets/scenes/gameplay/Lobby/boot changed.

### AUD-CHAR-014 — Existing finger rig implementation audit (2026-12-26T12:37:16+03:00)
- Current branch already contains tools/rig_meshy_fingers.gd, presentation/characters/meshy_rig.gd finger hierarchy/curl logic, and derived finger mesh + Skin resources for all four core characters.
- Uploaded source GLBs are byte-identical to the four repository LFS objects (SHA-256 recorded in ISSUE_HISTORY.md, event EVT-20261226-123716-01).
- All four Skin resources were fetched and parsed: bind_count=54, 54 named binds, exactly 30 finger binds (15 per hand), and no missing expected names.
- Runtime setup validates Skin binds, adds the bones, assigns the derived mesh and Skin, then applies right grip / left support curl. Tests cover finger axis conversion, stable parent frames, idempotence, first-person mantle opening/restoration and Skin validation.
- Structural evidence: VERIFIED. Godot execution and visual deformation: NOT VERIFIED. No source/asset changes made during this audit.
- Review risk: the generator derives finger locations and weights heuristically from hand-space geometry; source comments assume fingers extend along +Y and use a fixed knuckle threshold. This needs runtime visual validation on all four characters before calling the finger rig production-ready.


### AUD-CHAR-015 — Finger generator empty-sample fallback
- Reviewed `tools/rig_meshy_fingers.gd` directly on `fix/phase-2-test-failures`.
- Found that `_slice()` fabricated a finite point when no vertices fell within the requested height band, allowing chain fitting to continue without geometric evidence. The thumb-root centroid similarly divided by `maxi(n, 1)`, silently turning zero samples into `Vector3.ZERO`.
- Hardened both paths to fail closed: empty slices return a non-finite vector caught by existing chain validation; thumb-root fitting requires at least three samples.
- Source commit: `e2eef339cfcd38244420e27c70a7141d07505e12`.
- Static source review: VERIFIED. Godot parse/tool run, generated-resource comparison, and visual deformation: NOT VERIFIED. The equal-width X-band segmentation remains a heuristic risk.


### AUD-CHAR-016 — Trigger-safe right index pose
- `MeshyRig.GRIP_CURL` previously applied [25°, 50°, 35°] to the right index finger, curling it onto/near the trigger despite the user's reference requiring an extended index finger outside the trigger guard.
- Changed the right grip Index curl to [0°, 0°, 0°], leaving the finger in its authored extended rest pose. Added a source-level regression assertion; the other fingers retain their grip curl.
- Source/test commits: `a74dbd7b7469e347771f585542d46b89db7b953a`, `27b653a24209e61c8fa8b878d16bfa4dbae10fe7`.
- Structural source review: VERIFIED. Godot/GUT and visual clearance: NOT VERIFIED.

### AUD-CHAR-017 — Backward movement body-facing decision
- `sim/player_movement.gd` sets `body_yaw` to `s.yaw` only while AIM is held; otherwise it turns toward `wish_dir`, including a backward wish direction.
- `ArmoredRig.animate()` computes local velocity relative to `state.body_yaw` and feeds `Jog_Back` only when the body remains facing the view. Thus non-aim backward input becomes a turn toward travel, while aimed backward input is a true backpedal.
- No gameplay/simulation source changed. User approval is needed to change the non-aim facing policy; keep E64VX09 open until that design decision is made.


### AUD-CHAR-018 — View-facing directional locomotion
- User approved preserving view-facing body orientation during non-AIM and AIM directional movement.
- `sim/player_movement.gd` now assigns `body_yaw = s.yaw` while directional input is active, regardless of AIM. AIM continues to align body/view while stationary. Slide remains momentum-facing because slide velocity drives its trajectory.
- This removes the previous non-AIM turn-toward-`wish_dir` policy. It does not change movement velocity or acceleration calculations.
- Source commit: `0515cb2f0ad55361cc9bcb861383db6d64754c05`.
- Static diff/read-back: VERIFIED. Godot parser/tests, host-client determinism, and in-game animation: NOT VERIFIED.


### AUD-CHAR-019 — Render-frame locomotion orientation
- Root cause: `PlayerVisual.update_from()` interpolates the character root yaw but passes the current, non-interpolated simulation state to `ArmoredRig.animate()`. The rig used `state.body_yaw` for local velocity and aim twist, so the visible body and directional BlendSpace could use different yaw frames during turns.
- Fix: derive local movement and aim twist from `ArmoredRig.global_rotation.y`, matching the rendered/interpolated body frame without changing simulation yaw, global-facing policy, input mapping, or movement physics.
- Affected characters: Sentinel, Vanguard, Operative, Spacer through `MeshyRig` inheritance.
- Files: `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd`.
- Regression: `test_core_locomotion_blend_uses_rendered_body_yaw` checks forward, backward, left/right and all four diagonals for all four core rigs.
- Verification: `git diff --check` passed. Focused Godot/GUT execution was blocked by executable-path authorization; visual/runtime behavior remains NOT VERIFIED.
- Commit: not created; commit operation was denied by the workspace staged-change guard.


### AUD-CHAR-020 — CI #186 source root-cause correction (2026-12-26T17:42:00+03:00)
- Tested SHA ea3217d62ff4d31bb599e7e03b8142b768f4029f; run 51960874166 failed with 401/412 passing. Head orientation ~15–16°; other failures in fixture validation, finger pose/mantle, palm marker distances and idle blend tails.
- Source cause: duplicate local-rest inverse in the absolute Bone Pose conversion; Godot 4 pose includes rest. Also identity finger pose after modifying rest, and lerp-only blend-out.
- Test causes: incomplete 11-value synthetic arm cache, wrong wrist-vs-palm measurement and inverse unit conversion, mantle test probing trigger index, and character matrix exceeding the core-four scope.
- Commit 537beb900d63cda45a32022dbdbeeb4dfe2a4bc6 updates 5 source/test files. Static write/readback and whitespace scan only; runtime and visual verification NOT VERIFIED.


### EVT-20261226-174328-01 — Final source read-back correction
- Read-back of the first repair commit found one remaining forearm IK call still passing the removed local-rest parameter, one synthetic fixture still missing its final hand-rest basis, and one secondary-character loop still present in the weapon matrix. Corrected all three in commit fb98552ccd9fa9158a8b09a7c7786acccdf9b2d9.
- Verified by repository read-back: no old helper signature/call remains; both fixtures now contain the 11th entry; both weapon test loops use MeshyRig.CORE_CHARACTERS; assertion thresholds unchanged. Whitespace scan clean. No runtime tests run.



### AUD-CHAR-021 — Support palm contact drift from wrist-based reach clamping
- CI run `51963184209` tested `c1a6702761916e44206a3ad0b3d42f082d313a6b`: 411/412 tests passed. The sole failure was `test_both_hands_hold_the_weapon`; all 24 long-gun/core-four combinations measured 0.059–0.069 m palm distance from the Grip-to-Support line, versus <0.030 m.
- Source trace: `_pose_arms()` computes the support wrist by subtracting the palm-centre offset from the desired palm point. `_support_wrist_in_reach()` then clamped that wrist onto the weapon line, discarding the perpendicular component needed to keep the palm on the fore-end.
- Fix: clamp the palm target instead and reconstruct the wrist using the same transformed palm-to-wrist offset. Updated only `presentation/characters/armored_rig.gd`; no thresholds or assets changed.
- Static source review/read-back: pending. Godot/GUT, runtime, visual and device validation: NOT VERIFIED.

### AUD-CHAR-021 follow-up — fallback and pistol target ordering
- Read-back identified the need to preserve the incoming support target when no finger-frame metadata exists and to capture the pistol-specific support target only after its override.
- Corrected the fallback initialization and target assignment order in presentation/characters/armored_rig.gd, commit a910008af91dec04ca09ef141c3700388e798623.
- No test thresholds or assets changed. Godot/GUT/runtime/visual verification remains NOT VERIFIED.


### AUD-CHAR-022 — Support wrist reach annulus and palm contact (2026-12-26T18:13:12+03:00)
- CI run `51964747890` on tested SHA `5594b3b5a26f621610f6ac7c47619f11e36b743c` exposed 24 third-person left-palm-to-weapon-line failures across the four core characters and six long guns (0.0639–0.0668 m; required <0.030 m).
- Static source trace: `_pose_arms()` offsets the wrist from the desired palm; the previous `_support_wrist_in_reach()` checked only the palm's maximum reach. `_reach()` subsequently clamped the wrist to the two-bone solver's minimum/maximum annulus, moving the palm off the weapon line.
- Replaced the max-only palm clamp with a parameterized Grip-to-Support line solution that constrains the corresponding offset wrist to the reachable annulus.
- Commit `947a49f054be9a1011c1ab9d3d642515a47d1081`; file `presentation/characters/armored_rig.gd`. Static read-back only; Godot/GUT/CI/runtime/visual validation NOT VERIFIED.

### AUD-CHAR-023 — First-person fore-end reach on Operative and Spacer (2026-12-26T18:13:12+03:00)
- CI run `51964747890` exposed six failures in `test_first_person_hands_reach_the_weapon`: Operative and Spacer, each on arc_launcher, rail_sniper and scatter_gun, with palm-to-Support distances 0.094–0.127 m (required <0.080 m).
- The first-person route shares `_pose_arms()` and `_support_wrist_in_reach()`; its palm target was clamped without constraining the offset wrist to the solver's full reachable annulus. The same shared helper correction addresses both camera modes.
- Commit `947a49f054be9a1011c1ab9d3d642515a47d1081`; no thresholds or character assets changed. NOT VERIFIED: no post-fix GUT/CI/runtime/visual/device checks.


| E3M8KQ6 | AUD-CHAR-024 | Core character regression test parse failure | CI #205 reported a stale three-argument call to the four-argument support-wrist helper, incompatible argument types, and uninferrable locals in `test_character_rig.gd`; GUT ignored the script. Updated the fixture to the current API and explicit types. | High | TEST FIX COMMITTED — NOT VERIFIED |
| E3M8KQ7 | AUD-CHAR-025 | Missing English translation resource reference | CI #205 reported two failures opening `res://locale/strings.en.translation`; repository read-back confirmed no resource or source translation file exists. Cleared the stale project setting. | Medium | CONFIG FIX COMMITTED — NOT VERIFIED |
| E3M8KQ4 | AUD-CHAR-022 | Third-person support palm contact | CI #205 still reports 24 failures at 0.0646–0.0685 m. Added test-only diagnostics to determine whether the requested wrist is outside the actual arm reach or the post-modifier pose diverges from the requested target. | High | OPEN — DIAGNOSTIC CI PENDING |


| E3M8KQ4 | AUD-CHAR-022 | Grip diagnostic transform parity | Test-only TP support offset now uses the orthonormalized weapon basis, matching production; commit 67bdcbb. | High | DIAGNOSTIC CORRECTION COMMITTED — NOT VERIFIED |


| E3M8KQ8 | AUD-CHAR-026 | Generated English translation import disabled | CI #206 showed repeated formatting failures. CSV/import sidecar confirm the .translation resource is generated; clearing locale/translations disabled it. Restored the reference. | High | CONFIG RESTORED — NOT VERIFIED |
| E3M8KQ9 | AUD-CHAR-027 | Grip diagnostic invalid chain index | CI #206 failed at test_weapon_grip.gd:90 because arm chains have indices 0–2. Corrected shoulder lookup to upper-arm index 0. | Medium | TEST FIX COMMITTED — NOT VERIFIED |
| E3M8KQ4 | AUD-CHAR-022 | Third-person support palm contact | CI #206 aborted before the palm-distance assertion due to the diagnostic index error; no new IK measurement is available. | High | OPEN — REQUIRES POST-FIX CI |

| E3M8KQ4 | AUD-CHAR-028 | CI #223 confirms persistent third-person palm-contact failure | Historical measurement later traced to a unit mismatch in the test's palm-point transform. CI #233 ran the corrected target test with 412/412 passing. | Medium | CLOSED — TEST UNIT MISMATCH CORRECTED; VISUAL QA OPEN |


### AUD-CHAR-029 — Third-person grip test sampled outside the modifier-pose window (2026-12-26T21:07:29+03:00)
- CI #228 `51986330472` showed 411/412 passing and 24 palm-contact failures in the sole failing function. Diagnostic output showed repeated actual hand-basis values across distinct core rigs.
- Godot 4.7 `Skeleton3D.get_bone_global_pose()` documentation specifies that modifier-produced pose data should be read during `SkeletonModifier3D.modification_processed`. The test sampled through `Skeleton3D.skeleton_updated` instead.
- Updated `tests/unit/test_weapon_grip.gd` to sample from `rig._hold.modification_processed` and added a sample-count guard. No production solver change or threshold relaxation.
- Static source change only. CI/GUT and visual behavior NOT VERIFIED. If valid modifier-window measurements still fail, continue production IK investigation using those measurements.


### AUD-CHAR-030 — Stale post-callback bone reads in weapon-grip diagnostics (2026-12-26T21:14:30+03:00)
- CI #230 `51987524987` confirmed 411/412 passing and 24 palm-contact failures at 0.0646–0.0685 m vs <0.030 m. The sampling callback now runs on `HoldWeapon.modification_processed`, but later basis and shoulder diagnostics were still fetched outside that callback.
- Corrected the test to capture left hand, forearm, shoulder, and local hand rotation inside the signal; compute expected wrist from the requested support frame; and report local/global basis deltas.
- Test-only instrumentation. No production solver changes or threshold relaxation. CI/GUT verification NOT RUN; E3M8KQ4 remains OPEN.


### AUD-CHAR-031 — Weapon-grip test excluded by GDScript parse error (2026-12-26T21:20:18+03:00)
- CI #231 `51988358522` job concluded success but GUT loaded only 70 scripts / 408 tests and ignored `test_weapon_grip.gd` due to a parse error at line 107.
- The two diagnostic line continuations contained doubled backslashes. Replaced them with single-line expressions; source read-back only.
- Do not accept the 408/408 result as verification of E3M8KQ4. Await CI proving the target grip test is collected and executed. Production code unchanged.


### AUD-CHAR-032 — Mixed skeleton/metre units in the weapon-grip test (2026-12-26T21:26:11+03:00)
- CI #232 `51989020990` confirms 412 tests collected and 411 passed; only the target weapon-grip function failed.
- Modifier-window diagnostics show requested/actual hand basis <=0.04° and local basis <=0.00°. The measured palm offset was under-scaled by ~100x because the test converted it to metres before applying it to a skeleton-local bone transform.
- Corrected the test with separate skeleton-unit and metre-unit offsets. Production IK untouched. CI #233 verification pending; E3M8KQ4 remains OPEN.


### AUD-CHAR-033 — Automated weapon-grip regression resolved (2026-12-26T21:33:20+03:00)
- CI #233 `51989728079` / job `160744920738` / SHA `bcc0301f10307ec44e4a7098af7855dbe11b7a97`: 71 scripts, 412 tests, 412 passing. Log confirms the target test file and function executed.
- Root cause: test-only unit mismatch. `Skeleton3D.get_bone_global_pose()` returns a bone transform relative to the Skeleton3D frame; the test incorrectly applied a metre-converted offset in skeleton-local coordinates. Corrected with separate skeleton-unit and metre-unit offsets.
- No production IK or threshold changes. Automated regression CLOSED; live visual inspection remains NOT VERIFIED.


## 2026-12-27T00:23:36+03:00 — Main-menu hero pose and rotation regression
- **E64VX11 / QA-CHAR-054:** the selected home-screen hero was lowered into the floor because the display-pose modifier reset listed bone rotations to `Quaternion.IDENTITY` and moved root `Hips` to `Vector3.ZERO`. Restored each bone's authored rest rotation and the Hips rest position. This reverses the exact regression introduced by commit `3e4fdfea0bdb43158dabb5f78bb5ea95fa15bdee`, which replaced authored rest rotations with identity and the root Hips rest position with zero. `ui/main_menu/main_menu.gd` enables `display_pose` for the home-screen hero; this is the Home preview path, not the gameplay Lobby scene. No mesh, skin, animation asset, or gameplay physics changed.
- **E64VX12 / QA-CHAR-055:** the home hero drag handler accepted only `InputEventMouseMotion`; it now also consumes `InputEventScreenDrag`, preserving mouse rotation and enabling direct touchscreen rotation.
- Regression test: `tests/unit/test_character_display_pose.gd` checks that a non-identity root Hips rest rotation and 0.94 m rest height survive the display-pose reset.
- Source status: STATIC SOURCE FIX COMMITTED; Godot parser/GUT, Android touch runtime, and rendered front/side/back visual verification remain NOT VERIFIED. Do not close either issue until runtime review.
- Scope: home-screen hero preview only; no Lobby scene, boot flow, match movement, original assets, or character source assets changed.
- Event: EVT-20261227-002336-01.

## AUD-ONLINE-001 — Managed online infrastructure gap and scope re-opening (2027-01-01T14:09:00+03:00)
- Source inspection confirms the current online implementation is EOS Connect device-ID identity, public EOS lobbies and player-hosted EOS P2P through `Transport`; LAN and headless dedicated-server code paths also exist.
- `ServerSession` is authoritative at 60 Hz with 30 Hz snapshots; `Transport` provides a pre-admission HELLO handshake, message whitelist/ingress limits, ENet UDP, WebSocket and generic `MultiplayerPeer` adapters.
- The project does not currently contain a managed account/backend, matchmaker, server allocator/fleet, signed match-ticket admission, trusted cloud progression/result service or production server operations stack.
- Historical `PLAN.md` revision 5 explicitly cancelled O1–O4 hosted infrastructure. The owner instruction on 2027-01-01 supersedes that cancellation and reopens this workstream; the current EOS/LAN paths must remain until migration gates pass.
- Public references confirm PUBG MOBILE uses UE4, Call of Duty: Mobile uses Unity, and Godot 4.7 supports GDExtension C++ and ENet DTLS. Their proprietary internal server/backend implementations are not publicly disclosed; this audit does not claim to reproduce them exactly.
- Added `docs/online-infrastructure/{README,ARCHITECTURE,SECURITY_MODEL,IMPLEMENTATION_ROADMAP}.md`; updated `PLAN.md` and `docs/online.md` to distinguish current implementation from the approved target.
- No runtime code, scenes, assets, branches, cloud resources or dependencies changed. No tests/build/export/CI were run. Architecture docs are NOT a deployed backend.
- Status: ARCHITECTURE SPECIFICATION WRITTEN; implementation not started. Hosting provider, monthly budget and dependency approval remain required before provisioning or adding backend services.

## AUD-ONLINE-002 — Dedicated server had no dedicated export preset (2027-01-01T14:12:00+03:00)
- Source evidence: `export_presets.cfg` contained only client presets, all with `dedicated_server=false`. `.github/workflows/ci.yml` ran server smoke tests by launching the regular Linux client export with `--headless --server`; the server was not exported in Godot's dedicated-server resource mode.
- `server/server_main.gd` already provides a dedicated server entry, `--smoke-test`, graceful stop-file shutdown and status reporting. `Maps` defines four playable gameplay scenes: Station, Spire, Foundry and Airport.
- Godot 4.7 dedicated-server documentation confirms a separate export preset and `dedicated_server` feature tag are the supported path; its Resources export mode can strip visual assets while preserving resource references. Do not claim visuals were stripped until the actual PCK is inspected.
- Fix in source: added `Linux Dedicated Server` preset with `dedicated_server=true`, separate output path and no EOS client credentials; added a CI job to export it, verify executable/PCK/native library, and smoke-test 4 maps × 4 modes.
- Changed files: `export_presets.cfg`, `.github/workflows/native-platform-validation.yml`, `docs/online-infrastructure/IMPLEMENTATION_ROADMAP.md`.
- Status: FIXED IN SOURCE — NOT VERIFIED. CI must confirm export, PCK, native extension loading and all 16 map/mode smoke cases. No local Godot export was run.

### AUD-ONLINE-001 — Managed online infrastructure remains incomplete (2027-01-01T14:24:00+03:00)
- Owner instruction reopens the managed online workstream previously cancelled by PLAN.md revision 5. Existing EOS P2P and LAN paths remain in service during migration.
- Current source baseline has authoritative 60 Hz match simulation, 30 Hz snapshots, ENet/EOS transports and a headless server entry point, but no production backend, server allocator/fleet, central matchmaking, signed match tickets, DTLS admission or trusted cloud progression.
- Target architecture, security model and staged roadmap are documented under `docs/online-infrastructure/`.
- Status: IN PROGRESS. No external hosting or paid dependency was selected or provisioned.

### AUD-ONLINE-002 — Dedicated-server-specific export artifact
- Added the `Linux Dedicated Server` preset with `dedicated_server=true`, customized root visual stripping, separate server executable/PCK and native library.
- Native platform validation run #22 (`53130891112`) passed server export and all 16 map/mode smoke cases; logs confirm native rewind loaded. Finding CLOSED for the Linux export/smoke scope only. Windows/Android dedicated-server exports are not claimed.
- Initial CI attempt failed only because a broad `grep ERROR` gate treated known first-import localization diagnostics as fatal. Replaced it with Godot exit status, required output checks and runtime smoke tests. No translation assets were modified.

### AUD-ONLINE-003 — Linux single-node deployment lifecycle
- Added a Bash launcher and systemd template with validated configuration, argument-safe invocation, graceful stop-file shutdown, per-instance state/runtime directories and UDP-only firewall guidance.
- Local checks: `bash -n`, `systemd-analyze verify`, invalid map/port rejection and a fake-process graceful-stop test; 5/5 pass.
- Status: SOURCE AND LOCAL HARNESS VERIFIED; real Godot process, real Linux host installation, network connectivity and soak tests NOT VERIFIED.

### AUD-ONLINE-003 follow-up — final launcher and server CI (2027-01-01T14:30:20+03:00)
- CI #274 passed the Python tooling suite with 11/11 tests, including all five dedicated-server launcher/systemd regression tests.
- Native Platform Validation #30 passed the Linux dedicated-server export and all 16 map/mode smoke tests; Windows x86_64 and Android ARM64/x86_64 native builds passed, including Android 16 KB alignment.
- This closes source-level launcher and Linux dedicated-export validation. It does not close real-host deployment, public network admission, DTLS/ticket security, load/soak or multi-device runtime verification.
