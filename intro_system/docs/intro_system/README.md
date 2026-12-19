# IONFALL startup system

## Scope and integration status

This is a standalone implementation under `res://intro_system/`. It is not an
autoload, does not edit `project.godot`, and is not connected to `core/boot.gd`.
The intended client entry is `res://intro_system/flow/startup_flow.tscn`.
After successful preparation it changes to
`res://ui/main_menu/main_menu.tscn`.

The dedicated server, test clients, replay checks, native parity checks,
lighting test, pseudolocalization and join-link routing must remain controlled
by the existing boot router. Do not replace that router until the startup flow
has been reviewed and tested in Godot 4.7.2.

## Artwork required

Copy the exact source images into:

- `intro_system/art/1000078276.png` — Intro.
- `intro_system/art/1000078279.png` — Loading.

These two source files were not present in the supplied project ZIP. The scenes
therefore show a neutral navy fallback and a visible missing-art notice. No
other image was substituted or altered. Keep the originals unchanged; any
DAK1-to-DAKI lettering correction must be applied to a copy only after the
original image is supplied and the pixel-level correction can be reviewed.

The image slots use aspect-preserving display. Intro has a slow 4.5% camera
push; Loading adds restrained drifting dust. Shader files for light sweep,
energy wipe and metal sheen are included, but are not attached to source art
until the required image and its masks are available. This avoids lighting up
faces, text or other areas that should remain untouched.

## Target platforms

The code path is designed for the project's configured targets only:
Linux x86_64, Windows x86_64, Android arm64 and Web wasm32. Web pack
downloads are disabled. No iOS or macOS support is claimed.

## Resource manager

- `resources/pack_manifest.json` is the local schema-1 manifest; it currently
  declares zero packs, matching the approved no-external-content decision.
- `PackManifest` validates unique IDs, version, non-negative size, HTTPS URL
  and a 64-character hexadecimal SHA-256.
- `ResourceManager` reads `user://packs/state.json` through `AtomicFile`.
- PCK files are downloaded to `.part`, hashed incrementally with SHA-256,
  renamed only after verification, and mounted with
  `ProjectSettings.load_resource_pack`.
- Previous pack files are retained until the replacement has mounted and the
  state file has been written.
- Range continuation sends `Range` and `If-Range` only when a partial file
  has matching URL/size metadata and a saved ETag. A resume is accepted only
  for HTTP 206, matching ETag and a matching `Content-Range`. HTTP 200 restarts
  from zero; HTTP 416 discards the partial and retries once from zero.
- The downloader follows a limited number of HTTPS redirects and refuses
  redirects to non-HTTPS URLs.
- Web downloads are disabled. The local PCK path can still be used if a valid
  local pack is present.
- No threads are required. Hashing and HTTP polling yield between frames.

`MANIFEST_URL` in `resources/resource_manager.gd` is intentionally empty.
When hosting is approved, set it to an HTTPS raw manifest URL. Pack URLs must
also be HTTPS. GitHub Releases may redirect to an asset host; that host must
be reachable and support the tested Range/ETag behavior. Browser downloads
remain disabled until a CORS-capable source and browser persistence behavior
are verified.

## Progress

The progress total is built from actual work discovered during the run:
download bytes, hash bytes, one completed PCK mount step per pack, and the
state-file commit step. Local packs accepted by matching state metadata do
not add fictitious download or hash work. If a local file needs hashing, that
byte count is included; if it fails verification, the required download and
second hash are added when discovered. The denominator can therefore grow as
the manager discovers additional work, but it never advances on a timer.
Unknown byte totals display an indeterminate dash rather than a made-up
percentage.

## Run and test

1. Open the project with Godot 4.7.2.
2. Run `res://intro_system/flow/startup_flow.tscn` directly to test this
   subsystem without changing the project's configured main scene. Use
   `--show-intro` after the first run to preview the Intro and test its
   press-and-hold skip behavior.
3. Add the two required artwork files to `intro_system/art/`.
4. Run GUT tests:
   `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit/intro_system`
5. Review the startup scene and all platform behavior before a separate
   approved change to `core/boot.gd`.

A mock Range/ETag server is provided at `tools/mock_pack_server.py`. Its pure
response planner is covered by four Python unit tests. The server fixture
serves a deterministic payload over local HTTP for protocol inspection. The
production downloader intentionally requires HTTPS; use a local trusted TLS
reverse proxy for an end-to-end downloader test, or test against a controlled
HTTPS host with a trusted certificate.

## Known unverified behavior

The execution environment used to prepare this archive did not contain the
Godot executable and had no network access. Consequently no Godot import,
GDScript parse, scene run, GUT execution, PCK mount, HTTPS request, actual
Range/ETag resume, Android device test, Linux/Windows export or Web browser
test was possible. These are not represented as passed.
