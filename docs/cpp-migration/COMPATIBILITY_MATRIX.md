# IONFALL — Native Compatibility Matrix

**Engine:** Godot 4.7.2-stable  
**Audited branch:** `fix/phase-2-test-failures` @ `dbeeff0a4258d3cffc57eea12b183e4b4ceae9fd`

## Project-owned GDExtension

| Item | Evidence | Status |
|---|---|---|
| Binding source | godot-cpp tag `godot-4.5-stable`, commit `e83fd0904c13356ed1d4c3d09f8bb9132bdc6b77` | VERIFIED |
| API minimum | Generated manifest declares `compatibility_minimum = "4.5"` | VERIFIED |
| Engine | Godot 4.7.2 stable | VERIFIED |
| Compatibility | Godot 4.7 docs describe minor-version compatibility; runtime/API/precision still require testing | DOCS VERIFIED / RUNTIME NOT VERIFIED |
| C++ standard | Pinned godot-cpp applies C++17 flags on Linux, Windows and Android | VERIFIED |
| Build | SCons via `native/SConstruct` and `native/build.sh` | VERIFIED |
| Manifest | Generated under `native/bin/daki_native.gdextension` after native build; statically checked before import for schema, minimum version, selectors, safe paths, file existence and requested platform coverage | LINUX/WINDOWS/ANDROID CI VERIFIED (#53126999460, #53126999468) |
| Tick width and sample tolerance | Native history uses signed 64-bit ticks; native and GDScript history use the same absolute 1e-6 boundary tolerance; regression covers values above INT32_MAX and ring overwrite | LINUX CI VERIFIED (#53126999468) |

## Platform matrix

| Target | Build/export evidence | Runtime evidence | Status |
|---|---|---|---|
| Linux x86_64 | CI #52012050087 built native library, exported desktop, ran server smoke tests | `NATIVE_PARITY OK`, 8 players / 1,800 ticks | VERIFIED for this CI scenario |
| Windows x86_64 | Native DLL built; PE x86_64 verified by dedicated PR workflow #53126999460 | No Windows runtime parity job | BUILD VERIFIED / RUNTIME NOT VERIFIED |
| Android ARM64 | Native .so built; ELF AArch64 verified; 3 LOAD segments aligned to at least 16 KB in workflow #53126999460 | No physical-device runtime parity | BUILD VERIFIED / RUNTIME NOT VERIFIED |
| Android x86_64 | Native .so built; ELF X86-64 verified; 3 LOAD segments aligned to at least 16 KB in workflow #53126999460 | No runtime evidence | BUILD VERIFIED / RUNTIME NOT VERIFIED |
| Web / wasm32 | Web preset disables Extensions Support and excludes `native/*`; GDScript fallback exported | No native Web extension | VERIFIED for current fallback design |
| macOS / iOS | Not current project targets; no reviewed export/runtime evidence | None | OUT OF SCOPE |

## Phase 1 manifest validation

`tools/check_native_manifest.py` validates the generated manifest against the project's Godot feature version and the platform list passed to `native/build.sh`. It rejects missing binaries, missing required ABI selectors, unsupported selectors (including Web), duplicate library paths, path traversal and an extension minimum newer than the project engine. The check runs after native build and before project import. Six isolated Python unit tests cover valid multi-platform manifests and the rejection paths.

This is a static packaging/configuration check. It does not prove that a binary loads, that its ABI is valid at runtime, or that the native class is behaviorally equivalent on Windows/Android.

## Web constraints

Current Web export intentionally omits project-owned native code. Godot Web GDExtension requires Extensions Support and a separately compiled Web/WASM extension. Threaded Web configurations require cross-origin isolation headers. Do not enable native Web during Phase 0; any future work needs wasm32 build, hosting-header review, browser tests and a verified GDScript fallback.

## Android 16 KB

CI used Android NDK `29.0.14206865`; static ELF LOAD and APK ZIP alignment checks passed. This is package/alignment evidence, not device runtime verification. Android Developers document 16 KB support requirements and NDK r28+ defaults; prebuilt third-party libraries still need validation. The published Play requirement date recorded in this audit is 2027-02-01 for applicable updates targeting Android 15/API 35+ on 64-bit devices. Treat 16 KB device runtime testing as a release gate.

## Third-party extensions

| Extension | Evidence | Scope |
|---|---|---|
| EOSG 2.3.1 | Vendored addon, manifest and platform binaries | Keep existing online-service integration; no rewrite |
| Ziva Agent 3.4.1 | Proprietary license, manifest and native binaries | Owner review only; do not remove, upgrade or expand without approval |

## Official references

- [Godot 4.7 — godot-cpp compatibility](https://docs.godotengine.org/en/4.7/tutorials/scripting/cpp/about_godot_cpp.html)
- [Godot 4.7 — Web export](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_web.html)
- [Android Developers — 16 KB page sizes](https://developer.android.com/guide/practices/page-sizes)
- [MDN — crossOriginIsolated](https://developer.mozilla.org/en-US/docs/Web/API/Window/crossOriginIsolated)


## Dedicated PR platform build validation

`.github/workflows/native-platform-validation.yml` compiles the native extension for Windows x86_64 and Android ARM64/x86_64 on changes to native code, hitbox history or native build configuration. It reuses the existing composite setup and pinned toolchain. The Android job checks ELF architecture and 16 KB LOAD alignment directly on the produced shared libraries. This workflow validates compilation/packaging only; it does not replace Windows runtime parity, Android device/emulator parity, APK ZIP alignment or sustained device performance tests.


## Repeatable Linux benchmark evidence

The existing native hitbox path was measured in five paired rounds in workflow #53126999460. See `PERFORMANCE_BASELINE.md` for raw protocol and median p50/p95/p99/max. The run is a Linux debug CI measurement only; it is not a Release/device performance claim.


## Official compatibility references

- [Godot 4.7 integer type](https://docs.godotengine.org/en/4.7/classes/class_int.html)
- [Godot 4.7 approximate floating-point comparison](https://docs.godotengine.org/en/4.7/classes/class_%40globalscope.html)
- [Godot GDExtension version compatibility](https://docs.godotengine.org/en/latest/tutorials/scripting/cpp/about_godot_cpp.html)
- [Android 16 KB page-size support](https://developer.android.com/guide/practices/page-sizes)
