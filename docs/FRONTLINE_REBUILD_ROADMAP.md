# FRONTLINE — Six-Phase Rebuild Roadmap

**Baseline:** FRONTLINE 1.18.0 · Godot 4.8 · Android landscape + desktop  
**Planning branch:** `rebuild/phase-01-design-foundation`  
**Phase 01 status:** Design foundation documented  
**Phase 02 status:** Identity/menu source implementation complete on `rebuild/phase-02-identity`; automated validation pending  
**Important:** This roadmap describes the intended rebuild. A documented target is not a claim that its feature is already implemented.

## 1. Product direction

FRONTLINE will keep its own near-future industrial identity. The visual ambition is a large, detailed, readable 3D strategy world: broad terrain, substantial base buildings, recognizable vehicles and infrastructure, clear resource feedback, and a polished command interface.

Command & Conquer: Generals is used as a high-level reference for the feeling of scale, aerial readability, base composition, a compact command area, a minimap and visible funds. Clash of Clans' village editor is a reference for the clarity of moving, rotating and reorganizing structures. Neither game's protected art, assets, names, exact screen layouts, maps, sounds or text will be copied.

The game is designed for landscape Android first, while preserving comfortable desktop mouse and keyboard interaction. The overall interface is light and warm rather than a black full-screen theme.

## 2. Current baseline audit

The 1.18.0 project already has:
- A live 3D opening/menu sequence, local commander profile, Continue/New Operation flow, settings and Arabic/English UI.
- Five theatres and five operations.
- A two-resource economy: Alloy and Energy; finite deposits; Extractors; Surveyor supply runs; Relay-linked income; upkeep; and expandable storage.
- Contextual command panels and an isolated guided training scenario.
- Procedural 3D buildings, terrain dressing and vehicle models, plus synthesized menu and interface audio.

Known gaps relevant to this rebuild:
- The current economy does not document a separate Credits wallet or an actual market with buy/sell transactions. Those are new proposed systems.
- The current project has no documented full base-layout editor comparable to the requested move/rotate/reorganize experience.
- Much of the current 3D art is procedural. It should not be advertised as finished AAA-quality bespoke art.
- Some existing modular model assets still need their original source and redistribution rights confirmed.
- The central gameplay runtime remains large and should be separated gradually into clearer systems; avoid a risky all-at-once rewrite.
- Physical Android touch, sustained frame rate, heat and memory still require device verification.

The published 1.18.0 release remains the known stable baseline. This planning phase does not change its APK or claim that a new game build has been produced.

## 3. Six phases

### Phase 01 — Product, visual and systems foundation
**Deliverables**
- This roadmap, the visual/economy specification and the screen-flow specification.
- A reference interpretation for Generals-style scale and readable RTS composition.
- Original palette, typography, model-scale tiers, camera and asset-quality gates.
- An explicit economy contract covering Credits, Alloy, Energy, market buying/selling, building salvage and transaction feedback.
- Screen hierarchy, architecture boundaries, risks and measurable acceptance criteria.

**Exit gate:** The design documents agree with one another; current features and future proposals are clearly distinguished; no runtime behavior is claimed as implemented.

### Phase 02 — Identity and player journey
**Implemented in the current development branch; CI validation and visual review remain pending**
- Refine the original FRONTLINE emblem and launcher icon for clear recognition at small sizes.
- Create the opening animation: a constellation of moving points forms an F, resolves into an original tracked industrial-carrier emblem, then reveals the gold FRONTLINE title.
- Build a polished first-launch screen with Continue only when a save exists, New Operation as the clear primary action, and compact Training, Settings and Exit choices.
- Add the illustrated guide/commander character and a bright, live 3D background scene.
- Finish the deployment flow, language handling, and responsive Arabic RTL / English LTR behavior.

**Exit gate:** Every opening/menu route works; Continue has correct empty-save behavior; splash can finish or be skipped safely; menu text and actions remain readable on phone and desktop. Automated checks must pass before this phase is marked complete.

