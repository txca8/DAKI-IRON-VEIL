# IONFALL C++ Migration — Master Plan

**Status:** Phase 0 handoff complete; Phase 1 architecture/build hardening COMPLETE; Phase 2 profiling evidence collected on Linux CI; no additional gameplay system approved for native migration  
**Engine:** Godot 4.7.2-stable  
**Repository:** `txca8/DAKI-IRON-VEIL`  
**Working branch:** `fix/phase-2-test-failures`  
**Audited HEAD:** `dbeeff0a4258d3cffc57eea12b183e4b4ceae9fd`

## Objective

Evolve the existing project toward a measured multi-language architecture. Use C++ only where profiling demonstrates meaningful benefit or a native integration is required. GDScript remains the Godot-facing orchestration and fallback layer. Preserve gameplay, network compatibility, characters and export targets. This is not a rewrite.

## Language responsibilities

| Technology | Responsibility |
|---|---|
| C++17 / GDExtension | Proven CPU hot paths and native integration behind narrow APIs and parity gates |
| GDScript | Scenes, Nodes, Resources, UI, orchestration, lifecycle, signals, input, platform glue and fallback |
| Godot Shader Language | Keep `.gdshader`; it is Godot-specific, not raw GLSL drop-in |
| Python | Offline asset/build/test tooling; no runtime dependency without approval |
| JSON | External manifests, portable interchange and build metadata |
| Godot Resources | Keep typed `.tres/.res` gameplay data unless a concrete requirement justifies conversion |

## Non-negotiable constraints

- Use only `fix/phase-2-test-failures`; no task/phase/test/temporary branches. This overrides older one-feature-per-branch guidance.
- Do not delete, merge or rename branches or alter existing PRs without explicit approval.
- No Gameplay, Lobby or `core/boot.gd` changes as part of this audit.
- No asset replacement, destructive reimport or resource operation.
- No paid services, external branding or new dependencies without approval.
- Do not reimplement Godot rendering, Jolt physics, audio, NavigationServer, AnimationTree, ResourceLoader or network transports in C++.
- No production migration without a separately authorized implementation phase.
- Every migrated system needs parity, lifecycle, platform and performance evidence.
- Rollback must remain possible by restoring GDScript and disabling native use.

## Existing native baseline

The project already contains `HitboxRewindNative` in `native/src/hitbox_rewind.h`, `hitbox_rewind.cpp` and `register_types.cpp`. It handles hitbox history sampling and ray/capsule tests with a GDScript fallback.

The extension uses SCons and pinned godot-cpp commit `e83fd0904c13356ed1d4c3d09f8bb9132bdc6b77` (tag `godot-4.5-stable`); generated manifest minimum is 4.5. Godot 4.7 docs describe minor-version compatibility, subject to API/precision and runtime validation. The project uses single-precision Godot builds. The pinned build scripts enforce C++17 on Linux, Windows and Android.

## Phases and gates

### Phase 0 — Audit (documentation handoff recorded)
- Inspect architecture, source inventory, native code, export settings, CI, tests and dependencies.
- Classify 37 repository-derived domains as `MIGRATE`, `KEEP`, `HYBRID`, `ENGINE-NATIVE` or `UNVERIFIED`.
- Record platform constraints, evidence and performance gaps.
- Record the eight approved documents under `docs/cpp-migration/`.
- No production code changes and no native migration.

**Exit gate:** 37 domains have documented classifications; platform support/unknowns are explicit; the documentation package has been reviewed and approved. This closes the Phase 0 documentation handoff only and does not authorize production migration.

### Phase 1 — Architecture and extension hardening
Confirm module boundaries and C++/GDScript interfaces; retain current GDExtension/build chain unless evidence requires change; add ABI/interface and reproducibility checks only where justified; preserve Web fallback.

**Phase 1 hardening batch (2027-01-01):** Added a standard-library-only Python validator for the generated `daki_native.gdextension`. It checks manifest structure, minimum engine compatibility, allowed platform selectors, safe in-project library paths, file existence and requested platform coverage. Added six isolated unit tests and wired the validator after native compilation but before Godot import; the unit tests are wired into the PR test job.

**Phase 1 status:** COMPLETE for architecture, manifest validation and native build reproducibility. CI #53126999468 passed Linux native build/import, layer check, 6/6 manifest validator tests and 414/414 GUT tests (51,961 assertions); the native history suite passed 6/6. Native platform workflow #53126999460 passed Windows x86_64 build/PE validation and Android ARM64/x86_64 builds, architecture checks and 16 KB LOAD alignment (3 LOAD segments per library, minimum 16,384 bytes). Web GDScript fallback remains intact. Windows/Android runtime parity and physical-device performance remain Phase 6 gates. No native ABI, godot-cpp pin, character rig, weapon behavior or assets were changed.

**Exit gate:** architecture/toolchain approved; manifest validation passes; Linux, Windows and Android native libraries compile with correct platform selectors; Web fallback remains intact; no unrelated gameplay behavior changes. Runtime parity is handled by Phase 6.

### Phase 2 — First measured native unit
Select one isolated CPU hotspot only after profiling; implement behind existing GDScript interface; dual-run parity and edge-case tests before default enablement.

**Profiling status:** The existing HitboxRewindNative path has a five-round Linux CI debug benchmark (16 players, 10 simulated seconds per round). Median p50 improved 4.01%, while p95/p99 reductions were 37.25%/41.21%; paired runs matched 425 shots and 90 hits. This is not a Release or Android device baseline. No additional subsystem has been selected. Android Release profiling and full-match CPU attribution are required before another migration.

**Exit gate:** no parity regressions; load/fallback verified; repeatable gain exceeds noise and maintenance cost.

### Phase 3 — Simulation candidates
Evaluate weapon math, selected player-simulation math and serialization only if profiling shows material CPU cost. Do not move engine physics/collision semantics out of Godot.

### Phase 4 — Character, IK and presentation
No rig/locomotion/IK/grip/finger/animation migration until pose parity tests and visual verification exist. Skeleton3D, AnimationTree and SkeletonModifier3D remain engine-owned.

### Phase 5 — AI and networking
Keep AI state machines and transport orchestration in GDScript; consider isolated kernels only after scale tests and profiling.

### Phase 6 — Platform validation
Validate Linux, Windows, Android ARM64 and Web fallback. Compilation alone does not establish support.

### Phase 7 — Legacy retirement
Do not remove GDScript fallback until platform, parity, crash/lifecycle and rollback gates pass and the user approves removal.

## Current decision

No additional system is approved for migration. `HitboxRewindNative` remains the existing reference. The Linux CI result is a profiling lead only; Android Release/device measurements and full-match CPU attribution remain open.

## Rollback

Keep GDScript intact; gate native use by extension availability/feature switch; fall back and log on load/parity failure; keep API stable; never delete original assets or legacy scripts during initial rollout.
