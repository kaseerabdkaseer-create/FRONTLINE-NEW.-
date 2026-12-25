---
name: frontline-rts-controls
description: "Design, implement and test the classic RTS command loop in FRONTLINE: select units, box-select squads, issue movement and attack orders, and preserve Android touch parity."
---

# FRONTLINE RTS Controls

## Player intent
- Left click selects one friendly unit.
- Left drag creates a visible blue selection marquee and selects every friendly unit inside it.
- Shift-click and Shift-drag add or toggle friendly units without discarding the current selection.
- Double-click selects all friendly units of the same type.
- Right click on open ground sends the selected group to that destination.
- Right click on a visible rival unit or structure uses the relevant in-game attack order.
- Right click on a damaged friendly structure with Engineers selected sends a repair order.
- Right drag pans the camera; mouse wheel zooms.
- Ctrl+1–4 stores control groups; 1–4 recalls them.

## Order contract
A command must update each unit's authoritative order state, clear conflicting targets, set a valid destination and produce visible feedback. Keep MOVE, ATTACK, ATTACK-MOVE, HOLD, REPAIR and STOP distinct. Apply formation offsets relative to the direction of travel rather than fixed world axes.

## Input arbitration
- UI controls receive their own clicks; battlefield input must not steal them.
- Distinguish a right-click command from a right-drag camera gesture with a movement threshold.
- Keep Android tap-to-select and tap-to-command separate: tapping a friendly unit selects it; tapping a point after selection issues the move order; tapping an opponent can issue the existing game attack order.
- Preserve one-finger camera pan and two-finger pinch/pan.
- Avoid treating drag selection as a click after release.

## Feedback
Use a blue translucent box while selecting, blue unit selection rings, temporary order markers and concise status feedback. Never depend on color alone for ownership.

## Verification
Test click, drag, Shift-click, Shift-drag, double-click, right-click ground, right-click units, right-click buildings, right-drag pan, wheel zoom, mobile tap, mobile pan and pinch. Test with UI panels open and with empty selection. A headless test cannot prove that the gestures feel correct on a physical phone.
