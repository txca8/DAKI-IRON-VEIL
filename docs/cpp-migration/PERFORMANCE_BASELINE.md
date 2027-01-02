# IONFALL — Performance Baseline and Profiling Evidence

**Baseline:** PARTIAL; device/gameplay performance is NOT VERIFIED.  
**Evidence:** [CI #52012050087](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/52012050087), commit `dbeeff0a4258d3cffc57eea12b183e4b4ceae9fd`.

## CI evidence

- GUT: 413 tests and 51,951 assertions passed.
- Linux native parity log:

```text
NATIVE_PARITY begin platform=Linux build=1.0.0 (dbeeff0) players=8 ticks=1800
NATIVE_PARITY native_ms=902 gdscript_ms=964 hits=90 events=650
NATIVE_PARITY OK
```

This is one CI timing sample for one scripted scenario. It is not a statistically sound benchmark and does not prove general performance gain or Android/Windows parity.

- Two CI diagnostic samples reported 55.8 and 60.0 FPS, approximately 16.8 ms average, p95 17.07 ms, p99 18.00 ms and 186 MB process memory. The same log reported GPU/CPU 0.00 ms and draws 0; these are not representative rendered-game frame measurements and must not be used as a graphics baseline.
- Android export passed static ELF LOAD and APK ZIP alignment checks for 16 KB pages. Runtime verification on a 16 KB environment remains separate.

## Historical reference only

`docs/perf/hitbox-rewind-native.md` contains earlier hitbox microbench data from a shared Xeon VM. It is host-specific and is not an Android or whole-game baseline. Older phone figures in archived notes are obsolete and are not used here.

## Not measured — NOT VERIFIED

- Android real-device average/worst frame time and sustained FPS.
- CPU time split by simulation, AI, animation, render submission and networking.
- GPU frame time, overdraw, shadow cost and shader compilation stalls on target devices.
- RAM/RSS and peak allocation during a full match.
- Cold/warm map loading and content-pack download/verification.
- Thermal throttling and battery draw during a 20-minute session.
- Native extension load time/stability across device models.
- Windows runtime behavior/parity and Android ARM64 runtime parity.
- 16 KB device runtime behavior.
- Native Web performance; current Web uses GDScript fallback.

## Benchmark protocol before any migration

1. Freeze commit, Godot build, export template, renderer, device/OS and quality preset.
2. Fix map, players, bots, weapons, random seed and input sequence.
3. Warm up once; collect at least 10 repeated runs.
4. Report median, p95, p99, worst frame and variance.
5. Separate simulation, rendering, physics, AI, networking, loading and audio.
6. Record memory peak, allocations and extension load failures.
7. Measure cold and warm loading separately.
8. Repeat on Android ARM64 and desktop; do not compare unlike hardware as a direct before/after.
9. Require improvement beyond measurement noise without parity/stability regression.

**Decision:** No new C++ migration is justified by current performance evidence. Benchmark the existing hitbox path under controlled conditions before using it to justify additional native work.


## Repeated Linux CI hitbox benchmark — Phase 2 profiling evidence

**Run:** [Native platform validation #53126999460](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53126999460)  
**Commit:** `c98cfb9919fb0b31140a2728c1c8785309a74e45`  
**Environment:** Linux x86_64 GitHub-hosted runner, Godot 4.7.2 debug build.  
**Scenario:** 16 players, 10 simulated seconds per round, 5 paired rounds, measuring `SimWorld.step()` only.

All five native/GDScript pairs produced identical event counts: **425 shots and 90 hits per path per round**. The values below are medians of the five per-round statistics.

| Metric | Native C++ | GDScript | Native reduction |
|---|---:|---:|---:|
| p50 | 0.718 ms | 0.748 ms | 4.01% |
| p95 | 0.940 ms | 1.498 ms | 37.25% |
| p99 | 1.030 ms | 1.752 ms | 41.21% |
| Per-round maximum | 1.117 ms | 2.204 ms | 49.32% |

**Interpretation:** The current native hitbox path shows a small median improvement and a larger tail-latency reduction in this Linux debug CI scenario. This is evidence for retaining and investigating the existing native path, not proof of whole-game or device-level gain. It is not a Release export, Windows runtime measurement, Android measurement, GPU/frame-time measurement or battery/thermal result.

**Decision:** Do not port another gameplay subsystem from this result alone. Before selecting another C++ candidate, capture the same controlled benchmark in a Release build on representative Android ARM64 hardware and profile the full match to identify the actual CPU hotspot.

## Repeated Linux CI hitbox benchmark — Native Platform Validation #30

**Run:** [Native platform validation #30](https://github.com/txca8/DAKI-IRON-VEIL/actions/runs/53131714960)  
**Tested source commit:** `6f62771393c8f40cbcded7326e08a47f4e3ea917`  
**Environment:** Ubuntu 24.04 GitHub-hosted runner, Linux x86_64, Godot 4.7.2 debug build.  
**Scenario:** 16 players, 10 simulated seconds per round, five paired rounds, measuring `SimWorld.step()` only.

All five Native/GDScript pairs produced identical event counts: **425 shots and 90 hits per path per round**. Values below are medians of the five per-round statistics.

| Metric | Native C++ | GDScript | Native reduction |
|---|---:|---:|---:|
| p50 | 0.866 ms | 0.897 ms | 3.46% |
| p95 | 1.151 ms | 1.853 ms | 37.88% |
| p99 | 1.267 ms | 2.200 ms | 42.41% |
| Per-round maximum | 1.338 ms | 2.770 ms | 51.70% |

**Interpretation:** This independent five-round run again shows a small median improvement and a larger tail-latency reduction for the existing native hitbox path. The values differ from the previous CI run and should not be averaged across different runner sessions. This remains a Linux debug microbenchmark, not an Android/Windows runtime result, Release measurement, GPU/frame-time measurement or whole-game performance claim.

**Decision:** Retain the current native hitbox path. Do not port another gameplay system from these CI measurements alone; Android ARM64 Release profiling and full-match CPU attribution are still required.
