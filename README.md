# IONFALL: DAKI – IRON VEIL

**Developer:** DAKI OF SALLY  
**Publisher:** DAKI Studios  
**Android application ID:** `com.dakiofsally.dakiarena`  
**Engine:** Godot 4.7.2-stable (the source project targets this pinned toolchain)

IONFALL is the DAKI-branded continuation project prepared from the supplied source archive. This identity pass changes product metadata, Android package identity, project-owned presentation references, update repository routing, and application artwork. It does not yet constitute a gameplay rewrite or prove that every subsystem is release-ready.

## Open the project

1. Install the matching Godot 4.7.2-stable editor and export templates.
2. Extract the project archive into a folder, preserving its paths.
3. Open `project.godot` in Godot.
4. Allow the editor to import project assets.

## Repository

https://github.com/txca8/DAKI-IRON-VEIL

## Identity and update configuration

The Android package ID is `com.dakiofsally.dakiarena`. Release update metadata now targets the DAKI repository. GitHub Releases and release assets must be created in that repository using the `daki-<version>-<platform>` naming convention before in-app updates can succeed. Epic Online Services still requires a separately provisioned DAKI product and valid credentials; no credentials are included.

## Rights and third-party components

See `COPYRIGHT-AND-OWNERSHIP.md`, `LICENSE`, `licenses/THIRD_PARTY.md`, and `art/ASSETS.csv`. The project code is under the MIT License, Copyright (c) 2026 DAKI Studios. Third-party components keep their own licenses and attribution requirements; they are not DAKI-original assets.

## Current scope

This package is the identity/repository preparation stage only. It does not claim that Android/desktop exports, EOS services, live updating, or all gameplay paths have been rebuilt and tested.
