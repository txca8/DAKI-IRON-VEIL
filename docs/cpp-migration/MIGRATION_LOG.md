# IONFALL — C++ Migration Log

## 2027-01-01 — Phase 0 repository audit and documentation approval

**Audit start:** 2027-01-01 12:48:52 +03:00 (Iraq time)  
**Evidence refreshed:** 2027-01-01 12:51:19 +03:00  
**User approval received:** 2027-01-01 12:54 +03:00  
**Branch:** `fix/phase-2-test-failures`  
**Audited HEAD:** `dbeeff0a4258d3cffc57eea12b183e4b4ceae9fd`

### Inspected
- Complete recursive repository tree at audited HEAD.
- `project.godot`, `export_presets.cfg`, `.gitmodules`, `.gitignore`.
- Native SCons/build scripts, C++ header/source/registration.
- Toolchain/performance docs and `PLAN.md`.
- Samples from simulation, movement, player state, weapons, hitbox, bot, network, match, character rig, IK/grip, input, resources, platform, online, profile, UI, audio, diagnostics and tools.
- GUT parity, replay, movement, grip, combat and netcode tests.
- EOSG and Ziva manifests/docs; CI #52012050087 jobs and logs.
- Godot 4.7, Android Developers and MDN references for GDExtension, Web, shaders and 16 KB pages.

### Findings
- Existing project-owned GDExtension implements hitbox rewind/lag compensation.
- GDScript remains application/simulation orchestration; Godot owns physics, rendering, animation, audio, navigation and resource loading.
- Pinned godot-cpp build chain enforces C++17 on Linux, Windows and Android.
- Web excludes project native code and uses GDScript fallback.
- CI #52012050087 passed 413 tests / 51,951 assertions, desktop/Web exports, Android ARM64 export, static 16 KB checks and Linux native parity.
- One CI timing sample is not a robust whole-game performance baseline.

### Git policy
- One-branch user instruction overrides older `03_WORKFLOWS.md` guidance. All work stays on `fix/phase-2-test-failures`.
- Existing draft PR #3 targets `phase-2/first-third-person-integration`; it was not modified, closed, merged or retargeted.

### Changes recorded by this documentation handoff
- Added the eight approved Phase 0 documents under `docs/cpp-migration/` in one documentation-only commit.
- Updated this log and master plan to record user approval.
- No production code or assets changed.
- No branches created, deleted, merged or renamed.
- No existing pull requests changed.
- No CI run started or repeated.

### Verification status
- Repository/source inspection: VERIFIED for fetched files/tree at stated HEAD.
- Historical CI evidence: VERIFIED from existing logs; not rerun.
- Android real-device runtime/sustained performance: NOT VERIFIED.
- Windows runtime parity: NOT VERIFIED.
- Native Web extension: not enabled; current GDScript fallback export verified by CI.
- Full visual/runtime behavior: NOT VERIFIED.

### Next
Phase 0 documentation handoff is recorded. Phase 1 has not started. Do not change production code or begin native migration until a separate Phase 1 task is explicitly authorized and its implementation plan is agreed.


## 2027-01-01 — Phase 1 hardening batch: native manifest validation

**Work time:** 2027-01-01 13:00 +03:00 (Iraq time)  
**Base commit:** `b02ff736dc5caf147c499e5353a9801c32d9dff6`  
**Branch:** `fix/phase-2-test-failures`

### Evidence inspected
- Re-read current `native/SConstruct`, `native/build.sh`, `native/src/register_types.cpp`, `native/src/hitbox_rewind.h`, `project.godot`, `.github/actions/godot-project/action.yml`, `.github/workflows/ci.yml`, toolchain documentation and all relevant migration records at the current branch head.
- Confirmed the branch head was exactly `b02ff736dc5caf147c499e5353a9801c32d9dff6`; no concurrent branch commits were present.
- Confirmed `native/build.sh` emits a generated manifest for each binary currently built and the composite action imported the project immediately after native compilation.
- Checked the official Godot 4.7 documentation: GDExtensions targeting an earlier minor version are expected to work on later minor versions, subject to matching floating-point precision. SCons is the documented godot-cpp build system. The existing 4.5 binding pin was therefore retained; no evidence justified changing it.

### Implemented
- Added `tools/check_native_manifest.py`: validates required manifest sections, entry symbol, compatibility minimum against `project.godot`, supported platform selectors, unique/safe `res://native/bin/` paths, binary existence and all requested platform/ABI selectors.
- Added `tests/tooling/test_native_manifest.py`: six isolated unit tests.
- Wired manifest validation after `native/build.sh` and before Godot import in the composite action.
- Wired the Python unit test suite into the PR test job.
- Updated compatibility, test strategy, issue and master-plan records.

