# FRONTLINE Website — Design and Quality Review

Updated: 26 December 2026  
Site root: `site/`  
Source repository: `kaseerabdkaseer-create/FRONTLINE-NEW.-`

## Current site structure

- `index.html`: primary game landing page.
- `operations.html`: interactive operation briefs and five field theatres.
- `forces.html`: all eight unit roles and command formations.
- `release.html`: platform information, version note and official release links.
- `404.html`: branded not-found page.
- `styles.css`: shared typography, spacing, navigation, surfaces, responsive rules and motion.
- `app.js`: bilingual state, mobile navigation, scroll progress, reveal-on-scroll and accessible operation tabs.

The website is a static HTML/CSS/JavaScript experience. It does not need a framework, analytics, a cookie banner, a remote font service or third-party JavaScript.

## Design direction

The visual language is an original field-command editorial system: deep graphite and mineral-green surfaces, restrained mint telemetry, warm amber status accents, map-grid geometry, compact operational labels and photography used as atmosphere. The design avoids generic gradient-heavy SaaS layouts and repeated floating-card grids.

The shared design system keeps typography, contrast, controls, navigation, spacing and interaction states consistent across pages. Arabic is the default RTL language; the language control switches to English LTR and remembers the selection locally. Layouts are responsive for narrow phones, tablets and desktop widths.

## Reference research and applied patterns

This pass used curated examples and primary product references rather than copying a site template or claiming to audit hundreds of live sites:

- Lapa Ninja's game-site gallery (19 selected game landing pages) for varied hero composition and storytelling approaches: https://www.lapa.ninja/category/games/
- Lapa Ninja's broader landing-page archive for layout and hierarchy comparison: https://www.lapa.ninja/
- StarCraft II official website for a clear gameplay proposition, distinct feature sections and direct player actions: https://starcraft2.com/
- Age of Empires IV official website for organizing civilizations, campaigns, gameplay and platform information: https://www.ageofempires.com/games/age-of-empires-iv/
- WCAG 2.2 contrast and focus guidance: https://www.w3.org/TR/WCAG22/
- MDN reduced-motion preference guidance: https://developer.mozilla.org/en-US/docs/Web/CSS/@media/prefers-reduced-motion

The earlier project review recorded 59 relevant skill files across project-local FRONTLINE/Godot guidance, Anthropic skill collections and Vercel guidance. This implementation specifically applies the project-owned `.agents/skills/frontline-web-design/SKILL.md` and `.agents/skills/frontline-mobile-ui-ux/SKILL.md` principles: original identity, legible mobile-first layout, real RTL/LTR behavior, useful touch targets, visible focus, and honest release messaging.

## Photography and artwork

- The hero uses atmospheric industrial photography from Unsplash, credited to Adunais Pérez. It is explicitly labelled as reference photography, not a game screenshot.
- The original `frontline-hero.svg` remains available as project concept artwork, not as evidence of in-game fidelity.
- The other photographic panels are also atmospheric references and must not be captioned as actual gameplay.
- Image source: https://unsplash.com/photos/a-factory-with-smoke-coming-out-of-it-sK8keDxBEhM
- Unsplash license: https://unsplash.com/license

## Motion and accessibility

- Reveal transitions, restrained photo drift, scan highlight and map pulses are decorative only.
- `prefers-reduced-motion: reduce` disables the non-essential motion.
- Keyboard focus styles, skip navigation, semantic navigation landmarks, a mobile menu with expanded state and keyboard-operable operation tabs are included.
- The bilingual control updates page language and direction together; Arabic/English copy is kept in the same component positions.

## Release truth and version handling

- The website displays **1.17.0**, as supplied by the project owner for this update.
- At the time this website change was prepared, the inspected `main` branch still showed `config/version=1.16.0` in `project.godot`, and the Android workflow still referenced `1.16.0`. These game/build files were deliberately not modified as part of the website task.
- Android is the project's primary handoff target, ARM64 and landscape orientation.
- Desktop mouse/keyboard controls exist in the game project, but the inspected README did not document a published desktop installer.
- The release page links to GitHub Releases and does not invent a direct APK URL or claim a file is published without verification.
- The README describes local profile/save behavior and does not describe an online account server, cloud sync or multiplayer service.
- Physical-device performance, touch feel, thermal behavior and final screenshot fidelity are not claimed as tested by this website update.

## Deployment

Deploy the `site/` directory as the static root of a separate Vercel project linked to `kaseerabdkaseer-create/FRONTLINE-NEW.-`. The previously existing `frontline-game-site` Vercel project was linked to the separate `Aaage` repository; do not silently repoint or overwrite that project as part of this update.

## Final QA checklist

- [x] Arabic RTL default and English LTR toggle.
- [x] Shared header, footer, typography and color system across pages.
- [x] Responsive page layouts and compact mobile navigation.
- [x] Focus-visible states and skip link.
- [x] Reduced-motion support.
- [x] Operation tabs work by mouse, touch and keyboard.
- [x] Search-engine crawling is allowed by `robots.txt`.
- [x] Release copy distinguishes announced version metadata from a verified downloadable asset.
- [ ] Browser screenshot review at phone, tablet and desktop breakpoints.
- [x] Vercel production build completed with READY status for the final website commit (`c2f8b469`).
- [x] Production alias assigned: `https://frontline-official-site.vercel.app/`.
- [ ] Browser-level visual review on phone, tablet and desktop remains to be done from a networked browser; direct HTTP checks from the build environment were blocked by DNS/network restrictions.
