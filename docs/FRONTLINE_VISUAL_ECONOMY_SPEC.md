# FRONTLINE — Visual Scale, Interface and Economy Specification

**Applies to:** Android landscape first, desktop second  
**Reference build:** 1.18.0 / Godot 4.8  
**Status:** Phase 01 design specification; proposed Credits and market systems are not implemented yet.

## 1. What to learn from the visual references

Public Command & Conquer: Generals screenshots show several useful genre conventions:
- A wide aerial view where the base and the surrounding terrain are visible together.
- Buildings with distinct silhouettes and enough spacing to understand the base layout.
- A command area separated from the battlefield, with compact production/building choices.
- A minimap that provides orientation without replacing the main view.
- A visible funds readout, so the player can understand the economic consequence of a purchase.
- Construction progress shown in the world as well as through the interface.

FRONTLINE should modernize these ideas for landscape phones: a clearer map, larger touch targets, less visual clutter, more legible labels and responsive panels. Do not copy the screenshot composition pixel-for-pixel or reuse Generals artwork, models, icons, sound or wording.

Reference galleries reviewed:
- [Gamekult — Command & Conquer: Generals screenshots](https://www.gamekult.com/jeux/command-conquer-generals-3010005813/images.html)
- [CNC Generals World — screenshot gallery](https://www.cncgeneralsworld.com/generals/screenshots)
- [ArabHardware — Generals base screenshot](https://arabhardware.net/storage/uploads/2023-05/646205320000a.zh-widescreen.jpgmain64620532178bd.webp)

## 2. Overall art direction

**Target feel:** bright, premium industrial strategy — monumental infrastructure, warm daylight, readable terrain, clean gold highlights and carefully layered 3D detail.

The whole interface must not be black or near-black. Dark colors are allowed for text, outlines and small contrast surfaces only.

### Starting palette

| Role | Color | Use |
|---|---|---|
| Warm ivory | `#F3EBDD` | Main menu and light panels |
| Pale sand | `#DCC9A7` | Map surfaces and secondary panels |
| Champagne gold | `#C89B45` | Primary action, money and selected premium accents |
| Olive | `#7D8B61` | Environment and friendly status |
| Muted teal | `#42645E` | Secondary navigation and information |
| Deep graphite | `#2E3835` | Text, icon strokes and limited contrast areas |
| Soft white | `#FAF8F2` | Cards and high-contrast text surfaces |

Use gold to guide attention, not to fill every button. Keep body text dark and crisp on light backgrounds. Important states must use shape/icon/text as well as color.

### Typography and icon language

- Use a clear Arabic typeface with a matching Latin family. Candidate families must be checked for redistribution/embedding permissions before bundling.
- Arabic must use true RTL layout, not merely right-aligned LTR controls.
- Use one icon stroke/weight system. Avoid mixing emoji, thin outline icons and unrelated 3D icons in the same command deck.
- Give key numbers (Credits, Alloy, Energy, costs and income rates) a stable width and strong hierarchy.

## 3. Large 3D models and scale rules

The user-facing result should feel substantially larger and more detailed than the current procedural prototype, without turning the battlefield into a cluttered close-up.

### Screen-space targets at default tactical zoom

These are art-direction starting targets. They must be checked against the real camera and tuned after device profiling.

| Asset class | Desired visible height |
|---|---:|
| Command Hub / hero base building | 12–18% of the visible game-view height |
| Major production or logistics building | 9–14% |
| Standard utility building | 6–10% |
| Important ground vehicle / carrier | 4.5–7.5% |
| Small support unit / worker | 2.5–4.5% |
| Distant landmark | 3–8%, depending on silhouette |

- Hero buildings should have a large primary shape, a readable roofline, visible access levels and a few strong architectural details.
- Vehicles should have a distinct outline, cabin/body mass, wheels or tracks where appropriate, clear role-specific accessories and readable movement.
- A selected asset may be framed closer, but the normal game camera remains the standard quality test.
- Keep roads, resource areas and objective approaches open so the larger models do not obscure one another.
- A menu hero view can use a much closer model presentation than the actual match camera.

### Detail and material hierarchy

Build every priority asset in this order:
1. Primary silhouette and proportions.
2. Large structural forms and readable role.
3. Medium details: panels, supports, glass, doors, vents, access frames and surface breaks.
4. Small accents: bolts, trim, warning markings and restrained emissive indicators.
5. Materials, decals, lighting and animation polish.

Use consistent PBR materials: painted metal, bare metal, rubber, concrete, glass and ground surfaces. Keep roughness believable and avoid plastic-looking uniform gloss. Use shared materials/atlases where possible.

### LOD and mobile budget

Initial authoring bands for profiling, not performance guarantees:

| Asset | Close LOD | Gameplay LOD | Distant LOD |
|---|---:|---:|---:|
| Hero vehicle | 18k–32k triangles | 7k–12k | 1.5k–3k |
| Major building | 25k–45k | 8k–15k | 2k–4k |
| Standard building | 12k–25k | 4k–9k | 1k–2.5k |

Use 2K textures selectively for hero assets and 1K/shared atlases for repeated environment pieces as an initial target. Final limits depend on device memory, material count, draw calls, shadows and scene density. Profile the actual Android build before increasing these values.

## 4. Camera, lighting and world composition

- Keep the battlefield broad and legible; use close, standard and far zoom levels with smooth transitions.
- Large buildings must remain recognizable from the standard RTS camera.
- Use warm daylight as the default look, gentle sky fill and clear contact shadows.
- Add atmospheric depth behind distant terrain without washing out objectives or labels.
- Separate the world into foreground roads/terrain detail, mid-ground bases and landmarks, and a distant skyline.
- Use camera framing that shows enough space around a newly placed building to judge its footprint.
- Provide a simple visual cue for selected buildings and a translucent placement preview for the layout editor.

## 5. Match HUD and screen organization

The match screen should preserve the battlefield as the largest region.

- **Top resource rail:** Credits, Alloy, Energy, net income/upkeep and a compact pause control.
- **Main playfield:** broad 3D map and clearly marked neutral objectives.
- **Minimap:** fixed, readable corner panel with a camera-view indicator and clear friendly/objective symbols.
- **Bottom contextual deck:** actions relevant to the selected building, unit or empty selection state.
- **Side information panel:** operation objective, selected item summary or market details; collapsible so it does not permanently cover the map.
- **Transient feedback:** short messages for a completed sale, purchase, deposit, construction start, failed placement and insufficient funds.

On phones, touch targets should remain comfortably tappable and the bottom deck should avoid the system gesture areas. On desktop, preserve hover hints, keyboard shortcuts and mouse navigation.

## 6. Economy model: current system and proposed extension

### Current implementation baseline

The current documented game uses:
- **Alloy:** construction/production material gathered from finite deposits and Surveyor supply runs.
- **Energy:** generated and consumed by the base economy.
- **Relays:** currently contribute to the existing income/objective loop.
- **Upkeep and storage:** net operating values and capacity are part of the current HUD/economy.

The existing project documentation does not describe an independent Credits wallet or a complete buy/sell market. Those are proposed additions, not existing 1.18.0 features.

### Proposed three-part economy

| Value | Meaning | Main purpose |
|---|---|---|
| Credits | The player's in-game cash balance | Market transactions and trade services |
| Alloy | Physical construction material | Buildings, production and infrastructure |
| Energy | Operating resource | Running facilities and selected services |

Credits are fictional, offline game currency only. They are not real money, cannot be purchased with real money and have no cash-out value.

### How the player earns Credits

1. Sell surplus Alloy or Energy bundles at a neutral Trade Exchange.
2. Complete optional delivery contracts and receive a clearly stated contract reward.
3. Maintain access to neutral commercial routes/objectives that grant a small scheduled trade bonus.
4. Receive a visible operation-completion reward where the mission briefing states the amount in advance.

A sale must always produce a visible receipt and an immediate balance update. The player should never have to guess where income came from.

### How the player spends Credits

1. Buy Alloy or Energy supply shipments when local production is not enough.
2. Pay clearly priced optional delivery/storage services.
3. Purchase non-combat logistical convenience options only when their benefits and costs are visible.

The existing building/production costs continue to use Alloy and Energy in the first iteration of the market. Do not add Credits as a hidden third cost to every existing action.

### Initial market price examples

These are balancing placeholders to demonstrate the system, not final values:

| Trade lot | Player sells and receives | Player buys and pays |
|---|---:|---:|
| 100 Alloy | 90 Credits | 140 Credits |
| 100 Energy | 75 Credits | 120 Credits |

Example transaction:
- Balance before sale: 500 Credits.
- Sell 100 Alloy: +90 Credits.
- Balance after sale: 590 Credits.
- Buy 100 Energy: −120 Credits.
- Balance after purchase: 470 Credits.

The difference between buy and sell prices prevents a player from repeatedly buying and reselling the same lot for free profit.

### Price and stock rules

- Every price is shown before the player confirms a transaction.
- The market price may react to local stock and supply, but remains within a clearly bounded range around its baseline (initial proposal: ±20%).
- The buy price must remain higher than the sell price for the same good at the same market state.
- The exchange cannot sell stock it does not have.
- A transaction is atomic: either the full amount is accepted and balances update, or nothing changes.
- Balances and stock cannot become negative.
- The market shows quantity, unit rate, total value, current stock and the expected new balance before confirmation.
- Keep a transaction ledger with time, type, quantity, unit rate, gross change and resulting balance.

### Building layout, moving and salvage

The requested layout editor is inspired by the convenience of a village editor:
- Select a building, move it over a grid, rotate it, inspect the placement preview and confirm.
- Invalid placements show a clear reason and never silently delete or overwrite another structure.
- Completed optional buildings may be recycled for a partial Alloy salvage return (initial proposal: 50% of their original Alloy cost).
- Critical command/mission structures are not eligible for sale.
- Salvage returns material, not Credits, so the trade market remains the only source of cash generated by resource sales.
- The exact refund rules must be shown before confirmation and tested against save/load.

## 7. Economy interface states

The market panel must show:
- Current Credits balance.
- Selected good and available market stock.
- Buy and Sell tabs.
- Quantity control and per-unit price.
- Total proceeds/cost and balance after the transaction.
- Confirm and Cancel actions.
- A receipt/ledger entry after success.

Required edge states:
- Not enough Credits.
- Not enough goods to sell.
- Market stock depleted.
- Quantity exceeds available capacity.
- Market temporarily unavailable.
- Transaction canceled.
- Save/load during or immediately after a transaction.

## 8. Testing targets

### Visual
- Capture the same camera angle at close, standard and far zoom.
- Verify every hero building and vehicle/support machine is recognizable at standard zoom.
- Check silhouettes over bright sand, dark road and green terrain.
- Test the interface at short landscape phone heights and desktop 1080p.
- Check Arabic RTL and English LTR for clipped numbers, overlapping labels and mirrored control order.

### Economy
- Test a short match and a long match with low, normal and abundant resource stock.
- Verify that selling goods adds the stated Credits and removes exactly the sold quantity.
- Verify that buying goods removes the stated Credits and adds exactly the purchased quantity.
- Verify stock limits, price bounds, canceled transactions and save/load persistence.
- Verify that the player cannot profit by buying and immediately reselling the same goods.
- Verify that all receipts match the authoritative simulation values.

## 9. Definition of done

This specification is satisfied only when the implemented build matches the documented screen behavior, market calculations pass automated regression, the visuals pass camera-distance checks, and Android testing is reported with real device evidence.

**Phase 01 note:** This file defines targets. It does not claim that Credits, market transactions, building salvage, a new layout editor or these model budgets are already implemented.
