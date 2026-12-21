# Task 4: match preload and resource loading

Investigation date: 2026-12-21. Prior `docs/perf/cold-shader-cache.md` was
used as context; its timing results are not treated as measurements of this
checkout.

## Findings

`MatchPreload.paths()` collected map dependencies, weapon assets, and selected
character assets, but did not deduplicate across those groups. `run()` silently
skipped resources that `ResourceLoader.exists()` could not find, advanced the
bar only by file index, and did not check whether `load()` returned a resource.
That could leave a match missing required content without a clear failure.
There were no timings for the map, weapon, and character groups.

The previous loader already prefetched the gameplay/presentation scenes on
non-Mobile renderers. On Mobile it intentionally waits for the worker pool to
be idle before each synchronous load: the cold-cache report documents a
Godot 4.7.2 renderer deadlock involving background shader compilation. That
wait was preserved; it was not removed for speed.

## Changes

- Deduplicate paths while preserving dependency/map/weapon/character order.
- On non-Mobile renderers, request unique resources through
  `ResourceLoader.load_threaded_request()` and yield frames while they load.
  Cached resources are reused. Mobile keeps the worker-idle barrier and
  synchronous loading path for the known deadlock risk.
- Check missing paths, background request statuses, and `load()` results.
  Failures are logged, partial held references are released, progress does
  not advance, and the loading transition returns safely to the existing
  menu/lobby instead of continuing with missing assets.
- Report completed unique-resource progress, plus per-group load/wait times
  and total preload duration. The UI continues to ease toward the actual
  completed-work fraction.

## Files changed

- `presentation/match_preload.gd`
- `ui/match/loading_cover.gd`
- `tests/unit/test_warmup.gd`
- `docs/perf/task-4-loading.md`

## Checks and measurements

- GUT preload preflight/failure handling: passed.
- GUT preload path ordering/deduplication: passed.
- GUT threaded preload with a duplicated `.tres` resource and completion
  progress: passed.
- No complete map/weapon/character match-load timing could be collected.
  Godot's failed import attempt left the project's tracked import metadata
  invalid, so imported GLB loads and full match entry could not be profiled.
  The single-resource unit test is a correctness check, not a match-loading
  benchmark.
- No build or export was run, and no match-entry speedup is claimed.

The per-group timing output is now available in the next valid match run.
Validate the new desktop threaded path and full match load on a checkout with
valid imported resources; verify Mobile separately on target hardware while
retaining its worker-idle safety barrier.
