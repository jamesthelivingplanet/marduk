#!/bin/sh
# Saves a decklist through the running service and prints its deck id and page link.
# Usage: examples/save-example.sh [path-to-decklist.txt]   (needs python3 and curl)
f="${1:-$(dirname "$0")/example-deck.txt}"
python3 -c 'import json,sys; print(json.dumps({"decklist": open(sys.argv[1]).read()}))' "$f" |
  curl -s -X POST -H 'Content-Type: application/json' --data @- http://127.0.0.1:8491/tools/save_deck |
  python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("deck_id"), d.get("status")); print(d.get("view_url"))'
