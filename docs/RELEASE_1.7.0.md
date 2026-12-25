# FRONTLINE 1.7.0 — Content and economy update

## What changed

- Four operations are available. The new Frontier Hold operation is configured for an 18-minute match with larger starting reserves and a 90-second Relay hold requirement.
- Relay Belt, Blackout Protocol and Supply Line have longer match windows and longer capture requirements. Relay-based victory is gated until the five-minute opening phase has elapsed. Destroying the rival Command Hub remains an alternate victory condition.
- Four supported theatres are shown in deployment: Relay Plateau, Frostline, Redstone and Greenbelt. The unsupported Harbor District and Pine Valley entries were removed rather than silently falling back to the default map.
- Relay and resource-deposit positions are data-driven and differ by map.
- Greenbelt adds dense peripheral forest groves, a winding river, two distant service bridges, rock shelves and instanced foliage.
- Atlas, Northwatch and Bastion use distinct team accent colours on trim/signal materials.
- Units and facilities consume in-game Energy upkeep. The HUD shows net Energy income and the upkeep component. Resource storage caps are raised to allow longer matches and larger economies.
- Smoke tests were extended for the new mission, four-map catalog, instanced scenery and upkeep accounting.

## Asset and audio policy

This milestone adds original procedural scenery and materials, not a bulk third-party pack. Existing repository GLB files were not re-licensed by this change; verify their original source licences before redistributing them.

Menu ambience, UI tones and vehicle cues continue to use original synthesized game audio. No real-world weapon recordings are included or claimed.

## Verification status

GitHub Actions is configured to run the Godot 4.8 import, RTS system integration test, main-scene startup smoke test and Android ARM64 debug export. A successful export is not a substitute for testing on a physical Android device.

The APK is a debug-signed direct-install build, not a Play Store-signed release. Touch feel, sustained frame pacing, memory use, heat and balance still require real-device playtesting.
