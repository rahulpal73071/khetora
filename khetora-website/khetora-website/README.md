# Khetora — Marketing Website

A Next.js (App Router, TypeScript, Tailwind CSS v4) marketing site for Khetora, introducing the platform's real app features, its self-funded Phase 1 (1,200 farmers across six villages in Karnal & Panipat, Haryana), and the Phase 2 / Phase 3 roadmap — in English, Hindi, Punjabi, and Haryanvi.

## Quick start

```bash
npm install
npm run dev
```

Open `http://localhost:3000`. You'll see a brief branded splash, then the language-selection modal on first visit; your choice is remembered (localStorage) and changeable anytime from the header or footer.

```bash
npm run build   # production build
npm run lint    # ESLint
```

## Design system (v2)

This is a from-scratch visual pass, moving away from a conventional card-and-section template toward something more specific to Khetora:

- **One flat background colour site-wide** (`--color-bg`, a soft sage green sampled from the farmer illustration's own backdrop) instead of alternating section colours — cards and images float on top of it rather than the page being built from colour blocks.
- **Organic "blob" shapes instead of rectangular cards** — six blob variants (`.blob-1` through `.blob-6` in `app/globals.css`) applied across feature tiles, village cards, and CTAs, softening to a simple rounded rect only on small phones where extreme blobbing hurts readability.
- **Two-tier type system**: Baloo 2 / Baloo Paaji 2 (a rounded, characterful display face with real personality) for headlines only, paired with Mukta / Mukta Mahee for body text where legibility matters most. All four fonts are the same type foundry's purpose-built Indian-language superfamily — not the Inter/Poppins/DM Sans combination most generated sites reach for.
- **A branded loading splash** (`components/LoadingSplash.tsx`) using the real Khetora logo mark, shown briefly on page load with a scale/fade animation, respecting `prefers-reduced-motion`.
- **No stats bar.** Numbers (1,200 farmers, 6 villages, etc.) are woven into the hero trust line and the About section's callout instead of a dedicated data-dashboard-style row.
- **Real app screenshots**, not photography, drive the new "Inside the Khetora app" section — showing the actual 10 features of the Khetora app (land leasing, equipment rental, crop marketplace, weather, mandi prices, chat, notifications, saved listings, profile, nearby search) alongside the real feature-showcase graphic you provided.

## What's real vs. placeholder

**Real and working (including three of your own uploaded assets):**
- `public/images/illustrations/farmer-bull.png` — hero illustration
- `public/images/splash/khetora-splash.png` — loading splash logo
- `public/images/app-showcase/features-showcase.jpg` — the 10-feature app graphic
- Full 4-language content (English, Hindi, Punjabi, Haryanvi) — type-checked, so a missing translation key fails the build rather than silently breaking a language.
- Every statistic on the page is sourced — see the "Where our numbers come from" section on the live site, or `lib/translations/en.ts` → `sources`.
- All icons and the six-village trail-map illustration are hand-coded SVG (`components/icons/`, `components/TrailMap.tsx`).
- Language switching, mobile nav, responsive layout down to small phones, visible keyboard focus states, `prefers-reduced-motion` respected throughout (including the splash animation).

**Still placeholder:**
- 9 photographic images (about, six villages, how-it-works banner, trust photo). Each has a written generation prompt and exact file path in **`IMAGE_PROMPTS.md`**, which also suggests unDraw/Storyset as a faster route to more illustrations in the same style as the farmer-and-bull image.
- Contact details in `components/ContactSection.tsx` (`WHATSAPP_NUMBER`, `PHONE_NUMBER`, `EMAIL`) are placeholders — replace with real values before launch.
- Descriptions for the four smaller villages (Sundrah, Lohare, Ateli, Bhadaf) are intentionally general — see the note at the bottom of `IMAGE_PROMPTS.md`.
- The Haryanvi translation uses commonly recognized regional markers but has no single standardized written form — have a native speaker review `lib/translations/hry.ts` before shipping to real users.

## Project structure

```
app/
  layout.tsx        Root layout - loads Mukta/Mukta Mahee (body) + Baloo 2/Baloo Paaji 2 (display) fonts
  page.tsx           Assembles all sections, splash, and language modal
  globals.css         Design tokens (@theme block), blob-shape classes, splash keyframes
components/
  icons/index.tsx      Hand-coded line-art icon set
  TrailMap.tsx          Signature illustration - dashed trail connecting the 6 real villages
  LoadingSplash.tsx      Branded intro animation using the real Khetora logo
  Header.tsx, Footer.tsx, LanguageModal.tsx
  Hero.tsx               Uses the real farmer-and-bull illustration + the moto tagline
  AppFeaturesSection.tsx  NEW - the 10 real app features + the real showcase graphic
  AboutSection.tsx
  Phase1Section.tsx, Phase2Section.tsx, Phase3Section.tsx
  HowItWorks.tsx, VillagesSection.tsx, TrustSection.tsx
  SourcesSection.tsx, ContactSection.tsx
context/
  LanguageContext.tsx   Current-language state, localStorage persistence, modal visibility, font-wrapper class
lib/translations/
  types.ts              Shared Translation type - every language file must satisfy this (now includes hero.moto and appFeatures)
  en.ts, hi.ts, pa.ts, hry.ts
  index.ts               Exports the translations map keyed by language code
IMAGE_PROMPTS.md         Every remaining photo prompt + exact file path
```

## A note on fonts and sandboxed builds

`next/font/google` self-hosts Mukta, Mukta Mahee, Baloo 2, and Baloo Paaji 2 automatically at build time — **this requires internet access to fonts.googleapis.com**, which is standard on any normal machine or CI runner, but will fail in a fully offline/sandboxed build environment (you'd see a 403/fetch error mentioning `next/font`). This isn't a bug in the code; it's just how self-hosted Google Fonts work. On your machine, `npm run build` will fetch and self-host them with no further setup.

## Before you launch

1. Generate and drop in the 9 remaining images per `IMAGE_PROMPTS.md` (or source equivalents from unDraw/Storyset for a fully illustrated look matching the hero).
2. Replace placeholder contact details in `components/ContactSection.tsx`.
3. Have a native Haryanvi speaker review `lib/translations/hry.ts`.
4. Verify/refine the four smaller-village descriptions if you have real local details.
5. Add a real Open Graph share image and wire it into `app/layout.tsx`'s metadata.
6. Point a real domain at it and deploy (Vercel is the zero-config option for Next.js; any Node host works too via `npm run build && npm run start`).
