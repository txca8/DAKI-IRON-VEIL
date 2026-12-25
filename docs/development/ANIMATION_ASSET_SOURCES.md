# Animation Asset Sources

## Core-four mantle animation

- Project source file: `art/animations/sources/ual2_safety_vault_cc0.glb`
- Animation: `SafetyVault` from Quaternius Universal Animation Library 2.
- Source repository: https://github.com/tilakpatell/tilakverse-assets
- Original source path: `quaternius/universal-animation-library-2/Unreal-Godot/UAL2.glb`
- Original source blob: `e6add803561a0491cd0b8db8b1dc75dc77b3bee1` (20,717,364 bytes).
- Project extracted GLB blob: `0ed29a964e18b555b2176d100b842c6cb1b6c553` (trimmed to the single required animation and referenced data).
- License: CC0 1.0 Universal, recorded in the source pack's `License.txt`; official pack page: https://quaternius.com/packs/universalanimationlibrary2.html
- The extracted GLB retains the original `SafetyVault` keyframe data, humanoid skeleton, and mannequin. Other unrelated animations and unreferenced binary data were removed; the motion itself was not retimed or edited in the source asset.
- Source metadata: 23 frames at 30 FPS, duration approximately 0.733333 seconds; root translation/rotation/scale tracks are static (in-place motion). The project applies time scaling in the AnimationTree to align playback with the existing 18-tick mantle simulation.
- Intended targets: Sentinel, Vanguard, Operative, Spacer only.

## Additional ladder source retained

- Project source file: `art/animations/sources/soldier_climb_cc0.glb`
- Source repository: https://github.com/dtrajko/MoravaEngine
- Original source path: `Projects/Outpost/Assets/Models/SoldierAnimations/Soldier_Climb.glb`
- Original source blob: `f1bf6a8aeb2049702ce139c60b85340220213989` (949,784 bytes).
- License: CC0, as stated in `Projects/Outpost/Licenses.md` in the source repository.
- Contains `Climb_Loop`, `Climb_On`, and `Climb_Top`. It is not used for the short obstacle mantle because `Climb_Top` is a 3.933-second ladder exit sequence; it is retained unchanged as a possible future ladder-specific source.

## Integration boundary

- Original source assets are preserved; the project uses a trimmed copy of the selected UAL2 clip as its import source.
- No gameplay movement, mantle collision, mantle tick count, Lobby, boot flow, or original character meshes were changed.
- Animation retargeting and AnimationTree integration are source changes only until Godot 4.7.2 import, parser, runtime, and visual validation are performed in the final QA phase. Playback is time-scaled to the existing 18-tick mantle duration; no simulation movement or root motion was changed.
