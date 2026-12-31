# Marduk

**A Commander deck tool for AI agents. Save a decklist, ask questions about it, get numbers that code computed. Written in Blood.**

`Blood 0.0.23` · `pre-alpha language` · `UTCP + MCP` · `one binary` · `SQLite`

Marduk saves Commander decklists, caches [Scryfall](https://scryfall.com/docs/api) card data per card (shared by every deck), and answers small
questions about a deck as tools: mana curve, color pips and identity, lands, commander legality. **Code computes every number; the agent only
explains them.** It also serves a self-contained web page per deck for studying the cards.

It speaks two tool protocols on one port, with the same six tools in both: **UTCP** (`GET /utcp`, `POST /tools/<name>`) and **MCP** (`POST /mcp`).

> **Honest note:** Blood is a pre-alpha language and its standard library is unaudited. Marduk listens on `127.0.0.1` only and has no login:
> put a private network or a proxy in front of it, never the open internet.

## Tools

| Tool | Arguments | Answers |
|---|---|---|
| `save_deck` | `decklist`, optional `name`, optional `deck_id` | `deck_id`, curve, colors, lands and commander legality. With `deck_id` it replaces that deck's list (new list version, new snapshot) |
| `get_curve` | `deck_id` | mana value counts of nonland cards, average mana value |
| `get_colors` | `deck_id` | color pips, hybrid/Phyrexian buckets, color identity per color, commander identity, off-identity cards |
| `get_lands` | `deck_id` | land count, modal double-faced spell-lands counted apart, basics by name, nonbasics, lands by type line |
| `list_decks` | none | saved decks, their list version and last snapshot date (no Scryfall access) |
| `delete_deck` | `deck_id` | **does not delete.** Returns the deck's name, commanders, card count and `view_url`; the agent tells the user to press *Delete deck* on the page |

Every deck reply carries a `view_url`. `save_deck` takes its arguments in a `body` object (the decklist is too long for a URL); the other tools
take flat arguments (`deck_id`). Plain query-string arguments work for all of them.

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
| `MARDUK_TAILSCALE` | on | `off` skips all Tailscale sharing (see below) |
| `MARDUK_TAILNET_PORT` | unset | share the whole service on this one tailnet port (see below) |

## UTCP and MCP

- **UTCP:** `GET /utcp` serves the manual; each tool is `POST /tools/<name>` with a JSON body.
- **MCP:** `POST /mcp` speaks MCP over streamable HTTP (stateless: one JSON answer per POST, no session; `GET` and `DELETE` answer `405`). The
  server name is `marduk`, with the same six tools, names, descriptions and input schemas as `/utcp`: both are built from one list (`specs()` in
  `manual.blood`). Tool failures come back as MCP tool errors (`isError: true`).

Neither endpoint has a token of its own: who can reach the port is the network's job.

## Decklist format

`1 Card Name` per line (also `1x`, a bare name, a trailing `(SET) 123`, `*F*`). The commander (two for partners) goes under a
`Commander` header (ends at a blank line or the next header), or carries `*CMDR*` or `[Commander]` at the end of its line.
Sideboard, maybeboard and companion sections are counted and ignored. Lines that can't be read come back in `unparsed_lines`.
`examples/example-deck.txt` shows the shape.

## Deck page

Every reply's `view_url` (`http://127.0.0.1:8491/decks/<deck_id>`) is one self-contained HTML page (about 60 KB for 100 cards, no libraries).
Cards show as Scryfall images (lazy-loaded; offline they fall back to a text face). Hover tilts a card with a holographic shine, cards can be dragged
around (Reset layout puts them back), and a click opens a large view with flip for double-faced cards and prev/next. A Categories / Whole deck switch
groups the cards (creatures, instants, sorceries, artifacts, enchantments, planeswalkers, lands) or shows one grid with the commander first. A panel
shows the curve, pips, lands and commander checks from the same code-computed numbers, with the "cards as of" date. Incomplete decks show a banner,
the snapshot's numbers labelled with their list version, and the unknown cards as dashed placeholders.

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

`blood test`: 30 unit tests, all in memory (a stubbed HTTP client stands in for Scryfall, SQLite runs in memory). `NOTES.md` is a friction log of
Blood 0.0.23 surprises met while building this.

## License

MIT
