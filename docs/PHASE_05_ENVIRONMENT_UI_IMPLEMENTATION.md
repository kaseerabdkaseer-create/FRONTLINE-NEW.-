# FRONTLINE 1.22.0 — Phase 05 implementation notes

**Engine:** Godot 4.8  
**Targets:** Android landscape and desktop  
**Work branch:** `rebuild/phase-05-world-and-ui`  
**Status:** Source implementation prepared; automated Godot/Android checks are the release gate. Physical-device review remains separate.

## Visual identity and HUD

- Replaced the near-black lower Command Deck with warm ivory, pale selection/action surfaces, a subtle gold border and deep petrol action buttons with light text.
- Applied readable ink/green text to the selection, command context, General and Market sections.
- Reworked the Operations cards and progress tracks to sit on light surfaces; removed a duplicated Logistics progress card.
- Lifted the tactical minimap to a sage/olive field with a gold outline and mid-tone fog-of-war cells.
- Kept the upper status strip in a medium petrol tone rather than black, while the objective banner uses a light paper surface.
- Maintained the original warm ivory splash and home-screen treatment.

## raster PNG branding

- `project.godot` continues to point to `res://assets/branding/frontline_icon.svg`.
- Android adaptive icon foreground/background/monochrome files remain raster PNG.
- The splash screen loads `frontline_icon.svg` into `FrontlineSplashEmblem`; no CFG file is used as artwork.
- `PROFILE_PATH` and audio settings CFG files are only local text configuration, not logos, icons or splash images.

## 3D environment and performance

- Shifted the default Relay Plateau to warm daylight with stronger ambient fill, a softer atmospheric haze and lighter mineral material values. Distinct alternate-biome palettes are preserved.
- Brightened the weathered rock, concrete, service metal and amber-detail ranges in the procedural terrain dressing.
- Added two original large landmarks outside the central playable lanes: Monumental Cooling Exchange and Terraced Signal Spire.
- Reused repeated primitive geometry through a per-instance mesh cache and disabled shadow casting on the fine landmark details to reduce avoidable mobile rendering cost.
- The additions are procedural project-authored meshes; no unverified third-party model or audio pack was introduced.

## Audio and continuity

- Added a soft, synthesized construction-start cue to the existing original audio director.
- Construction feedback is played when a building placement is accepted; the existing completion and production cues remain.
- Fixed Continue availability to recognize save schema 12, matching the latest save migration.

## Validation and known limits

The automated test suite is extended to check the raster PNG splash texture path, 1.22.0 project version, light lower deck surfaces, contrasting action buttons, Operations card tone, the two landmark nodes, daytime ambient fill and the construction-start audio cue.

Passing CI verifies import, parsing and automated logic only. It does not replace physical Android testing for touch ergonomics, sustained frame rate, temperature, memory use or device-specific visual review. The procedural landmarks are original mid-poly scene assets, not a claim of final AAA art or universal device performance.
