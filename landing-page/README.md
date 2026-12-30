# Hydravia — landing page

Static marketing site for the Hydravia app, plus the legal pages the App Store
requires. Built with [Astro](https://astro.build) in static mode: every page is
prerendered to plain HTML and **no JavaScript is shipped to the browser**.

```bash
npm install
npm run dev       # http://localhost:4321
npm run build     # → dist/
npm run preview   # serve dist/ locally
npm run check     # TypeScript + Astro diagnostics
```

## Before this goes live

Everything that still needs a real value lives in [`src/config.ts`](src/config.ts)
and renders on the page inside an orange dashed box, so nothing can ship
unnoticed. After filling them in:

```bash
npm run build && grep -r "À COMPLÉTER" dist/   # must return nothing
```

| Value | Why it is needed |
| --- | --- |
| `LEGAL_ENTITY` | Publisher named in both legal pages |
| `LEGAL_ADDRESS` | Required of an App Store publisher |
| `LEGAL_JURISDICTION` | Governing law in the terms |
| `CONTACT_EMAIL` | Apple requires a working support contact; GDPR requires a reachable address for data requests |
| `APP_STORE_ID` / `APP_STORE_URL` | The live listing (set since the 1 December 2026 release) |

The site is served from `www.hydravia.app` (`hydravia.app` redirects to it).
If that host changes, update **`site`** in [`astro.config.mjs`](astro.config.mjs),
the `Sitemap:` line in [`public/robots.txt`](public/robots.txt) and the links in
[`public/llms.txt`](public/llms.txt). They feed canonical URLs, `hreflang` and
the sitemap, which must name the host that actually serves the pages.

### The download buttons

The CTAs link to the App Store listing. Emptying `APP_STORE_URL` turns them
back into a dimmed, non-clickable `<span>` with a "Coming soon" badge.

## Content

All copy lives in [`src/i18n/index.ts`](src/i18n/index.ts) — nothing is
hardcoded in a template, except the guides (below). French is the source of truth and exports the key
type, so **an English catalogue missing a key fails `npm run check`** rather
than rendering `undefined`. This mirrors how the app's own `src/core/i18n`
works.

When the home page's copy or screenshots change, update `HOME_UPDATED` in
[`src/config.ts`](src/config.ts) (`LEGAL_UPDATED` for the legal pages,
`PRESS_UPDATED` for the press kit, `updated` in
[`src/guides.ts`](src/guides.ts) for a guide): the sitemap gives these dates to search
engines.

Routes: French at the root, English under `/en`. On Vercel, `/fr` redirects to
the root ([`vercel.json`](vercel.json)).

```
/            /en           home
/press       /en/press     press kit
/privacy     /en/privacy   privacy policy
/terms       /en/terms     terms of use
/guides/…    /en/guides/…  guides, each language with its own address
```

Adding a language means adding a catalogue to `src/i18n` plus one thin page per
route; the page structure itself is shared in `src/components/Home.astro`.

### Guides

Each guide is one page per language, in `src/pages/guides/` and
`src/pages/en/guides/`, in the `src/layouts/Guide.astro` layout. `src/guides.ts`
lists them with their addresses: the footer, the sitemap, `hreflang` and the
language switch follow that list, and a guide can exist in French alone. The
text sits in the page, not in `src/i18n`: change both versions together.
`public/llms.txt` is written by hand: add the guide there too.

They quote the labels of Apple's settings: check the steps again when a new iOS
comes out.

### Legal pages

Written to describe what the app **actually** does, verified against the app
source rather than boilerplate. In particular:

- Coordinates *are* sent to Open-Meteo when location is granted. "Nothing
  leaves your phone" would be false, so the privacy policy says exactly what
  goes where, in a table.
- Purchases go through Apple alone: the app checks them on the device with
  StoreKit 2, and no receipt is sent to us or to a third party.
- The website section covers Vercel, which hosts the site and counts its visits
  (Vercel Web Analytics, added in `src/layouts/Base.astro`): page views only.
  Its script sets no cookie and stores nothing on the device as long as the
  site never calls `identify` or `group`. It is served from Vercel's standard
  address so that content blockers recognise it, which is the opt-out the
  policy describes. Sending custom events or adding
  another tool means updating that section.
- The Screen Time section states that Hydravia cannot read usage statistics,
  which is a property of Apple's Family Controls sandbox.
- The terms carry Apple's required auto-renewing-subscription disclosures
  (renewal window, 24-hour cancellation rule, forfeited trial) and a health
  disclaimer, since the app suggests water quantities.

**These are not a substitute for legal review.** They are a solid, accurate
starting point — have them checked before publishing.

## Screenshots

The phones and watches on the page are real captures from the simulator
(iPhone 18 Pro Max, 1320×2868; Apple Watch, 416×496), one set per language in
`captures/fr/` and `captures/en/`, put in a device frame
(`captures/frames/`). They show the current App Store version: when the app's
look changes, replace them.

```bash
# After replacing captures/<lang>/iphone-*.png or watch-*.png:
captures/build-mockups.sh
```

The script draws each `mockup-*.png`, converts it to webp and copies it to
`public/shots/<lang>/`. It needs Google Chrome and `cwebp`.

The share images (`public/og.jpg`, `public/og-en.jpg`, 1200×630) use the home
mockup: `captures/build-og.sh` draws them again.

### Press kit

The downloads of `/press` are in `public/press/`. After the mockups change, or
the app icon:

```bash
node captures/build-press.mjs
```

It writes one JPEG per capture, the icon, one zip per language and the file
sizes the page shows (`src/press-files.json`). The film is encoded from the
full-quality one, which stays out of git: see `captures/encode-film.swift`.
Update the facts in `src/i18n` (`press.*`) when prices, languages or the
required iOS version change.

## Design

Colours, radii and shadows in `src/styles/global.css` are mirrored from the
app's `Design/Theme.swift` (`Palette`); the droplet-with-keyhole logo in
`src/components/Logo.astro` uses the same SVG path as the app icon. Change one,
change the other.

Space Grotesk is self-hosted in `public/fonts/` — the same face the app uses.
Serving it ourselves avoids a third-party request (and therefore a consent
banner for a font).

## Dependencies

`overrides` in `package.json` gives `svgo` (which Astro installs and this site
doesn't use) patched versions of three packages. Remove it once `npm audit`
stays clean without it.

## Deploying

`npm run build` emits a fully static `dist/`, deployable to Netlify, Vercel,
Cloudflare Pages, GitHub Pages or any static host. No server, no runtime, no
environment variables.

Configure the host to serve `dist/` with `trailingSlash: never` semantics to
match `astro.config.mjs` — most detect this from the output automatically.
