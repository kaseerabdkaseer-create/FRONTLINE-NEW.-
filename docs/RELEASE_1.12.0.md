# FRONTLINE 1.12.0 — Cinematic Command and Field Operations

## Cinematic first launch
- Rebuilt the splash into an original tactical command-card sequence over the live 3D battlefield.
- Added a timed logo/title reveal, radar sweep, scanline and reticle treatment, staged system readouts, animated progress and a skip action.
- Added an opening camera push-in that settles into the menu's slow battlefield drift.
- Preserved landscape-first responsive sizing and Arabic/English localization.

## Command and production
- General rank 2 unlocks one doctrine-specific Command Power:
  - Atlas Logistics: a resource airlift with a small bonus for each completed Warehouse.
  - Northwatch Recon: an extended 18-second map-information sweep.
  - Bastion Engineering: a 22-second fabrication surge that accelerates building and production.
- Command Powers consume one Command Point and share a 90-second recharge.
- Nearby Surveyors now provide a smaller construction-assist bonus; Engineers remain the stronger specialist builder.
- Selecting a Workshop or Hangar routes the next unit order into that facility's own queue. Without a selected factory, orders use the least-loaded matching queue.
- Save schema 10 preserves command-power recharge and active fabrication time while remaining compatible with earlier saves.

## World and model presentation
- Expanded the procedural terrain shader with more varied erosion, mineral flecks, surface wear and fine breakup.
- Added deterministic MultiMesh batches for weathered stone chips and road scuffs to control draw-call growth.
- Added instanced tread-link fasteners and small structural foundation details.

## Validation boundary
The Android build is a debug-signed direct-install handoff for testing, not a Play Store-signed package. CI validates import, the RTS integration suite, main-scene startup and APK export. Touch precision, long-session frame pacing, memory and thermal behaviour still require physical-device testing.
