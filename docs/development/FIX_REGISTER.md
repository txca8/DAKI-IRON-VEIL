# Fix Register

Record each source change with its exact issue ID, timestamp, commit, and verification boundary. Fix entries do not replace the permanent issue history.

| Fix ID | Issue ID | Date | Change | Files | Branch / commit | Verification |
|---|---|---|---|---|---|---|
| FIX-CHAR-071 | E64VX09 | 2026-12-26T12:47:00+03:00 | Use rendered/interpolated rig yaw, rather than the latest simulation body yaw, when converting velocity into locomotion BlendSpace coordinates and calculating aim twist; add eight-direction coverage across the four core rigs | `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/phase-2-test-failures` — not committed; commit action denied by workspace guard | SOURCE CHANGE MADE; `git diff --check` passed; focused Godot/GUT run denied by executable-path authorization; visual/runtime NOT VERIFIED |
| FIX-CHAR-047 | E91QP26 | 2026-12-25T20:18:01+03:00 | Compare source animation position tracks against the source bone key `pelvis`, not the target bone name `Hips`; preserve source-key validation regression | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/phase-2-test-failures` — `7691213e8b8e74bbf9939b5f2f35e5c2a91f5c58` | FIXED IN SOURCE — NOT VERIFIED; CI run 51819440861 exposed valid source pelvis tracks rejected; no rerun |
| FIX-CHAR-048 | E4P9N31 | 2026-12-25T20:18:01+03:00 | Correct first-person arm extraction test fixtures: use PackedInt32Array bone indices and complete weight arrays; test invalid weight values without constructing an invalid surface | `tests/unit/test_reduced_mesh.gd` | `fix/phase-2-test-failures` — `422b9770cfab23886c1c67952f5a6657f6c9ab2e` | TEST FIX COMMITTED — NOT VERIFIED; CI run 51819440861 exposed invalid test fixtures; no rerun |
| FIX-CHAR-046 | E6F1N92 | 2026-12-25T20:14:35+03:00 | Correct the first finger phalanx parent contract: joint 1 attaches to the existing hand bone, not a nonexistent unnumbered finger bone; add a pre-build Skin validation and hierarchy regression for Sentinel | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/phase-2-test-failures` — `fa4ac8e0941de685b23d59161f9578726e859a37` | FIXED IN SOURCE — NOT VERIFIED; run 51819440861 exposed the validator defect; no rerun after fix |
| FIX-CHAR-041 | E5A7N2P | 2026-12-25T18:22:06+03:00 | Clamp the first-person support wrist from the weapon Grip marker, not the offset right-wrist target; add a synthetic reach-anchor regression test | `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/first-third-person-integration` — `bead524e715b8e26271c8ed615c7129596713ce6`, `cf610ba8afd59ff94a8400d2754b85e7fa8fcc11`, `242ea2189002a186c59d8b3c6de2366e12502a71` | FIXED IN SOURCE — NOT VERIFIED; no GUT/runtime/visual checks |
| FIX-CHAR-039 | E5A7N2K | 2026-12-25T18:18:32+03:00 | Refresh affected Skeleton3D child transforms after spine/collarbone pose changes; remove deprecated full-skeleton refresh and duplicate far-LOD pose work; guard Hips/Spine indices required by modifier IK | `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/first-third-person-integration` — `9c19519c5cdd0fc4b39877d9726fd8b77be2db72`, `7b4736586fa278e981123d2369e76b2a7c0b8442`, `fe58b9c1d26d2a5cfb793fad60953e35a0947c83`, `449fc7cbb008a876014c3dce1dffa43b4303625d` | FIXED IN SOURCE — NOT VERIFIED; no GUT/runtime/visual checks |
| FIX-CHAR-040 | E5A7N2M | 2026-12-25T18:18:32+03:00 | Reset animation delta when AnimationTree is inactive, detail rate is zero, or rig dependencies are unavailable; add pause/resume backlog regression coverage | `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/first-third-person-integration` — `050a1790b204c5a769a2c520d56d439d96cad56e`, `414fd72593e7e90f28691be2f6c28ac7b4d6cd0d`, `cdb909758bf2ac9d63dbdea83a715b395b58d595` | FIXED IN SOURCE — NOT VERIFIED; no GUT/runtime checks |
| FIX-CHAR-038 | E2P7M5Q | 2026-12-25T17:21:21+03:00 | Centralize effective first-/third-person state after scope blending; stop hidden first-person rig updates in third person; source local recoil, muzzle flash and tracer from the visible body weapon; persist the view-button state | `presentation/first_person_view.gd`, `presentation/input/touch_controls.gd`, `game/match.gd`, `tests/unit/test_view_mode_integration.gd` | `phase-2/first-third-person-integration` — `c341c9922d4833f614e8bafabaa67352603433c9` | FIXED IN SOURCE — NOT VERIFIED; no parser/GUT/runtime/visual checks run |
| FIX-CHAR-001 | E64VX08 | 2026-12-25 (time not recorded for historical commits) | Separate body-facing yaw from view/aim yaw; add body-yaw replication and snapshot coverage | `sim/player_sim_state.gd`, `sim/player_movement.gd`, `sim/sim_world.gd`, `presentation/player_visual.gd`, character rig scripts, `net/net_entity.gd`, `net/snapshot.gd`, `tests/unit/test_m3_protocol.gd` | `fix/movement-body-facing` — `2ca991373f2e0bc48b60502711aa57e40ca9ebdf`, `ed05d0a99bb5b82826fd5813039d9b09cc087712`, `7373352429352b95ee7dd4e80dc40cd004a927cb` | NOT VERIFIED — no tests or visual runtime check in this task |
| FIX-CHAR-002 | E64VX08 | 2026-12-25 (time not recorded for historical commits) | Keep Low-tier Meshy characters on shared PBR shading rather than runtime stylized material path | `presentation/characters/meshy_rig.gd`, `presentation/characters/meshy_character.gdshader`, `tools/bake_character_tiers.gd`, `tests/unit/test_reduced_mesh.gd` | `fix/movement-body-facing` — `0a95d22314597d593ae61119215261ab2e75765a`, `eec606128ef5b28820352362fde82510fd998fda` | NOT VERIFIED — no tests or render comparison |
| FIX-CHAR-003 | E64VX08 | 2026-12-25 (time not recorded for historical commits) | Stabilize two-bone IK bend direction and zero-length target fallback | `presentation/characters/character_rig.gd`, `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/movement-body-facing` — `5000306d2b8a1202bdc24d5092b1eb83be0ceec9`, `7be00639fcfab62cf1a312268f695f759eaeae18` | NOT VERIFIED — tests added but not run |
| FIX-CHAR-004 | E82KM41 | 2026-12-25T13:11:19+03:00 | Validate cached and baked AnimationLibrary resources and Transform3D grip metadata; warn and skip invalid resources | `presentation/characters/meshy_rig.gd` | `fix/movement-body-facing` — `f581ad6285f02c359531b3d9c0039309b02f7037` | FIXED IN SOURCE — NOT VERIFIED; cache rebuild path not exercised |
| FIX-CHAR-005 | E91QP26 | 2026-12-25T13:27:17+03:00 | Add fail-fast validation for mapped source/target bones, rest transforms, chain directions and pelvis height; stop retargeting safely when source data is invalid; add all-selectable regression coverage | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/movement-body-facing` — `859190e20baa9a93b9a4c2d647eb719158987f29`, `f54876034b88d372c5202b08c5742353ce16a96b`, `079c80f6b257069972d10dcc33c5675faeab3c73`, `4435db9875afa4bfe259e0d947356f868508c0ac` | NOT VERIFIED — focused tests not run; actual skeleton data and visual retargeting still require runtime validation |

| FIX-CHAR-057 | E3M8KQ4 / E3M8KQ5 | 2026-12-26T18:13:12+03:00 | Replace max-only palm reach clamp with a segment-parameter solution that constrains the offset wrist to the two-bone solver's minimum/maximum reachable annulus while keeping the palm on the Grip-to-Support line; addresses third-person palm drift and first-person slim-rig fore-end reach | `presentation/characters/armored_rig.gd` | `fix/phase-2-test-failures` — `947a49f054be9a1011c1ab9d3d642515a47d1081` | SOURCE FIX COMMITTED — NOT VERIFIED; repository read-back only; no Godot/GUT/CI/runtime/visual check after commit; no thresholds changed |

## Required fields for future fixes
- Fix ID, permanent issue ID, event timestamp, and root cause/evidence.
- Full file paths and full commit SHA.
- Branch name.
- Exact checks run and results.
- Known limitations and rollback commit/revert instructions.
- Corresponding immutable event in `ISSUE_HISTORY.md`.

| FIX-CHAR-006 | E38RN52 | 2026-12-25T13:29:59+03:00 | Harden Meshy finger-bake tool input, geometry, skin-weight and animation-bake failure paths without running the tool or replacing generated assets | `tools/rig_meshy_fingers.gd` | `fix/movement-body-facing` — `fdb1e330ed293fd931180916c8c8cbf610e8189c`, `f943f4a2f5715571fb6072701e6915f63276321b`, `73f74edb59bb711869c93aa2e1c1c0e3ea315a4a` | FIXED IN SOURCE — NOT VERIFIED; tool not executed and generated resources were not touched |
| FIX-CHAR-007 | E38RN52 | 2026-12-25T13:30:37+03:00 | Validate native character ArrayMesh surface count, vertex arrays, skin arrays and supported influence layout before LOD baking | `tools/bake_native_character_meshes.gd` | `fix/movement-body-facing` — `dc24ad33c2735a0252aff990cfee24178fe48dbc` | FIXED IN SOURCE — NOT VERIFIED; native bake tool not executed and no generated resources changed |
| FIX-CHAR-008 | E51PW90 | 2026-12-25T13:33:24+03:00 | Cache original finger rest transforms and restore them before applying the right grip and perspective-specific left support curl; add all-selectable regression coverage | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/movement-body-facing` — `5dd58ebea9b57dc65ddb81a22bd006a530db3841`, `1e7a830866e011fbb086a192f486ea2f89368c20` | FIXED IN SOURCE — NOT VERIFIED; focused test and real-scene hand pose not checked |
| FIX-CHAR-009 | E82KM41 | 2026-12-25T13:51:26+03:00 | Validate all runtime-required animation clips and finite, non-singular grip metadata before accepting cached/baked libraries or returning generated retarget output; scope Meshy-specific regression loops to the core four | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/movement-body-facing` — `f7092be7620a882c26bbc12484f5960d2d923bf3`, `7d6ca8ae6c867c9094834c3e35ba8fbbba1996c6`, `fc429cc7aca9dc661deb62fc4c50a6777518511b` | FIXED IN SOURCE — NOT VERIFIED; tests and runtime resource loading not run |
| FIX-CHAR-010 | E26TR90 | 2026-12-25T13:55:21+03:00 | Interpolate remote `body_yaw` with `lerp_angle` between snapshots; add midpoint and angle-wrap regression tests | `net/remote_interpolator.gd`, `tests/unit/test_remote_interpolator.gd` | `fix/movement-body-facing` — `29efe1320cad6c339a204ba32452ae46e17caf82`, `4de4dbcba1180782bdd3530740dae840b32192a2` | FIXED IN SOURCE — NOT VERIFIED; tests and multiplayer visual behavior not run |

| FIX-CHAR-011 | E43JM72 | 2026-12-25T13:58:12+03:00 | During `SLIDE`, face the body's lower half along horizontal momentum rather than reversed movement wish; keep aim override and existing slide physics | `sim/player_movement.gd`, `tests/unit/test_movement.gd` | `fix/movement-body-facing` — `f8ecb7df03c5a3a8540e71d41c9fc96a6440a9e1` | FIXED IN SOURCE — NOT VERIFIED; regression test added but not run; no runtime or multiplayer visual validation |

| FIX-CHAR-012 | E74QK20 | 2026-12-25T14:01:37+03:00 | Replace the single-clip completion sentinel with full directional clip-set validation; add missing clips individually and check errors | `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/movement-body-facing` — `fea1907b74b57340dd5d94f25f983e30953a9184` | FIXED IN SOURCE — NOT VERIFIED; no test/import/runtime validation run |

| FIX-CHAR-013 | E3M8KQ1 | 2026-12-25T14:08:22+03:00 | Map `MANTLE` to the existing airborne animation state instead of default ground locomotion; centralize state mapping and add regression coverage | `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/character-completion` — `7faf26d475df465cd0a2e59ab103262778cb5315`; `205a38774b470ad82af91f0a1d49e735f8f1d531` | FIXED IN SOURCE — NOT VERIFIED; dedicated mantle clip absent; no tests/import/runtime validation run |

| FIX-CHAR-014 | E91QP26 | 2026-12-25T14:48:19+03:00 | Enforce mapped target skeleton direct-parent topology using the four supplied core GLB hierarchies; add regression coverage that rejects a mismatched mapped parent | presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd | phase-2/character-completion — df5e110e097c04ce432f256ff1e5abd75bfbed52; cb37ec651b4c1e827a1dbd4f30bdff5fb647cef3 | FIXED IN SOURCE — NOT VERIFIED; source UAL hierarchy, Godot import, tests and visual retargeting remain unverified |
| FIX-CHAR-015 | E6F1N92 | 2026-12-25T14:48:19+03:00 | Validate core Meshy rig scene, Skeleton3D, mesh count and all 30 finger binds per hand before adding finger bones; guard invalid bind hierarchy and bind-pose data | presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd | phase-2/character-completion — df5e110e097c04ce432f256ff1e5abd75bfbed52; cb37ec651b4c1e827a1dbd4f30bdff5fb647cef3 | FIXED IN SOURCE — NOT VERIFIED; tests/import/runtime/visual checks not run; no assets rewritten |
| FIX-CHAR-016 | E82KM41 | 2026-12-25T14:54:20+03:00 | Reject named-but-empty or structurally incomplete retarget clips; validate finite duration, all 22 mapped bone rotation tracks, the pelvis position track, and non-empty keys; add regression fixture and empty-clip rejection | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/character-completion` — `e24b344285e9dc0d10b97a56baa926e2cef86dc8`; `c3eba94cf0ba6d69a7b212a56f020d637d909a0f` | FIXED IN SOURCE — NOT VERIFIED; no Godot parse/test/import/runtime checks run |
| FIX-CHAR-017 | E6F1N92 | 2026-12-25T14:55:14+03:00 | Preflight the tier mesh, material, and retargeted animation library before attaching the Meshy model; discard the unattached model and clear references on failure | `presentation/characters/meshy_rig.gd` | `phase-2/character-completion` — `facb3c7ec098680b4cd665731e31d967bf78e5c7` | FIXED IN SOURCE — NOT VERIFIED; setup failure injection and runtime checks not run |
| FIX-CHAR-018 | E82KM41 | 2026-12-25T14:57:38+03:00 | Validate the node-path portion of every retarget Animation track against the actual rig-relative Skeleton3D path for cached, baked, and generated libraries; add mismatch regression coverage | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/character-completion` — `d5db7d160eb4d5287628e5dde9cef801627e2879`; `abda72b1a343a47d55cf1397c32b418e4f0f1862` | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/test/import/runtime checks run |
| FIX-CHAR-019 | E82KM41 | 2026-12-25T14:58:30+03:00 | Validate every retarget key time and typed key value; reject non-finite/out-of-range times, non-finite or non-unit/zero quaternions, and non-finite position vectors; add invalid-quaternion regression | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/character-completion` — `5dfed0ce760bda56582188997388dd01eaf77796`; `74d3e404bb65677ba7c272a74f425b86860656fc`; `26369b7a82b2cbeff6bdcce984c1d1b81a686993` | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/test/import/runtime checks run |
| FIX-CHAR-020 | E82KM41 | 2026-12-25T14:59:11+03:00 | Extend regression coverage to reject non-finite pelvis position keys and key times beyond animation duration | `tests/unit/test_character_rig.gd` | `phase-2/character-completion` — `1bdc0406dc94b9696a8a7dc55c0cec47534de87c` | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/test execution |
| FIX-CHAR-021 | E82KM41 | 2026-12-25T15:01:56+03:00 | Revalidate process-wide in-memory retarget AnimationLibrary against the current Skeleton3D path; evict invalid animation/grip entries and restore grip metadata from valid cached resources | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/character-completion` — `8a623cce7eb5571e710e10e80410600c2aa9b5e9`; `bbf685f0c2bf93523d575892365acd1726c3f2d5`; `2e5a6cff1edde1700b5105693f182c5331234212`; `9ecd439a94d870415ff8fcd62e6a5f2cb9ef00ff` | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/test/import/runtime checks run |
| FIX-CHAR-022 | E77DJ13 | 2026-12-25T15:08:37+03:00 | Stamp generated retarget AnimationLibraries with `retarget_version` and reject missing/outdated versions; bump the per-user cache filename to v2; add version regression coverage | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/character-completion` — `eb3a2a76c93fc50be381f1eda28bb559fd5cee1d`, `5d2c30a9087a94100a6eca9f1dcbda597ee9ef88` | FIXED IN SOURCE — NOT VERIFIED; no Godot tests or bake/save/reload validation run |
| FIX-CHAR-023 | E77DJ13 | 2026-12-25T15:09:52+03:00 | Make `rebake=true` bypass in-memory AnimationLibrary reuse while preserving the old cache until successful replacement; add regression coverage | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/character-completion` — `91758da4fcb0e5420d45b5ed0cb5b36adeabd158`, `9bf7a7288ec2240691098ae72de6e6c977b6c955` | FIXED IN SOURCE — NOT VERIFIED; no Godot test or bake execution |
| FIX-CHAR-024 | E91QP26 | 2026-12-25T15:23:09+03:00 | Enforce every mapped direct-parent relationship in the UAL source skeleton validator and require pelvis root; add a regression that corrupts and restores the left-clavicle parent | presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd | phase-2/character-source-hardening — e4ff2acc53b3528f6f4e60264d4bb8a7f26692af; 2d0c2e99ebaca9480822eb00e6c32d7a4110d429 | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/test/import/diagnostic/runtime/visual execution |
| FIX-CHAR-025 | E82KM41 / E91QP26 | 2026-12-25T15:28:11+03:00 | Reject ambiguous UAL source scenes and validate all required source clips and finite positive durations before retarget sampling; add regression coverage for missing, zero-duration, and null source cases | presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd | phase-2/retarget-source-preflight — 567b50dacd1c9ab4cdbca82a5354a67e654c2073; 9e934b372cedba24f8828327d50e016fbc52763c | FIXED IN SOURCE — NOT VERIFIED; Godot parser/tests/import/retarget/runtime/visual checks not run |

| FIX-CHAR-026 | E91QP26 | 2026-12-25T15:32:34+03:00 | Validate mapped UAL source animation track node paths against the resolved AnimationPlayer root-to-Skeleton3D path; reject duplicate mapped rotations, duplicate pelvis position tracks, keyless/invalid mapped keys, and clips with no mapped rotation data while allowing omitted static-bone tracks; add source regression coverage and reuse the validator in the read-only diagnostic | presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd, tools/inspect_character_retarget.gd | phase-2/retarget-source-track-integrity — d805205a1fec55d6cd07e05f3230a5b222d1e04a, f7720d1b11f824fd55cc504640e6ac6063ab06c4, 6265578ebb6b7ab77daff460c16573daaa241f3a, 57a66911b58781e47301b1cf82e11e7decdc9092, 4dd31231e792d74453d02a68fbbbc40a3086f78c, fe3a1a5519ff732750a73417d9ff7aa1dc8e43eb, dcabe50ec096d7972bf9f0cca73c4b8c5a6a9bb2, 8da644bf19fb23dcb52338eeb07e19446a25ac55 | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/test/import/retarget/runtime/visual execution |

| FIX-CHAR-027 | E91QP26 | 2026-12-25T15:47:56+03:00 | Require every mapped Meshy body bone to have a named Skin bind in addition to the 30 finger binds; add a finger-only Skin regression fixture proving missing body binds are rejected | presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd | phase-2/finger-frame-preflight — 3e333e95714870dbf67c661b8df135469237b88c; d008c6932297bb465b57bb5f43b715d4289e7ec7 | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/tests/import/retarget/runtime/visual execution |

| FIX-CHAR-028 | E4P9N31 | 2026-12-25T15:56:00+03:00 | Preflight first-person arm mesh surfaces and skin influences; fail safely before changing the rig when mesh arrays are malformed; handle valid non-indexed triangles and degenerate shoulder segments | presentation/characters/armored_rig.gd, tests/unit/test_reduced_mesh.gd | phase-2/first-person-arm-mesh-preflight — c372975752355ec132c3d1cfaa5c338253354eea; 6a922a38011736a74b2a6a8ea36e08d93ee27adb; d7b53ded028f18a60d8431064231e0f3c927f935 | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/tests/import/runtime/visual execution |

| FIX-CHAR-029 | E7M4Q29 | 2026-12-25T16:17:08+03:00 | Add CC0 SafetyVault animation, retarget it only for Sentinel/Vanguard/Operative/Spacer, synchronize playback with the existing mantle simulation, preserve weapon handling, and support first-person arm-only playback | art/animations/sources/ual2_safety_vault_cc0.glb; presentation/characters/meshy_rig.gd; presentation/characters/armored_rig.gd; presentation/characters/character_rig.gd; presentation/first_person_view.gd; tools/rig_meshy_fingers.gd; tools/inspect_character_retarget.gd; tests/unit/test_character_rig.gd; docs/development/ANIMATION_ASSET_SOURCES.md | phase-2/mantle-animation-integration — asset e1c4cedc2088b0a91f8a0a71b6068ae8452dc02b; asset-source-doc 6a973b7924c11cc7e8b19be66d4fef31aad7bb44; source c00d26c48e15fec51e26534d82ccdbbc217b3574, 68f5102fa7fabdd308d4ab63c96247055635acef, a7343d212cfd28716e9330347f332d071a2d3eb1, dd0737cb723f2dbe72078e1a3641568d7bb16113, 33b0bc6738b0b4de0484cfcdcaf7a84f472e7e43, 91fc5a4ed18e24d8a61dfa9e52587778e53552bf, a3c826f7483edddb80f8bf802300c50fada9bfd2, de6ad8fbc2b0aa137d8a9962b09706e6bea66c69; bake/diagnostic 113d053b62f4b126fb8b01b5236f26e55b7d49ca, c4cabb3abdd4bea06fe0ff809740fa1deb7cdd8f; tests f37f35807c3f4286871a8beb2e2caab210801891, c5cf99fab2d2e774015b0dbd16d1b4eef47f1977 | FIXED IN SOURCE — NOT VERIFIED; no Godot import/parser/tests/retarget/runtime/visual execution |

| FIX-CHAR-029-FP | E7M4Q29 | 2026-12-25T16:18:33+03:00 | Open first-person finger rests during mantle and restore weapon grip/support curls after exiting | presentation/characters/meshy_rig.gd; tests/unit/test_character_rig.gd | phase-2/mantle-animation-integration — 4c815c0d79e135373cb03eb816e5f33382f47fda; 3994a7ca0d1b74f020f3f91d18ae290b72658f1d | FIXED IN SOURCE — NOT VERIFIED; no Godot execution |
| FIX-CHAR-030 | E5R8N2L | 2026-12-25T16:23:16+03:00 | Disable the HoldWeapon SkeletonModifier3D when animation detail is zero (dead/inactive remote rig), while keeping it active for far/off-screen LOD and re-enabling it on respawn | `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd` | `phase-2/dead-character-modifier-idle` — source e8173a2db1da8dacce2d64fb82181b1fa22065ba; test 352aefe2805f162f39fca8838a5728ee76caa5e6 | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/GUT/runtime/performance validation |

| FIX-CHAR-031 | E9L2Q4A | 2026-12-25T16:32:56+03:00 | Align character preload with the actual tier material dependency: Low loads the 1K albedo used by its runtime PBR material; Medium/High load their material resources | `presentation/characters/meshy_rig.gd`; `tests/unit/test_reduced_mesh.gd` | `phase-2/low-tier-character-preload-fix` — source 0021892f5ad2ebb918de57efc87a28c8329d536b; test ddf9feb926d2825dd4009f9b6663dce0c974043c | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/GUT/import/runtime/performance/build/CI validation |

| FIX-CHAR-032 | E9L2Q4A | 2026-12-25T16:34:53+03:00 | Include the High Meshy mesh in Low/Medium match preloads because first-person arm extraction replaces the body mesh with High; avoid duplicate High path | `presentation/characters/meshy_rig.gd`; `tests/unit/test_reduced_mesh.gd` | `phase-2/low-tier-character-preload-fix` — source 77eae9abf98dff405a5e7033a307ea18b034f62a; test e278e67779eb72207b3b0468ad9d199bab16bcdc | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/GUT/import/runtime validation |

| FIX-CHAR-033 | E4R7C9P | 2026-12-25T16:41:03+03:00 | Establish a readiness contract for core Meshy rigs; make setup failure atomic; protect first-person extraction and restore the body mesh on failure; guard presentation consumers from incomplete rig state | `presentation/characters/character_rig.gd`; `presentation/characters/meshy_rig.gd`; `presentation/characters/armored_rig.gd`; `presentation/first_person_view.gd`; `presentation/player_visual.gd`; `tests/unit/test_character_rig.gd` | `phase-2/character-initialization-recovery` — source 553a498a5cc7d366af567a718e4a56aec48c508d, 146c9dfdee223ba6a11b5665e623fe8ff660895f, 236c843b3ac73613b769a1777fb4858793925449, 4759f110d33c6e93a031aa8afd92ca2365e1e83f, ed1611d8c7c5a336106c511dc5aa9ae9c09b8e88, b67be6cb73d254daea6c4c1ceabf5f2aabd1f687, 4dd0f795bff7414734669ffc91c2abb4fa5b05dd; tests 56196a763ddd8af48af5cbce703247da19fcf88f, 6cf0bcc361ed7c42942edcec8de4d715cc6567d8 | FIXED IN SOURCE — NOT VERIFIED; no Godot parser/GUT/import/runtime/visual validation |

## FIX-CHAR-034 — Full rest-frame correction for core character retargeting
- Problem: the primary and Mantle retarget paths aligned only the child direction, leaving bone roll/twist unresolved. Hand bones without chain children inherited the forearm correction.
- Change: introduced shared _rest_frame_correction() using the complete orthonormal source and target rest bases. Both _retarget_to() and _retarget_external_clip() now compute an independent correction for every mapped bone. Retarget cache contract advanced to v3; Mantle cache contract advanced to v2.
- Regression: test_meshy_rest_frame_correction_preserves_bone_roll.
- Files: presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd.
- Commits: source 34f7f57e2700da92753bfe9eab515e9fc8a8c62d, 9cde3b8f33671d31d49ef6a6cb0fc42bf69e5298; test 7faadc3fe5ff1d3959d4f6561aebbe5aa7b92a99.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot execution or visual acceptance. v2 baked assets were not overwritten; rebake is deferred to the planned validation stage.

## FIX-CHAR-035 — Finger curl axes in each joint's parent frame
- Problem: finger joints 2/3 were assigned a hand-space curl axis as though their parent-local coordinate frames were identical to the hand. Thumb direction calculation mixed child-local rest offsets with the hand-space palm frame and changed while earlier joints were curled.
- Change: transform hand-space axes into each joint's current parent rest frame; derive thumb segment directions from global rest positions; snapshot thumb axes before changing any finger rest.
- Regression: test_meshy_finger_curl_axis_uses_parent_rest_frame.
- Files: presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd.
- Commits: source c5a9a9ded9e1a00c139988b3d1b95eefccfc975c and 952ead6bbf10ccd31d70f7261468cc86f719c21f; test 3bbb67c2a68f4cd1ab3836c29cd8695b38491ef.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/visual checks were run; no assets were modified.


## FIX-CHAR-036 — Snapshot finger-chain parent rest frames before curling
- Problem: FIX-CHAR-035 converted hand-space axes into parent frames but re-read hierarchical global rest frames while earlier proximal joints were already being modified. Distal axes could therefore depend on loop order and mutated ancestor rests.
- Change: snapshot the hand frame and every relevant finger-parent global-rest basis before the first mutation. Use those immutable frames for all joint-axis conversions during the curl pass.
- Regression: test_meshy_finger_curl_parent_frames_are_stable_during_mutation.
- Files: presentation/characters/meshy_rig.gd; tests/unit/test_character_rig.gd.
- Branch: phase-2/finger-chain-rest-frame-stability. Source commit: d719fe6c648e0ff724964b157cad33869375873c; test commit: 5b3670044fcab19ef55b789ae1c8dbdc64e3aa68.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/visual checks were run; no source assets or scenes changed.


## FIX-CHAR-037 — Transactional weapon markers and arm-chain invariants
- Problem: weapon marker lookup was direct-child-only even though the rig's documented contract allowed nested transformed markers. `hold_model()` queued the current weapon for deletion before validating the incoming model, while first-person switching updated state and hid existing models before replacement validation. IK also indexed arm/rest caches without checking the two complete chains.
- Change: added `WeaponModels.find_marker()` and `marker_errors()` for unique recursive Muzzle/Grip/Support markers and finite, non-singular root/marker transforms. `ArmoredRig.hold_model()` now validates before replacing, preserves the previous weapon on failure, and returns success/failure. `set_weapon()` commits the weapon ID only through the validated replacement path. First-person viewmodel switching now validates the candidate before changing visibility/current ID and resolves nested markers consistently. Arm IK validates both chain hierarchies and finite positive segment lengths before accessing cached data. Hold preview now retains its previous valid model on rejection.
- Regression: `test_weapon_markers_support_nested_transforms`, `test_weapon_marker_contract_rejects_missing_and_duplicate_markers`, and `test_armored_rig_rejects_weapon_replacement_transactionally`.
- Files: `presentation/weapon_models.gd`, `presentation/characters/armored_rig.gd`, `presentation/first_person_view.gd`, `tools/hold_preview/hold_preview.gd`, `tests/unit/test_character_rig.gd`.
- Commits: `d0f02e0a0a69f94dd29911e26923227125dfa5ac`, `19f703a7ff903e2bdfdfe9dfd64977820125506f`, `242ca9cd58794d32bfc4732ac57ded10b54a3556`, `452473ebe651c3e3243ce39494c822e5d2e40dc2`, `6afb347d7a5ed93db5922399cf77c936628c5123`, `2b523fd22517f868d7a1affe495a3401ec99be79`, `f0f378e611e3a50cee6fc31946378c73b979f9ed`, `16fb4ee43198981474544de92aad5e09179fd7eb`, `b93a88591fc5322626c4a33dc07b5ab2fded388f`, `cc355e700667c16e40d09db28db16df4932f8e04`.
- Branch: `phase-2/weapon-grip-system-integrity`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/GUT/import/runtime/visual checks were run. No art assets were replaced or modified.
- Rollback: revert the commits above on the task branch; do not revert unrelated phase-two commits.


### EVT-20261225-170754-01 — GDScript continuation correction
- Source read-back caught doubled trailing continuation characters in the newly added arm-chain and weapon-root transform guards. Corrected them to the single GDScript continuation character and re-fetched both files. No runtime behavior changed.
- Corrective commits: `b93a88591fc5322626c4a33dc07b5ab2fded388f`, `cc355e700667c16e40d09db28db16df4932f8e04`.
- This is source read-back only, not a parser or test run. QA-CHAR-033 remains NOT RUN.


### EVT-20261225-170844-01 — Cross-weapon and core-character regression coverage
- Added `test_all_weapon_models_satisfy_grip_marker_contract` to inspect all seven weapon definitions for unique markers and non-degenerate muzzle/support offsets.
- Added `test_core_characters_have_valid_weapon_ik_chains` for Sentinel, Vanguard, Operative and Spacer.
- Test commit: `71ffafbe26bef17f3f579525b71a672d25563728`. Tests remain NOT RUN by the Phase 11 validation policy.

### EVT-20261225-171015-01 — Out-of-tree marker transform correction
- Godot 4.7 Node3D documentation states that `global_transform` returns identity and `global_position` returns zero when a node is outside the SceneTree. Weapon candidates are validated before attachment, so marker preflight and grip-shift calculation must not use global transforms at that point.
- Added `WeaponModels.marker_transform_in_root()`, composing the local transforms along the marker's ancestry. Marker validation and `grip_shift()` now use root-local transforms; ArmoredRig caches the same root-local marker positions before adding the candidate. Updated regressions to exercise the unparented case.
- Commits: `101b5c9b245ae5c5779d206842aa8eaa2c646e54`, `b186bf759d459a502aa8ad12ad97f90e5cb77cf4`, `f11efdc98be60d59ef4209e9daa7c560fdd217c6`, `ca16c154efa7f259c8f946a9441e41e328a8264f`. API reference: https://docs.godotengine.org/en/4.7/classes/class_node3d.html. Source read-back only; no parser/GUT execution.


### EVT-20261225-171122-01 — Cache resolved weapon marker references
- Godot 4.7 Node.find_children() documentation warns that descendant searches can be slow. Removed repeated marker-tree searches from per-frame paths: ArmoredRig caches the Muzzle marker when attaching a weapon; FirstPersonView caches Muzzle/Grip/Support when a viewmodel becomes current and reuses those references during pose updates.
- Commits: `9312807402fe0465ce6bec1b7023b7ad618adc0d`, `0cf456f11c3364c3701eb267d1b7ff2ff7360c75`. Source read-back only; no parser/GUT/runtime/performance checks.


### EVT-20261225-171237-01 — Empty-hand state reset
- Clearing a held model through the documented `hold_model(null)` path now clears `_weapon_id`, cached Muzzle reference, hold-ready state and switch timer. This prevents the same weapon ID from being treated as already selected after the weapon was explicitly removed.
- Regression extended in `test_armored_rig_rejects_weapon_replacement_transactionally`. Commits: `5ab5ecbc952b2db9a5210aea76351c3ed34663e7`, `79d8773af0f64752382a5bb7240a40a640972690`. Not run.


### EVT-20261225-171321-01 — Clarify support marker regression assertion
- Changed the test description from an arm-reach claim to the exact measured property: support-marker offset relative to the grip stays within the configured weapon range. The assertion measures weapon-local marker spacing only; it does not prove shoulder-to-wrist reach or visual contact.
- Test commit: `d0b227aa4e9ee473d0d72916f15a769b3599e5aa`. Not run.


### EVT-20261225-171436-01 — Cache arm-chain validation at skeleton setup
- Moved the full arm topology/rest-geometry validation to the end of `_cache_bones()`. Per-frame IK entry points now read one cached boolean instead of repeatedly traversing bone parents and checking transforms/lengths. Missing upper/forearm/hand bones are recorded as an invalid chain before any rest lookup, preventing invalid-index reads.
- Regression setup now explicitly validates its synthetic arm cache. Commits: `de0c0eb9c5a5d8a5a941efcac4a9bda3420be79a`, `7aace230bae62c88d1fb42430adf5b85c7fca061`. Not run.

## FIX-CHAR-042 — Cache the hips bone used by ArmoredRig weapon IK
- Problem: `_validate_weapon_arm_setup()`, the Lobby display-pose refresh, and immediate weapon placement referenced `_b_hips`, but the member was undeclared and `_cache_bones()` never populated it. Godot 4.7.2 therefore rejected `armored_rig.gd` at parse time, preventing `ArmoredRig` and its `MeshyRig` subclass from loading.
- Change: declared `_b_hips`, resolve the exact `Hips` bone once in `_cache_bones()`, and retain the existing cached-index validation before any Skeleton3D refresh.
- Regression: `test_core_characters_have_valid_weapon_ik_chains` now checks the cached Hips index for each core character; the synthetic transactional weapon test also supplies a valid cached Hips index.
- Files: `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd`.
- Commits: source `b8ea98a0e852968a877b49f4c783dfcfd942f36a`; core-four cache assertion `c4895a6c914841e16815790905fffccb323c386c`; null-safe failure guard `641e21afd15e2d229c09d5544c230f26ee0ad201`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No parser/GUT/runtime check has been run after the change.

## FIX-CHAR-043 — Correct the duplicate weapon-marker regression fixture
- Problem: the failing test added a second `Grip` as a sibling of the first. Godot 4.7 requires unique names among siblings, so the fixture did not create a valid pair of same-name descendants.
- Change: place the duplicate `Grip` under a separate `DuplicateMarkerBranch` child. Keep the existing production `WeaponModels.find_marker()` implementation, which recursively searches descendants and rejects a second exact-name match. Reverted the unnecessary production-code traversal rewrite.
- Regression: `test_weapon_marker_contract_rejects_missing_and_duplicate_markers` now constructs two `Grip` descendants in different branches.
- Files: `tests/unit/test_character_rig.gd`; `presentation/weapon_models.gd` restored to the existing integration-branch version.
- Commits: reverted source rewrite `af0cfb6beec484eeb58960457abf8e7440fc4d40`; corrected test `4e255c656cf10890527e32ffe7b9f874f325279d`.
- API basis: Godot 4.7 Node documentation requires unique sibling names and documents `find_children()` as returning all matching descendants: https://docs.godotengine.org/en/4.7/classes/class_node.html.
- Status: TEST FIX COMMITTED — NOT VERIFIED. The corrected regression has not been rerun.

## FIX-CHAR-044 — Accept one UAL root helper above the pelvis
- Problem: `test_meshy_source_parent_topology_is_enforced` failed its hard-coded assertion that the UAL pelvis must have parent index -1. This assumption was stricter than the supported skeleton contract and was not backed by an import/runtime inspection.
- Change: accept either a root pelvis or a pelvis directly parented to one root helper; reject deeper helper chains. Extend the regression to validate the allowed shape and reject a nested helper chain.
- Files: `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd`.
- Commits: source `bc4e2c7dd285467494c8b7de76a903f5b837e6dd`; test `babdc04a57a51dc09e172b563a71f7a8cf4d535d`.
- Status: FIXED IN SOURCE — NOT VERIFIED. The UAL import topology and regression remain unverified in Godot 4.7.2.
## FIX-CHAR-045 — Remap every malformed SafetyVault bufferView reference without changing the source asset
- Problem: CI run 51816944105 stopped in `Prepare SafetyVault animation source` at accessor 1 (`bufferView=40668`). The earlier repair corrected only accessor 14, but static inspection of the source GLB shows that all 211 accessors store the matching bufferView byte offset instead of its array index. The 211 offsets each map uniquely to one of the 211 bufferViews.
- Change: replace the one-accessor special case with a source-specific offset-to-index remap for all 211 accessor references. Validate the GLB header/chunks, the single embedded BIN buffer, all bufferView byte ranges, unique byte offsets, exact accessor/view counts, unique mapping for every accessor, and valid post-remap indices before writing the generated derivative. The original GLB is read-only and remains unchanged.
- Files: `tools/prepare_ual2_safety_vault.py`; existing preparation hook remains in `.github/actions/godot-project/action.yml`. The generated output remains `art/animations/generated/ual2_safety_vault_cc0_importfix.glb` and ignored by Git.
- Commits: initial remap `02dac3b59fa8170daa158c680157f500f2bc883e`; GLB chunk-marker/escape correction `696f40c6f2f9e0ca89ce159282d243d703da5b9d`.
- Static verification: source GLB contains 211 accessors and 211 bufferViews; all 211 accessor references map uniquely to matching byteOffset entries; all bufferView ranges fit inside the 659276-byte embedded BIN buffer. This is structural inspection only, not execution of the Python script.
- Status: FIXED IN SOURCE — NOT VERIFIED. No script execution, Godot 4.7.2 import, retarget bake/save/reload, Mantle runtime playback, visual check, GUT, build, or CI rerun has been performed.
- Rollback: revert commits `696f40c6f2f9e0ca89ce159282d243d703da5b9d` and `02dac3b59fa8170daa158c680157f500f2bc883e` to restore the previous preparation script. The original GLB is not changed.


## FIX-CHAR-046 — First finger phalanx must use the hand as its parent
- CI evidence: run 51819440861 passed SafetyVault derivative preparation and the Godot project import action, then failed GUT (363/401 passed, 38 failed). All four core Meshy rigs were rejected by `_finger_skin_errors()` because it looked for `RightHandThumb` / `LeftHandThumb` as target bones before `_add_finger_bones()` creates the numbered phalanges.
- Root cause: the first joint's actual parent is the existing hand bone (`RightHand` / `LeftHand`). `_add_finger_bones()` already creates the first phalanx under that hand; the validator used a different, nonexistent unnumbered finger name.
- Fix: changed the validator's joint-1 parent to `hand_name`. Added a focused Sentinel regression that validates the source Skin before finger creation, adds all 30 finger bones, and asserts each first phalanx is parented directly to its hand.
- Files: `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd`.
- Commit: `fa4ac8e0941de685b23d59161f9578726e859a37`.
- Status: FIXED IN SOURCE — NOT VERIFIED. The preceding CI run is evidence of the defect, not verification of this fix. No test/build/CI rerun has been performed.
- Rollback: revert `fa4ac8e0941de685b23d59161f9578726e859a37`; this restores the prior validator and test source without touching character assets.


## FIX-CHAR-047 — Source pelvis position track uses source bone naming
- CI run 51819440861 logged valid UAL clips as having an unexpected position track `pelvis`.
- Root cause: `_source_animation_errors()` iterates source animation track names (`BONE_MAP.keys()`) but compared the position track to `BONE_MAP["pelvis"]` (`Hips`), which is the target skeleton's bone name.
- Fix: compare against the source key `"pelvis"` in both key-value validation and pelvis-position counting. The existing preflight regression fixture already contains `Skeleton3D:pelvis`; its assertion message now makes this contract explicit.
- Files: `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd`.
- Commit: `7691213e8b8e74bbf9939b5f2f35e5c2a91f5c58`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No test/CI rerun after this correction.
- Rollback: revert `7691213e8b8e74bbf9939b5f2f35e5c2a91f5c58`.

## FIX-CHAR-048 — Valid Godot ArrayMesh skin test fixture
- CI run 51819440861 showed the test fixture failed inside `ArrayMesh.add_surface_from_arrays()` before `ArmoredRig._arms_only()` was reached: Godot reported `Bones array must be a PackedInt32Array`; the short-weight fixture likewise supplied an invalid array shape.
- Fix: construct valid surfaces with `PackedInt32Array` bone indices and a complete `PackedFloat32Array` weight array. Exercise rejection using an out-of-range bone bind index and an out-of-range weight value while preserving valid array lengths. Remove the unsupported float-bone fixture claim.
- File: `tests/unit/test_reduced_mesh.gd`.
- Commit: `422b9770cfab23886c1c67952f5a6657f6c9ab2e`.
- Status: TEST FIX COMMITTED — NOT VERIFIED. No GUT/CI rerun after the fixture correction.
- Rollback: revert `422b9770cfab23886c1c67952f5a6657f6c9ab2e`.


## FIX-CHAR-049 — Base ArmoredRig pelvis-name compatibility
- CI run 51820940775 showed the shared arm-chain cache rejected the legacy ArmoredRig skeleton, preventing weapon attachment and causing downstream null access in weapon/head tests.
- Root cause: _cache_bones() looked up only the Meshy target name Hips, while the base ArmoredRig skeleton uses the source-style name pelvis.
- Fix: cache Hips first and fall back to pelvis; the head-level pass now refreshes the chest subtree before reading the head-parent basis.
- File: presentation/characters/armored_rig.gd. Commit: e572c30ea4c78f2c56e5eb92f481e1a1d4119fa6.
- Status: FIXED IN SOURCE — NOT VERIFIED. Rollback: revert the source commit.

## FIX-CHAR-050 — First-person ArrayMesh surface index and weight validation
- CI run 51820940775 showed an unindexed surface provides no usable ARRAY_INDEX value; assigning Nil directly to PackedInt32Array aborted extraction.
- Fix: accept an absent index array and generate sequential indices for valid non-indexed triangle surfaces. Added raw weight validation before ArrayMesh normalizes or rejects malformed values, preserving finite [0,1] values and exact per-vertex influence counts.
- File: presentation/characters/armored_rig.gd. Commit: e572c30ea4c78f2c56e5eb92f481e1a1d4119fa6.
- Status: FIXED IN SOURCE — NOT VERIFIED. Rollback: revert the source commit.

## FIX-CHAR-051 — Character regression fixture corrections
- CI run 51820940775 exposed an AnimationPlayer fixture that called get_animation_library before registering the default library, and a synthetic Skin skeleton that omitted its existing helper binds head_end and headfront.
- Fix: explicitly register an AnimationLibrary and include both helper bones in the synthetic pre-build Skin fixture. Parent-topology tests now use unparent_bone_and_rest(), assert that the mutation occurred, and restore both original parent and local rest.
- File: tests/unit/test_character_rig.gd. Commits: 4a91951a1d62f612b4d920805a9b561a1211b1f6, 3b70faf99b0ad5b3d1469e11d5db71d21fb3a138.
- Status: TEST FIX COMMITTED — NOT VERIFIED. Rollback: revert both test commits.

## FIX-CHAR-052 — Raw influence-weight regression coverage
- The previous invalid-weight test relied on ArrayMesh preserving an out-of-range value, but ArrayMesh construction can normalize or reject malformed surface input before _arms_only() sees it.
- Fix: assert the production raw-weight validator directly using a PackedFloat32Array containing an out-of-range influence; keep the ArrayMesh fixture valid so the bind-index test reaches _arms_only().
- Files: presentation/characters/armored_rig.gd, tests/unit/test_reduced_mesh.gd. Commits: e572c30ea4c78f2c56e5eb92f481e1a1d4119fa6, 4c287d727d28c23b77d597fe645d5eb6a40abf00.
- Status: FIXED IN SOURCE — NOT VERIFIED. Rollback: revert both commits.

## FIX-CHAR-053 — Expected malformed weapon rejection severity
- CI run 51820940775 recorded the deliberate malformed-weapon replacement test as an unexpected GUT error because the rejection path emitted push_error.
- Fix: report a rejected malformed candidate with push_warning; the previous valid weapon remains attached and the replacement still returns false.
- File: presentation/characters/armored_rig.gd. Commit: e572c30ea4c78f2c56e5eb92f481e1a1d4119fa6.
- Status: FIXED IN SOURCE — NOT VERIFIED. Rollback: revert the source commit.


## FIX-CHAR-054 — Default animation-library preflight reads live source clips
- CI run 51823875561 showed the preflight regression did not reliably observe a removed clip, a changed duration, a redirected track path, or a duplicate rotation track through AnimationPlayer's name lookup.
- Fix: resolve the default AnimationLibrary once and inspect its own has_animation() / get_animation() data, returning a clear error when the default library is absent. This matches the actual UAL source contract and reads the live resource being validated.
- File: presentation/characters/meshy_rig.gd. Status: FIXED IN SOURCE — NOT VERIFIED. Rollback: revert this commit.

## FIX-CHAR-055 — Skeleton topology validation uses named parent edges
- CI run 51823875561 showed the parent-removal regression checks were not detecting the intended edge mutations.
- Fix: compare the actual parent bone name against the required mapped parent name in both target and UAL source validators. Regression fixtures now mutate the parent index directly to root, assert the mutation, inspect individual validation messages, and restore the original parent/rest.
- Files: presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd. Status: FIXED IN SOURCE — NOT VERIFIED. Rollback: revert this commit.

## FIX-CHAR-056 — Mapped body Skin binds are enumerated from BONE_MAP
- CI run 51823875561 showed the finger-only Skin regression did not observe the expected missing Hips body bind.
- Fix: enumerate every source-to-target mapping entry explicitly when validating required body binds; strengthen the regression fixture to prove it contains exactly the finger binds and no Hips bind, then inspect the validator's individual error messages.
- Files: presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd. Status: FIXED IN SOURCE — NOT VERIFIED. Rollback: revert this commit.


## FIX-CHAR-057 — Make zero-duration source animation regression deterministic
- Evidence: user-started CI run 51826612481 had 401/402 passing; the remaining assertion was the zero-duration source clip case.
- Read-back showed the production validator already rejects Animation.length <= 0.0 before processing tracks. The test previously created a fully populated animation, changed its length, and registered it without asserting that the library retained the exact zero-length resource.
- Fix: use a fresh trackless Animation with length 0.0; assert its length, successful AnimationLibrary.add_animation(), retained resource identity, and registered length before checking the validator error.
- File: tests/unit/test_character_rig.gd. Status: FIXED IN TEST SOURCE — NOT VERIFIED. Rollback: revert commit 556c7bada16729e6d2eff53edfdfcb6ea5675c8b.


## FIX-CHAR-058 — Correct invalid-duration source animation fixture
- Evidence: run 51828158702 failed because setting Animation.length=0.0 yielded 0.001; the test removed Pistol_Aim_Up twice and left it absent for subsequent checks.
- Root cause: Godot 4.7.2 ANIM_MIN_LENGTH is 0.001 and Animation::set_length() clamps lower values. The test's zero-duration premise was impossible through the public setter.
- Fix: use INF to exercise the validator's non-finite duration guard; remove the clip only once; restore the valid source clip after the negative case; add AnimationPlayer to autofree.
- File: tests/unit/test_character_rig.gd. Commit 2525f856d66a5bbd4e21cc25b9e470dd50e553d1. NOT VERIFIED. Rollback: revert this commit.

## FIX-CHAR-059 — Correct far-LOD head orientation test coordinate space
- Evidence: run 51828158702 failed test_far_detail_keeps_weapon_in_hand with 9.583 degrees against a 3-degree limit.
- Root cause: expected rig-space up used only the model's 180-degree rotation and ignored the imported Skeleton3D node transform.
- Fix: derive expected rest-up in rig space from the actual skeleton-to-rig basis multiplied by the Skeleton3D global-rest basis. No production animation/IK behavior changed.
- File: tests/unit/test_character_rig.gd. Commit 2525f856d66a5bbd4e21cc25b9e470dd50e553d1. NOT VERIFIED. Rollback: revert this commit.


## FIX-CHAR-060 — Keep the skinned body visible when animation setup fails
- Evidence: user reports no menu operator and no player/bot bodies in the run-110 Android APK. CI/export logs do not include an on-device runtime session, so the exact Android failure trigger is not confirmed.
- Code defect addressed: the core MeshyRig readiness contract required AnimationTree and HoldWeapon even after a valid body mesh/material/skin had been constructed. A later animation-stage failure called _fail_setup(), freed the model, and PlayerVisual hid the rig.
- Fix: resolve the first available mesh/material tier, explicitly show the model/mesh, mark the body ready before animation setup, and retain it in a static pose if retargeting or AnimationTree/HoldWeapon setup fails. Added regression tests for tier fallback order and body readiness without animation nodes.
- Files: presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd. Commit: 0ed2275a79d21c401bb0db780b577fdbf3c88322.
- Status: SOURCE MITIGATION COMMITTED — NOT VERIFIED ON ANDROID. Exact device-side trigger remains open. Rollback: revert commit 0ed2275a79d21c401bb0db780b577fdbf3c88322.



## FIX-CHAR-061 — Bake current core-character animation libraries before export
- Evidence: run 51860620000 Unit Tests logs explicitly rejected all four shipped `*_anims.res` libraries for stale retarget/mantle metadata and missing `Mantle`. Android export excludes `art/characters/ual/*`, the runtime fallback source `UAL1_Standard.glb`.
- Root cause: the build workflow imported the project but did not rebake the core libraries. The tests can regenerate them in memory because the source GLB is present in the CI checkout; the exported APK had no equivalent guaranteed fresh baked resource.
- Fix: new `tools/bake_meshy_animations.gd` instantiates each core rig, validates the complete AnimationLibrary + Mantle + HoldWeapon setup, then saves the current library to the existing `*_anims.res` resource. Run it after project import and before Android and desktop/web export. The source GLB remains a build-time input and stays excluded from Android runtime.
- Related symptom path: without a valid library, MeshyRig retains a static visible body but has no AnimationTree/HoldWeapon; first-person arm extraction requires AnimationTree, explaining the missing arms and weapon hold.
- Files: `tools/bake_meshy_animations.gd`, `.github/workflows/ci.yml`, `presentation/player_visual.gd`, `tests/unit/test_character_rig.gd`.
- Status: COMMITTED — NOT VERIFIED until the workflow runs and a new APK is tested. Rollback: revert commits 0f672d0, 429433e, 3edee0f, e9888fc, 82ec225 in reverse order.

## FIX-CHAR-062 — Restore measured mobile remote-character animation LOD distances
- Evidence: `docs/perf/characters-main-thread.md` documents the measured 15 m full-IK / 30 m far-animation schedule. Current `PlayerVisual.gd` had drifted to 35 m / 45 m, keeping expensive two-arm IK active on many more nearby combatants.
- Fix: restore 15 m / 30 m thresholds and add a regression assertion. This is a workload reduction based on the project's previous benchmark, not a claim of measured FPS recovery on the user's phone.
- Status: COMMITTED — NOT VERIFIED ON DEVICE. Rollback: revert commit 3edee0fa7df6f55badb402ee26656079632be278 and its test commit if required.

- Build-tool preflight hardened in commit 0f672d099532fedb05a250f9bcab20f32bac29d3: it now checks all directional clips, the two-arm IK chain, Pulse Rifle attachment and successful first-person arm extraction before writing the baked resource.


## FIX-CHAR-063 — Remove editor-incompatible Settings autoload reference from weapon model tool script
- Evidence: GitHub Actions run 51908324602 failed both export jobs. Godot 4.7.2 reported `Identifier not found: Settings` at `presentation/weapon_models.gd`; the script is `@tool`, while `Settings` is a project autoload not available as a compile-time global in the editor/tool context. The subsequent `WeaponModels.has()` failure was cascading from the failed script compilation, not a missing API implementation.
- Fix: resolve the `Settings` node through the active `SceneTree` at runtime, use its `video("detail")` method when available, and fall back to `high` for editor/headless contexts without the autoload. No material/LOD values changed.
- File: `presentation/weapon_models.gd`. Commit: `dea8e594faa761dd24f3ef10aacfb273087244a5`.
- Verification: SOURCE COMMITTED — NOT VERIFIED; no rerun after fix. Rollback: revert `dea8e594faa761dd24f3ef10aacfb273087244a5`.


## FIX-CHAR-064 — Apply head leveling in scheduled far-character LOD
- Evidence: CI run `51909341809` executed 405 tests; 404 passed and `test_far_detail_keeps_weapon_in_hand` failed at line 991 because head-up error was 9.583° (expected <3°).
- Root cause: `_hold_weapon()` returned early from the `_ik == false` far-LOD branch after hand-anchored weapon placement, before calling `_level_head()`. The helper existed but the runtime modifier path did not apply it.
- Fix: call `_level_head()` in the far-LOD branch after each scheduled animation update, and after `_pose_arms()` in the near-IK branch so final spine/arm pose changes do not leave the head stale.
- File: `presentation/characters/armored_rig.gd`. Commit: `356ec08ed9c6988d92fb5664dcc6770d906b0606`.
- Verification: SOURCE FIX COMMITTED — NOT VERIFIED. No rerun after fix. Rollback: revert `356ec08ed9c6988d92fb5664dcc6770d906b0606`.

## FIX-CHAR-065 — Refresh the head bone transform after leveling
- Evidence: CI run `51911709211` (#132) repeated the same failure after FIX-CHAR-064: `test_far_detail_keeps_weapon_in_hand` measured 9.583° (expected <3°); 404/405 tests passed. Export jobs were skipped.
- Re-diagnosis: the far-LOD path already called `_level_head()`; therefore the previous missing-call diagnosis was incomplete. `_level_head()` set the head's local pose rotation but did not force-refresh that bone's cached global transform and descendants before readback.
- Fix: call `_skeleton.force_update_bone_child_transform(_b_head)` immediately after setting the head pose rotation.
- File: `presentation/characters/armored_rig.gd`. Commit: `eadb051e428d9bbb19638cafefc39dad19f6fe50`.
- Verification: SOURCE COMMITTED — NOT VERIFIED. No CI/GUT rerun or device validation yet. Rollback: revert `eadb051e428d9bbb19638cafefc39dad19f6fe50`.


## FIX-CHAR-066 — Instrument persistent far-LOD head pose regression (diagnostics only)
- CI #137 (`51914020687`) repeated the exact 9.5832745° failure after FIX-CHAR-065; 404/405 passed. Android/Desktop/Release were skipped.
- Both production-side attempts (head-level call placement and explicit head child-transform refresh) failed to change the measured value. No further speculative production change is justified.
- Added a diagnostic line to `test_far_detail_keeps_weapon_in_hand` capturing head/rest up vectors, local pose rotation, head/parent global bases, rest basis, cached rest basis, aim twist/pitch, tree state, IK and animation delta. The original <3° assertion remains unchanged.
- File: `tests/unit/test_character_rig.gd`; commit `54843b4c6d5d1d46534961d861a462dc09e0c1a0`.
- Status: DIAGNOSTIC INSTRUMENTATION COMMITTED — NOT VERIFIED. Rollback: revert the diagnostic commit.

## FIX-CHAR-067 — Convert desired head orientation through the bone's local rest basis
- Evidence: CI #141 (`51918461552`) still failed only `test_far_detail_keeps_weapon_in_hand`: 404/405 passed; head angle remained 9.5832745° vs <3°. Export jobs were skipped.
- Trace: `animate()` manually advances AnimationTree -> Skeleton3D evaluates the head parent pose -> `HoldWeapon._process_modification_with_delta()` calls `_hold_weapon()` and `_level_head()` -> test samples final pose. The previous conversion used only `parent_global.inverse() * upright`, but `set_bone_pose_rotation()` writes a pose rotation relative to the bone's rest transform. The head's non-identity local rest basis was omitted.
- Fix: `pose_local = head_rest_local.inverse() * parent_global.inverse() * upright`; retain the explicit head child-transform refresh. Source commit `c02d8b8c59b92be2af483961025256507041997e`.
- Test hardening: capture the final pose on `modification_processed`, assert the modifier ran, and print diagnostic values in the assertion message. Test commit `49f6e8b9d1f16c8e66d9ecc6c1d03e4211b0a84d`.
- Status: FIX COMMITTED — NOT VERIFIED. Do not weaken <3°. Rollback in reverse order: revert test commit, then source commit.


## FIX-CHAR-068 — Reject finger joints without supporting geometry samples
- Root cause: `tools/rig_meshy_fingers.gd` used a finite fallback coordinate when a requested finger-height slice had no vertices, and converted a zero-sample thumb-root centroid to `Vector3.ZERO`. This could allow a syntactically valid but geometry-unsupported finger chain to be generated.
- Fix: empty slices now return a non-finite vector that the existing chain validation rejects; thumb-root fitting requires at least three supporting vertices.
- Scope: bake tool only. No generated resources, original GLBs, gameplay, Lobby, or boot files changed.
- Commit: `e2eef339cfcd38244420e27c70a7141d07505e12`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot parser/tool/test/resource/visual run. Equal-width X-band finger segmentation remains a separate heuristic risk.
- Rollback: revert `e2eef339cfcd38244420e27c70a7141d07505e12`.


## FIX-CHAR-069 — Keep the rifle-grip right index finger off the trigger
- Evidence: the existing right-hand `GRIP_CURL` bent Index [25°, 50°, 35°], contradicting the user's explicit trigger-safe reference.
- Fix: set only `GRIP_CURL["Index"]` to [0°, 0°, 0°], preserving its authored extended rest pose. Middle/ring/pinky/thumb grip curls remain unchanged.
- Regression: `test_meshy_rifle_grip_keeps_index_off_trigger` asserts the index remains straight and the middle finger still curls.
- Files: `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd`.
- Commits: source `a74dbd7b7469e347771f585542d46b89db7b953a`; test `27b653a24209e61c8fa8b878d16bfa4dbae10fe7`.
- Status: FIXED IN SOURCE — NOT VERIFIED. No Godot/GUT or visual check. Confirm trigger-guard clearance on all four core characters.
- Rollback: revert test commit, then source commit.


## FIX-CHAR-070 — Preserve view-facing body during directional movement
- Root cause: outside AIM, `PlayerMovement.step()` rotated `body_yaw` toward `wish_dir`, so backward/side input turned the whole character toward travel instead of selecting backpedal/strafe gait.
- Fix: while non-slide directional input is active, align `body_yaw` to `s.yaw` regardless of AIM. Keep stationary non-AIM free-look behavior, stationary AIM alignment, and slide momentum-facing behavior.
- File: `sim/player_movement.gd`. Commit: `0515cb2f0ad55361cc9bcb861383db6d64754c05`.
- Scope: shared deterministic simulation facing state. Movement velocity, acceleration, speeds, collisions, and input mapping unchanged.
- Status: FIXED IN SOURCE — NOT VERIFIED. Must validate Godot parser/tests, host-client replay parity, forward/back/strafe/diagonal gait, slide/mantle transitions and Android visuals.
- Rollback: revert `0515cb2f0ad55361cc9bcb861383db6d64754c05`.


## FIX-CHAR-071 — Correct Godot 4 absolute Bone Pose conversion
- Root cause: _pose_rotation_from_global_basis removed local Bone Rest after already converting through the current parent pose. Godot 4 Bone Pose includes Bone Rest.
- Fix: parent-local absolute pose = inverse(parent global pose) × target global pose. Updated head, spine, leg and arm IK call sites; removed obsolete rest argument.
- File: presentation/characters/armored_rig.gd. Regression test now uses non-identity parent/child rests and asserts the absolute target.
- Status: SOURCE FIX COMMITTED — NOT VERIFIED. Commit 537beb900d63cda45a32022dbdbeeb4dfe2a4bc6.

## FIX-CHAR-072 — Reset finger pose to modified rest
- Root cause: identity pose overrode the curled Bone Rest in Godot 4.
- Fix: MeshyRig resets each curled/restored finger pose to Bone Rest. Trigger-safe right index remains straight; mantle regression now probes Middle1.
- Files: presentation/characters/meshy_rig.gd, tests/unit/test_character_rig.gd.
- Status: SOURCE FIX COMMITTED — NOT VERIFIED. Commit 537beb900d63cda45a32022dbdbeeb4dfe2a4bc6.

## FIX-CHAR-073 — Correct palm-centre QA and arm fixtures
- Root cause: two synthetic fixtures omitted the 11th hand-rest basis; weapon tests compared wrist origins to grip/palm markers and used the inverse units conversion. Character matrix also included secondary characters.
- Fix: completed fixtures; palm centre = hand pose × (palm offset × hand scale / units-per-metre); tests now cover MeshyRig.CORE_CHARACTERS only. Assertion thresholds unchanged.
- Files: tests/unit/test_character_rig.gd, tests/unit/test_first_person_arms.gd, tests/unit/test_weapon_grip.gd.
- Status: TEST SOURCE FIX COMMITTED — NOT VERIFIED. Commit 537beb900d63cda45a32022dbdbeeb4dfe2a4bc6.

## FIX-CHAR-074 — Deterministic idle blend-out
- Root cause: lerp-only zero-target blend-out left non-zero movement, crouch and sprint values after stop.
- Fix: move_toward for zero targets, preserving the existing eased blend-in path.
- File: presentation/characters/armored_rig.gd. Commit 537beb900d63cda45a32022dbdbeeb4dfe2a4bc6. Status: SOURCE FIX COMMITTED — NOT VERIFIED.


### EVT-20261226-174328-01 — Final source read-back correction
- Read-back of the first repair commit found one remaining forearm IK call still passing the removed local-rest parameter, one synthetic fixture still missing its final hand-rest basis, and one secondary-character loop still present in the weapon matrix. Corrected all three in commit fb98552ccd9fa9158a8b09a7c7786acccdf9b2d9.
- Verified by repository read-back: no old helper signature/call remains; both fixtures now contain the 11th entry; both weapon test loops use MeshyRig.CORE_CHARACTERS; assertion thresholds unchanged. Whitespace scan clean. No runtime tests run.



## E3M8KQ4 — Support palm offset lost during weapon reach clamping
- Evidence: CI run 51963184209: 411/412 tests passed; `test_both_hands_hold_the_weapon` failed only on left-palm distance to the weapon segment (0.059–0.069 m; required <0.030 m) across the four core characters and six long guns.
- Root cause: the support reach helper clamped the wrist onto the weapon line. The palm-centre offset was not preserved, leaving the palm displaced from the fore-end.
- Fix: clamp the palm target instead, then derive the wrist target by subtracting the transformed palm-to-wrist vector.
- Source file: `presentation/characters/armored_rig.gd`. Regression acceptance remains unchanged.
- Rollback: revert the source-fix commit.
- Verification: static source review/read-back only. Focused Godot/GUT, CI rerun, runtime and visual checks are NOT VERIFIED.

## FIX-CHAR-056 — Preserve support palm target across fallback and pistol branches
- Initialized the palm target from the incoming support point for rigs without finger-frame metadata.
- Captured the final palm target after the pistol-specific support target override, preserving the two-handed pistol placement contract.
- File: presentation/characters/armored_rig.gd. Commit: a910008af91dec04ca09ef141c3700388e798623.
- Static source read-back only. Godot/GUT/CI/runtime/visual verification NOT RUN.




| FIX-CHAR-058 | E3M8KQ6 | 2026-12-26T18:29:36+03:00 | Update the support-wrist regression fixture to the current four-argument helper contract; use explicit Vector3 types and assert the Grip-origin reachable-annulus result. Restores test-script parseability; does not change production code or thresholds. | `tests/unit/test_character_rig.gd` | `fix/phase-2-test-failures` — `9d164a69106e2d0d86db65a105a4e05bcf965b37` | TEST FIX COMMITTED — NOT VERIFIED |
| FIX-CHAR-059 | E3M8KQ7 | 2026-12-26T18:29:36+03:00 | Clear the project translation list entry pointing to absent `res://locale/strings.en.translation`; no replacement resource was invented. | `project.godot` | `fix/phase-2-test-failures` — `06fd9f047d4a809432bd4d7eac9a8b01214d6552` | CONFIG FIX COMMITTED — NOT VERIFIED |
| FIX-CHAR-060 | E3M8KQ4 | 2026-12-26T18:29:36+03:00 | Add post-modifier diagnostic context to the third-person grip assertion (actual/expected wrist, wrist delta, target reach and scaled maximum reach); no acceptance threshold or production behavior changed. | `tests/unit/test_weapon_grip.gd` | `fix/phase-2-test-failures` — `876edd3c12005d17d5532a52be0ffc8207922501`, `252fc41430c4e7f25858f86c53f4d7737cf2f2fa` | DIAGNOSTIC TEST CHANGE COMMITTED — NOT VERIFIED; awaiting a new CI run |


| FIX-CHAR-061 | E3M8KQ4 | 2026-12-26T18:31:08+03:00 | Align test-only TP_SUPPORT_AT diagnostic transform with production by orthonormalizing the weapon global basis before applying the marker offset. | `tests/unit/test_weapon_grip.gd` | `fix/phase-2-test-failures` — `67bdcbb92aba6bb4fee1af5b8973f3d784cb24ff` | DIAGNOSTIC CORRECTION COMMITTED — NOT VERIFIED |


| FIX-CHAR-062 | E3M8KQ8 | 2026-12-26T20:35:00+03:00 | Restore the generated English translation resource in project settings. The CSV source and import sidecar exist; the .translation file is generated/ignored. This restores localized format placeholders used by HUD, settings, and match UI. | `project.godot` | `fix/phase-2-test-failures` — `6c18d080589be085b8fee85654780119595349c4` | CONFIG RESTORED — NOT VERIFIED |
| FIX-CHAR-063 | E3M8KQ9 | 2026-12-26T20:35:00+03:00 | Correct the test-only shoulder lookup to use the upper-arm entry at `chains[1][0]`; no production code or assertions changed. | `tests/unit/test_weapon_grip.gd` | `fix/phase-2-test-failures` — `4c9ca5abbf67a2b3c8a290f51bfde0e34f3057fc` | TEST DIAGNOSTIC FIX — NOT VERIFIED |

| FIX-CHAR-064 | E3M8KQ4 | 2026-12-26T20:53:37+03:00 | Extend the failing third-person grip assertion with requested-vs-final support-hand basis angle and explicit palm, closest-point and support-target measurements. Test-only instrumentation; no production IK or threshold change. | `tests/unit/test_weapon_grip.gd` | `fix/phase-2-test-failures` — `476a8abd5cfdfc95c01728f3954f5106e1c54ebd` | DIAGNOSTIC COMMITTED — NOT VERIFIED; root cause still open |

| FIX-CHAR-065 | E3M8KQ4 | 2026-12-26T21:07:29+03:00 | Sample modifier-produced bone poses during `HoldWeapon.modification_processed` and assert that a sample was emitted. Kept as supporting test instrumentation; CI #233 executes the target test and passes all 412 tests. | `tests/unit/test_weapon_grip.gd` | `fix/phase-2-test-failures` — `033e186845e0e40719df3b46cb6db0bb86b152b5`, `3b64a9103ab2f9bb39291cd0c9cd1851e8e77180` | VERIFIED IN CI #233 — SUPPORTING TEST INSTRUMENTATION |

| FIX-CHAR-069 | E3M8KQ4 | 2026-12-26T21:14:30+03:00 | Capture left hand, forearm, shoulder, and hand-local rotation inside the HoldWeapon modifier signal; calculate expected wrist from the requested support frame and emit local/global basis deltas. CI #231 caught invalid doubled-backslash line continuations in the diagnostic expressions; corrected them to single-line expressions. | `tests/unit/test_weapon_grip.gd` | `fix/phase-2-test-failures` — `22b8472edcaf3ee80674941d572faa1c8575ce49`, `2f19ebede54c7eac9fe99ec7332e6b8edfc2bdd8` | DIAGNOSTIC CAPTURE VERIFIED BY CI #233 — TARGET TEST EXECUTED |

| FIX-CHAR-070 | E3M8KQ4 | 2026-12-26T21:20:18+03:00 | Fix GDScript parse failure in the new grip diagnostics by replacing two doubled-backslash line continuations with single-line expressions. Prevents GUT from ignoring test_weapon_grip.gd; test-only source correction. | `tests/unit/test_weapon_grip.gd` | `fix/phase-2-test-failures` — `2f19ebede54c7eac9fe99ec7332e6b8edfc2bdd8` | PARSER FIX VERIFIED BY CI #233 — TEST FILE LOADED |

| FIX-CHAR-071 | E3M8KQ4 | 2026-12-26T21:26:11+03:00 | Fix mixed units in the grip test: transform the palm point with raw skeleton-unit offsets, but use a separate metre-converted offset for rig-space expected-wrist calculations. CI #232 diagnostics proved the hand basis was correct and exposed the approximately 100x under-scaled palm measurement. Production IK unchanged. | `tests/unit/test_weapon_grip.gd` | `fix/phase-2-test-failures` — `bcc0301f10307ec44e4a7098af7855dbe11b7a97` | TEST ROOT-CAUSE CORRECTION VERIFIED — CI #233 412/412 |


## 2026-12-27T00:23:36+03:00 — Main-menu hero pose and rotation regression
- **E64VX11 / QA-CHAR-054:** the selected home-screen hero was lowered into the floor because the display-pose modifier reset listed bone rotations to `Quaternion.IDENTITY` and moved root `Hips` to `Vector3.ZERO`. Restored each bone's authored rest rotation and the Hips rest position. This reverses the exact regression introduced by commit `3e4fdfea0bdb43158dabb5f78bb5ea95fa15bdee`, which replaced authored rest rotations with identity and the root Hips rest position with zero. `ui/main_menu/main_menu.gd` enables `display_pose` for the home-screen hero; this is the Home preview path, not the gameplay Lobby scene. No mesh, skin, animation asset, or gameplay physics changed.
- **E64VX12 / QA-CHAR-055:** the home hero drag handler accepted only `InputEventMouseMotion`; it now also consumes `InputEventScreenDrag`, preserving mouse rotation and enabling direct touchscreen rotation.
- Regression test: `tests/unit/test_character_display_pose.gd` checks that a non-identity root Hips rest rotation and 0.94 m rest height survive the display-pose reset.
- Source status: STATIC SOURCE FIX COMMITTED; Godot parser/GUT, Android touch runtime, and rendered front/side/back visual verification remain NOT VERIFIED. Do not close either issue until runtime review.
- Scope: home-screen hero preview only; no Lobby scene, boot flow, match movement, original assets, or character source assets changed.
- Event: EVT-20261227-002336-01.
