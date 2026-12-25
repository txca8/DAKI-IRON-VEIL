# Development Log

Chronological record of engineering work in this repository.

| Timestamp (Iraq, +03:00) | Phase | Work item | Branch | Commit | Status |
|---|---|---|---|---|---|
| 2026-12-25T13:33:24+03:00 | 2 — Realistic Characters | Fixed repeated Meshy finger-rest curl accumulation across first-/third-person transition and added all-selectable regression coverage; no assets changed | `fix/movement-body-facing` | `5dd58ebea9b57dc65ddb81a22bd006a530db3841`; `1e7a830866e011fbb086a192f486ea2f89368c20` | FIXED IN SOURCE; NOT VERIFIED — regression test and visual pose not run |
| 2026-12-25T13:30:37+03:00 | 2 — Realistic Characters | Added fail-fast native Mixamo mesh-bake validation for ArrayMesh surfaces and skin arrays before LOD processing; no bake or asset rewrite performed | `fix/movement-body-facing` | `dc24ad33c2735a0252aff990cfee24178fe48dbc` | FIXED IN SOURCE; NOT VERIFIED — tool not executed |
| 2026-12-25T13:29:59+03:00 | 2 — Realistic Characters | Hardened Meshy finger-bake CLI, mesh, skin-weight, degenerate-chain and animation-bake failure paths; tool was not executed and no assets were rewritten | `fix/movement-body-facing` | `fdb1e330ed293fd931180916c8c8cbf610e8189c`; `f943f4a2f5715571fb6072701e6915f63276321b`; `73f74edb59bb711869c93aa2e1c1c0e3ea315a4a` | FIXED IN SOURCE; NOT VERIFIED — no tool execution or asset regeneration |
| 2026-12-25T13:28:27+03:00 | 2 — Realistic Characters | Reviewed retarget/bake history: no retarget algorithm or cache-key changes found in later 2026-12-24 rig commits; preserved all existing user caches and left E77DJ13 open pending provenance | `fix/movement-body-facing` | No source commit; investigation recorded in `ISSUE_HISTORY.md` | INVESTIGATION ONLY; no cache invalidation or runtime rebake |
| 2026-12-25T13:27:17+03:00 | 2 — Realistic Characters | Added fail-fast source/target skeleton map and rest-pose validation plus regression coverage for all eight selectable characters; runtime validation remains pending | `fix/movement-body-facing` | `859190e20baa9a93b9a4c2d647eb719158987f29`; `f54876034b88d372c5202b08c5742353ce16a96b`; `079c80f6b257069972d10dcc33c5675faeab3c73`; `4435db9875afa4bfe259e0d947356f868508c0ac` | SOURCE UPDATED; NOT VERIFIED — no tests/build/CI run |
| 2026-12-25T13:21:51+03:00 | Roadmap / all phases | Added the canonical 12-phase High-Detail / Realistic development roadmap, phase scopes, exit criteria, and explicit owner approval gates; linked it from the engineering records index | `fix/movement-body-facing` | `795dfad271454f32b6a1725fe22f79f6b031fd6b` (roadmap); `d33d80dd87f1e2d6d15ffb3f35ce6e097c447137` (index) | DOCUMENTED; roadmap and index re-read from GitHub; content presence verified |
| 2026-12-25 | 2 — Realistic Characters | Separate movement-facing body yaw from view yaw; align upper-body aim; add replication coverage; retain PBR shading on Low tier; stabilize arm IK edge cases; validate animation cache resources | `fix/movement-body-facing` | See [Fix Register](FIX_REGISTER.md) | IN PROGRESS; runtime behavior NOT VERIFIED |

## Recording format
For each new entry include:
- Date and phase.
- Short work item and reason.
- Branch and full commit SHA.
- Files changed (or link to the fix register entry).
- Verification status and evidence.
- Remaining risks or follow-up.

Do not describe planned work as completed work.
| 2026-12-25 | 2 — Realistic Characters | Harden Meshy retarget-library acceptance: require every runtime clip and a finite, non-singular grip transform; narrow Meshy-specific regression loops to Sentinel, Vanguard, Operative, Spacer | `fix/movement-body-facing` | `FIX_REGISTER.md` — FIX-CHAR-009 | FIXED IN SOURCE — NOT VERIFIED; tests/import/runtime not run; `CharacterRig.SELECTABLE` unchanged |
| 2026-12-25T13:55:21+03:00 | 2 — Realistic Characters | Fix remote player body-facing interpolation: interpolate `body_yaw` with shortest-angle path and add midpoint/wrap regression tests | `fix/movement-body-facing` | `FIX_REGISTER.md` — FIX-CHAR-010 | FIXED IN SOURCE — NOT VERIFIED; no tests/build/CI or live multiplayer visual validation run |