### Phase 03 — Field camera and command experience
**Planned work**
- Rework camera framing, zoom bounds, touch gestures and desktop input.
- Make selecting, deselecting, moving the camera and opening contextual panels distinct actions.
- Improve minimap readability, objective markers, selection feedback, status messages and command-deck spacing.
- Keep the map itself visually dominant and avoid covering it with persistent menus.

**Exit gate:** Touch and mouse input pass repeatable interaction tests; no command is issued accidentally by a camera gesture; map and objective markers remain readable at all supported zoom levels.

### Phase 04 — Base editing, production and economy
**Planned work**
- Add a dedicated layout-edit mode for moving, rotating, snapping and reorganizing eligible buildings on a grid.
- Add valid-placement previews, blocked-area feedback, cancel/confirm behavior and save-safe layout changes.
- Preserve Alloy and Energy as material/operating resources, then add a separate in-game Credits wallet and a neutral trade exchange.
- Implement transparent buy/sell quotes, stock-aware prices, delivery contracts, a transaction ledger and clear income/spend notifications.
- Add carefully tested building salvage rules and production-cost feedback.

**Exit gate:** No transaction can create negative balances or duplicate resources; every price is visible before confirmation; saving/loading preserves the economy and layout; market and building-editor tests pass.

### Phase 05 — 3D art, environment and audio
**Planned work**
- Replace priority placeholders with original, licensed, production-ready models.
- Build large, layered buildings and readable vehicle/support-machine silhouettes using consistent materials and surface detail.
- Add close/gameplay/distant LODs, shared material atlases, environmental dressing, lighting and restrained atmospheric effects.
- Improve original interface, ambient and construction feedback audio.
- Profile representative scenes before increasing model density or shadow complexity.

**Exit gate:** Priority assets pass silhouette, material, camera-distance, provenance and performance reviews. No asset is called AAA or device-ready without supporting evidence.

### Phase 06 — Training, progression and release
**Planned work**
- Expand the guided training path for camera, selection, construction, logistics, market transactions and base editing.
- Complete operation progression, local saves, results summaries, accessibility and language coverage.
- Run automated regression, Android export checks, and hands-on device tests.
- Produce a release candidate only after user review and the final acceptance checklist.

**Exit gate:** Full regression suite passes; Android package validates; touch/performance/device results are reported honestly; known limitations are listed with the release.

## 4. Production rules

1. **Large forms first:** map composition and building silhouettes come before small surface decoration.
2. **Readable at gameplay zoom:** details that disappear at normal camera distance do not justify extra mobile cost.
3. **Original identity:** references inform design principles only; all FRONTLINE artwork, text, names and layout decisions remain original.
4. **License before import:** record source, author, license and redistribution terms before adding any third-party asset.
5. **One feature slice at a time:** implement, test, review and then continue to the next slice.
6. **No unsupported quality claims:** screenshots, device measurements and asset provenance are required for performance or quality claims.
7. **Fictional and abstract presentation:** keep gameplay presentation stylized and non-graphic; avoid real-world operational or weapon detail.

## 5. Phase 01 acceptance checklist

- [x] Confirmed repository baseline and preserved the published 1.18.0 release.
- [x] Audited existing art, UI, economy and production documents.
- [x] Reviewed public Generals screenshots as visual references.
- [x] Defined the light industrial palette and large-model readability targets.
- [x] Specified the proposed Credits market separately from the existing Alloy/Energy economy.
- [x] Specified the screen flow and six-phase implementation order.
- [x] Recorded asset-license, performance and architecture risks.
- [ ] Runtime implementation and in-device testing — intentionally reserved for later phases.

**Phase 01 is a documentation/design milestone.** It does not replace scripts, import new models, change gameplay values or publish a new APK. Phase 02 begins only after the user reviews this foundation.
