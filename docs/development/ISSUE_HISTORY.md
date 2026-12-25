# Issue History — Append-Only Event Ledger

**Important:** This ledger is append-only. Never edit or remove an existing event. Add a correction or new lifecycle event instead.

Historical issues below were migrated from the previous audit register. Their original discovery timestamps were not recorded, so they are explicitly marked UNKNOWN. The registration timestamp is not claimed to be the original discovery time.

| Event ID | Issue ID | Event timestamp (+03:00) | Event type | Status after event | Details / evidence |
|---|---|---|---|---|---|
| EVT-20261225-131925-01 | E77DJ13 | 2026-12-25T13:19:25+03:00 | MIGRATED / REGISTERED | OPEN | AUD-CHAR-001: retarget cache key is `user://hero_anims_v1_%s.res`; explicit algorithm-version invalidation was not established. Original discovery time UNKNOWN. Investigate cache staleness before changing versioning. |
| EVT-20261225-131925-02 | E82KM41 | 2026-12-25T13:19:25+03:00 | MIGRATED / FIX COMMITTED | FIXED IN SOURCE — NOT VERIFIED | AUD-CHAR-002: cache and baked-library validation was strengthened in `presentation/characters/meshy_rig.gd`; commit `f581ad6285f02c359531b3d9c0039309b02f7037`. GitHub commit time: 2026-12-25T10:11:19Z / 2026-12-25T13:11:19+03:00. Runtime cache/rebake behavior has not been tested. Original discovery time UNKNOWN. |
| EVT-20261225-131925-03 | E91QP26 | 2026-12-25T13:19:25+03:00 | MIGRATED / REGISTERED | OPEN | AUD-CHAR-003: bone maps, skeleton hierarchy, rest poses, and A-Pose/T-Pose retarget conversion remain to be validated. Original discovery time UNKNOWN. |
| EVT-20261225-131925-04 | E64VX08 | 2026-12-25T13:19:25+03:00 | MIGRATED / REGISTERED | OPEN | AUD-CHAR-004: body yaw, upper-body aim, IK, and weapon grip changes still require visual validation in real gameplay scenes. Original discovery time UNKNOWN. |

## New event entry format

Append one row for every lifecycle event:

| Event ID | Issue ID | Event timestamp (+03:00) | Event type | Status after event | Details / evidence |
|---|---|---|---|---|---|

Event types include:
- DISCOVERED
- INVESTIGATION UPDATE
- FIX STARTED
- FIX COMMITTED
- VERIFICATION PASSED
- VERIFICATION FAILED
- REOPENED
- BLOCKED / UNBLOCKED
- RESOLVED
- CORRECTION

Each event must identify the actor/work item, evidence, affected files, commit/test references, and next action as applicable. Do not change previous rows.
