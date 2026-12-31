# Blood friction log

Things in Blood 0.0.23 that were missing, broke or surprised me while building this project.

- `blood pkg add http --caps ...` refuses ("authority approval required, no files modified") even when `--caps` lists
  the direct dependency's caps. It does not write the transitive `grants`; I had to write `package.blood` by hand
  from the lines it prints.
- `blood new` does not run `git init` (fine, but the generated `.gitignore` assumes a repo).
- Two `pub fn main` in one namespace are a `duplicate_definition`, and `std.sys.Host` can only be provided at a program root
  (a `main` or a `test`), so a throwaway probe program has to temporarily replace the real `main.blood`.
- `s[a..b].to_owned()` is refused on `str` (a slice of a `str` is already `str`); the hint is clear but `view str`
  vs `str` costs a few round trips.
- `let` is mutable, so a local that is only read still needs `.clone()` when stored in an owned field; borrowed
  params can't be moved into struct literals (`moved_read_param`).
- `blood new` also generates no `blood-lint.json`/CI; `blood lint` leaves ~15 `advice` findings after `--fix` (mostly
  `needless_clone` it could not fix itself, `swappable_str_params`). No warnings remain.
- `try f()` only wraps ONE failure type (`try` wraps exactly one failure ... names 2); a call with two types needs a `catch`
  with one arm per type, and an enum failure type (`http.ClientError`, `sql.Error`, `http.InvalidHeader`) can't be matched
  with `Type { .. }`, only by variant or a bare `e =>` arm. Cost me a few round trips each.
- `sql"...".exec()` returns `i64`, so a function ending in it needs `let _ =`; the error message is clear.
- Same-name `priv fn` in two files of one package is a `duplicate_definition` (privacy is per package namespace, not per file).
- `http.Client.Stub` routes are first-match and `on_post` appends: a test that wants a different reply for the same path
  must call `clear_routes()` first, otherwise the old reply keeps winning (this hid a real bug-shaped failure for a while).
- `std.sys.Host` can only be provided in `main`/`test`; helper layers use `needs`. `http.ClientFetch` (single request, no pool) is the
  right client layer inside a handler on the server reactor; `http.Client.Host` was not needed and not tried.
- `blood test` prints an `unprepared` line per test before running them (noise when piping).
- `utcp-bridge` side: a tool with a `body_field` only gets a body when the model passes that field; flat arguments go to the query
  string, so handlers should accept both (this service does).
- Small gaps: `std.time.Timestamp` has no from-seconds constructor, so I wrote `Timestamp { ns: secs * 1_000_000_000 }` against its
  field. `Map<str, V>` encodes as a JSON object in insertion order, which was exactly what I needed (sorted by hand).
- `std.json.decode` into a struct ignores unknown fields and takes `null`/missing as `Option`, which made Scryfall's huge card
  objects painless. `str.find` fails `NotFound` (not `Option`), `std.text.rfind` too; I wrote a byte-level `rfind_byte` before
  noticing, harmless.
- Not Blood: Scryfall's `/cards/collection` answers `not_found` for full `A // B` names; only the front face works. Found only
  because the review asked for a live call; the stub tests had passed with full names.
- Nothing crashed or miscompiled; every failure above was a diagnostic I could act on.
- `std.sys.Command` is a plain struct (set `.args`, `.timeout_ns`), which is nice; `Process.run` fails with two error types so it needs `let x: Option<Output> = try ...`.
- Struct fields named like JSON keys `Self`/`DNSName` can't be derived (capitalised, `Self` is reserved), so `std.json.Cursor` was the way to read `tailscale status --json`.
