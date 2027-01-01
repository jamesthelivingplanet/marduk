<p align="center"><img src="assets/icon.svg" width="120" alt="Marduk logo"></p>

# Marduk

**A Commander deck tool for AI agents. Save a decklist, ask questions about it, get numbers that code computed. Written in Blood.**

`Blood 0.0.23` · `pre-alpha language` · `UTCP + MCP` · `one binary` · `SQLite`

Marduk saves Commander decklists, caches [Scryfall](https://scryfall.com/docs/api) card data per card (shared by every deck), and answers small
questions about a deck as tools: mana curve, color pips and identity, lands, commander legality. **Code computes every number; the agent only
explains them.** It also serves a self-contained web page per deck for studying the cards.

It speaks two tool protocols on one port, with the same eight tools in both: **UTCP** (`GET /utcp`, `POST /tools/<name>`) and **MCP** (`POST /mcp`).

> **Honest note:** Blood is a pre-alpha language and its standard library is unaudited. Marduk listens on `127.0.0.1` only and has no login:
> put a private network or a proxy in front of it, never the open internet.

## Tools

| Tool | Arguments | Answers |
|---|---|---|
| `save_deck` | `decklist`, optional `name`, `deck_id`, `statuses`, `moxfield_url`, `owner` | `deck_id`, `owner`, curve, colors, lands and commander legality, plus `status_summary` and `statuses_changed`. With `deck_id` it replaces that deck's list (new list version, new snapshot) |
| `get_deck` | `deck_id`, optional `only` (`owned`, `proxy` or `missing`) | the deck's `owner`, every card with `qty`, `commander`, `owned`, `proxy`, `missing`, a `summary` (with `missing_total_usd`, `missing_unpriced`, `prices_as_of`), per-card `price_usd` and `buy_url`, the Moxfield link; with `only=proxy` or `missing` also `text`, one `qty name` line per card. Prices older than 24 h are refreshed from Scryfall first (old ones are kept, with `prices_error`, if Scryfall fails) |
| `set_status` | `deck_id`, optional `set` + `names`, optional `cards` | changes which copies are owned, proxies or missing; the list and `list_version` do not change |
| `get_curve` | `deck_id` | mana value counts of nonland cards, average mana value |
| `get_colors` | `deck_id` | color pips, hybrid/Phyrexian buckets, color identity per color, commander identity, off-identity cards |
| `get_lands` | `deck_id` | land count, modal double-faced spell-lands counted apart, basics by name, nonbasics, lands by type line |
| `list_decks` | none | saved decks, their owner, list version, how many cards are owned, proxy and missing, and last snapshot date (no Scryfall access) |
| `delete_deck` | `deck_id` | **does not delete.** Returns the deck's name, commanders, card count and `view_url`; the agent tells the user to press *Delete deck* on the page |

Every deck reply carries a `view_url`. `save_deck` and `set_status` take their arguments in a `body` object (they are too long for a URL); the other
tools take flat arguments (`deck_id`, `only`). Plain query-string arguments work for the flat ones.

## Card status (owned, proxy, missing)

Each card of a deck has copies that are owned, proxies, or missing. A card with no status is fully owned, so existing decks need nothing. For every card
`owned + proxy + missing` must equal its copies in the list (a count left out is 0); if any card in a call breaks that, or a name is not in the deck or
matches two cards, the whole call is rejected, nothing is saved, and the error names the cards. Names ignore case and punctuation, and a double-faced
card can be named by its front face; the list's own spelling comes back. The commander is a card like any other.

- `set_status` takes `set` (`owned`, `proxy` or `missing`) with optional `names` (all copies of those cards; no names means the whole deck), and/or
  `cards: [{name, owned, proxy, missing}]` for an exact split. `set` is applied first, then `cards`.
- `save_deck` can carry `statuses` (same shape as `cards`) and `moxfield_url` (`https://moxfield.com/decks/...`; an empty string clears it). Sending the
  same list again with only these keeps `list_version`.
- `save_deck` also takes an optional `owner`: plain text such as a first name, 1 to 40 characters, none of `< > " ' &` and no control characters (anything else is rejected with `invalid_owner`). An empty or omitted `owner` keeps the current one; a new deck starts as `James`. Changing only the owner keeps `list_version`, the list and its dates. There are no accounts: the owner is just a label.
- Statuses never change the list, its version or its dates. When `save_deck` changes the list, statuses of cards no longer in it are dropped, and if a card
  now has fewer copies than its proxy + missing, `missing` shrinks first, then `proxy`; each change is listed in `saved.status_adjusted`.

## Quick start

```sh
blood test && blood check && blood lint
blood build marduk.main -o marduk      # needs Blood 0.0.23 (see package.lock) and clang + lld
./marduk                               # listens on 127.0.0.1:8491
examples/save-example.sh               # saves examples/example-deck.txt and prints the deck page link
```

`marduk.service` is a systemd user unit template (copy it to `~/.config/systemd/user/`, adjust `ExecStart`).
Settings are environment variables:

| Variable | Default | |
|---|---|---|
| `MARDUK_DB` | `~/.local/share/marduk/marduk.db` | SQLite file: one row per card, shared by all decks |
| `MARDUK_ASSETS` | `assets/` beside the binary | directory with `tokens.css`, `theme.css` and `fonts/` (see [DESIGN.md](DESIGN.md)) |
| `MARDUK_TAILSCALE` | on | `off` skips all Tailscale sharing (see below) |
| `MARDUK_TAILNET_PORT` | unset | share the whole service on this one tailnet port (see below) |

## UTCP and MCP

- **UTCP:** `GET /utcp` serves the manual; each tool is `POST /tools/<name>` with a JSON body.
- **MCP:** `POST /mcp` speaks MCP over streamable HTTP (stateless: one JSON answer per POST, no session; `GET` and `DELETE` answer `405`). The
  server name is `marduk`, with the same eight tools, names, descriptions and input schemas as `/utcp`: both are built from one list (`specs()` in
  `manual.blood`). Tool failures come back as MCP tool errors (`isError: true`).

Neither endpoint has a token of its own: who can reach the port is the network's job.

## Decklist format

`1 Card Name` per line (also `1x`, a bare name, a trailing `(SET) 123`, `*F*`). The commander (two for partners) goes under a
`Commander` header (ends at a blank line or the next header), or carries `*CMDR*` or `[Commander]` at the end of its line.
Sideboard, maybeboard and companion sections are counted and ignored. Lines that can't be read come back in `unparsed_lines`.
`examples/example-deck.txt` shows the shape.

## Deck page

The look follows a small design system ([DESIGN.md](DESIGN.md)): `tokens.css`, `theme.css` and the self-hosted fonts are plain files in `assets/`, served at `/assets/...` (keep the directory beside the binary, or set `MARDUK_ASSETS`); the pages make no request to anything but those and Scryfall card images.

Every reply's `view_url` (`http://127.0.0.1:8491/decks/<deck_id>`) is one self-contained HTML page (about 60 KB for 100 cards, no libraries; styles and fonts come from `/assets`).
Cards show as Scryfall images (lazy-loaded; offline they fall back to a text face). Hover tilts a card with a holographic shine; press and hold a card
for about 300 ms to lift it and move it around, and it snaps back to its place on release (a plain click opens the large view with flip for double-faced cards and prev/next). Card names there and in the list link to Scryfall. A Categories / Whole deck / List switch
groups the cards (creatures, instants, sorceries, artifacts, enchantments, planeswalkers, lands) or shows one grid with the commander first. A panel
shows the curve, pips, lands and commander checks from the same code-computed numbers, with the "cards as of" date. Incomplete decks show a banner,
the snapshot's numbers labelled with their list version, and the unknown cards as dashed placeholders.

Status on the page: a summary line (`X owned · Y proxy · Z missing of N`), an All / Owned / Proxy / Missing filter that applies to the grid and the list,
and a small badge on cards with proxy or missing copies. With the Proxy or Missing filter on, *Copy list* copies one `qty name` line per card using that
status's count. The *List* tab is a table (qty, name, type, mana value, and owned / proxy / missing steppers that move a copy between columns); tick rows
and use *Mark selected* to set them all at once. Changes are saved with `POST /decks/<id>/status` (it needs the `X-Marduk: status` header, like delete,
and runs the same code as `set_status`); errors show inline. The side panel has a Moxfield link field (`POST /decks/<id>/moxfield`, same header; empty
clears it) and a *Copy for Moxfield* button that copies the decklist (a Commander section, then `qty name` lines) and opens the saved Moxfield link, or
moxfield.com when there is none. Marduk makes no calls to Moxfield.
The card popup has a *Status* dropdown (Owned / Proxy / Missing) that sets all copies of that card; a split card shows a disabled *Mixed (…)* option, and the List tab has the per-copy steppers.

Prices: each card image has a price chip (top right) and the List tab a Price column, both linking to the TCGplayer purchase link Scryfall gives (or the
Scryfall page when it has none); no chip when Scryfall has no USD price. With the Missing filter on, the summary shows the missing total (price x missing
copies) and how many missing cards have no price. A note says prices are for Scryfall's default printing of the name, not the printing you own, with their date.

## Decks grid

`GET /decks` is a page with one tile per saved deck: the commander's card art (from the card data already cached; a plain box when there is none), the
deck name, color identity pips, an owned / proxy / missing bar with the counts as text (`52 / 0 / 48`), what the missing cards would cost at the stored
prices (`$147.91 to buy`, plus `2 unpriced` when some missing cards have no price; nothing when nothing is missing) and the owner. A tile links to the
deck page. The grid reads only the database: no Scryfall request and no price refresh. A filter bar at the top has *All* and one button per owner;
filtering happens in the browser and nothing is remembered. `/` is not a route (as before); the deck page has a *← Decks* link back to the grid.

The deck page's side panel has an Owner field (`POST /decks/<id>/owner` with `{"owner": "..."}`, header `X-Marduk: status`, same rules as `save_deck`,
answers with the `get_deck` JSON).