| 2026-12-25T13:58:12+03:00 | 2 — Realistic Characters | Correct slide body-facing to follow momentum instead of reversed movement wish; add focused regression coverage | `fix/movement-body-facing` | E43JM72 / FIX-CHAR-011 — `f8ecb7df03c5a3a8540e71d41c9fc96a6440a9e1` | FIXED IN SOURCE — NOT VERIFIED; no tests/build/CI/runtime checks run |

| 2026-12-25T14:01:37+03:00 | 2 — Realistic Characters | Harden directional gait clip generation against partial AnimationLibraries; add core-four setup and partial-set regression coverage | `fix/movement-body-facing` | E74QK20 / FIX-CHAR-012 | FIXED IN SOURCE — NOT VERIFIED; tests/import/runtime not run |

| 2026-12-25T17:58:32+03:00 | 2 — Realistic Characters | Versioned retarget cache acceptance for the core four by algorithm version, source animation path, and target skeleton path; legacy resources fall back to current retargeting and v2 user cache; secondary cache behavior preserved | `fix/movement-body-facing` | `177072fef0030bc5bf97ab6a07d3b2dfda25b859`; `a41f9c66cb61e29eef5b57e1b8c28be23411d489` | FIXED IN SOURCE; NOT VERIFIED — no tests/import/cache regeneration/runtime checks |

| 2026-12-25T17:59:46+03:00 | 2 — Realistic Characters | Restricted strict retarget-cache versioning to Sentinel, Vanguard, Operative, and Spacer; preserved all secondary-character cache behavior and corrected the cache-save guard | `fix/movement-body-facing` | `8a9ade799747dafc27bdb43e7ff8121853211597`; `3d280aedf49d87b853cb1f026ddbeaf7d44c64c5` | SOURCE CORRECTION COMMITTED; NOT VERIFIED — no tests/import/runtime checks |

| 2026-12-25T18:01:06+03:00 | 2 — Realistic Characters | Replaced metadata-only retarget persistence with ConfigFile sidecars for version/source/skeleton/grip; updated the core-four bake tool and added a manifest round-trip test | `fix/movement-body-facing` | `191a85de88e26c0225db3641f7eabcdabd56b408`; `762a294543271cb9453f37e91ed3da188e2585a3`; `d31f46474618d540606ccce2c15561a6d2a46bd8` | SOURCE UPDATED; NOT VERIFIED — no Godot run; baked resources/manifests still require regeneration |

| 2026-12-25T18:02:20+03:00 | 2 — Realistic Characters | Complete the retarget manifest round-trip fixture with all required runtime clips so the validation assertion tests persistence rather than an intentionally incomplete library | `fix/movement-body-facing` | `6857f6ea4bdf7ac6f60376b0697172384a175a9d` | TEST SOURCE UPDATED; NOT RUN |

| 2026-12-25T18:03:17+03:00 | 2 — Realistic Characters | Hardened retarget manifest parsing against missing keys using explicit ConfigFile key checks and typed non-null defaults | `fix/movement-body-facing` | `3405c331b79b674adf0fad9bff9e9488d99f91fb` | SOURCE UPDATED; NOT VERIFIED — tests not run |

| 2026-12-25T18:05:13+03:00 | 2 — Realistic Characters | Added nearest-mapped-ancestor validation for source and target skeleton chains, preserving support for unmapped twist/helper bones; added synthetic hierarchy regression cases | `fix/movement-body-facing` | `650a5c2cd153f64cc0568cdb0a628b34c0cfdaa9`; `162e491919a89629cb50bac82ef60a0f67d5b9c1`; `d706c5b7beaa262e8e91423bc3f99067c7718af2` | FIXED IN SOURCE; NOT VERIFIED — no Godot test/import/runtime run; real asset hierarchy remains pending |

| 2026-12-25T18:06:13+03:00 | 2 — Realistic Characters | Expanded mapped-ancestry checks to the complete 21-edge skeleton parent graph, including torso/arm and pelvis/leg branches; updated synthetic fixture | `fix/movement-body-facing` | `44640c1af01874c4235f6557227bfe7a9a2fbf02`; `bc2a859251c0b824f0f4053c2fbc5d3f221028b4` | SOURCE UPDATED; NOT VERIFIED — tests not run |

| 2026-12-25T18:07:17+03:00 | 2 — Realistic Characters | Made retarget parent-basis evaluation helper-bone-aware and incremented core-four retarget cache generation to v3 to invalidate output generated by the previous algorithm | `fix/movement-body-facing` | `aefd1f793c5be04337c277bfbd0ca5b383ce1687`; `af9b752da4711595c787da5d8f92198374206cf7` | SOURCE UPDATED; NOT VERIFIED — tests/cache regeneration not run |

| 2026-12-25T18:08:20+03:00 | 2 — Realistic Characters | Require complete mapped-parent coverage and validate every unmapped helper/twist bone's local rest transform; add singular-helper regression coverage | `fix/movement-body-facing` | `43a77694b8ea8eddfdb13ec74bb0c807de9625a9`; `6ce1492c3a7d358b92985a4840f59a2c1c45b511` | SOURCE UPDATED; NOT VERIFIED — tests not run |
