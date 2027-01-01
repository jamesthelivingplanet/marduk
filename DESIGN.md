# DESIGN.md: shared design system

One design system for every app with a UI. Copy this file into each repo as DESIGN.md so Claude and other coding agents follow it.

## Principles

- **Dark everywhere.** Every app uses the same dark base. No light theme.
- **Mystical, not loud.** Lots of empty black, thin linework, one strong accent. Ancient seal meets control-room readout.
- **One accent per app.** The shared core is the same in every app. Each app adds its own small accent set, and nothing else.
- **Original only.** Evoke the mood of Evangelion and Magic without copying either: no NERV leaf, no mana symbols, no Evangelion title font.
- **Plain HTML first.** No framework needed. Everything here is CSS variables plus a few classes.

## Core colours

Colours live in two layers. The palette names each colour once. The roles say what each colour is for, and components only ever use the roles. To recolour an app, change which palette colour a role points to.

### Palette (named colours)

| Token | Value | Description |
|---|---|---|
| --abyss | #0d0a12 | Near black with a purple tint |
| --dusk | #18131f | Dark violet grey |
| --violet-line | #342a47 | Muted violet |
| --bone | #f2eff6 | Off-white |
| --lilac-grey | #9a8fb0 | Soft greyish lilac |
| --seal-red | #e01b24 | Deep blood red |
| --coral | #ff5c5c | Bright coral red |
| --moss | #3a9a5a | Calm green |
| --signal-blue | #2f7fd1 | Clear blue |
| --hazard-yellow | #ffd23f | Warning yellow |
| --hazard-orange | #ff8a1f | Readout orange |
| --acid-green | #9be22d | Bright acid green |

### Roles (what each colour is for)

| Role | Uses | Purpose |
|---|---|---|
| --void | --abyss | Page background |
| --panel | --dusk | Cards, tiles, panels, inputs |
| --line | --violet-line | Borders and dividers |
| --ink | --bone | Main text, titles |
| --dim | --lilac-grey | Secondary text, labels |
| --seal | --seal-red | The one accent: links, primary buttons |
| --error | --coral | Errors, failed actions |
| --ok | --moss | Success, saved |
| --info | --signal-blue | Neutral highlight, in progress |
| --warn | --hazard-yellow | Warnings, needs attention |
| --signal | --hazard-orange | Title text in special cases only |
| --focus | --acid-green | Keyboard focus ring, 2px outline with 2px offset |

Rules: text is always --ink or --dim on --void or --panel. Use --seal sparingly, at most one red thing per view that is not a link. Never put red text on a red background.

## App accents

Each app lists its own accent colours in its repo's own DESIGN.md, not here. Keep to at most three, and use them only for the app's own data, such as status or categories. Every other colour comes from the core above.

## Fonts

- **Titles:** Playfair Display 900, ALL CAPS, squeezed horizontally to about 78% (transform: scaleX(0.78) or font-stretch where available), tight letter spacing. Logo, page titles and section titles only.
- **Body and UI:** Inter 400 and 600. Body 16px, line height 1.55. All text is --ink (white) or --dim. Labels 13px in --dim, sentence case. Titles may use --signal orange only in special cases.
- **Numbers and code:** Inter with tabular figures (font-variant-numeric: tabular-nums). Use a monospace font only for real code.
- **Sizes:** page title 40 to 52px, section title 24 to 28px, card title 17px, body 16px, small 13px. Nothing smaller than 13px.
- **Loading:** self-host both fonts as woff2 files in each app (both are free under the SIL Open Font License), so pages work with no outside requests. Fall back to Georgia for titles and system-ui for body.

## Spacing and shape

- Spacing scale: 4, 8, 12, 16, 24, 32, 48, 64px.
- Page content max width 1240px, 16px side gutters on phones.
- Radius: 8px inputs and buttons, 10px panels and tiles, 14px large cards.
- Borders: 1px --line. Thin double rules (an outer 2px --ink line plus an inner 1px line at 50%) are reserved for logo-like frames.
- Glow: only on the seal or a focused accent element, a soft blur in --seal. Never on text blocks.

## Components

- **Buttons:** primary is --seal background with --ink text. Secondary is transparent with a 1px --line border. Height 44px, padding 0 16px, 600 weight.
- **Inputs:** --panel background, 1px --line border, 16px text, focus ring 2px --focus.
- **Buttons next to inputs:** always on one row aligned to the bottom (align-items: flex-end), so buttons line up with the input box and never with its label. Inputs and buttons share the same 44px height.
- **Button feedback:** every button changes on hover (primary brightens with a soft --seal glow, secondary border turns --dim and text --ink) and on press (shifts down 1px and darkens slightly).
- **Tiles and cards:** --panel, 10px radius, 1px --line, 16px padding. Hover raises the border to --dim.
- **Tables:** no zebra stripes. Rows divided by 1px --line, header in --dim 13px.
- **Status bars:** thin 6px bars with rounded ends, segment colours from the app accent set.
- **Dropdowns:** use the shared dropdown component (dropdown.css + dropdown.js), never a native select. Trigger 44px, --panel, 1px --line, 8px radius, --ink text; open list 44px rows, hover/keyboard highlight --line, selected row has a left bar and a check, disabled rows --dim.
- **Links:** --ink with a 1px --seal underline. Hover makes the text --seal.
- **Empty states:** one line of --dim text and one secondary button. No illustrations.

## Motion and access

- Transitions 120 to 180ms ease-out, on colour and border only.
- Respect prefers-reduced-motion: turn off all motion.
- Touch targets at least 44px. Visible focus on every control.
- Contrast: body text at least 4.5:1 against its background.

## Logo

- Each app's own mark is described in its repo's DESIGN.md.
- Each app gets its own mark in the same language: thin lines, one seal-like symbol, the app name in the title type.