Deleting a deck is the person's action: the page's *Delete deck…* button opens a confirm dialog and then calls `POST /decks/<id>/delete` (it needs
the `X-Marduk: delete` header, which a cross-site form post can't send). The agent's `delete_deck` tool only describes the deck. Cards stay cached.
Anyone who can open a deck page can delete that deck.

## Sharing on Tailscale (optional)

On start the service runs `tailscale serve --bg --https=8491 --set-path=/decks http://127.0.0.1:8491/decks`, so deck pages open for everyone on the
tailnet at `https://<machine>.<tailnet>.ts.net:8491/decks/<deck_id>` (tailnet only, never Funnel). Only `/decks/...` is proxied; the tool endpoints
(`/tools/*`, `/mcp`, which write), the manual and `/healthz` stay on loopback. `view_url` is the tailnet URL when the share worked and the loopback URL
otherwise. `MARDUK_TAILSCALE=off` skips all of this. The serve entry stays when the service stops; remove it with
`tailscale serve --https=8491 --set-path=/decks off`.

To let remote agents call the tools, set `MARDUK_TAILNET_PORT=<port>`: the service then runs `tailscale serve --bg --https=<port> http://127.0.0.1:8491`,
so the **whole** service (pages, `/utcp`, `/tools/*`, `/mcp`) is on that one tailnet port, and page links and the manual's tool URLs use that address.
The tools write (`save_deck` replaces decks), so who may reach that port is the Tailscale ACL's job.

## How it behaves

- Scryfall `POST /cards/collection`, up to 75 cards per request, 100 ms between requests, `User-Agent` and `Accept` set.
- Every fetch also stores the card's USD price (`prices` table). When a deck is read (get_deck, the deck page), prices missing or older than 24 h are asked for again in
  the same batched collection call; if Scryfall fails the old price is kept and dated (`prices_as_of`, `prices_error`).
- Only cards not in the cache are fetched. A cached card older than 30 days is fetched again the next time a deck using it is asked about (best
  effort: if Scryfall can't be reached the old copy is used, `cards_as_of` shows its age and the reply says so).
- No queue. A card that can't be fetched is `not_fetched` and tried again on the next request. A name Scryfall doesn't know is `not_found`.
- Scryfall down: answers come from the cache; legality is only "as of" the oldest cache date among the deck's cards. If some cards are unknown the
  reply is `status: incomplete`: the last saved snapshot with its date and list version, plus `unknown_cards`. A deck with no complete snapshot gets no numbers.
- Pips are counted from the front face (both halves of split cards). Generic, `X` and snow symbols are not pips. Commanders are listed apart and
  excluded from the curve, pips and land counts.
- Requests to Scryfall time out after about 12 s (3 s to connect). Double-faced and split cards are looked up by front-face name (`Fire`), because
  Scryfall's collection endpoint does not know `Fire // Ice`.

## Tests

`blood test`: 65 unit tests, all in memory (a stubbed HTTP client stands in for Scryfall, SQLite runs in memory). `NOTES.md` is a friction log of
Blood 0.0.23 surprises met while building this.

## License

MIT
