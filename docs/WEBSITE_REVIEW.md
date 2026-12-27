# FRONTLINE Official Website — Final Launch Pass

**Date:** 27 December 2026  
**Source:** `site/` in `kaseerabdkaseer-create/FRONTLINE-NEW.-`  
**Design branch:** `website/final-launch-site-1-0`  
**Public game build represented by the site:** FRONTLINE 1.29.0

## Purpose

This site is the public introduction and download point for FRONTLINE. The primary user journey is:

1. Understand what FRONTLINE is.
2. See its strategic systems, theatres and force roles.
3. Check what is actually available on each platform.
4. Download the latest published Android preview from the official GitHub Release.

The site must not imply that an unpublished PC installer, cloud account system, online multiplayer or physical-device validation exists.

## Design direction

The visual identity is an original industrial field-command editorial system: deep graphite and mineral-green surfaces, restrained mint telemetry, warm amber status accents, map-grid geometry, compact operational labels and original FRONTLINE concept art.

The new homepage is composed as:
- a high-contrast proposition and primary Android CTA;
- an original vector battlefield concept visual, explicitly labelled as concept art and not a gameplay screenshot;
- compact project proof points;
- three strategic pillars (economy, infrastructure and field command);
- a five-theatre atlas;
- an eight-role force directory;
- a current-release call to action;
- a transparent platform and service-status section.

The download page has one clear install action, verified file metadata, a release link and a concise installation/security note. The release page summarizes only changes present in the published 1.29.0 build. Existing operations, forces, help and legal pages remain available and use a consistent main navigation.

## Skills and design guidance reviewed

Project-local skills reviewed:
- `.agents/skills/frontline-web-design/SKILL.md`: original identity, deliberate hierarchy, responsive layouts, real RTL/LTR behavior, accurate release messaging and no generic template look.
- `.agents/skills/frontline-mobile-ui-ux/SKILL.md`: touch-first navigation, comfortable hit areas, clear feedback, scroll and layout behavior, Arabic RTL and English LTR.
- `.agents/skills/frontline-game-quality/SKILL.md`: separate code/CI success from browser visual QA and physical-device validation; report evidence honestly.

The name **Holmark / Hallmark** did not match a skill file or installed skill entry in the project catalog inspected for this pass. No requirements are attributed to it.

## External references reviewed

These sites were reviewed for high-level patterns, not as templates to copy:
- [The Battle of Polytopia](https://polytopia.io/) — a short proposition, visible play/download action and compact game identity.
- [Age of Empires](https://www.ageofempires.com/) — organizing a larger franchise through readable game, community and news navigation.
- [Company of Heroes](https://www.companyofheroes.com/) — franchise atmosphere, artwork and direct platform/store actions.
- [Lapa Ninja game-site gallery](https://www.lapa.ninja/category/games/) — varied composition and storytelling approaches across game landing pages.
- [W3C WCAG 2.2](https://www.w3.org/TR/WCAG22/) — contrast, keyboard focus and accessible interaction guidance.
- [MDN reduced-motion preference](https://developer.mozilla.org/en-US/docs/Web/CSS/@media/prefers-reduced-motion) — honor users who request reduced motion.

The implementation does not reuse their protected logos, copy, screenshots or layouts. The site uses FRONTLINE's own icon and vector concept art.

## Current verified download information

The site points to the published GitHub Release:
- Version: **1.29.0**
- Release tag: `frontline-1.29.0`
- File: `FRONTLINE-1.29.0-debug.apk`
- Exact file size: **37,874,444 bytes** (approximately **36.1 MiB**)
- Platform: Android, ARM64, landscape
- Package: `com.aaage.frontline`
- Version code: `41`
- Direct APK: https://github.com/kaseerabdkaseer-create/FRONTLINE-NEW.-/releases/download/frontline-1.29.0/FRONTLINE-1.29.0-debug.apk
- Release notes: https://github.com/kaseerabdkaseer-create/FRONTLINE-NEW.-/releases/tag/frontline-1.29.0

The package is debug-signed for direct testing and sharing. It is not Play Store-signed. Windows/PC controls exist in the source project, but no public Windows installer was found in the repository's published releases at the time of this review. The current build is single-player, uses local profiles and saves, and does not provide online accounts, cloud sync or multiplayer services.

Version 1.30.0 is a development candidate, not a published APK; it is intentionally not shown as a downloadable release.

## SEO, sharing and accessibility

- Arabic is the default page language and RTL direction; the language control switches the site to English LTR and remembers the preference locally.
- Homepage and download page include canonical, Open Graph and Twitter metadata.
- Homepage includes VideoGame structured data for the current Android offering.
- Sitemap and robots directives remain in the static site root.
- A native share action uses `navigator.share` where available and falls back to copying the current page URL.
- Keyboard focus styling, skip navigation and responsive navigation are retained.
- Existing reveal motion honors `prefers-reduced-motion`; the new launch pages also define reduced-motion overrides.
- No analytics, cookie banner, remote font service or third-party JavaScript dependency was added.

## Technical layout

The site remains static HTML, CSS and JavaScript with no front-end framework. Shared styling stays in `site/styles.css`; the interactive language, navigation, scroll, tabs, FAQ and share logic stays in `site/app.js`. The current Vercel project uses the FRONTLINE repository and the static site configuration in `site/vercel.json`.

## Final QA status

- [x] Verified the public 1.29.0 release asset and exact file size.
- [x] Replaced stale 1.17.0 copy and links on homepage/download/release/support.
- [x] Homepage redesigned around FRONTLINE's own identity and core systems.
- [x] Download action links directly to the verified 1.29.0 APK.
- [x] Desktop/PC availability is clearly marked as not publicly downloadable.
- [x] Original concept artwork is not misrepresented as gameplay.
- [x] Arabic RTL and English LTR content supported.
- [x] Share sheet and clipboard fallback added.
- [x] Main navigation standardized across landing, operations, forces, support and legal pages.
- [x] Reduced-motion, focus-visible and responsive CSS retained.
- [x] All 10 HTML pages checked for missing local file references.
- [x] JavaScript parser check, CSS brace-balance check and Vercel JSON parse passed.
- [x] Git-connected Vercel preview reached READY: https://frontline-official-site-mvjzh6rvr-vv13-4b07.vercel.app
- [x] Godot project validation on the site PR completed successfully.
- [ ] Browser-level visual checks at phone/tablet/desktop breakpoints; the preview environment is protected by team SSO, so it is not suitable as a friend-facing public URL.
- [ ] Production alias confirmation: the official production domain still points to the previous main-branch deployment. The Vercel GitHub check reports the team's daily free deployment/API limit (`api-deployments-free-per-day`, more than 100 deployments); the production build was not replaced in this pass.
- [ ] Physical-phone usability is not part of this website review and is not claimed.

The public production link must not be announced as updated until the existing Vercel deployment limit allows a production deployment. The existing official website domain remains the intended destination; no SSO protection or team billing setting was changed.
