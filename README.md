# What's coming in V1.0.01 ?

**IONFALL: DAKI – IRON VEIL** is an existing, advanced military sci-fi FPS project. V1.0.01 is planned as a quality and presentation upgrade to the current game—not a rebuild and not a replacement of its gameplay systems.

## Development and new features

The following items define the planned focus for this update. They are development targets, not claims that the work is already complete.

### 1. High-Detail / Realistic visual direction
- Move the game's art direction away from the old stylized / low-poly description toward **High-Detail / Realistic Military Sci-Fi**.
- Improve the visual consistency of existing assets through detailed geometry, realistic surface treatment and physically based materials (PBR).
- Preserve the same visual direction across Android, Windows and Linux; quality settings may scale rendering cost, but should not intentionally turn the game into a low-detail art style.

### 2. Characters, armor and animation
- Improve the realism and consistency of the existing character roster, armor, clothing and equipment.
- Refine skeleton/rig presentation, hand poses, weapon grip alignment and first-/third-person animation where required.
- Address visible clipping and unnatural weapon-holding poses without replacing original character assets unnecessarily.

### 3. Weapons and equipment
- Upgrade existing weapon presentation with more detailed geometry, materials, attachments and surface wear.
- Refine weapon handling, recoil, firing and reload presentation.
- Preserve existing weapon behavior and loadout systems unless a separately approved gameplay change is required.

### 4. Maps and environments
- Upgrade the existing **Station, Spire, Foundry and Airport** environments with more convincing architecture, surface detail, PBR materials, lighting and environmental presentation.
- Preserve each map's existing layout, gameplay space and core design. No map-size changes are part of this update.
- Review map-specific presentation issues, including the Airport thumbnail reference.

### 5. Lighting, materials and visual effects
- Improve material consistency (Albedo, Normal, Roughness, Metallic and AO where appropriate), lighting, shadows, reflections and atmosphere.
- Polish muzzle flashes, impacts, sparks, smoke and other combat feedback while keeping gameplay visibility clear.
- Apply cinematic effects selectively according to each renderer's actual capabilities and measured device performance.

### 6. Performance and platform quality
- Profile the existing project before making performance changes.
- Improve LOD/HLOD, visibility, texture usage, draw-call and rendering costs where measurements identify a real bottleneck.
- Keep Android, Windows and Linux as the primary targets for this update. Web remains a later target and must not delay this work.
- Do not publish FPS, thermal or device-performance claims without fresh measurements on representative current hardware.

### 7. UI and presentation polish
- Refine presentation quality and visual consistency across menus and in-game interfaces.
- Correct the adaptive application icon composition so the artwork uses its available area appropriately, without blurred padding or unnecessary shrinkage.
- Preserve approved original Intro and Loading artwork; do not replace or redraw it as part of general polish.

## Official 12-stage execution roadmap

This is the complete V1.0.01 development sequence. The stages are not seven broad categories and must not be collapsed into them. Work proceeds in order; each stage requires review and owner approval before the next stage begins.

1. **Full Project Audit**
   - Inspect the current repository, architecture, gameplay systems, scenes, scripts, assets, licenses, platform configuration and existing documentation.
   - Classify existing content as KEEP, UPGRADE, REPLACE (approval required), or UNVERIFIED.
   - Verify the actual rendered game, identify technical and visual risks, and record what cannot yet be verified.
   - Establish a prioritized, evidence-backed baseline without changing unrelated gameplay or replacing assets.

2. **Realistic Characters**
   - Improve the existing character roster, armor, clothing, equipment, proportions, materials and visual consistency.
   - Review rigs, skeleton mapping, animation retargeting, facial/hand details where available, and LOD behavior.
   - Correct unnatural poses, clipping and character-to-world integration while preserving approved source assets.

3. **Weapons & Equipment**
   - Upgrade the existing weapon and equipment presentation: geometry, attachments, sights, magazines, grips, surface wear and PBR response.
   - Refine hand placement, weapon alignment, recoil, firing, reload and weapon-switch animation.
   - Preserve weapon behavior, loadouts and gameplay balance unless a separate gameplay change is explicitly approved.

4. **Environment & Architecture**
   - Upgrade Station, Spire, Foundry and Airport using detailed military sci-fi architecture, props, structural variation, signage and environmental storytelling.
   - Preserve existing map boundaries, layouts, sightlines, collision, navigation and playable space; no map resizing.
   - Review each map's presentation and asset references, including thumbnails and scene-specific issues.

