# Khetora website — what changed

Drop these folders into your project, overwriting the matching ones:
`app/`, `components/`, `context/`, `lib/`. Add `public/demo/khetora-app-demo.html`
into your existing `public/` folder (create the `demo` subfolder if it doesn't
exist yet).

## Content, updated to match the funding business plan
- Hero, stats, About, Phase 1/2/3, How It Works, Trust and Sources now reflect
  the business plan: a completed farmer survey across **Bhiwani, Hisar, Rohtak
  and Charkhi Dadri** districts (not the earlier Karnal/Panipat/"1,200 farmers"
  story), a Phase 1 pilot anchored in Hisar, Phase 2 expansion to 4–5 districts,
  and Phase 3 reaching 8–10 districts.
- "Inside the Khetora app" now lists the six pillars from the plan: verified
  land leasing, equipment rental & resale, AI weather advisory, live/predicted
  mandi prices, the **Khetora Saathi** AI assistant, and the **government
  schemes hub**.
- The Villages section is re-enabled (it was commented out) and rebuilt around
  the four survey districts, with the exact sentence you asked for: the survey
  was conducted in Bhiwani, Hisar, Rohtak and Charkhi Dadri, and Khetora keeps
  being created/updated/re-updated from those and every response since.
- Trust section now names both founders with their real credentials (Sunidhi —
  CCS HAU Hisar + IIT Bombay MBA 2025; Rahul Pal — IIT Bombay Chemical
  Engineering, pre-final-year).
- Contact email changed to **Admin@khetora.com**.
- Sources section gains a line crediting myScheme.gov.in / pmkisan.gov.in /
  pmfby.gov.in for the government-scheme content.

## Design
- Cards are now plain rounded rectangles everywhere (`globals.css` — the
  `.blob-*` classes are unchanged in name so no component markup had to
  change, only their `border-radius`). Colors, fonts and overall layout are
  untouched.

## New: the app demo, embedded live
- `components/AppDemoSection.tsx` is a new section placed directly under the
  Hero. It embeds `public/demo/khetora-app-demo.html` — the actual interactive
  Khetora prototype (phone-number/OTP login, land + equipment browsing,
  weather, mandi prices, the Saathi chat, and the schemes hub) — in a same-origin
  iframe, so it's fully working, not a screenshot.
- `components/StatsBar.tsx` existed in the codebase but was never wired into
  the page — it's now rendered under the demo section.

## Type changes
`lib/translations/types.ts` gained `appDemo` (for the new section's copy) and
`trust.foundersIntro` / `trust.founders` (for the founders block). All four
languages (`en`, `hi`, `pa`, `hry`) were rewritten in full and verified to have
matching keys and matching list lengths (checked programmatically).
