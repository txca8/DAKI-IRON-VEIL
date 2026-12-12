# IONFALL: DAKI – IRON VEIL — Identity Pass Report

## Applied
- Godot project display name set to `IONFALL: DAKI – IRON VEIL`.
- Developer/publisher metadata set to `DAKI OF SALLY` (developer) and `DAKI Studios` (publisher) where the platform supports it.
- Android application ID set to `com.dakiofsally.dakiarena` in both Android export presets.
- Windows/Linux/Android export filenames changed to DAKI-specific names.
- Main project icon and Android launcher icon inputs replaced with artwork derived from the exact image supplied by the user.
- Project-owned custom URI scheme migrated from `ionfall://` to `daki://`; parser, Android intent filter, QR generation, and corresponding tests were updated together.
- Updater repository routing changed to `txca8/DAKI-IRON-VEIL`; accepted release asset prefix changed to `daki-`.
- Project-owned Android/tools plugins and the project-owned weapon asset namespace renamed to DAKI paths, with references updated.
- Project-owned UI, docs, release metadata, CI and build helper references rebranded.
- EOS product display default and lobby/socket namespace changed to DAKI identifiers. EOS credentials are not supplied and must be provisioned for the DAKI product.

## Preserved intentionally
- `LICENSE` now reads "Copyright (c) 2026 DAKI Studios" at the project owner's direction; the MIT terms are unchanged.
- Third-party licenses and attribution files remain. Their removal would violate or risk violating license conditions. The original asset provenance manifests (`art/ASSETS.csv`, `audio/ASSETS.csv`) were preserved; only the renamed weapon-folder path in the art manifest was updated.
- Vendored Epic Online Services plugin source retains its upstream/vendor history comments.
- Gameplay architecture, maps, assets, scenes, balance and UI layout were not redesigned in this phase.

## Not verified / outstanding
- No Godot executable is available in this execution environment; editor import, GDScript parse, automated GUT suite, desktop export, Android export and on-device launch have not been run.
- The GitHub repository must have release assets named `daki-<version>-linux.zip`, `daki-<version>-windows.zip`, and `daki-<version>-android-arm64.apk` plus `SHA256SUMS` for self-update to work.
- Epic Online Services must be configured with DAKI's own product/sandbox/deployment/client credentials. The old credentials must not be reused unless the account owner explicitly authorizes it and Epic configuration is migrated.
- Android signing keystore must be newly provisioned and kept outside the repository.
- Package ID syntax is valid, but Google Play uniqueness/availability has not been checked.
- Trademark and ownership clearance for the DAKI name and supplied logo has not been legally verified.

## Rights statement
The DAKI product identity and new DAKI branding do not make bundled third-party assets DAKI-original. See `COPYRIGHT-AND-OWNERSHIP.md`, `LICENSE`, `licenses/THIRD_PARTY.md`, and `art/ASSETS.csv`.

## Credits policy
The in-game About screen lists only credits with a legal requirement: game-icons.net (CC BY 3.0), fonts (SIL OFL 1.1), Godot Engine (MIT) and Epic Online Services / EOSG (EOS SDK License, MIT). Attribution lines for CC0 content were removed because CC0 requires none. Provenance records remain in `art/ASSETS.csv`.
