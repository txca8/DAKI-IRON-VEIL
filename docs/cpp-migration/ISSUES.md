# IONFALL — C++ Migration Issues and Open Risks

These are migration gates/evidence gaps, not permission to change unrelated gameplay systems.

## RISK-01 — Native parity coverage is Linux-only
**Status:** BUILD GATE VERIFIED / RUNTIME PARITY OPEN. Linux native parity is verified; Windows x86_64 native build/PE and Android ARM64/x86_64 native builds/16 KB ELF alignment passed in CI #53126999460. Runtime parity on Windows/Android remains unverified.  
**Impact:** Compile success does not establish platform behavior.  
**Gate:** Add Windows and Android runtime parity before migrating further systems.  
**Phase 0:** Record only; do not rerun CI just to repeat this evidence.

## RISK-02 — Web does not load project-owned native code
**Status:** CURRENT DESIGN. Web preset disables Extensions Support, excludes `native/*`, and keeps GDScript fallback.  
**Gate:** Preserve fallback. Native Web, if ever requested, needs wasm32 build, COOP/COEP hosting review and browser tests.

## RISK-03 — No current Android device performance baseline
**Status:** OPEN. CI checks Android export and static 16 KB alignment, not sustained physical-device gameplay. Linux timing is not an Android baseline.  
**Gate:** Capture repeatable device metrics before selecting a CPU hotspot.

## RISK-04 — GUT shutdown reports resource/RID leaks
**Status:** OPEN / NEEDS TRIAGE. Successful GUT job reports renderer dummy resources, RID allocations and 50 ObjectDB instances at exit after 413 tests; CI #53122810450 also reported 7 GUT orphaned children at shutdown.  
**Impact:** Could be test cleanup or engine/harness lifetime behavior; evidence does not identify a production leak.  
**Gate:** Isolate with focused test subsets and verbose diagnostics before attributing to game code.

## RISK-05 — Ziva Agent is an existing proprietary native dependency
**Status:** OPEN / OWNER REVIEW. `addons/ziva_agent/` includes proprietary license, v3.4.1 manifest, GDExtension manifest and platform binaries. CI logs show editor startup and duplicate-instance warning; `project.godot` does not list it in `editor_plugins`.  
**Gate:** Confirm intentional retention/load path. Do not remove, upgrade, contact service or expand use without approval.

## RISK-06 — Existing native implementation is the parity reference
**Status:** ACTIVE CONTROL. `HitboxRewindNative` mirrors `HitboxHistory`/`Hitbox` and has GUT parity tests plus Linux match parity.  
**Gate:** Preserve interface/tests; changes need independent regression evidence.

## Known non-issue — first-import translation message

`docs/toolchain.md` documents `Cannot open file 'res://locale/strings.en.translation'` as expected on a fresh checkout before CSV import generates the ignored artifact. CI shows it before first filesystem import. Do not register a defect unless it persists after import.

## Known non-issue — C++ standard

Pinned `godot-cpp` SCons scripts require C++17 and Linux/Windows/Android platform tools invoke the common compiler flags. No separate C++ standard issue is opened.


## RISK-07 — Generated GDExtension manifest was not statically validated before import
**Status:** CLOSED — CODE AND LINUX PR CI VERIFIED. The native build generated `native/bin/daki_native.gdextension`, then proceeded directly to Godot import. There was no repository-owned check that every requested platform selector mapped to an existing in-project binary or that the declared minimum engine version was not newer than the project.
**Fix:** Added `tools/check_native_manifest.py`, six fixture-based unit tests, and CI/composite-action integration before import.
**Verification:** CI #53122810450 passed the Linux native build/import path and all 6 manifest validator tests; GUT passed 413/413 tests with 51,951 assertions. Windows/Android builds and runtime parity remain separate open gates.


## RISK-08 — Native history tick narrowed GDScript's 64-bit integer
**Status:** CLOSED IN CODE AND LINUX PR CI (#53124684127). `SimWorld.tick` and GDScript `int` use Godot's signed 64-bit integer, but `HitboxRewindNative::Entry::tick`, `record()` and `at()` used C++ `int` (typically 32-bit). A long-running authoritative process could wrap native history indexing while the GDScript fallback continued to use the full 64-bit range.
**Fix:** Changed native tick storage and method parameters to `std::int64_t`, changed ring modulo indexing to accept 64-bit ticks, and added a regression test above INT32_MAX including fractional sampling and ring overwrite.
**Verification:** CI #53124684127 compiled and loaded the updated Linux extension; the extended GUT suite passed 414/414 tests and 51,961 assertions, including large-tick history parity and ring overwrite. Windows/Android compilation/runtime remains a separate platform gate.


## RISK-09 — Relative approximate comparison aliases adjacent large simulation ticks
**Status:** CLOSED IN CODE AND LINUX PR CI (#53124684127). Both `HitboxHistory.sample()` and `HitboxRewindNative::sample_entry()` used Godot's relative `is_equal_approx` comparison when the older ring entry was missing. At tick 2,147,483,648, the relative tolerance can treat a difference of one full tick as approximately equal, returning the next tick's pose after the older slot was overwritten.
**Fix:** Replaced the relative comparison in both implementations with the same absolute `1e-6` tick tolerance. Extended the regression to compare native and GDScript history at the 64-bit boundary, fractional interpolation and ring overwrite.
**Verification:** CI #53124684127 passed the native and GDScript large-tick regression and the full 414-test GUT suite. No hitbox geometry or damage rule changed.


## RISK-10 — Windows/Android native builds are not exercised by the main pull-request test job
**Status:** CLOSED FOR NATIVE BUILD GATE by CI #53126999460. The main PR workflow still skips desktop and Android export jobs, but the dedicated native-platform workflow now verifies the Windows DLL and Android ARM64/x86_64 libraries on native build runners.
**Fix:** Added `.github/workflows/native-platform-validation.yml`, scoped to native/runtime parity changes. It builds Linux+Windows and Linux+Android through the existing composite action, verifies the Windows PE architecture, checks Android ARM64/x86_64 ELF architecture and validates every Android LOAD segment is 16 KB aligned. It does not export APKs or claim device runtime parity.
**Verification:** CI #53126999460 passed both jobs. Windows PE x86_64 check passed; Android AArch64 and X86-64 ELF checks passed with three LOAD segments per library and minimum alignment 16,384 bytes. This closes compilation/packaging only; runtime parity remains a separate gate.


## RISK-11 — Standalone benchmark depended on autoload-bound test/diagnostic scripts
**Status:** CLOSED IN CI #53126999460. The five-round benchmark now runs using the shared parity helper. The benchmark is launched as a standalone `SceneTree` script. Its prior references to `SimHarness` and `NativeParityCheck` caused their dependent scripts to compile in script mode, where the `BuildInfo` autoload identifier was not available. The benchmark then failed before measuring any simulation work.
**Fix:** Extracted the deterministic fight setup and command generation into `game/native_parity_fight.gd`, a small shared `RefCounted` helper with no autoload dependency. The parity runner, GUT tests and benchmark now share that helper. The benchmark preloads the movement resource directly and no longer loads `SimHarness` or the diagnostic node script.
**Verification:** CI #53126999460 produced five native and five GDScript samples; every paired round matched 425 shots and 90 hits. Full GUT passed in CI #53126999468. The benchmark remains a Linux debug CI measurement, not an Android Release result.
