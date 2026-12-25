# IONFALL — 12-Phase Development Roadmap

**Document status:** ACTIVE — canonical roadmap for the current High-Detail / Realistic development cycle  
**Created:** 2026-12-25  
**Working branch:** `fix/movement-body-facing`  
**Current phase:** Phase 2 — Realistic Characters  
**Roadmap owner / approval authority:** Project owner  
**Engine:** Godot 4.7.2-stable

---

## 1. Purpose and authority

This document is the single ordered roadmap for the current 12-phase visual and production-quality development cycle of the existing IONFALL project.

It supplements, and does not replace, the broader product, gameplay, architecture, platform, and release requirements in the repository's root `PLAN.md`. If a conflict exists, the latest explicit project-owner instruction takes precedence. The roadmap must not be used as permission to rebuild the game or expand its scope.

The phases are sequential. Work may be prepared in later phases, but a phase is not considered complete until its exit criteria are met and the project owner explicitly approves moving to the next phase. No automatic phase transition is permitted.

## 2. Project-wide constraints

- Preserve the existing game, gameplay systems, combat rules, maps, map layouts, and map dimensions.
- Keep the approved **High-Detail / Realistic Military Sci-Fi** art direction. Do not intentionally downgrade Android to a low-detail art style to obtain performance.
- Scale rendering cost responsibly by platform and quality tier while preserving the same art direction.
- Preserve original user assets, Meshy assets, source textures, models, and animation files. No deletion or replacement without explicit approval.
- Do not make unrelated changes to gameplay, Lobby scenes, or `boot.gd`.
- No vehicles or aircraft are included in this development scope.
- No paid services, external studio logos, or new dependencies without explicit approval.
- Do not claim visual quality, FPS, thermal behavior, platform parity, or successful validation without actual evidence.
- Avoid builds, exports, CI runs, and broad test suites unless explicitly authorized. Prefer focused, low-cost static inspection when sufficient.
- All implementation must follow the repository's engineering standards, platform rules, and relevant graphics guidance.

## 3. Phase status overview

| # | Phase | Current status |
|---:|---|---|
| 1 | Full Project Audit | COMPLETED — initial audit baseline; findings remain tracked and may be reopened |
| 2 | Realistic Characters | IN PROGRESS |
| 3 | Weapons & Equipment | NOT STARTED |
| 4 | Environment & Architecture | NOT STARTED |
| 5 | PBR Materials | NOT STARTED |
| 6 | Lighting & Shadows | NOT STARTED |
| 7 | Visual Effects (VFX) | NOT STARTED |
| 8 | Audio & Animation Polish | NOT STARTED |
| 9 | Performance Engineering | NOT STARTED |
| 10 | UI & Presentation | NOT STARTED |
| 11 | QA & Validation | NOT STARTED |
| 12 | Final Release | NOT STARTED |

Status is a workflow state, not a claim that every feature in a phase is already correct. The detailed phase record and issue registers are authoritative for evidence and open defects.

---

## 4. The twelve phases

### Phase 1 — Full Project Audit

**Objective:** Establish an evidence-based understanding of the existing project before making visual-development changes.

**Scope:**
- Inspect project structure, scenes, scripts, resources, imports, and existing systems.
- Inventory existing maps, characters, weapons, rigs, animation paths, materials, rendering settings, and quality tiers.
- Identify technical debt, broken references, risky code paths, asset issues, and platform-specific concerns.
- Record existing constraints and distinguish verified facts from assumptions.
- Establish the audit, issue, fix, and QA documentation workflow.

**Exit criteria:**
- Existing project architecture and major content pipelines have a documented baseline.
- Findings have evidence, severity/priority where applicable, and permanent issue IDs.
- Risks and unverified areas are explicitly identified.
- The owner accepts the audit baseline.

**Status:** COMPLETED as the initial audit baseline. New findings remain subject to the permanent issue-tracking process.

### Phase 2 — Realistic Characters

**Objective:** Improve the existing character assets and presentation so characters read as detailed, physically plausible military sci-fi combatants.

**Scope:**
- Inspect existing character meshes, armor, proportions, materials, skeleton hierarchies, bone maps, and rest poses.
- Review A-Pose/T-Pose handling, retargeting, animation imports, baked resources, and cache validity/versioning.
- Improve locomotion presentation, turning, body-facing behavior, upper-body aim, and animation transitions.
- Correct arm IK, hand poses, weapon grips, and first-/third-person integration.
- Preserve source meshes, textures, animation sources, and original assets.

**Exit criteria:**
- Every supported character rig has its skeleton hierarchy, bone map, and rest pose reviewed.
- Retargeting and cache behavior are reliable, with stale-cache handling documented and safely addressed.
- Turning and locomotion are visually checked in all required directions.
- Weapon aim, IK, hand grips, and first-/third-person poses are visually checked in real scenes.
- Authorized focused tests pass; untested behavior remains explicitly NOT VERIFIED.
- Remaining defects and platform limitations are recorded.
- The owner explicitly approves Phase 3.

**Status:** IN PROGRESS. See [Phase 2 record](PHASE_02_CHARACTERS.md) and the issue/fix/QA registers.

