# QA Register

Only record checks that were actually executed. Planned checks belong under “Pending validation”.

## Executed checks

| Date | Scope | Check | Environment | Result | Evidence |
|---|---|---|---|---|---|
| 2026-12-25 | Phase 2 character changes | No tests, builds, exports, CI jobs, or device runs were executed as part of the current work sequence. | Not run | NOT RUN | Explicitly recorded to avoid implying validation |

## Pending validation

| ID | Scope | Required check | Platforms | Status |
|---|---|---|---|---|
| QA-CHAR-001 | Body facing and replicated yaw | Run focused simulation/network snapshot tests; verify forward, backward, left, right, and diagonal movement plus aiming transitions in-game | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-002 | Low-tier PBR character materials | Run reduced-mesh/material unit test and compare Low/Medium/High renders under equivalent lighting | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-003 | Arm IK | Run focused IK tests including parallel poles and zero-length targets; inspect elbow/wrist stability in animation | All supported 3D targets | NOT VERIFIED |
| QA-CHAR-004 | Animation cache | Exercise valid, invalid, and stale cache paths; confirm safe rebake behavior | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-005 | Core-four skeleton mapping and rest poses | Run source/target mapped-ancestry, helper-bone parent-basis, and invalid helper-rest regression tests; inspect actual imported Skeleton3D hierarchy and global rests for Sentinel, Vanguard, Operative, Spacer; verify A-Pose/T-Pose retarget alignment | Android, Windows, Linux | NOT VERIFIED — source assets/imported scenes not yet validated |
| QA-CHAR-006 | First-/third-person weapon grip | Run grip tests and inspect hands, wrists, support hand, weapon alignment, and clipping in real scenes | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-007 | Meshy finger curl across perspective changes | Run `test_meshy_finger_curl_is_idempotent_across_view_change` for all eight selectable characters; inspect repeated first-/third-person transitions for stable finger rest poses | Android, Windows, Linux | NOT VERIFIED |
| QA-CHAR-008 | Core-four retarget cache versioning | Run manifest round-trip regression; execute the bake tool for Sentinel, Vanguard, Operative, and Spacer; verify each baked `.res` has a matching `.retarget.cfg`; load legacy/missing/mismatched resources; confirm fallback, v3 user-cache save/reuse, and unchanged secondary cache behavior | Android, Windows, Linux | NOT VERIFIED — bake/import/runtime validation pending; export blocked until manifests exist |

## QA rules
- Include exact command, test name, device/OS, renderer, and build identifier when applicable.
- Separate PASS, FAIL, BLOCKED, and NOT RUN.
- A headless/dummy-renderer result cannot establish visual quality or GPU performance.
- Do not infer cross-platform parity from a single platform.

