#!/usr/bin/env bash
# Shows the Sway pages on your own computer, on a LOCAL gnodev chain, before
# anything is deployed. Nothing here touches the Onyx testnet.
#
#   Tab 1:  bash scripts/preview.sh chain     starts the local chain (leave it running)
#   Tab 2:  bash scripts/preview.sh story     plays the takeover on the local chain
#   Then open http://localhost:8888/r/sway/checker in your browser.
#
# Uses gnodev's public test key (test1). It only exists on local dev chains and
# holds no real value. Never use this mnemonic on a real network.
set -e
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GNODEV="$HOME/.gno/bin/gnodev"
GNOKEY="$HOME/.gno/bin/gnokey"
KEY=devtest
MNEMONIC="source bonus chronic canvas draft south burst lottery vacant surface solve popular case indicate oppose farm nothing bullet exhibit title speed wink action roast"

call() {
  local pkg="$1" fn="$2"; shift 2
  echo "--- $pkg: $fn $*"
  local args=()
  for a in "$@"; do args+=(-args "$a"); done
  echo "" | "$GNOKEY" maketx call -pkgpath "gno.land/r/sway/$pkg" -func "$fn" "${args[@]}" \
    -gas-fee 1000000ugnot -gas-wanted 60000000 -broadcast \
    -chainid dev -remote 127.0.0.1:26657 -insecure-password-stdin "$KEY" >/dev/null
}

case "$1" in
  chain)
    cd "$SRC"
    exec "$GNODEV" ./p/power ./p/ledger ./p/view ./p/daokit ./r/checker ./r/dao/open ./r/dao/guarded ./r/dao/playground
    ;;
  story)
    if ! "$GNOKEY" list 2>/dev/null | grep -q "$KEY"; then
      echo "--- Adding the local test key ($KEY)"
      printf '%s\n\n\n\n' "$MNEMONIC" | "$GNOKEY" add --recover "$KEY" -insecure-password-stdin -quiet
    fi
    call dao/open Setup
    call dao/guarded Setup
    call dao/playground Reset
    # Open DAO: Bob gathers votes and empties the treasury.
    call dao/open DemoPropose bob bob 1000
    call dao/open DemoVote 1 bob
    call dao/open DemoDelegate ann bob
    call dao/open DemoDelegate di bob
    call dao/open Execute 1
    # Guarded DAO: the same story; the guard refuses Di's hand-over.
    call dao/guarded DemoPropose bob bob 1000
    call dao/guarded DemoVote 1 bob
    call dao/guarded DemoDelegate ann bob
    call dao/guarded DemoDelegate di bob || echo "--- guarded: refused by the Sway guard, as expected"
    echo
    echo "DONE. Open these in your browser:"
    echo "  http://localhost:8888/r/sway/checker"
    echo "  http://localhost:8888/r/sway/dao/playground"
    ;;
  *) echo "Use: preview.sh chain   (tab 1), then preview.sh story   (tab 2)"; exit 1 ;;
esac
