# Design system

Marduk follows a small shared design system: dark only, no framework, no outside requests.

## Rules

- **Tokens.** `tokens.css` is the shared file and is never edited per project (it holds every hex colour of the palette, the radii and the two font stacks). Components use the role variables (`--void`, `--panel`, `--line`, `--ink`, `--dim`, `--seal`, `--error`, `--ok`, `--info`, `--warn`, `--signal`, `--focus`), never hex colours and never font names. Page CSS is loaded after `tokens.css` and `theme.css`.
- **Colour.** Text is `--ink` or `--dim` only (`--error` for error messages). `--seal` (red) is used sparingly: primary buttons, the missing status, the header seal. One accent per screen is plenty.
- **Type.** Titles: Playfair Display 900, caps, `scaleX(.78)`. Body: Inter 400 and 600, 16px/1.55. Labels: 13px `--dim`. Numbers use `tabular-nums`. Nothing is smaller than 13px. Both fonts are self-hosted as woff2 (SIL OFL, licences next to the files); there are no requests to font services.
- **Spacing and shape.** Spacing steps 4, 8, 12, 16, 24, 32, 48, 64 px. Page width at most 1240px. Radius 8px for inputs and buttons (`--radius-s`), 10px for tiles (`--radius-m`), 14px for cards and panels (`--radius-l`). Borders are 1px `--line`.
- **Buttons and inputs.** Buttons are 44px high. Primary is `--seal`; secondary has a `--line` border. Hover lightens or darkens, press moves 1px down and darkens. Inputs sit on `--panel` and show `--focus` when focused. A row of input and button aligns to the bottom (`align-items:flex-end`). `:focus-visible` always shows the `--focus` outline (it is in `tokens.css`).
- **Tables and bars.** No zebra stripes. Bars are 6px high and rounded.
- **Motion.** 120 to 180ms. `prefers-reduced-motion` turns all transitions off.

## Marduk

Marduk is one Blood binary; both pages are built from Blood strings.

| File | Holds |
|---|---|
| `assets/tokens.css` | The shared tokens, byte for byte (a test checks it). |
| `assets/theme.css` | Marduk's own variables and the `@font-face` rules. The only other place with hex colours and font names. |
| `assets/fonts/` | `playfair-display-900.woff2`, `inter-400.woff2`, `inter-600.woff2` and their OFL licence texts. |
| `chrome.blood` | What both pages share: the header mark, the component CSS (`SHARED_CSS`), the stylesheet links and the Content-Security-Policy. |
| `page.blood`, `grid.blood` | The deck page and the decks grid: their own CSS (role variables only) and markup. |
| `assets.blood` | The routes that serve `assets/`. |

**Tokens and theme.** `theme.css` adds the mana colours `--mana-white #f3ecd2`, `--mana-blue #2f7fd1`, `--mana-black #2b2530` (edge `#a99fb3`), `--mana-red #d8452e`, `--mana-green #3a9a5a`, and the roles `--pip-w/u/b/r/g` (plus `--pip-b-edge`, `--pip-c`, `--pip-ink`) used for colour pips and nothing else.

**Status colours.** `--status-owned` is `--ok`, `--status-proxy` is `--info`, `--status-missing` is `--seal`. Owned, proxy and missing bars, badges, dots and filters use these and nothing else.

**Header mark.** An inline SVG (`MARK` in `chrome.blood`): a card outline at 63:88 holding a thin red eye seal ringed by 24 wedges, five mana diamonds (white, blue, black, red, green, from the `--pip-*` roles) and the MARDUK wordmark in the title font. The deck page and the grid use the same markup; it links to `/decks`.

**How the assets are served.** `GET /assets/tokens.css`, `GET /assets/theme.css` and `GET /assets/fonts/<name>.woff2` read the files on each request from the assets directory: `$MARDUK_ASSETS`, else `assets/` beside the executable, else `~/.repositories/marduk/assets`. Content types are `text/css; charset=utf-8` and `font/woff2`; fonts are cached for a year (`immutable`), stylesheets for an hour. They need no header (they are plain GETs), only plain file names are accepted, and a missing file is a 404. With `MARDUK_TAILNET_PORT` unset, `/assets` is shared on the tailnet next to `/decks`. The pages' Content-Security-Policy allows own styles, own fonts, Scryfall card images and nothing else.
