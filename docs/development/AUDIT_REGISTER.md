# Audit Register

Findings from source inspection. Severity describes potential impact, not proof that a runtime failure occurs.

| ID | Date | Area | Finding / evidence | Severity | Status |
|---|---|---|---|---|---|
| AUD-CHAR-001 | 2026-12-25 | Animation cache | Runtime cache key uses `user://hero_anims_v1_%s.res`; explicit retarget-algorithm version invalidation was not established during review. A stale but structurally valid cache may therefore remain a concern. | Medium | OPEN — investigate before changing cache version |
| AUD-CHAR-002 | 2026-12-25 | Animation resources | Cache and baked-library paths previously accepted resources based on limited metadata checks. Validation was added for AnimationLibrary type and Transform3D `grip` metadata. | Medium | FIXED IN SOURCE; runtime NOT VERIFIED |
| AUD-CHAR-003 | 2026-12-25 | Skeleton / retargeting | Full validation of bone maps, skeleton rest poses, and A-Pose/T-Pose conversion across all character rigs remains outstanding. | High | OPEN |
| AUD-CHAR-004 | 2026-12-25 | Character presentation | Body yaw, upper-body aim twist, arm IK, and weapon grip changes have not received visual validation in actual gameplay scenes. | High | OPEN |

## Severity guide
- Critical: data loss, security exposure, or game-blocking failure.
- High: major gameplay/presentation failure or broad character/platform impact.
- Medium: localized correctness or reliability risk.
- Low: limited polish, maintainability, or non-blocking issue.

## Status guide
Use OPEN, IN PROGRESS, FIXED IN SOURCE, VERIFIED, NOT REPRODUCED, or BLOCKED. Do not mark a finding VERIFIED solely because code was edited.
