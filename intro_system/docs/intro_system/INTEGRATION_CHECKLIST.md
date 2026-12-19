# Startup integration checklist — Godot 4.7.2

- [ ] Supply the exact Intro and Loading source PNGs.
- [ ] Review the original-art result and any isolated DAKI lettering correction.
- [ ] Open and run `intro_system/flow/startup_flow.tscn` in the editor.
- [ ] Resolve all script/parser/import warnings.
- [ ] Run the GUT tests.
- [ ] Test first run, subsequent run, local offline mode and resource failure.
- [ ] Test PCK SHA-256 rejection and replacement rollback.
- [ ] Test Range 206 + ETag, ignored Range 200, 416 and interrupted transfer
      against a trusted HTTPS server.
- [ ] Test Linux x86_64, Windows x86_64 and Android arm64.
- [ ] Confirm Web uses local resources only and never starts pack downloads.
- [ ] Verify dedicated-server and special command-line paths bypass client UI.
- [ ] Only after explicit approval, connect the flow in `core/boot.gd`.
- [ ] Do not modify `project.godot`, export presets, Lobby or Updater as part
      of this integration.
