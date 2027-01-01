# IONFALL — Current and Target Architecture

**Audit ref:** `fix/phase-2-test-failures` @ `dbeeff0a4258d3cffc57eea12b183e4b4ceae9fd`

## Current architecture

- **Engine-owned:** Godot 4.7.2, Jolt Physics, CharacterBody3D/collision queries, RenderingServer/Mobile renderer, AnimationPlayer/AnimationTree/Skeleton3D/SkeletonModifier3D, NavigationServer3D, AudioServer, ResourceLoader/FileAccess and Godot networking peers.
- **GDScript application:** `sim/`, `net/`, `bots/`, `modes/`, `game/`, `presentation/`, `core/`, `intro_system/`, `ui/`.
- **Project-owned GDExtension:** `native/` — `HitboxRewindNative`, used for hitbox history and ray/capsule tests.
- **Third-party extensions:** EOSG online integration and Ziva Agent editor/agent integration.
- **Tooling/data:** Python and GDScript tools, Godot Resources, JSON manifests/build metadata, `.gdshader` assets.

## Simulation boundary

`SimWorld` is the authoritative fixed-tick simulation. `PlayerSimulation.step()` composes player movement and weapon simulation for server simulation and client prediction. `SimPlayer` is a `CharacterBody3D`; it owns a Godot physics body and replayable `PlayerSimState`. A native movement port must not bypass Godot/Jolt movement or collision semantics.

`PlayerCommand` quantizes movement/view input. `WeaponSim` derives deterministic spread/recoil from stable seeds. These are high-risk parity boundaries.

## Existing native boundary

`SimWorld.native_rewind` uses `HitboxRewindNative` only when the class is registered; the GDScript fallback remains. The native class exposes record/remove/clear/sample/trace/trace_poses/intersect operations using Godot Variant and packed-array types. It mirrors `HitboxHistory` and `Hitbox`, uses `std::unordered_map` and fixed-size 30-entry player rings. `native/SConstruct` disables floating-point contraction for parity (`-ffp-contract=off` or MSVC `/fp:precise`).

## Target layering

| Layer | Responsibility |
|---|---|
| GDScript | Scenes, Nodes, UI, lifecycle, signals, input, game rules, orchestration, service facades and fallbacks |
| C++17 / GDExtension | Only measured CPU-heavy kernels or native APIs not adequately exposed by Godot |
| Godot engine / existing SDKs | Physics, rendering, animation evaluation, audio, navigation, resource loading and supported network transports |
| Python | Offline validation, import/bake, build, packaging and test tools |
| JSON | Manifests, build metadata, interchange and versioned external data |
| Godot Resources | Typed gameplay tuning and engine-integrated assets; preserve `.tres/.res` |
| Shaders | Keep Godot `.gdshader`; it is Godot's GLSL-like language, not raw GLSL drop-in source |

## Native interface rules

1. Prefer narrow, typed, batch-oriented APIs and packed arrays.
2. Do not pass scene trees/presentation nodes into pure kernels.
3. Do not retain Godot object pointers beyond valid lifetime.
4. Treat extension methods as main-thread-only unless thread safety is explicitly designed and tested.
5. Use RAII; bound collection lifetimes; validate lengths, indices, enums and finite values.
6. Do not throw C++ exceptions across the GDExtension boundary.
7. Preserve GDScript fallback for Web and extension-load failure.

## Third-party integrations

- EOSG 2.3.1 is vendored; `core/online.gd` and `net/online/eos_backend.gd` orchestrate existing EOS platform/lobby/P2P behavior. Do not recreate it.
- Ziva Agent v3.4.1 has a proprietary license and native binaries. CI logs show editor-side initialization and a duplicate-instance warning. It is outside gameplay migration scope; dependency/load behavior needs owner review.

## Official references

- [Godot 4.7 — godot-cpp](https://docs.godotengine.org/en/4.7/tutorials/scripting/cpp/about_godot_cpp.html)
- [Godot 4.7 — GDExtension](https://docs.godotengine.org/en/4.7/engine_details/engine_api/gdextension/index.html)
- [Godot 4.7 — Shader language](https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/shading_language.html)
