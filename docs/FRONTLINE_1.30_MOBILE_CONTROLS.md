# FRONTLINE 1.30.0 — Mobile Field Controls

**Engine:** Godot 4.8  
**Platforms:** Android landscape + desktop  
**Status:** Implemented on `feature/mobile-control-system-1-30`; automated validation runs in the pull-request workflow. Physical-device acceptance remains outstanding.

## Player controls

### Selection and camera modes

- **CAMERA** is the navigation mode. One-finger battlefield drag pans the camera.
- **SELECT** is a persistent selection mode. A one-finger drag immediately displays the blue selection marquee; a tap on a friendly unit still selects it.
- The existing long-press-then-drag selection gesture remains available as a fallback while CAMERA mode is active.
- Two-finger pan and pinch-to-zoom continue to work in either mode.
- Returning to CAMERA clears pending map-target modes so a previous order cannot capture the next battlefield tap.

### Direct command actions

- **ALL UNITS** selects all available friendly units without requiring a current selection.
- **ATTACK** arms an explicit target-selection state. The player taps a visible rival unit or structure; a tap on open ground does not become an accidental movement order.
- **ATTACK-MOVE**, **STOP**, **HOLD**, **RETURN TO BASE** and **CLEAR** continue to use the existing order handlers.
- Unit and structure selection still opens the existing contextual command page, so production, repair, rally, upgrade and dismantle actions remain attached to their current gameplay systems.

### Four mobile control groups

- Four numbered slots are always available in compact/mobile landscape.
- Each slot shows the number of live friendly units currently stored in it.
- Tap a slot to recall that group.
- Select a squad, tap **SAVE**, then tap a numbered slot to store or overwrite that group.
- Group membership continues to use the existing save/load persistence implementation and the desktop Ctrl+1–4 / 1–4 shortcuts remain unchanged.

## Input arbitration

- HUD controls and panels keep priority over battlefield gestures.
- SELECT mode changes drag selection only; a single tap on a friendly unit still selects it, and a single tap on open ground with a squad selected still issues MOVE.
- ATTACK mode suppresses ground movement while a target is being chosen.
- Switching back to CAMERA cancels pending attack, attack-move, rally and resource-target actions.
- Group buttons do not consume battlefield touches because they are normal UI buttons.

## Automated acceptance coverage

The Godot integration suite checks:
- mobile control row and four group slots are present;
- compact landscape reveals mobile controls while wide desktop layout keeps the mobile-only rows hidden;
- Selection and Camera buttons reflect the active mode;
- Attack visibly arms target selection and Camera cancels it;
- Save followed by a group slot stores the selected squad;
- each group slot updates its live unit count;
- tapping a numbered group recalls its stored units;
- existing group persistence tests continue to pass.

The Android pull-request workflow imports the project, executes the full RTS integration suite, starts the main scene headlessly and exports a debug APK artifact. It publishes a named release only after a push to `main`.

## Manual device pass still required

Automated tests do not establish physical touch ergonomics. Before public release, test on at least one Android phone in landscape:
- one-finger pan in CAMERA mode and direct marquee in SELECT mode;
- two-finger pinch and pan, including gestures near screen edges;
- Arabic RTL and English LTR placement;
- tapping Attack and then a rival target versus open ground;
- saving and recalling all four groups;
- readability, actual touch reach, frame rate and device thermals.

Weather, team flags and match-team presets remain a separate battle-setup follow-up. They are intentionally not bundled into this control pass.
