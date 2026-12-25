# Audit Register

This is the audit view of issues. Permanent lifecycle IDs are authoritative; see [Issue Register](ISSUE_REGISTER.md) and [Issue History](ISSUE_HISTORY.md) for current state and timestamped events.

| Issue ID | Legacy audit ID | Area | Finding / evidence | Severity | Current status |
|---|---|---|---|---|---|
| E77DJ13 | AUD-CHAR-001 | Animation cache | Core-four cache acceptance now requires a persistent sidecar manifest matching retarget version, source animation path, target skeleton path, and grip transform; legacy v1 caches are bypassed for the core four. | Medium | FIXED IN SOURCE — NOT VERIFIED |
| E82KM41 | AUD-CHAR-002 | Animation resources | Cache and baked-library paths previously accepted resources based on limited metadata checks. Validation for AnimationLibrary type and Transform3D `grip` metadata was added in commit `f581ad6285f02c359531b3d9c0039309b02f7037`. | Medium | FIXED IN SOURCE — NOT VERIFIED |
| E91QP26 | AUD-CHAR-003 | Skeleton / retargeting | Source/target validators now verify nearest mapped ancestry for all 21 mapped parent edges, including torso/arm and pelvis/leg branches while allowing unmapped twist/helper bones; finite/non-singular mapped and helper rest transforms and non-degenerate segments remain checked. Actual imported core-four hierarchy and A-Pose/T-Pose appearance remain unverified. | High | FIXED IN SOURCE — NOT VERIFIED |
| E64VX08 | AUD-CHAR-004 | Character presentation | Body yaw, upper-body aim twist, arm IK, and weapon grip changes have not received visual validation in actual gameplay scenes. | High | OPEN |

## Severity guide
- Critical: data loss, security exposure, or game-blocking failure.
- High: major gameplay/presentation failure or broad character/platform impact.
- Medium: localized correctness or reliability risk.
- Low: limited polish, maintainability, or non-blocking issue.

Do not mark an issue resolved solely because code was edited. Every status transition must be appended to [Issue History](ISSUE_HISTORY.md) using the same permanent issue ID.
