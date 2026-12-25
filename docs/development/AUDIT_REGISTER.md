# Audit Register

This is the audit view of issues. Permanent lifecycle IDs are authoritative; see [Issue Register](ISSUE_REGISTER.md) and [Issue History](ISSUE_HISTORY.md) for current state and timestamped events.

| Issue ID | Legacy audit ID | Area | Finding / evidence | Severity | Current status |
|---|---|---|---|---|---|
| E77DJ13 | AUD-CHAR-001 | Animation cache | Added `RETARGET_CACHE_VERSION=2` metadata validation to generated/cached/baked AnimationLibraries, bumped the per-user cache key to v2, and made forced rebakes bypass memory and disk caches; outdated or unversioned resources are rejected. The read-only diagnostic now validates all four baked resources; regeneration and save/reload verification remain pending. | Medium | FIXED IN SOURCE — NOT VERIFIED |
| E82KM41 | AUD-CHAR-002 | Animation resources | Cache and baked-library paths previously accepted resources based on limited metadata checks. Validation for AnimationLibrary type and Transform3D `grip` metadata was added in commit `f581ad6285f02c359531b3d9c0039309b02f7037`. | Medium | FIXED IN SOURCE — NOT VERIFIED |
| E91QP26 | AUD-CHAR-003 | Skeleton / retargeting | Source and target validators now enforce every mapped direct-parent relationship, rest topology, UAL source track paths, and finger Skin binds; the read-only diagnostic checks baked-library version/path integrity. New source-parent regression is authored but not run. Actual Godot 4.7.2 import/runtime execution and visual A-Pose/T-Pose acceptance remain outstanding. | High | IN PROGRESS |
| E64VX08 | AUD-CHAR-004 | Character presentation | Body yaw, upper-body aim twist, arm IK, and weapon grip changes have not received visual validation in actual gameplay scenes for the four core characters. | High | IN PROGRESS |
| E3M8KQ1 | — | Movement animation | `Move.MANTLE` previously fell through to ground locomotion; mapped to the airborne fallback because no dedicated mantle clip exists. | Medium | FIXED IN SOURCE — NOT VERIFIED |

| E6F1N92 | — | Runtime finger Skin setup | Core-four Skin resources have 54 binds each (24 body + 30 finger); setup now validates expected binds and fails safely on invalid data. | Medium | FIXED IN SOURCE — NOT VERIFIED |

## Severity guide
- Critical: data loss, security exposure, or game-blocking failure.
- High: major gameplay/presentation failure or broad character/platform impact.
- Medium: localized correctness or reliability risk.
- Low: limited polish, maintainability, or non-blocking issue.

Do not mark an issue resolved solely because code was edited. Every status transition must be appended to [Issue History](ISSUE_HISTORY.md) using the same permanent issue ID.

## 2026-12-25T15:26:22+03:00 — Phase 2 topology regression review
- Static review of the UAL source validator, target validator, retarget-cache acceptance, and read-only diagnostic found no further production-code defect that can be safely proven without imported Godot resources or runtime evidence.
- Improved regression coverage instead: all mapped parent edges are now individually tested for validator rejection, including all four core target rigs. QA-CHAR-020; commit `b6be973a5566237fe2e5ea25d19968e55325fcb7`.
- Negative finding: no additional hand/weapon pose tuning or dedicated Mantle implementation is justified from static source alone; the latter still lacks an approved dedicated clip.
- NOT VERIFIED: no Godot parser, tests, imports, bake, runtime, or visual inspection executed.

## 2026-12-25T15:28:11+03:00 — Retarget source preflight
- Static finding: _retarget_to() previously accepted multiple source AnimationPlayers/Skeleton3Ds by selecting element zero and could skip missing required clips; invalid clip durations were not rejected until after generation, despite being used in the sampling frame-count calculation.
- Added exact-one node validation and pre-sampling clip presence/resource/duration validation. Added source-preflight regression coverage (QA-CHAR-021; FIX-CHAR-025; commits 567b50dacd1c9ab4cdbca82a5354a67e654c2073, 9e934b372cedba24f8828327d50e016fbc52763c).
- NOT VERIFIED: no Godot parser/tests/import/retarget/runtime/visual checks. E82KM41/E91QP26 remain open pending imported source data and runtime acceptance.

## 2026-12-25T15:32:34+03:00 — UAL source animation track-path integrity
- Static call-path review found _retarget_to() extracted mapped bone names from NodePath subnames but did not ensure the node-path portion resolved to the actual UAL Skeleton3D. This could accept a mapped track aimed at another node with the same bone name.
- Added pre-sampling validation for mapped node paths, duplicate mapped tracks, key counts/times/values, and non-empty mapped rotation data. Static source bones remain optional by design; no requirement was added for all 22 bones to animate in every clip.
- Regression source and read-only diagnostic updated. FIX-CHAR-026; QA-CHAR-022; event EVT-20261225-153425-01.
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
