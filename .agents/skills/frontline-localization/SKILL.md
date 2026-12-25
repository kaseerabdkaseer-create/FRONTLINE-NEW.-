---
name: frontline-localization
description: "Maintain FRONTLINE English and Arabic text, persistence, RTL/LTR direction, control labels and mobile-safe translated layouts."
---

# FRONTLINE Localization

## Language model
- English and Arabic are the supported first languages.
- UI text is looked up through the FrontlineLocale autoload using stable keys, not duplicated literals in each scene.
- The selected language persists in the local display settings.
- Locale changes must update visible controls immediately.

## Arabic layout
- Set UI roots to RTL for Arabic and LTR for English.
- Keep numerical values, unit identifiers and short technical terms legible inside mixed-direction labels.
- Use containers and ScrollContainers so longer Arabic labels do not overflow short landscape displays.
- Never translate keys, internal unit IDs, save properties or code identifiers.

## Implementation rules
- Keep the same key in both language dictionaries.
- Use format placeholders consistently; translation strings must preserve the correct number and order of placeholders.
- Add new labels and buttons through translation keys and attach their key metadata so an active language change updates them.
- Give user-facing status messages and field help translations as the localization layer expands.
- Preserve the fallback language for missing optional values, but tests must catch missing core menu and command labels.

## Verification
Switch languages from the deployment menu and from the General page. Check menu, manual, HUD, tabs, command buttons, minimap, Operations, General, pause panel and end-state overlays. Verify restart and save/load retain the language preference.