### Local verification
- `python3 -m unittest discover -s tests/tooling -p 'test_*.py' -v`: **6/6 PASS** using isolated temporary project fixtures.
- The tests were run against the exact script/test content prepared for this commit.
- Godot import, native compilation, GUT, Windows build, Android build, runtime extension loading and gameplay parity were **NOT RUN** in this environment.

### Scope and rollback
- No C++ source, GDScript gameplay, scenes, assets, renderer, godot-cpp pin, ABI, export preset, or Web fallback changed.
- Rollback: revert this commit. The validator and test wiring are additive; the existing native build output and runtime code are unchanged.

### Status
- Phase 1 static manifest-validation slice: IMPLEMENTED / LOCAL UNIT TESTS VERIFIED.
- Integrated CI and all-platform reproducibility: PENDING.
- Phase 1 exit gate: OPEN.


## 2027-01-01 — Phase 1 CI verification addendum

**Verification time:** 2027-01-01 13:05 +03:00 (Iraq time)  
**Commit tested:** `b3a010ae4047415b723a3e16862deb4ad4f5ca19`  
**GitHub Actions:** [CI #53122810450](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53122810450)

### Verified results
- Native build and generated-manifest validation completed successfully on Linux before Godot import.
- Simulation/presentation layer check: PASS.
- Native manifest validator unit tests: **6/6 PASS**.
- Godot GUT: **413/413 tests PASS**, **51,951 assertions**, 72 scripts, 169.139 seconds.
- CI job conclusion: SUCCESS.

### Remaining observations
- GUT reports 7 orphaned test children and shutdown-time renderer RID/resource/ObjectDB leaks. These match the existing RISK-04 cleanup investigation and are not treated as a new production leak diagnosis.
- Fresh-import translation messages for `res://locale/strings.en.translation` appeared before CSV import. This remains the already documented first-import behavior, not a new regression.
- The PR workflow skips desktop and Android build jobs. Windows/Android native build and runtime parity remain NOT VERIFIED by this run.

### Phase 1 status
The Linux-integrated manifest hardening slice is VERIFIED. The complete Phase 1 cross-platform reproducibility gate remains OPEN.


## 2027-01-01 — Phase 1 correctness fix: preserve 64-bit simulation ticks

**Work time:** 2027-01-01 13:10 +03:00 (Iraq time)  
**Base commit:** `e904d44eea2e6410cf9e029cc6775f3674714f04`  
**Branch:** `fix/phase-2-test-failures`

### Evidence and root cause
- Re-read `sim/sim_world.gd`, `sim/hitbox_history.gd`, `native/src/hitbox_rewind.h`, `native/src/hitbox_rewind.cpp` and `tests/unit/test_hitbox_native.gd` at the current branch head.
- `SimWorld.tick` and GDScript `int` are Godot signed 64-bit values. The native `Entry.tick`, `record()` and `at()` used C++ `int`, which is 32-bit on the supported toolchains. This silently narrowed the native history timeline after INT32_MAX ticks.
- Godot 4.7's Variant documentation describes GDScript integers as 64-bit; the GDExtension API maps Variant INT to `int64_t`. See [Godot 4.7 Variant](https://docs.godotengine.org/en/4.7/classes/class_variant.html).

### Implemented
- Changed native history tick storage and method parameters to `std::int64_t`.
- Changed ring modulo helper and sample tick conversion to preserve the 64-bit range; non-finite/out-of-range fractional ticks now fail safely instead of being converted to an out-of-range integer.
- Added a GUT regression test using tick 2,147,483,648, fractional interpolation, and ring overwrite after `HitboxHistory.LENGTH`.
- No GDScript simulation, hitbox shapes, gameplay rules, native class API names, assets or platform manifests changed.

### Verification
- Source/API contract review: VERIFIED.
- Native compile and GUT regression: PENDING CI for this commit.
- Windows/Android compile/runtime: NOT VERIFIED.
- No local Godot CLI or native toolchain run is claimed.

### Rollback
Revert this commit. The change is isolated to native tick width and its regression test; no saved data or network protocol changes are introduced.


## 2027-01-01 — Phase 1 regression diagnosis: large-tick approximate comparison

**CI run:** [#53124096714](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53124096714)  
**Commit tested:** `bcb1c30d1d4abd987b1d9432964e91813c349796`  
**Result:** FAILED — 413/414 GUT tests; 51,956/51,957 assertions.

### Failure evidence
- Linux native compilation and Godot extension import passed.
- Manifest validation and layer check passed.
- New `test_history_ticks_keep_godot_64_bit_integer_range` failed at the ring-overwrite assertion: native history returned the next tick's pose instead of an empty sample after the older slot had been overwritten.
- Root cause: `Math::is_equal_approx` uses relative tolerance; at large tick magnitudes it considers a one-tick difference approximately equal. The GDScript fallback used the same comparison, so both paths shared the defect.

### Corrective change
- Replaced relative approximate equality with matching absolute `1e-6` tolerance in `HitboxHistory.sample()` and `HitboxRewindNative::sample_entry()`.
- Expanded the regression to check native and GDScript results at large ticks, fractional interpolation and ring overwrite.
- No hitbox shapes, damage, weapon, network protocol or scene behavior changed.

### Verification status
- Failing test reproduced in CI: VERIFIED.
- Root cause confirmed by the native/GDScript implementation and failure output: VERIFIED.
- Corrective patch: IMPLEMENTED.
- Corrective CI run: PASS — CI #53124684127, 414/414 GUT tests and 51,961 assertions.


## 2027-01-01 — Phase 1 corrected large-tick parity verification

**Verification time:** 2027-01-01 13:22:40 +03:00 (Iraq time)  
**Commit tested:** `0e5e4d3cb08e9be5d084ec1abd3cf3999598e268`  
**GitHub Actions:** [CI #53124684127](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53124684127)

### Verified results
- Linux native C++ build and GDExtension import: PASS.
- Generated manifest validation: PASS.
- Simulation/presentation layer check: PASS.
- Native manifest validator unit tests: 6/6 PASS.
- GUT: **414/414 tests PASS**, **51,961 assertions**, 72 scripts, 161.137 seconds.
- `test_hitbox_native.gd`: **6/6 PASS**, including 64-bit tick storage, fractional sampling, GDScript/native parity and ring overwrite after a large tick.
- CI test job conclusion: SUCCESS.

### Remaining observations
- CI #53124684127 still skips desktop and Android build jobs by workflow design. Windows/Android native compilation and runtime parity remain NOT VERIFIED by this run.
- GUT still reports 7 orphaned test children and shutdown-time renderer RID/resource/ObjectDB leaks. These remain under RISK-04 and are not attributed to the tick fix.
- Fresh-import translation messages and Ziva duplicate-instance warning remain existing observations; no unrelated plugin, localization or asset changes were made.

### Phase 1 status
The manifest validator and large-tick history correctness fixes are VERIFIED on Linux. The complete cross-platform Phase 1 exit gate remains OPEN.


## 2027-01-01 — Phase 1 cross-platform native build gate added

**Work time:** 2027-01-01 13:25 +03:00 (Iraq time)  
**Base commit:** `5bb146acf073276256021e88aa82d5a5be702ad2`  
**Branch:** `fix/phase-2-test-failures`

### Why this was added
- The main PR CI intentionally skips `build-desktop` and `build-android` to control build time/storage.
- Linux native compilation and GUT parity now run on PRs, but Windows and Android native libraries were not rebuilt for each migration change.

### Implemented
- Added `.github/workflows/native-platform-validation.yml`, scoped to native, hitbox-history and native-build configuration changes.
- Windows job builds Linux+Windows through the existing composite action, validates the generated manifest and checks that the DLL is a PE x86_64 binary.
- Android job installs the already-pinned JDK/SDK/NDK versions, builds Linux+Android ARM64/x86_64, validates the manifest, checks ELF machine types and verifies each LOAD segment has at least 16 KB alignment.
- No new third-party project dependency, gameplay code, assets, export preset or release workflow changed.

### Verification status
- Workflow YAML/source review: VERIFIED.
- First Windows/Android workflow execution: PENDING.
- Runtime parity on Windows/Android and physical Android device: NOT VERIFIED.


## 2027-01-01 — Phase 2 profiling harness diagnosis and isolation

**CI run:** [#53126226722](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53126226722)  
**Commit tested:** `f373dc9d1598236c2780edf76a10adb5abf7f7be`

### Failure evidence
- Linux/Windows native build and Windows PE validation passed.
- Android ARM64/x86_64 native build, ELF machine checks and 16 KB LOAD alignment passed.
- Main Linux CI/GUT passed 414/414 tests and 51,961 assertions.
- The optional five-round benchmark failed before timing because standalone `SceneTree -s` compilation pulled in `BuildInfo` through `NativeParityCheck` and `SimHarness`; no benchmark sample was produced.

### Corrective change
- Extracted the deterministic fight scenario into `game/native_parity_fight.gd`, so GUT, the parity diagnostic and the standalone benchmark use one shared implementation without pulling in autoload-bound diagnostics/test helpers.
- Updated benchmark setup to preload `movement_config.tres` directly and load the shared helper.
- Added a guard for an incomplete fight setup so a failed setup exits cleanly rather than causing a secondary array-index error.

### Verification status
- Root cause from the GDScript compile log: VERIFIED.
- Helper extraction and caller updates: IMPLEMENTED.
- Benchmark and full regression after extraction: PENDING CI.


## 2027-01-01 — Phase 1 build gate closed; Phase 2 Linux profiling baseline

**Commit:** `c98cfb9919fb0b31140a2728c1c8785309a74e45`  
**Native platform workflow:** [#53126999460](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53126999460)  
**Main CI:** [#53126999468](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53126999468)

### Platform and regression verification
- Linux native build/import and manifest validation: PASS.
- Windows x86_64 native DLL build and PE architecture check: PASS.
- Android ARM64 and x86_64 native builds: PASS.
- Android ELF machine checks: AArch64 and X86-64 PASS.
- Android 16 KB alignment: both libraries have 3 LOAD segments; minimum alignment 16,384 bytes: PASS.
- Manifest validator: 6/6 tests PASS.
- GUT: 414/414 tests, 51,961 assertions PASS.
- Native hitbox suite: 6/6 PASS, including 64-bit tick and ring overwrite parity.
- Web GDScript fallback unchanged.

### Shared deterministic benchmark helper
- Extracted fight setup/command generation into `game/native_parity_fight.gd`.
- `game/native_parity_check.gd`, `tests/unit/test_hitbox_native.gd` and `tools/bench/bench_sim_tick.gd` now share the same helper.
- The benchmark no longer loads `SimHarness` or the BuildInfo-dependent diagnostic script when launched as a standalone SceneTree script.

### Five-round Linux CI benchmark
- 16 players, 10 simulated seconds per round, five paired rounds; `SimWorld.step()` only.
- Every native/GDScript pair matched 425 shots and 90 hits.
- Median per-round p50: native 0.718 ms vs GDScript 0.748 ms (4.01% lower).
- Median per-round p95: native 0.940 ms vs GDScript 1.498 ms (37.25% lower).
- Median per-round p99: native 1.030 ms vs GDScript 1.752 ms (41.21% lower).
- Median per-round maximum: native 1.117 ms vs GDScript 2.204 ms (49.32% lower).
- Environment: Linux x86_64 GitHub runner, Godot 4.7.2 debug build. These numbers do not represent Release, Android, Windows runtime, GPU or whole-game performance.

### Decision and remaining gates
- Phase 1 architecture/build hardening: COMPLETE.
- Phase 2 profiling: Linux CI baseline collected for the existing native hitbox path; no additional C++ system selected.
- Android Release/device performance, Windows runtime parity and full-match CPU attribution remain NOT VERIFIED. Do not port further systems until those measurements identify a material hotspot.


## Official technical references used for the verified changes

- Godot 4.7 `int` is a signed 64-bit integer: https://docs.godotengine.org/en/4.7/classes/class_int.html
- Godot `is_equal_approx()` uses an epsilon that scales with magnitude; absolute tick-boundary tolerance is therefore used for absolute simulation tick comparisons: https://docs.godotengine.org/en/4.7/classes/class_%40globalscope.html
- Godot GDExtension minor-version compatibility and floating-point precision requirements: https://docs.godotengine.org/en/latest/tutorials/scripting/cpp/about_godot_cpp.html
- Android 16 KB page-size requirements, ELF LOAD alignment and NDK r28+ defaults: https://developer.android.com/guide/practices/page-sizes

## 2027-01-01 — Native platform validation #30 and refreshed hitbox benchmark

**Source commit tested:** `6f62771393c8f40cbcded7326e08a47f4e3ea917`  
**Native platform workflow:** [#30 / 53131714960](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53131714960)  
**Main CI:** [#274 / 53131714977](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53131714977)

### Verified
- Linux dedicated-server export and 16/16 map/mode headless smoke cases passed; native rewind loaded.
- Windows x86_64 native DLL build and PE architecture validation passed.
- Android ARM64 and x86_64 native builds passed; both ELF libraries have three LOAD segments with minimum alignment 16,384 bytes.
- Main CI passed 414/414 GUT tests and 51,961 assertions; Python tooling tests passed 11/11, including five launcher/systemd tests.
- Five-round Linux hitbox benchmark: native p50/p95/p99/max medians 0.866/1.151/1.267/1.338 ms; GDScript 0.897/1.853/2.200/2.770 ms. Each pair matched 425 shots and 90 hits.

### Limitations
- Benchmark is Linux x86_64 debug CI and measures `SimWorld.step()` only; it is not Android Release, Windows runtime, full-match or GPU performance.
- Android/Windows native library build checks do not establish gameplay runtime parity on those platforms.
- GUT shutdown still reports 7 orphan nodes, 50 ObjectDB instances and renderer RID/resource cleanup warnings; these remain open observations.
- No additional gameplay system was selected for C++ migration from this benchmark. Android device profiling and full-match CPU attribution remain required.
