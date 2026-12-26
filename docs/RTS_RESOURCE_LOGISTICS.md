# FRONTLINE Field Logistics — Design Contract

## Core supply loop
1. A Surveyor discovers a finite Alloy field.
2. Select one or more Surveyors and use Gather / Supply Run, then select the field. On desktop, direct contextual assignment is also available.
3. Surveyors travel to the field, load Alloy into a bounded 120-unit cargo hold and update the visible field reserve.
4. A loaded Surveyor automatically returns to the nearest completed friendly Command Hub or Warehouse.
5. The cargo is converted into banked Alloy on arrival. The Surveyor repeats the route while the selected field has stock.

## Economy relationship
- Extractors remain the steady, passive income infrastructure attached to a finite reserve.
- Surveyor runs provide a deliberate, player-directed logistics layer. Both use the same reserve, so over-extraction can exhaust a field sooner.
- Generators provide Energy; Relays provide income and map-control value; Warehouses increase storage by 1,600 for each completed facility.
- A full bank blocks unloading but does not destroy cargo. The Surveyor waits at its drop-off until capacity opens.
- Engineers accelerate nearby construction. Surveyors remain useful for reconnaissance, construction assistance and resource hauling, so the player chooses how to allocate them.

## Feedback requirements
- A supply order has an immediate status message and destination marker.
- Cargo appears in the Surveyor selection summary and as a compact visible crate load.
- The reserve label changes as the field is harvested.
- The main tactical HUD reports active runs, total cargo in transit and the current factory's production progress/ETA/queue length.
- The Operations panel shows a dedicated logistics objective/progress card.

## Save compatibility
Schema 11 stores the Surveyor's gather state, field index, gather timer and cargo amount. Schemas 1–10 continue to load with the default idle gather state and empty cargo. Invalid gather states are normalized to idle.

## Balance starting values
- Cargo capacity: 120 Alloy.
- Collection speed: 18 Alloy per simulation second.
- A completed Command Hub or Warehouse is a valid drop-off.
- Starting Surveyor assignment is attempted only to a currently discovered, non-depleted field. A second Surveyor remains free when available.

These are initial tuning values for repeated playtests, not final balance claims.
