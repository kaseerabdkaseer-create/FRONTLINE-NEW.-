# FRONTLINE — RTS Controls, General Progression and Tactical AI

## Desktop command model

| Input | Result |
|---|---|
| Left-click friendly unit | Select one unit |
| Double-click friendly unit | Select all friendly units of that type |
| Left-drag | Blue selection marquee; select units inside |
| Shift + click or drag | Add/toggle units without clearing the current selection |
| Right-click open terrain | Move the current squad to the destination |
| Right-click visible rival unit | Issue the existing Attack order |
| Right-click visible rival structure | Issue the existing Structure Attack order |
| Right-click damaged friendly structure with Engineers selected | Issue Repair |
| Right-drag | Pan camera |
| Mouse wheel | Zoom |
| Q | Select visible combat units |
| E | Select visible units of the selected type |
| H | Center camera on own Command Hub |
| Ctrl+1–4 / 1–4 | Store / recall one of four control groups |
| Escape | Pause or resume |

A right-click is interpreted as a command when released without a pan gesture. Right-drag remains a camera pan. The selection box and unit rings use blue feedback.

## Android command model

Tap a friendly unit to select it. Tap open ground to move the selected squad; tap a visible rival contact to issue the matching in-game order. Double-tap selects same-type friendly units visible on screen. CAMERA mode keeps one-finger drag assigned to camera panning; SELECT mode makes a one-finger drag draw the blue selection marquee immediately, while single taps still select units. The legacy 280 ms long-press selection gesture remains available as a fallback. Two-finger pinch pans and zooms in either mode. Tap the minimap to move the camera, and use its viewport frame to read the current view. The compact mobile strip always exposes All Units, the Selection/Camera mode switch, and four control-group slots. Each slot displays its live unit count; tap a slot to recall it, or press SAVE then a numbered slot to overwrite that group. With units selected, the command strip provides Attack, Attack-Move, Stop, Hold, Return to Base and Clear. Attack explicitly arms target selection: tap a visible rival unit or structure; tapping open ground will not issue an unintended move order. UI controls take precedence over battlefield input.

## Formations

LINE, COLUMN and WEDGE offsets are oriented relative to the squad's travel direction. A temporary blue marker confirms the commanded destination. Formations now feed obstacle-aware A* routing and light local separation. They are still destination patterns rather than full collision-safe formations or complete 3D crowd navigation.

## General

The General begins at rank 1 and can be promoted twice.

| Feature | Rule |
|---|---|
| Rank 1 → 2 | 280 Alloy + 160 Energy |
| Rank 2 → 3 | 420 Alloy + 260 Energy |
| Passive effect | +10% production speed per rank above 1 |
| Command Point cap | Starts at 3; increases by 1 per promotion |
| Relay reward | +1 Command Point the first time each distinct Relay is secured by the player |
| Supply Convoy | Costs 1 Command Point; grants 150 Alloy + 100 Energy |

The system deliberately keeps the General's first abilities small and legible. More distinct active abilities and deeper balance belong to the next gameplay iteration.

## Localization

English and Arabic are available in the deployment screen and General page. The selected language is stored locally. Arabic switches the interface roots to right-to-left layout; English uses left-to-right layout. The core deployment/manual interface, tabs, unit and structure names, order feedback, General page, pause help, Operations, relay ownership and minimap are localized. A few rare system-error messages and final end-state copy may still need localization.

## Save compatibility

Save schema version 6 stores General rank, Command Points, capacity and the history of one-time Relay rewards in addition to the prior local operation state. Older supported saves load with default General progression values.


## Rival tactical director

Rival units are assigned stable Relay objectives using unit roles and current map state. The director evaluates ownership, travel distance, existing squad assignments, friendly presence and visible player pressure. It keeps capture orders active while a site is neutral or player-held. When a site is safely owned by the rival, surplus capture units redeploy and one selected guard remains. Visible pressure retains defenders at the threatened point. Production adaptation still uses only the player composition visible to the rival.
