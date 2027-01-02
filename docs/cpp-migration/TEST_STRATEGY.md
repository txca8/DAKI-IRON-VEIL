# IONFALL — Native Migration Test Strategy

## Existing evidence

Latest reviewed CI: [#53126999468](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53126999468), commit `c98cfb9919fb0b31140a2728c1c8785309a74e45`. Cross-platform native build evidence: [#53126999460](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53126999460).

- 413 GUT tests / 51,951 assertions passed.
- Layer check passed.
- Linux native parity smoke test: `NATIVE_PARITY OK`.
- Linux server smoke tests passed for configured maps/modes.
- Windows and Web exports passed.
- Android ARM64 export and static 16 KB checks passed.
- No new Godot build or gameplay test was run during Phase 0.
- Phase 1 local Python tooling tests: 6/6 passed for manifest acceptance, missing ABI selector, missing binary, newer compatibility minimum, unsupported Web selector and path traversal. These are isolated fixture tests, not a Godot/GDExtension runtime test.
- CI #53122810450 completed successfully: Linux native build/import, manifest validation, layer check and GUT all passed. GUT reported 413 tests / 51,951 assertions in 169.139 seconds. The PR workflow skipped desktop and Android build jobs.
- CI #53126999468 completed successfully: Linux native build/import, manifest validation, layer check, 6/6 Python manifest tests and 414/414 GUT tests / 51,961 assertions passed. The native hitbox suite passed 6/6.
- Native platform workflow #53126999460 passed Windows x86_64 PE validation and Android ARM64/x86_64 ELF architecture/16 KB LOAD alignment checks.
- Five-round Linux CI benchmark in #53126999460: identical 425 shots/90 hits per path per round; median p50 0.718/0.748 ms, p95 0.940/1.498 ms, p99 1.030/1.752 ms, max 1.117/2.204 ms (native/GDScript). Debug CI only; not Android Release performance.

## Existing regression coverage

| Area | Tests / harness | Observed purpose |
|---|---|---|
| Hitbox native parity | `tests/unit/test_hitbox_native.gd`, `tests/rewind_fixture.gd` | History sampling, trace parity, capsule intersection, player removal and match parity |
| Replay determinism | `tests/unit/test_replay_determinism.gd` | Same-seed simulation and restore/replay checks |
| Movement | `tests/unit/test_movement.gd` | Grounding, movement modes, jump, coyote time, slide, mantle, ramps and separation |
| Combat | `tests/unit/test_world_combat.gd` and weapon tests | Fire, hit, damage, kill, respawn, projectile/grenade and firing restrictions |
| Grip / first person | `tests/unit/test_weapon_grip.gd`, first-person arm tests | Weapon markers, hand contact and arm reach contracts |
| Netcode | `tests/unit/test_netcode.gd` | ENet localhost, prediction, packet loss/latency/jitter, clock recovery, handshake and malformed messages |
| Character rig | `tests/unit/test_character_rig.gd` and pose/display tests | Rig creation and presentation contracts |

Native-only GUT tests may skip when the extension is absent. CI builds and loads the Linux extension before the reviewed GUT run; do not interpret a skipped native test as a pass.

## Phase 1 automated checks

- Run `python3 -m unittest discover -s tests/tooling -p 'test_*.py' -v`.
- After each requested native build, validate the generated manifest with the exact platform arguments passed to `native/build.sh`.
- The manifest check must complete before Godot's import step so malformed or incomplete native packaging fails early.

## Mandatory tests before any migration

### Functional parity
- Run old GDScript and new C++ side by side from identical initial state, commands, seeds, entity IDs and ticks.
- Compare state after every tick, not only final state.
- Compare events, scores, damage, projectiles, action IDs and network-visible outputs.
- Require bit-for-bit equality where current contracts require it; define tolerances before implementation elsewhere.

### Determinism
- Repeat on the same build/platform.
- Restore snapshots and replay.
- Run long scripted matches with per-tick state hashes.
- Do not weaken existing Linux bit parity without evidence and approval.

### Lifecycle and memory
- Repeated create/destroy/reset cycles.
- Player removal and entity generation changes.
- Extension-load failure and GDScript fallback.
- Invalid lengths, indices, enums, NaN/Inf and extreme values.
- Leak/crash diagnostics.
- No worker-thread use without explicit thread-safe design and stress testing.

### Integration
- Load GDExtension in editor and exported builds.
- Verify class registration before native calls.
- Verify fallback when library is missing/incompatible.
- Ensure no scene/UI/Lobby/boot behavior changes.

## Platform gates

| Target | Required validation |
|---|---|
| Linux x86_64 | Build, extension load, GUT, parity, server smoke, stability |
| Windows x86_64 | Build, extension load, runtime parity, paths and stability |
| Android ARM64 | Build, signed APK, 16 KB ELF/ZIP checks, install/launch, device parity and sustained session |
| Android x86_64 | Build/runtime tests if this ABI is shipped |
| Web | GDScript fallback parity, export and browser tests; native Web only if separately approved and built for wasm32 |

## Performance acceptance

Measure before/after on the same hardware/build. Report median/p95/p99 and variance; separate CPU, GPU, memory, loading and thermal behavior. Reject microbenchmark wins that worsen full-match performance, battery, load time or stability.

**Exit:** A migrated system is incomplete until it passes functionality, parity, integration, lifecycle/memory, platform and measured-performance gates. Do not remove GDScript fallback during initial rollout.


## Large-tick history regression

The native/GDScript parity suite now explicitly covers tick values above INT32_MAX, fractional interpolation and ring-slot overwrite. Both paths must use the same absolute tick-boundary tolerance; relative approximate equality is not acceptable for absolute simulation tick comparisons because its tolerance grows with the magnitude of the tick.


## Benchmark harness requirements

The standalone benchmark must avoid test-harness and diagnostics scripts that depend on autoload initialization. The deterministic fight scenario is shared through `game/native_parity_fight.gd`. Each benchmark run must produce five samples per path and identical shot/hit counts for each paired round before its timing summary is accepted.


## Latest verified migration workflow results

- CI #53126999468: 414/414 GUT tests, 51,961 assertions; native hitbox suite 6/6; manifest validator 6/6; Linux native build/import and layer check PASS.
- Native platform workflow #53126999460: Windows x86_64 PE build PASS; Android ARM64 and x86_64 ELF builds PASS; each Android library has three LOAD segments aligned to at least 16,384 bytes.
- Five-round Linux CI benchmark: 16 players, 10 simulated seconds per round; five native and five GDScript samples; every pair matched 425 shots/90 hits. Median p50 0.718/0.748 ms, p95 0.940/1.498 ms, p99 1.030/1.752 ms, max 1.117/2.204 ms (native/GDScript). Debug CI only; not Android Release performance.
- Shared deterministic fight setup is in `game/native_parity_fight.gd`; the parity runner, GUT and benchmark use the same helper.
