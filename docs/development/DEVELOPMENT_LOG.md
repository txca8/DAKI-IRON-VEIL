# Development Log

Chronological record of engineering work in this repository.

| Timestamp (Iraq, +03:00) | Phase | Work item | Branch | Commit | Status |
|---|---|---|---|---|---|
| 2026-12-25T13:21:51+03:00 | Roadmap / all phases | Added the canonical 12-phase High-Detail / Realistic development roadmap, phase scopes, exit criteria, and explicit owner approval gates; linked it from the engineering records index | `fix/movement-body-facing` | `795dfad271454f32b6a1725fe22f79f6b031fd6b` (roadmap); `d33d80dd87f1e2d6d15ffb3f35ce6e097c447137` (index) | DOCUMENTED; roadmap and index re-read from GitHub; content presence verified |
| 2026-12-25 | 2 — Realistic Characters | Separate movement-facing body yaw from view yaw; align upper-body aim; add replication coverage; retain PBR shading on Low tier; stabilize arm IK edge cases; validate animation cache resources | `fix/movement-body-facing` | See [Fix Register](FIX_REGISTER.md) | IN PROGRESS; runtime behavior NOT VERIFIED |

## Recording format
For each new entry include:
- Date and phase.
- Short work item and reason.
- Branch and full commit SHA.
- Files changed (or link to the fix register entry).
- Verification status and evidence.
- Remaining risks or follow-up.

Do not describe planned work as completed work.
