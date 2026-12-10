#!/usr/bin/env bash
# Plays a Sway demo story on a LOCAL gnodev chain, one step at a time.
# Start gnodev first (see README), then:  story.sh <dao> <step>
#   dao:  demodao | opendao | guardeddao
#   step: setup | propose | vote | ann | di | undo | execute
# Uses gnodev's public test key (test1). It only exists on local dev chains and
# holds no real value. Never use this mnemonic on a real network.
set -e
GNOKEY="$HOME/.gno/bin/gnokey"
KEY=devtest
MNEMONIC="source bonus chronic canvas draft south burst lottery vacant surface solve popular case indicate oppose farm nothing bullet exhibit title speed wink action roast"
DAO="$1"
case "$DAO" in demodao|opendao|guardeddao) ;; *) echo "Use: story.sh <demodao|opendao|guardeddao> <step>"; exit 1 ;; esac
PKG="gno.land/r/sway/$DAO"

if ! "$GNOKEY" list 2>/dev/null | grep -q "$KEY"; then
  echo "--- Adding the local test key ($KEY)"
  printf '%s\n\n\n\n' "$MNEMONIC" | "$GNOKEY" add --recover "$KEY" -insecure-password-stdin -quiet
fi

call() {
  echo "--- $DAO: $1 ${*:2}"
  args=()
  for a in "${@:2}"; do args+=(-args "$a"); done
  echo "" | "$GNOKEY" maketx call -pkgpath "$PKG" -func "$1" "${args[@]}" \
    -gas-fee 1000000ugnot -gas-wanted 60000000 -broadcast \
    -chainid dev -remote 127.0.0.1:26657 -insecure-password-stdin "$KEY"
}

case "$2" in
  setup)   call Setup ;;
  propose) call DemoPropose bob bob 1000 ;;
  vote)    call DemoVote 1 bob ;;
  ann)     call DemoDelegate ann bob ;;
  di)      call DemoDelegate di bob ;;
  undo)    call DemoUndelegate di ;;
  execute) call Execute 1 ;;
  *) echo "Steps: setup propose vote ann di undo execute"; exit 1 ;;
esac
echo "--- Done. Refresh http://localhost:8888/r/sway/$DAO"
