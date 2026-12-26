# FRONTLINE — Screen Flow and Information Architecture

**Status:** Phase 01 design foundation  
**Targets:** Android landscape first · Desktop landscape · Arabic RTL + English LTR

## 1. Player journey

```text
Animated FRONTLINE Splash
          |
          v
First Launch / Local Commander Profile
          |
          v
Main Menu
  |       |       |
  |       |       +--> Settings / Language / Audio / Display / Controls
  |       +----------> Field Manual / Training
  +------------------> Continue (only when a valid local save exists)
          |
          v
New Operation
          |
          v
Choose Theatre / Region
          |
          v
Choose Command Profile
          |
          v
Operation Briefing / Map / Difficulty
          |
          v
Loading / Deployment
          |
          v
Live Match
  |       |        |          |
  |       |        |          +--> Market / Trade Exchange
  |       |        +-------------> Base Layout Editor
  |       +----------------------> Operations / General / Field Manual
  +------------------------------> Pause / Save / Settings
          |
          v
Results / Rewards / Continue or Return to Menu
```

## 2. Animated opening

The opening should be short, polished and skippable:
1. A small field of light points appears on a warm neutral background.
2. The points rotate and connect to form an original capital F.
3. The F resolves into a simple tracked industrial-carrier emblem, designed as a logo silhouette rather than a detailed vehicle render.
4. A controlled gold light sweep reveals the FRONTLINE title.
5. The menu background fades in and the primary action receives focus.

Do not force a long splash on every return to the menu. A first boot may show the full sequence; subsequent entry may use a shorter transition.

## 3. Main menu

Primary action: **New Operation**.  
Secondary action: **Continue**, shown only when a valid save exists.  
Other choices: Training, Field Manual, Settings and Exit.

Design rules:
- Use a bright industrial scene with warm sunlight and a live camera drift.
- Keep the logo and title prominent but not oversized.
- Include an illustrated guide/commander character as a supporting element, not as a full-screen blocker.
- Use gold for the primary action, ivory panels and olive/teal supporting accents.
- Do not require an online account for the local preview.

## 4. Deployment flow

One decision per step:
1. **Theatre:** select the region/map and view a small preview.
2. **Command profile:** select the fictional command identity and its clearly explained economic/utility flavor.
3. **Operation briefing:** objective, estimated duration, starting resources, map conditions and difficulty.
4. **Deploy:** explicit confirmation before loading the match.

Show what changes when the player changes an option. Avoid hidden costs or unexplained modifiers.

## 5. Match screen layout

| Region | Purpose |
|---|---|
| Top rail | Credits, Alloy, Energy, net income/upkeep, pause |
| Main center | Large 3D battlefield, base, terrain and neutral objectives |
| Lower-left | Minimap and camera-view indicator |
| Bottom deck | Contextual actions for the current selection |
| Side drawer | Operation objective, selected-item details, economy summary or market |
| Center notices | Short purchase, sale, build, placement and objective feedback |

The main battlefield should occupy most of the usable screen. Panels are collapsible. No persistent panel should obscure the center of the playfield.

## 6. Contextual command deck

The bottom deck changes according to context:
- Nothing selected: Operations, General and a small set of global shortcuts.
- A construction/logistics object selected: its relevant building, supply or maintenance actions.
- A production facility selected: the items that facility can produce, their cost and progress.
- A building selected in layout mode: Move, Rotate, Confirm, Cancel and eligible Recycle.
- A market terminal selected: Open Exchange and show available trade stock.

Every action must show its cost before committing and return clear success/failure feedback.

## 7. Base layout editor

The editor is a separate, deliberate mode:
1. Enter Layout Mode.
2. Select an eligible completed building.
3. Move the placement ghost over the grid.
4. Rotate in clear fixed steps.
5. Show valid/invalid status with both color and icon/text.
6. Confirm or cancel.
7. Optionally select Recycle for eligible structures and review the exact salvage return before confirming.

Do not allow moving a building while another transaction or save operation is halfway complete. Preserve the previous layout if the player exits or cancels.

## 8. Market / Trade Exchange

The exchange is a distinct screen or side drawer, not a popup that blocks the whole match.

It contains:
- Credits balance at the top.
- Buy / Sell tabs.
- Alloy / Energy selection.
- Market stock and unit price.
- Quantity selection.
- Total Credits received/paid.
- Projected balance after the trade.
- Confirm / Cancel.
- Recent transaction ledger.

After a sale, show a clear positive Credits receipt. After a purchase, show the cost and the quantity added. Never imply that a real-money payment occurred.

## 9. Pause, saving and results

Pause page:
- Resume.
- Save / Load where supported.
- Settings.
- Field Manual.
- Return to Menu with a confirmation when unsaved progress could be lost.

Results page:
- Outcome and operation name.
- Objective summary.
- Credits earned from contracts/sales rewards, if applicable.
- Alloy and Energy summary.
- Major construction/logistics milestones.
- Continue / New Operation / Main Menu.

## 10. Localization and responsive behavior

- Arabic layout uses true right-to-left flow, mirrored navigation where appropriate and correct number alignment.
- English remains left-to-right.
- Keep resource icons and numeric values adjacent in both languages.
- Use scalable containers; no key button or currency amount may be cut off on a short landscape phone.
- On desktop, preserve keyboard focus and hover descriptions; do not make a mouse-only control essential to the Android experience.
- Touch controls must avoid the operating system gesture edges.

## 11. Screen-flow acceptance checks

- Continue is hidden when there is no valid local save.
- Every deployment step can go back without losing unrelated settings.
- Loading can only begin after a valid operation selection.
- Market and layout editor can be opened and closed without corrupting the selected operation.
- Every purchase/sale presents a confirmable total and resulting balance.
- Pause/resume, save/load and result navigation preserve state.
- All screens are readable in Arabic RTL and English LTR at phone and desktop landscape sizes.
