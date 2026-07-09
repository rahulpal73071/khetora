# Khetora — Image & Illustration Prompts

**Update:** three of the site's key visuals are now real, working assets you provided — no generation needed:
- The hero illustration (farmer with bull) → `public/images/illustrations/farmer-bull.png`
- The loading splash logo → `public/images/splash/khetora-splash.png`
- The 10-feature app showcase → `public/images/app-showcase/features-showcase.jpg`

The site also ships with **working hand-coded SVG icons and the trail-map illustration** (in `components/icons/index.tsx` and `components/TrailMap.tsx`) — those need no image generation either.

The **9 photographic images** below are still placeholders. Each `<img>` tag in the code already points at the exact path listed here, and gracefully hides itself (falling back to the site's background colour) if the file doesn't exist yet — so the site works today, and looks progressively better as you drop images in.

## A note on illustration style

If you'd like more illustrations in the same flat, blob-backed style as the farmer-and-bull image, free resources like **unDraw** (undraw.co) and **Storyset** (storyset.com, by Freepik — free with attribution or paid without) offer this exact aesthetic, recolourable to Khetora's palette, with proper licensing for commercial use. That's a faster and more consistent path for illustration-style art than the photographic prompts below, which are written for a documentary-photo look instead.

## How to use this doc

1. Copy a prompt below into ChatGPT (with image generation), Midjourney, DALL·E, or similar.
2. Save the result at the **exact path** given (same filename, `.jpg` or `.png` both work — just keep the name).
3. Refresh the site — the image appears automatically, no code changes needed.

**Style notes to paste alongside every prompt**, so the set feels like one coherent shoot rather than 9 random images:
> Photographic, natural daylight, warm golden-hour or soft morning light, documentary/editorial style (not stock-photo posed), real Haryana rural setting, muted warm colour grading (ochre, deep green, soft blue sky) — no text or logos in the image.

---

## 1. About / Why Khetora Exists
**Path:** `public/images/about/about-village-elder-phone.jpg`
**Aspect ratio:** 4:3 (landscape)

> An elderly Haryanvi farmer sitting on a charpai (woven rope cot) outside a modest brick farmhouse, a younger field-partner in casual shirt sitting beside him showing him something on a phone screen, both engaged and smiling, cups of chai on a small stool between them, warm afternoon light, rural Haryana courtyard setting with a tractor partially visible in the background, documentary/editorial photography, warm tones.

## 2–7. Villages (one per village, six total)

### Karnal
**Path:** `public/images/villages/karnal-basmati-fields.png`
**Aspect ratio:** 16:10

> Wide shot of a lush green basmati rice paddy field in Karnal, Haryana, India, irrigation canal visible at the edge of the frame, early evening golden light, a farmer wading through the shallow water tending the crop, distant silhouette of rural rooftops, documentary landscape photography, rich greens and golden light.

### Panipat
**Path:** `public/images/villages/panipat-wheat-canal.png`
**Aspect ratio:** 16:10

> A golden wheat field ready for harvest along a canal in Panipat, Haryana, with a traditional handloom weaving frame visible under a covered veranda in the background, subtly nodding to Panipat's identity as the City of Weavers, warm late-afternoon light, documentary photography style.

### Sundrah
**Path:** `public/images/villages/sundrah-paddy-fields.png`
**Aspect ratio:** 16:10

> A small close-knit Haryana farming village at sunrise, rows of paddy and wheat fields in a rotation pattern, a farming family working together in the field, simple rural houses with a hand pump visible, warm morning mist, documentary rural photography.

### Lohare
**Path:** `public/images/villages/lohare-family-farm.png`
**Aspect ratio:** 16:10

> A small family-run farm plot in rural Haryana, modest in size, a farmer and his teenage son working together with simple hand tools near a small tractor, close-knit rural community feel, warm daylight, documentary photography, authentic and unposed.

### Ateli
**Path:** `public/images/villages/ateli-dairy-buffalo.png`
**Aspect ratio:** 16:10

> A Murrah buffalo and a few local cattle grazing near a small Haryana farmhouse, a farmer's wife feeding the buffalo by hand, crop fields visible behind the animals showing mixed crop-and-dairy livelihood, warm late-afternoon light, documentary rural photography, authentic and warm.

### Bhadaf
**Path:** `public/images/villages/bhadaf-field-partner-visit.png`
**Aspect ratio:** 16:10

> A Khetora field partner (young person in casual collared shirt, notebook in hand) sitting cross-legged on a cot with a farming family outside their home, an older farmer gesturing while talking, warm and trusting body language, rural Haryana courtyard, golden hour light, documentary photography.

## 8. How It Works — banner
**Path:** `public/images/how-it-works/how-it-works-field-visit.jpg`
**Aspect ratio:** 21:9 (wide banner)

> A wide establishing shot of a Khetora field partner walking down a dirt path between wheat fields in rural Haryana toward a small cluster of farmhouses, morning light, a farmer waving from a distance, sense of a journey/visit about to happen, documentary landscape photography, warm and inviting.

## 9. Trust section — team/field photo
**Path:** `public/images/trust/trust-team-in-field.jpg`
**Aspect ratio:** 16:10

> Two or three people in casual field-work clothing (no branded uniforms, no visible logos) walking together through a wheat field in Haryana at golden hour, carrying notebooks and a phone, backs partially to camera or in profile, small and unglamorous — a working team, not a corporate stock photo, documentary photography, warm tones.

---

## Optional: social share image (Open Graph)

Not currently wired into the code, but recommended before launch. Add it at `public/images/og-image.jpg` (1200×630px) and reference it in `app/layout.tsx`'s `metadata.openGraph.images` field.

**Prompt:**features-showcase
> A wide, warm photograph of a wheat field in Haryana at sunrise with the Khetora green-and-gold colour palette naturally present in the scene (golden wheat, deep green leaves, soft blue sky), plenty of empty sky space at the top third of the frame for a logo/title to be overlaid later, documentary landscape photography, 1200x630 aspect ratio.

---

## A note on the six smaller villages

Karnal and Panipat are real, well-documented districts/cities (sourced facts about them are in `lib/translations/en.ts` and cited in the Sources section of the site). **Sundrah, Lohare, Ateli, and Bhadaf** are smaller local villages — I wasn't able to independently verify hyperlocal details (population, exact tehsil, etc.) for these specific hamlets as distinct from other same-named villages elsewhere in Haryana, so their descriptions on the site are intentionally general (crop patterns, landholding size) rather than citing specific unverifiable statistics. If you have real details about these four villages, it's worth updating `villages.list` in each `lib/translations/*.ts` file with more specific, accurate descriptions.
