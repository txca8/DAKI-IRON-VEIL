# Sentry integration (Godot)

IONFALL uses the official Sentry Godot SDK **2.6.1**, pinned to the upstream release
archive and verified by SHA-256 before extraction.

## Local editor setup

From the repository root, run:

```bash
bash tools/install_sentry_godot.sh
```

Then open the project in Godot 4.7.2. The SDK is installed under `addons/sentry/`
and intentionally ignored by Git because it contains large prebuilt platform binaries.
The project DSN and initialization settings are in `project.godot`.

## Enabled signals and privacy

- Automatic error and crash reporting.
- Performance tracing at a 10% sample rate to limit production overhead and event volume.
- Scene-tree context on captured events.
- Automatic release naming from the application name and version.
- PII sending is disabled; Godot log-file attachments are disabled.
- The SDK's default session tracking remains enabled.

Structured logs and metrics are available in the SDK, but this integration does not add
game-specific log or metric calls.

## Platform notes

- Android export presets already enable Godot's Gradle build, which Sentry requires.
- Windows and Linux use the SDK's native crash/error backend.
- Web support is provided by the Sentry Godot SDK; exported-browser verification remains pending.
- Native crash stack traces need matching debug-symbol export templates and symbol uploads.
  This has not been configured yet.

## Verification status

The Sentry project and DSN are provisioned. CI installs the pinned addon before Godot
imports the project; local setup uses the script above. A real running-game event has not
yet been observed in Sentry, so end-to-end verification remains pending.