## CSS tokens

```css
:root {
  color-scheme: dark;
  accent-color: var(--focus);

  /* Palette: named colours. Components never use these directly. */
  --abyss: #0d0a12;
  --dusk: #18131f;
  --violet-line: #342a47;
  --bone: #f2eff6;
  --lilac-grey: #9a8fb0;
  --seal-red: #e01b24;
  --coral: #ff5c5c;
  --moss: #3a9a5a;
  --signal-blue: #2f7fd1;
  --hazard-yellow: #ffd23f;
  --hazard-orange: #ff8a1f;
  --acid-green: #9be22d;

  /* Roles: what components use. */
  --void: var(--abyss);
  --panel: var(--dusk);
  --line: var(--violet-line);
  --ink: var(--bone);
  --dim: var(--lilac-grey);
  --seal: var(--seal-red);
  --error: var(--coral);
  --ok: var(--moss);
  --info: var(--signal-blue);
  --warn: var(--hazard-yellow);
  --signal: var(--hazard-orange);
  --focus: var(--acid-green);

  --radius-s: 8px;
  --radius-m: 10px;
  --radius-l: 14px;
  --font-title: "Playfair Display", Georgia, serif;
  --font-body: Inter, system-ui, sans-serif;
}

:focus-visible { outline: 2px solid var(--focus); outline-offset: 2px; }
```

## CSS themes

Every app that uses CSS must build its look as a theme made of CSS custom properties, which plain CSS supports with no build step or framework.

- **Two files.** tokens.css holds the shared core above, copied unchanged into every repo. theme.css holds the app's own accent tokens from its repo's DESIGN.md. Load tokens.css first, then theme.css.
- **Tokens only.** Components use var(--token) for every colour, font, radius and spacing value. No hex codes or font names inside component styles.
- **Override by layer.** A theme only sets or overrides custom properties on :root or on a [data-theme] attribute. It never restyles components directly.
- **One base.** Themes change accents, not the dark base. No light theme and no theme toggle.

## For agents

- Read this file before changing any UI in a repo that holds it.
- Components use only role tokens, never palette tokens or hex codes. A new colour goes into the palette first, then gets a role.
- Don't add a CSS framework or a component library.
- Keep the dark base. Don't add a light theme or a theme toggle.

## Marduk

Marduk is one Blood binary; both pages are built from Blood strings.

| File | Holds |
|---|---|
| `assets/tokens.css` | The shared tokens, byte for byte (a test checks it). |
| `assets/theme.css` | Marduk's own variables and the `@font-face` rules. The only other place with hex colours and font names. |
| `assets/icon.svg`, `icon-*.png`, `apple-touch-icon.png`, `favicon.ico`, `manifest.webmanifest` | The app icons (the header eye seal on a dark square; maskable ones have extra padding) and the web app manifest. The icon files carry the two hexes #0d0a12 (background) and #e01b24 (seal), and with tokens.css and theme.css are the only files allowed hex colours. Served by `serve_asset`; `/favicon.ico` is a route too. |
| `assets/dropdown.css`, `assets/dropdown.js` | The shared dropdown component (identical in every app). It replaces every native select; the original select stays in the page, hidden, and gets the same change events. `dropdown.js` is the one script loaded from `/assets` (CSP `script-src 'self' 'unsafe-inline'`). |
| `assets/fonts/` | `playfair-display-900.woff2`, `inter-400.woff2`, `inter-600.woff2` and their OFL licence texts. |
| `chrome.blood` | What both pages share: the header mark, the component CSS (`SHARED_CSS`), the stylesheet links and the Content-Security-Policy. |
| `page.blood`, `grid.blood` | The deck page and the decks grid: their own CSS (role variables only) and markup. |
| `assets.blood` | The routes that serve `assets/`. |

**Tokens and theme.** `theme.css` adds the mana colours `--mana-white #f3ecd2`, `--mana-blue #2f7fd1`, `--mana-black #2b2530` (edge `#a99fb3`), `--mana-red #d8452e`, `--mana-green #3a9a5a`, and the roles `--pip-w/u/b/r/g` (plus `--pip-b-edge`, `--pip-c`, `--pip-ink`) used for colour pips and nothing else.

**Status colours.** `--status-owned` is `--ok`, `--status-proxy` is `--info`, `--status-missing` is `--seal`. Owned, proxy and missing bars, badges, dots and filters use these and nothing else.

**Header mark.** An inline SVG (`MARK` in `chrome.blood`): a card outline at 63:88 holding a thin red eye seal ringed by 24 wedges, five mana diamonds (white, blue, black, red, green, from the `--pip-*` roles) and the MARDUK wordmark in the title font. The deck page and the grid use the same markup; it links to `/decks`.

**How the assets are served.** `GET /assets/tokens.css`, `GET /assets/theme.css`, the icons and manifest (`/assets/icon*.png`, `icon.svg`, `favicon.ico`, `manifest.webmanifest`, types image/png, image/svg+xml, image/x-icon, application/manifest+json, cached a day) and `GET /assets/fonts/<name>.woff2` read the files on each request from the assets directory: `$MARDUK_ASSETS`, else `assets/` beside the executable, else `~/.repositories/marduk/assets`. Content types are `text/css; charset=utf-8` and `font/woff2`; fonts are cached for a year (`immutable`), stylesheets for an hour. They need no header (they are plain GETs), only plain file names are accepted, and a missing file is a 404. With `MARDUK_TAILNET_PORT` unset, `/assets` is shared on the tailnet next to `/decks`. The pages' Content-Security-Policy allows own styles, own fonts, own icons and manifest (`img-src ... 'self'`, `manifest-src 'self'`), Scryfall card images and nothing else.
