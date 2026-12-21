# Task 3: current performance investigation

Investigation date: 2026-12-21. The historical reports in this directory were
read as context only; none is treated as a measurement of this checkout.

## Current-build measurements

No representative gameplay FPS, CPU/GPU frame time, draw/object count, physics
cost, shadow cost, memory, or sustained frame-pacing measurement could be
obtained in this environment. Godot 4.7.2 is available, but this session has no
GPU device (`/dev/dri` is absent) and the project cannot currently load its
imported GLB scenes. A headless run uses Godot's dummy renderer, so it cannot
produce meaningful rendering or GPU measurements. No performance gain is
claimed.

The project has 627 LFS assets. They were fetched and checked out, but the
headless import run made the tracked `.import` metadata invalid (`valid=false`)
for resources that previously pointed to their imported scenes. The effects
budget test then failed to load `art/weapons/daki/frag_grenade.glb`; this makes
the current workspace unsuitable for a valid gameplay profile.

The old reports document useful historical evidence, not current results:

- `m4.md` reports an Adreno 650 GPU near 11–12 ms in some combat scenarios,
  CPU/main-thread pressure and shader-specialization hitches; it also records
  shadow cost and the remaining unmeasured phone-host cases.
- `characters-main-thread.md` and `rendering-pass.md` record earlier animation,
  mesh, material, and effect optimizations.
- `m6.md` records an older Iris Xe run; its FPS was capped at 60 and cannot
  establish this checkout's present headroom.

The corresponding mitigations are already present in this checkout, including
character animation LOD, reduced character meshes, pooled/capped effects,
weapon far meshes, map material/culling changes, mobile shadow policies, and
per-minute PERF logging. These are source observations, not proof of their
current-device impact.

## Measurement correction

`Diagnostics.frame_stats` and match hitch counts used Godot's `delta`, which
can be clamped on long frames. The hitch logger already used wall-clock
intervals, so percentiles and hitch counts could disagree with the logged
stall. Frame timing now uses the greater of engine delta and monotonic
wall-clock frame interval. Match PERF samples and adaptive-quality decisions
use that same interval. Match PERF output now also separates process and
physics CPU time and records peak rendered objects alongside draws,
primitives, and particles.

This improves diagnostic accuracy; it does not demonstrate a faster game.
Shadows/lights are still not isolated by a current-device measurement.

## Files changed

- `core/diagnostics.gd`
- `game/match.gd`
- `tests/unit/test_frame_stats.gd`
- `docs/perf/task-3-current.md`

Godot also rewrote 354 tracked `.import` metadata files during the failed
asset-import attempt. They are generated workspace changes and are not part of
the performance fix.

## Checks and remaining work

- Godot 4.7.2 FrameStats tests: passed, including wall-clock timing cases.
- Adaptive-quality tests: passed.
- Effects-budget test: failed because the grenade GLB import was unavailable.
- Full GUT suite: failed in this environment; it produced resource/rendering
  errors and failures, so it is not evidence of a performance regression.
- No build or export was run.

A target-hardware run with valid imported resources is still required to
establish before/after percentiles, identify any remaining CPU/GPU/physics
bottleneck, and verify 30/45–60/60/90 FPS targets. Until then, these targets
remain unproven.
