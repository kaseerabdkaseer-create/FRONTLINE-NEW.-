# FRONTLINE 1.17.0 — Lighting, Interface and Performance Polish

## Lighting and visual presentation
- Reworked the daylight rig with a warmer directional sun, restrained cool fill, more natural shadow direction and controlled ambient balance.
- Added three quality-specific sun-shadow profiles: Low disables real-time sun shadows, Medium uses two cascades, and High uses four cascades with a longer range.
- Added subtle Filmic color grading and more controlled atmospheric depth so structures and field units retain contrast.
- Improved the 3D facility-preview lighting without changing the stable logical roots used by selection, health, pathfinding or saves.

## Runtime and CPU/GPU care
- Disabled shadow casting on the batched stone chips and road-wear marks, which are surface detail rather than meaningful silhouette casters.
- Disabled shadows for small terrain rocks while retaining larger scene forms.
- Kept the distant forest batches shadow-free; they remain visible as environmental silhouettes without multiplying the sun-shadow pass.
- Kept the Compatibility renderer and avoided Forward+-only post-processing.
- The splash screen's fine grid uses fewer draw commands, and its sound cue is generated once and reused instead of rebuilding audio data on launch.

## Interface and audio
- Added consistent soft panel elevation and clearer borders to the home, deployment and settings surfaces.
- Added explicit hover, pressed and keyboard/gamepad focus states to key menu and command buttons.
- Refined splash title scale and retained the animated radar-led opening.
- Replaced the simple splash tone sequence with an original layered synthesized brand sting, built in memory and routed through the existing UI audio bus.

## Verification and limitations
- CI must pass Godot 4.8 import, RTS integration tests, main-scene startup smoke checks and Android APK export before this release is considered build-verified.
- CI checks verify settings and behavior, but cannot prove real phone CPU/GPU frame times, temperature, input feel, speaker balance or visual quality.
- The APK remains debug-signed for direct testing; it is not a Play Store production-signed package.
- Physical Android device testing is still required.
