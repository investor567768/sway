#!/usr/bin/env bash
# Deploys Sway to the Gno Onyx testnet under your own address, one step at a time.
# Run inside Ubuntu (Windows Terminal on Windows): it asks for your key password.
#
#   deploy.sh prepare          copy this repository, switch package paths to your address, run all tests
#   deploy.sh power | ledger | sway | demodao | demokit | opendao | guardeddao | playground
#                              deploy one package (order: power, ledger, sway, demokit, then the DAOs)
#   deploy.sh status           show which packages are on chain
#   deploy.sh balance          show your balance
#   deploy.sh story <dao> <step>
#       dao:  demodao | opendao | guardeddao
#       step: setup | propose | vote | ann | di | undo | execute
#   deploy.sh play <Function> [args...]
#                              call any function of the open playground DAO, for example:
#                              deploy.sh play Reset      deploy.sh play Hand ann bob
set -e
ADDR=g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg
KEY=sway-onyx
CHAIN=onyx-1
RPC=https://rpc.onyx.testnets.gno.land:443
WEB=https://onyx.testnets.gno.land
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$HOME/sway-deploy"
GNO="$HOME/.gno/bin/gno"
GNOKEY="$HOME/.gno/bin/gnokey"

pkgpath() {
  case "$1" in
    power|ledger|demokit) echo "gno.land/p/$ADDR/sway/$1" ;;
    sway)                 echo "gno.land/r/$ADDR/sway" ;;
    demodao|opendao|guardeddao|playground) echo "gno.land/r/$ADDR/sway/$1" ;;
  esac
}
pkgdir() {
  case "$1" in
    power|ledger|demokit) echo "p/$1" ;;
    *) echo "r/$1" ;;
  esac
}

check() {
  echo "--- Checking whether $1 is on chain"
  local out
  if out="$("$GNOKEY" query vm/qfile -data "$1" -remote "$RPC" 2>&1)"; then
    echo "--- YES: $1 is live."
  else
    echo "--- NO: $1 is not on chain. The reply was:"
    echo "$out" | tail -n 5
  fi
}

addpkg() {
  local path; path="$(pkgpath "$1")"
  echo "--- Deploying $path"
  if "$GNOKEY" maketx addpkg -pkgpath "$path" -pkgdir "$OUT/$(pkgdir "$1")" \
    -gas-fee 2000000ugnot -gas-wanted 90000000 -broadcast \
    -chainid "$CHAIN" -remote "$RPC" "$KEY"; then
    echo "--- Live: $WEB/${path#gno.land/}"
  else
    echo "--- The reply did not come back cleanly (often a slow connection)."
    sleep 8
    check "$path"
  fi
}

call() {
  local dao="$1" fn="$2"; shift 2
  local path; path="$(pkgpath "$dao")"
  echo "--- $dao: $fn $*"
  args=()
  for a in "$@"; do args+=(-args "$a"); done
  "$GNOKEY" maketx call -pkgpath "$path" -func "$fn" "${args[@]}" \
    -gas-fee 2000000ugnot -gas-wanted 60000000 -broadcast \
    -chainid "$CHAIN" -remote "$RPC" "$KEY"
  echo "--- DAO page:   $WEB/${path#gno.land/}"
  echo "--- Sway check: $WEB/r/$ADDR/sway:check/$path"
}

story() {
  local dao="$1"
  case "$2" in
    setup)   call "$dao" Setup ;;
    propose) call "$dao" DemoPropose bob bob 1000 ;;
    vote)    call "$dao" DemoVote 1 bob ;;
    ann)     call "$dao" DemoDelegate ann bob ;;
    di)      call "$dao" DemoDelegate di bob ;;
    undo)    call "$dao" DemoUndelegate di ;;
    execute) call "$dao" Execute 1 ;;
    *) echo "Steps: setup propose vote ann di undo execute"; exit 1 ;;
  esac
}

case "$1" in
  prepare)
    rm -rf "$OUT"
    cp -r "$SRC" "$OUT"
    cd "$OUT"
    find . -type f \( -name '*.gno' -o -name 'gnomod.toml' \) -print0 | xargs -0 sed -i \
      -e "s#r/sway/sway#r/$ADDR/sway#g" \
      -e "s#gno.land/r/sway/#gno.land/r/$ADDR/sway/#g" \
      -e "s#/r/sway/#/r/$ADDR/sway/#g" \
      -e "s#gno.land/p/sway/#gno.land/p/$ADDR/sway/#g"
    echo "--- Paths now used:"
    grep -h '^module' p/*/gnomod.toml r/*/gnomod.toml
    if grep -rn --include='*.gno' -e 'gno.land/r/sway/' -e 'gno.land/p/sway/' -e '"/r/sway/' . ; then
      echo "STOP: some old paths were not replaced"; exit 1
    fi
    echo "--- Running all tests on the renamed copy"
    "$GNO" test ./...
    echo "PREPARED."
    ;;
  power|ledger|sway|demodao|demokit|opendao|guardeddao|playground) addpkg "$1" ;;
  status)
    for p in power ledger sway demodao demokit opendao guardeddao playground; do check "$(pkgpath $p)"; done ;;
  balance) "$GNOKEY" query "bank/balances/$ADDR" -remote "$RPC" ;;
  story) story "$2" "$3" ;;
  play)  shift; call playground "$@" ;;
  *) echo "Use: prepare | power | ledger | sway | demodao | demokit | opendao | guardeddao | playground | status | balance | story <dao> <step> | play <Function> [args]"; exit 1 ;;
esac
