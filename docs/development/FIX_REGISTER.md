# Fix Register

Record each source change with its exact issue ID, timestamp, commit, and verification boundary. Fix entries do not replace the permanent issue history.

| Fix ID | Issue ID | Date | Change | Files | Branch / commit | Verification |
|---|---|---|---|---|---|---|
| FIX-CHAR-001 | E64VX08 | 2026-12-25 (time not recorded for historical commits) | Separate body-facing yaw from view/aim yaw; add body-yaw replication and snapshot coverage | `sim/player_sim_state.gd`, `sim/player_movement.gd`, `sim/sim_world.gd`, `presentation/player_visual.gd`, character rig scripts, `net/net_entity.gd`, `net/snapshot.gd`, `tests/unit/test_m3_protocol.gd` | `fix/movement-body-facing` — `2ca991373f2e0bc48b60502711aa57e40ca9ebdf`, `ed05d0a99bb5b82826fd5813039d9b09cc087712`, `7373352429352b95ee7dd4e80dc40cd004a927cb` | NOT VERIFIED — no tests or visual runtime check in this task |
| FIX-CHAR-002 | E64VX08 | 2026-12-25 (time not recorded for historical commits) | Keep Low-tier Meshy characters on shared PBR shading rather than runtime stylized material path | `presentation/characters/meshy_rig.gd`, `presentation/characters/meshy_character.gdshader`, `tools/bake_character_tiers.gd`, `tests/unit/test_reduced_mesh.gd` | `fix/movement-body-facing` — `0a95d22314597d593ae61119215261ab2e75765a`, `eec606128ef5b28820352362fde82510fd998fda` | NOT VERIFIED — no tests or render comparison |
| FIX-CHAR-003 | E64VX08 | 2026-12-25 (time not recorded for historical commits) | Stabilize two-bone IK bend direction and zero-length target fallback | `presentation/characters/character_rig.gd`, `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/movement-body-facing` — `5000306d2b8a1202bdc24d5092b1eb83be0ceec9`, `7be00639fcfab62cf1a312268f695f759eaeae18` | NOT VERIFIED — tests added but not run |
| FIX-CHAR-004 | E82KM41 | 2026-12-25T13:11:19+03:00 | Validate cached and baked AnimationLibrary resources and Transform3D grip metadata; warn and skip invalid resources | `presentation/characters/meshy_rig.gd` | `fix/movement-body-facing` — `f581ad6285f02c359531b3d9c0039309b02f7037` | FIXED IN SOURCE — NOT VERIFIED; cache rebuild path not exercised |
| FIX-CHAR-005 | E91QP26 | 2026-12-25T13:27:17+03:00 | Add fail-fast validation for mapped source/target bones, rest transforms, chain directions and pelvis height; stop retargeting safely when source data is invalid; add all-selectable regression coverage | `presentation/characters/meshy_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/movement-body-facing` — `859190e20baa9a93b9a4c2d647eb719158987f29`, `f54876034b88d372c5202b08c5742353ce16a96b`, `079c80f6b257069972d10dcc33c5675faeab3c73`, `4435db9875afa4bfe259e0d947356f868508c0ac` | NOT VERIFIED — focused tests not run; actual skeleton data and visual retargeting still require runtime validation |

## Required fields for future fixes
- Fix ID, permanent issue ID, event timestamp, and root cause/evidence.
- Full file paths and full commit SHA.
- Branch name.
- Exact checks run and results.
- Known limitations and rollback commit/revert instructions.
- Corresponding immutable event in `ISSUE_HISTORY.md`.

| FIX-CHAR-006 | E38RN52 | 2026-12-25T13:29:59+03:00 | Harden Meshy finger-bake tool input, geometry, skin-weight and animation-bake failure paths without running the tool or replacing generated assets | `tools/rig_meshy_fingers.gd` | `fix/movement-body-facing` — `fdb1e330ed293fd931180916c8c8cbf610e8189c`, `f943f4a2f5715571fb6072701e6915f63276321b`, `73f74edb59bb711869c93aa2e1c1c0e3ea315a4a` | FIXED IN SOURCE — NOT VERIFIED; tool not executed and generated resources were not touched |
| FIX-CHAR-007 | E38RN52 | 2026-12-25T13:30:37+03:00 | Validate native character ArrayMesh surface count, vertex arrays, skin arrays and supported influence layout before LOD baking | `tools/bake_native_character_meshes.gd` | `fix/movement-body-facing` — `dc24ad33c2735a0252aff990cfee24178fe48dbc` | FIXED IN SOURCE — NOT VERIFIED; native bake tool not executed and no generated resources changed |