### Phase 3 — Weapons & Equipment

**Objective:** Upgrade the existing weapons and equipment to the approved realistic military sci-fi quality bar without changing their gameplay behavior unless separately approved.

**Scope:**
- Inspect existing weapon models, geometry, proportions, attachments, sights, magazines, barrels, and detail density.
- Improve weapon presentation, material response, surface details, and visual consistency.
- Review first-person and third-person weapon models, hand alignment, grips, reload/handling animations, and attachment alignment.
- Review existing equipment and character-held props for scale, clipping, and integration.
- Preserve original assets and gameplay tuning.

**Exit criteria:**
- Existing weapon and equipment assets have a documented review.
- Approved visual corrections are implemented without unintended gameplay changes.
- Weapon grips, attachment alignment, and relevant animations are reviewed in their actual scenes.
- Asset import/resource references are valid.
- Remaining issues are registered and the owner approves Phase 4.

### Phase 4 — Environment & Architecture

**Objective:** Increase environmental realism and architectural detail while preserving the identity, dimensions, routes, and gameplay layout of all existing maps.

**Scope:**
- Review the existing Station, Spire, Foundry, and Airport environments and any additional maps present in the project.
- Improve architectural forms, modular detail, structural variation, believable scale, and environmental storytelling.
- Review floors, walls, ceilings, props, damage, wear, and transitions between modular pieces.
- Preserve collision, navigation, spawn locations, gameplay routes, map size, and core layout unless separately approved.
- Do not introduce vehicles or aircraft.

**Exit criteria:**
- Existing maps receive a documented visual and structural review.
- Approved detail improvements preserve gameplay geometry and map dimensions.
- No unintended collision, navigation, spawn, or visibility regressions are introduced.
- Original assets remain preserved.
- The owner approves Phase 5.

### Phase 5 — PBR Materials

**Objective:** Establish consistent, physically plausible material quality across characters, weapons, equipment, and environments.

**Scope:**
- Review albedo/base color, roughness, metallic, normal, ambient occlusion, and other supported material maps.
- Correct material assignments, texture color spaces, scale, tiling, and surface response.
- Establish reusable material standards and shader conventions.
- Review material behavior under the intended lighting conditions and across quality tiers.
- Keep the approved art direction consistent across Android, Windows, and Linux.

**Exit criteria:**
- Material standards and exceptions are documented.
- Representative asset categories have been visually reviewed under controlled lighting.
- Material maps and import settings are valid.
- No unintended stylized/posterized fallback remains in active paths where realistic PBR is required.
- The owner approves Phase 6.

### Phase 6 — Lighting & Shadows

**Objective:** Establish cinematic, readable, physically plausible lighting while respecting each renderer and target platform.

**Scope:**
- Review world/environment lighting, direct and indirect illumination, exposure, color management, and ambient contribution.
- Review shadow quality, bias, filtering, cascades, contact behavior, and performance cost.
- Review baked and real-time lighting paths, lightmaps, reflections, and environment probes where used.
- Review fog, atmosphere, and contrast without obscuring combat readability.
- Verify renderer-specific behavior rather than assuming identical rendering paths.

**Exit criteria:**
- Representative maps and scenes have a documented lighting review.
- Lighting remains readable during gameplay and does not hide players or important geometry.
- Shadow and lighting settings are checked on the applicable renderers and platforms.
- No unverified visual parity or performance claim is made.
- The owner approves Phase 7.

### Phase 7 — Visual Effects (VFX)

**Objective:** Improve the quality, consistency, readability, and technical reliability of combat and environmental visual effects.

**Scope:**
- Review muzzle flashes, projectiles, impacts, sparks, energy effects, shield effects, damage feedback, teleport/respawn effects, and environmental effects already in the game.
- Improve timing, scale, lighting interaction, material response, and animation.
- Preserve gameplay feedback and distinguishability between teams and combat events.
- Review transparency, overdraw, particle budgets, and effect lifecycle.
- Avoid adding effects that obscure targets or reduce combat readability.

**Exit criteria:**
- Existing major VFX categories are inventoried and reviewed.
- Approved effects are visually consistent and correctly triggered/cleaned up.
- Effects remain readable in representative combat situations.
- Platform-specific cost is assessed without unsupported performance claims.
- The owner approves Phase 8.

### Phase 8 — Audio & Animation Polish

**Objective:** Polish the overall sensory presentation and animation integration after the main visual systems have stabilized.

**Scope:**
- Review weapon firing, reloads, impacts, footsteps, movement, ambience, UI feedback, and existing audio buses.
- Review animation timing, transitions, blending, foot placement, recoil, hit reactions, and event synchronization.
- Check audio spatialization, attenuation, occlusion, and mix consistency where implemented.
- Ensure visual and audio events correspond to the same gameplay events.
- Preserve gameplay timing and simulation authority.

**Exit criteria:**
- Core audio categories and character/weapon animation transitions have been reviewed.
- No obvious missing, duplicated, stuck, or incorrectly timed presentation events remain in reviewed paths.
- Animation and audio behavior is checked in real scenes.
- Remaining issues are documented and the owner approves Phase 9.

