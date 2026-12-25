---
name: frontline-mobile-ui-ux
description: "Touch-first HUD, menu, map and command-panel design for FRONTLINE on Android and desktop."
---

# FRONTLINE Mobile UI and UX

## Interaction principles
- Touch is a first-class input path, not a scaled mouse interface.
- Use generous hit areas, clear pressed/selected/disabled states and short labels.
- Keep map visibility and the primary objective available while commands are being issued.
- Do not make color the only ownership cue; combine it with text, icons, shape or progress.
- Avoid accidental orders when a user scrolls a panel or touches a button.
- Desktop selection and hotkeys must remain usable when mobile controls are added.

## Layout
- Use anchors and containers instead of fixed offsets where content can vary.
- Use scroll containers for content that can exceed the available landscape height.
- Recalculate centered panels when the viewport changes.
- Keep the HUD hierarchy stable: resources/objective, battlefield/minimap, selection, then command tabs.
- Prefer compact summaries; put secondary details in a dedicated tab rather than filling the battlefield.

## Feedback and accessibility
- Confirm commands with concise status text and a visible state change.
- Use readable font sizes at native phone viewing distance.
- Use high-contrast text against opaque panels.
- Keep touch targets comfortably sized and leave room around screen edges.
- Ensure mute, pause, save/load and exit/resume states are explicit.

## Verification
- Check 16:9 desktop and at least one narrower landscape aspect ratio.
- Inspect menu, manual, pause overlay, bottom tabs and end state.
- Test touch scrolling and camera gestures separately.
- A passing headless test does not prove that controls feel right on a phone.
