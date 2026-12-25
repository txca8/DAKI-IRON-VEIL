# Fix Register

Record each source change with its exact commit and verification boundary.

| ID | Date | Change | Files | Branch / commit | Verification |
|---|---|---|---|---|---|
| FIX-CHAR-001 | 2026-12-25 | Separate body-facing yaw from view/aim yaw; add body-yaw replication and snapshot coverage | `sim/player_sim_state.gd`, `sim/player_movement.gd`, `sim/sim_world.gd`, `presentation/player_visual.gd`, character rig scripts, `net/net_entity.gd`, `net/snapshot.gd`, `tests/unit/test_m3_protocol.gd` | `fix/movement-body-facing` — `2ca991373f2e0bc48b60502711aa57e40ca9ebdf`, `ed05d0a99bb5b82826fd5813039d9b09cc087712`, `7373352429352b95ee7dd4e80dc40cd004a927cb` | NOT VERIFIED — no tests or visual runtime check in this task |
| FIX-CHAR-002 | 2026-12-25 | Keep Low-tier Meshy characters on shared PBR shading rather than runtime stylized material path | `presentation/characters/meshy_rig.gd`, `presentation/characters/meshy_character.gdshader`, `tools/bake_character_tiers.gd`, `tests/unit/test_reduced_mesh.gd` | `fix/movement-body-facing` — `0a95d22314597d593ae61119215261ab2e75765a`, `eec606128ef5b28820352362fde82510fd998fda` | NOT VERIFIED — no tests or render comparison |
| FIX-CHAR-003 | 2026-12-25 | Stabilize two-bone IK bend direction and zero-length target fallback | `presentation/characters/character_rig.gd`, `presentation/characters/armored_rig.gd`, `tests/unit/test_character_rig.gd` | `fix/movement-body-facing` — `5000306d2b8a1202bdc24d5092b1eb83be0ceec9`, `7be00639fcfab62cf1a312268f695f759eaeae18` | NOT VERIFIED — tests added but not run |
| FIX-CHAR-004 | 2026-12-25 | Validate cached and baked AnimationLibrary resources and Transform3D grip metadata; warn and skip invalid resources | `presentation/characters/meshy_rig.gd` | `fix/movement-body-facing` — `f581ad6285f02c359531b3d9c0039309b02f7037` | NOT VERIFIED — static change only; cache rebuild path not exercised |

## Required fields for future fixes
- Fix ID, date, issue/audit ID, root cause and evidence.
- Full file paths and full commit SHA.
- Branch name.
- Exact checks run and results.
- Known limitations and rollback commit/revert instructions.