### Phase 9 — Performance Engineering

**Objective:** Measure and improve performance without sacrificing the approved art direction or making unsupported platform claims.

**Scope:**
- Profile CPU, GPU, rendering, physics, animation, memory, loading, shader compilation, and asset streaming where applicable.
- Review draw calls, visible object counts, overdraw, texture memory, LODs, culling, batching, and resource lifetimes.
- Review Android thermal behavior, sustained frame time, battery cost, and memory pressure on actual devices.
- Review Windows and Linux performance on representative hardware.
- Tune quality tiers based on measured results, keeping the same art direction.
- Use profiling evidence to justify any optimization or quality adjustment.

**Exit criteria:**
- Baselines are measured on identified devices and configurations.
- Bottlenecks are supported by profiling evidence.
- Changes are compared against recorded before/after measurements.
- Sustained behavior and memory are reviewed on available target hardware.
- No FPS, thermal, or platform-parity claim exceeds the evidence.
- The owner approves Phase 10.

### Phase 10 — UI & Presentation

**Objective:** Polish the complete player-facing presentation and ensure the interface and application identity are coherent.

**Scope:**
- Review menus, HUD, lobby presentation, loading, match transitions, results, settings, and accessibility presentation.
- Review typography, spacing, hierarchy, iconography, touch targets, scaling, and aspect ratios.
- Review application icon/adaptive icon assets, splash/presentation assets, and map thumbnails.
- Preserve existing flows and gameplay behavior; any Lobby or boot changes require explicit task scope and approval.
- Maintain DAKI / IONFALL branding and remove obsolete branding only through approved changes.

**Exit criteria:**
- Required UI surfaces have been reviewed on target aspect ratios and input types.
- Presentation assets and application identity are consistent.
- UI remains readable and usable on Android and desktop.
- Any required Lobby or boot changes have explicit approval and are separately documented.
- The owner approves Phase 11.

### Phase 11 — QA & Validation

**Objective:** Perform a structured, evidence-backed validation of the integrated project before release preparation.

**Scope:**
- Review gameplay-critical flows, character and weapon presentation, all existing maps, UI, audio, VFX, loading, networking, and save behavior.
- Run only authorized focused tests and platform checks, recording exact commands, environments, outcomes, and logs.
- Validate Android, Windows, and Linux on available representative devices/hardware.
- Review import errors, missing resources, runtime errors, regressions, and known limitations.
- Confirm all release-blocking issues are resolved and verified or explicitly accepted by the owner.

**Exit criteria:**
- The agreed QA matrix has actual recorded results.
- Release-blocking issues are resolved and VERIFIED, or have explicit owner-approved disposition.
- Known limitations and untested platform combinations are clearly listed.
- No test/build/export/CI result is claimed without evidence.
- The owner approves Phase 12.

### Phase 12 — Final Release

**Objective:** Prepare and deliver the approved release from the validated project state.

**Scope:**
- Confirm release version, branding, store/application metadata, legal notices, licenses, and asset provenance.
- Review export presets, signing configuration, package identifiers, permissions, and platform requirements.
- Produce only the release builds explicitly authorized by the owner.
- Verify package integrity, signatures, install/launch behavior, and release artifacts.
- Record release commit, build identifiers, checksums, known issues, and rollback/recovery information.

**Exit criteria:**
- Phase 11 acceptance is complete and the owner authorizes release production.
- Release artifacts are actually built and their signatures/integrity are verified.
- Install/launch checks are completed on the agreed target platforms.
- Release notes, checksums, known issues, and provenance are recorded.
- The owner explicitly approves publication/distribution.

---

## 5. Phase control and approval gate

For every phase:

1. Confirm the phase objective and scope before work.
2. Inspect the actual source/assets relevant to the task before editing.
3. Record findings with permanent issue IDs and evidence.
4. Present options and trade-offs before large or risky changes.
5. Make the smallest change that addresses the evidenced root cause.
6. Record each fix and its full commit SHA in the fix register.
7. Record only checks actually executed in the QA register.
8. Keep unverified source changes labelled **FIXED IN SOURCE — NOT VERIFIED**.
9. Review the phase exit criteria with the project owner.
10. Stop at the phase boundary and wait for explicit owner approval before starting the next phase.

A phase may be reopened if new evidence reveals an incomplete fix or regression. Preserve its historical records and append a new timestamped event; do not erase previous results.

## 6. Documentation links

- [Project plan](../../PLAN.md)
- [Engineering records index](README.md)
- [Issue register](ISSUE_REGISTER.md)
- [Issue history](ISSUE_HISTORY.md)
- [Development log](DEVELOPMENT_LOG.md)
- [Audit register](AUDIT_REGISTER.md)
- [Fix register](FIX_REGISTER.md)
- [QA register](QA_REGISTER.md)
- [Phase 2 — Realistic Characters](PHASE_02_CHARACTERS.md)

## 7. Current execution pointer

**Current phase: Phase 2 — Realistic Characters.**

Do not begin Phase 3 until Phase 2 exit criteria are met and the project owner explicitly approves the transition. Continue using the existing working branch and the current issue/fix/QA records unless a separate task requires a new branch.
