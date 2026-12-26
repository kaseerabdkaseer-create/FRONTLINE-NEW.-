# FRONTLINE asset sources and licence register

Last reviewed: 26 December 2026  
Scope: the assets and runtime-authored environment content included in FRONTLINE 1.29.0.

## Kenney — City Kit (Suburban)

- Source: https://kenney-assets.itch.io/city-kit-suburban
- Licence stated by the publisher: Creative Commons CC0 1.0 Universal.
- Included project paths: `assets/environment/city/` (the `building-type-*.glb`, `house-*.glb`, `tower-*.glb`, `tree-*.glb` and the matching `Textures/colormap.png` atlas).
- CC0 permits use, adaptation and redistribution without requiring attribution. FRONTLINE credits Kenney here as a courtesy.

## Quaternius — Ultimate Nature Pack

- Source: https://quaternius.com/packs/ultimatenature.html
- Licence stated by the publisher: CC0.
- Included project paths: `assets/environment/nature/` (bush, dead-tree, fern, grass, pine and tree GLB assets).
- The publisher's FAQ confirms that the pack licence is stated on the pack page and included with the downloaded kit. FRONTLINE credits Quaternius here as a courtesy.

## Project-authored and reassembled content

The following content is authored or assembled inside FRONTLINE's repository:
- map layouts, resource/Relay coordinates, deployment descriptions and mission configuration;
- procedural terrain dressing, Greenbelt river/bridge scenery, instanced foliage, industrial landmarks and gameplay structures;
- the terrain shader, material configuration, HUD, icons, menus, and the synthesized interface/ambience cues.

The `assets/environment/modular/` GLB variants and atlas are stored as project modular exports. Their original source package was not independently verified in this register; do not redistribute those files as a standalone asset pack until the source archive and included licence are matched.

## Audio and recordings

The menu tones, ambience beds and vehicle-presence cues in this build are synthesized in-project. This register does not claim that they are field recordings or recordings of real equipment. No third-party sound library is redistributed by this release.

## Skill and code references

The project-local skills in `.agents/skills/` include upstream skill material. Their source repositories and licence notices are recorded under `.agents/skills/THIRD_PARTY_LICENSES/`. The skill packs are development references, not runtime game assets.

## Release checklist

Before adding any new external asset pack:
1. Record the publisher and exact pack URL.
2. Copy the licence text from the source archive into the project licence register.
3. Keep the original attribution/notice file when the licence requires it.
4. Check whether the asset is permitted in a redistributed Android game package.
5. Check texture size, import compression, mipmaps, draw calls and memory on a target Android device.


## FRONTLINE original identity refresh — 26 December 2026

- `assets/branding/frontline_icon.png` and `assets/branding/frontline_adaptive_background.png` (the icon PNG is also used as the adaptive foreground) are original project-authored raster game artwork for the warm ivory, gold and petrol FRONTLINE identity.
- `assets/branding/frontline_guide_character.jpg` is an original AI-generated character illustration created specifically for the FRONTLINE field-guide role on 26 December 2026. The source was generated for this project and composited onto the matching warm ivory menu background for a compact, transparent-looking presentation. It is not a third-party game character or an asset copied from another title.
- The guide art is a menu illustration only. It does not imply a rendered in-game NPC, voice actor or animated character system.
- The animation of the F-to-carrier mark is drawn by the project's own Godot script; it does not redistribute footage or art from Command & Conquer: Generals.


## Phase 05 additions — 26 December 2026

- The Monumental Cooling Exchange and Terraced Signal Spire are original procedural Godot models authored in `scripts/world_art_upgrade.gd`; their geometry is generated in project code and uses shared primitive meshes.
- The warmer terrain, fog and lighting palette, environmental dressing, minimap palette and Operations cards are original in-project presentation work.
- The construction-start sound is a short synthesized in-project tone created by `scripts/frontline_audio_manager.gd`; it is not a field recording or third-party audio sample.
- No new third-party runtime asset pack was added in Phase 05. Existing CC0 City Kit and Ultimate Nature content retain their recorded source and licence terms above.


## Raster icon and splash art refresh — 26 December 2026

- The active application/launcher icon is `assets/branding/frontline_icon.png`, a project-specific raster game-art image (PNG).
- Android adaptive icon layers are raster PNG files: `frontline_icon.png` as the adaptive foreground and `frontline_adaptive_background.png` as the adaptive background.
- The native Android splash and the in-game cinematic opening use raster image assets; the in-game background is `frontline_splash_background.jpg` and the emblem is the PNG launcher art.
- The previous SVG branding files are legacy source assets only and are no longer referenced by the application icon, Android launcher preset or splash scene.


## FRONTLINE 1.29.0 additions

- assets/branding/frontline_splash_transparent.png is a project-generated 432×432 transparent PNG used only for the Android system splash icon; the actual launcher icon files remain unchanged.
- shaders/contact_shadow.gdshader is project-authored shader code used for batched soft contact shading under game objects.
- The Trade Exchange model, shared facility foundation details, UI guide, dismantle feedback and training speech-bubble layout are project-authored.