5. **PBR Materials**
   - Establish consistent physically based material standards for Albedo, Metallic, Roughness, Normal and Ambient Occlusion.
   - Improve material scale, texel density, surface wear, decals, trim sheets and texture import/compression settings.
   - Preserve original source assets; optimize derived copies only where needed and approved.

6. **Lighting & Shadows**
   - Refine the cinematic lighting language, baked lighting, LightmapGI, probes, reflections, practical/emissive lights and shadow quality.
   - Validate renderer-specific support and visual results on Mobile, Forward+ and Compatibility where applicable.
   - Maintain the same art direction across platforms with measured quality scaling, not a deliberately low-detail visual style.

7. **Visual Effects (VFX)**
   - Polish muzzle flashes, impacts, sparks, smoke, explosions, hit feedback, spawn effects and environmental effects.
   - Keep effects readable during combat and scale density/cost by quality tier without changing gameplay feedback semantics.
   - Pool and cap effects where profiling demonstrates a need.

8. **Audio & Animation Polish**
   - Refine weapon layers, impacts, footsteps, ambience, reverb zones, UI feedback and mix consistency.
   - Polish locomotion, aiming, firing, recoil, reloads, transitions and character reactions.
   - Keep camera shake and motion effects optional and verify synchronization with gameplay events.

9. **Performance Engineering**
   - Profile CPU, GPU, physics, rendering, memory, loading and sustained thermal behavior before optimizing.
   - Apply evidence-led improvements to LOD/HLOD, visibility, occlusion, draw calls, texture memory, shaders and loading.
   - Establish representative Android, Windows and Linux baselines; never claim FPS, thermal gains or parity without measurements.

10. **UI & Presentation**
    - Refine menus, HUD, settings, loading presentation, typography, responsive layouts and platform-specific interaction.
    - Correct the adaptive application icon composition and verified map-thumbnail issues.
    - Preserve the approved original Intro and Loading artwork; no redraw or replacement without explicit approval.

11. **QA & Validation**
    - Validate core gameplay, multiplayer, bots, modes, maps, character/weapon presentation, loading, save data and regression paths.
    - Run the platform test matrix on actual supported hardware and record exact build, device, settings, results and unresolved issues.
    - Confirm there are no new errors/warnings and that release criteria are met; untested platforms remain NOT VERIFIED.

12. **Final Release**
    - Freeze scope, resolve release-blocking defects, verify licenses and asset provenance, and review versioning and release notes.
    - Produce and validate approved platform exports, signatures, package requirements, checksums and distribution artifacts.
    - Publish only after explicit release approval and a complete QA handover.

**Stage gate:** Do not start the next stage until the current stage has an evidence-backed report and explicit owner approval. This roadmap does not authorize rebuilding systems, resizing maps, replacing assets, changing gameplay/Lobby/boot behavior, running builds/tests/CI, or publishing releases without the required task scope and approval.

## Existing game foundation

This update continues the current game. The project already contains multiplayer and match systems, bots, player and weapon presentation, and four playable map families. The audit also identified existing LAN and online/EOS paths, multiple game modes and spectator functionality. These systems are to be preserved and reviewed—not recreated from scratch.

## Audit items to resolve during development

- Complete the visual review of actual in-game character, weapon, map, lighting and UI output; source inspection alone does not verify final rendered quality.
- Investigate the Android export exclusions affecting high-resolution character materials and determine a platform-safe asset strategy.
- Review quality-tier settings that currently reduce material detail or disable visual effects, ensuring that performance scaling does not undermine the realistic art direction.
- Add Airport to the relevant automated map smoke-test coverage where applicable.
- Correct the Airport map thumbnail reference if confirmed against the current UI asset mapping.
- Establish fresh Android / Windows / Linux performance baselines before making performance claims.

## Release discipline

V1.0.01 scope will be considered complete only after the relevant changes are implemented and validated. Items above are planned work, not a statement that they are already implemented, exported or tested. Existing gameplay, maps and original assets must not be removed or replaced without explicit approval.

**Developer:** DAKI OF SALLY  
**Publisher:** DAKI Studios  
**Engine:** Godot 4.7.2-stable  
**Primary platforms:** Android, Windows, Linux

Repository: https://github.com/txca8/DAKI-IRON-VEIL
