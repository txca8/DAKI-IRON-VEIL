# IONFALL — System Inventory (Phase 0)

**Scope:** 37 repository-derived system domains mapped from the audited source tree. This does not claim every domain is a standalone module.

**Classification:** `MIGRATE` = approved native implementation after evidence; `KEEP` = retain current GDScript/Resources; `HYBRID` = GDScript orchestration plus a narrow native kernel/engine service; `ENGINE-NATIVE` = Godot/Jolt/existing native SDK; `UNVERIFIED` = insufficient evidence or no separate subsystem established.

**Decision:** No additional system is approved as MIGRATE. Existing `HitboxRewindNative` is the native reference.

| # | System | Evidence / implementation | Class | C++ assessment / gate |
|---:|---|---|---|---|
| 1 | Character system | `presentation/characters/{character_rig,armored_rig,meshy_rig}.gd`, `first_person_view.gd`; GDScript + Godot skeletons | HYBRID | No rig lifecycle port; pure pose math only after profiling and pose parity |
| 2 | Animation | AnimationPlayer/AnimationTree/Skeleton3D | ENGINE-NATIVE | Keep evaluation in Godot |
| 3 | IK / weapon grip | `armored_rig.gd`, `first_person_view.gd`, grip tests | HYBRID | High-risk; transform/hand/palm/finger parity and visual review |
| 4 | Combat orchestration | `sim/sim_world.gd`, `player_simulation.gd`, `weapon_sim.gd` | HYBRID | Keep world orchestration; profile isolated loops |
| 5 | Weapon simulation | `sim/weapon_sim.gd`, `weapon_data.gd`, `player_sim_state.gd` | HYBRID | Seed-identical per-tick spread/recoil/reload parity |
| 6 | Ballistics / hitscan | `sim/hitbox.gd`, `hitbox_history.gd`, `native/src/hitbox_rewind.cpp` | HYBRID | Existing native path; preserve bit-for-bit results |
| 7 | Damage / health | `sim/sim_world.gd`, player state and combat tests | KEEP | No demonstrated native benefit for simple deterministic rules |
| 8 | Bot AI | `bots/bot_brain.gd`, bot config/scripts | KEEP | Profile bot-count scaling before considering kernels |
| 9 | Physics / collision | Jolt setting, `sim/sim_player.gd`, physics queries | ENGINE-NATIVE | Never recreate Jolt or Godot collision |
| 10 | Networking | `net/protocol.gd`, `wire.gd`, `transport.gd`, `composite_peer.gd` | HYBRID | Keep transports; codec-only C++ only if measured |
| 11 | Rendering | Mobile renderer, map materials, `.gdshader` | ENGINE-NATIVE | No custom C++ renderer |
| 12 | World streaming / map loading | `presentation/match_preload.gd`, scenes, ResourceLoader | ENGINE-NATIVE | Keep engine loading/import pipeline |
| 13 | Audio | `presentation/audio/game_audio.gd`, AudioServer/nodes | ENGINE-NATIVE | Keep mixing, decoding and playback in Godot |
| 14 | UI / HUD | `ui/hud/`, `ui/main_menu/`, `ui/lobby/` | KEEP | GDScript + Control nodes |
| 15 | Input | `presentation/input/input_adapter.gd`, `sim/player_command.gd` | ENGINE-NATIVE | Keep device events in Godot; preserve command quantization |
| 16 | Camera / view modes | `presentation/first_person_view.gd`, Camera3D scenes | ENGINE-NATIVE | Keep camera lifecycle/control in Godot |
| 17 | Asset pipeline | `tools/bake_meshy_animations.gd`, `rig_meshy_fingers.gd`, Python tools | HYBRID | Python offline; GDScript for editor-aware work |
| 18 | Profiling / diagnostics | `core/diagnostics.gd`, `log_service.gd`, `tools/bench/` | KEEP | Use Godot Profiler first |
| 19 | Inventory / pickups / loadouts | `sim/sim_world.gd`, `weapon_data.gd`, `weapons.gd` | KEEP | Match pickups/loadouts; no proven high-volume backend |
| 20 | Interaction | `sim/player_command.gd` INTERACT and world/session handlers | UNVERIFIED | Establish ownership/use cases before classifying |
| 21 | Game modes / objectives | `modes/game_mode.gd`, `sim/sim_world.gd`, mode Resources | KEEP | Keep data-driven |
| 22 | Spawn / respawn | `sim/sim_world.gd`, `sim/sim_player.gd`, server session | KEEP | Preserve generations, protection and replay |
| 23 | Matchmaking / online | `core/online.gd`, `net/online/eos_backend.gd`, EOSG | ENGINE-NATIVE | Keep EOS SDK; no recreation of lobbies/P2P |
| 24 | Save / load | `core/profile.gd`, `profile_data.gd`, `atomic_file.gd` | KEEP | Keep versioned data and atomic writes |
| 25 | Progression / unlocks | `core/profile_data.gd`, `core/unlocks.gd` | KEEP | Keep business rules in GDScript/data |
| 26 | Mission system | `modes/wave_director.gd`; no standalone mission system confirmed | UNVERIFIED | Do not invent or port an unverified subsystem |
| 27 | Settings | `core/settings.gd`, `project.godot` | KEEP | Engine-facing configuration stays in Godot |
| 28 | Localization | `locale/strings.csv`, TranslationServer setup | ENGINE-NATIVE | Keep Godot importer/Translation resources |
| 29 | Replay / determinism | `game/replay_check.gd`, replay tests | KEEP | Preserve as oracle; add dual-run comparisons |
| 30 | Security / protocol validation | `net/protocol.gd`, `server_session.gd`, EOS auth | HYBRID | Validate native inputs; no anti-cheat system established |
| 31 | Telemetry | `core/diagnostics.gd`, `log_service.gd` | UNVERIFIED | Remote telemetry backend not established |
| 32 | Platform integration | `core/platform.gd`, `addons/daki_android/`, EOSG | HYBRID | Keep platform glue/SDKs; verify each ABI |
| 33 | Resource/content packs | `intro_system/resources/resource_manager.gd`, downloader/verifier/store | ENGINE-NATIVE | Keep HTTP/FileAccess/HashingContext in Godot |
| 34 | Memory management | Godot Node/RefCounted/Resource; native RAII containers | ENGINE-NATIVE | No custom allocator without measured need |
| 35 | Loading / initialization | startup flow, match preload, `core/boot.tscn` | KEEP | Do not modify boot or Lobby in this migration |
| 36 | Multiplayer synchronization | client/server sessions, snapshots, interpolation, clock sync | HYBRID | Serialization kernels only after profiling; preserve protocol/ticks |
| 37 | Build / release / CI | workflows, composite action, `native/build.sh`, SCons, Python tools | KEEP | Preserve pipeline; add reproducibility/platform gates when authorized |

## Highest-risk boundaries

1. `PlayerSimulation` / `PlayerMovement`: deterministic replay, physics calls, collision and prediction.
2. `WeaponSim`: seeds, spread, recoil, reload, fire modes and action ordering.
3. `net/protocol.gd` / `net/wire.gd`: compatibility, validation, endian/quantization and malformed input.
4. Character rig / IK / grip: existing visual defects make early port unsafe.
5. Hitbox history: already native; preserve parity and fallback.

## Candidate order — not approved migrations

Keep and benchmark `HitboxRewindNative`; profile packet serialization and weapon simulation at representative 8/16-player scale; consider a small batch C++ kernel only if gains are repeatable on Android and Windows as well as Linux. No candidate is approved by this inventory alone.
