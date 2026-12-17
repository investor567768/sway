#!/usr/bin/env bash
# Deploys Sway to the Gno Onyx testnet under your own address.
# Put "mainnet" first to use Gno.land mainnet instead (chain gnoland-1), for example:
#   deploy.sh mainnet balance      deploy.sh mainnet upgrade      deploy.sh mainnet status
# Run inside Ubuntu (Windows Terminal on Windows).
#
#   deploy.sh prepare        copy this repository, switch package paths to your address, run all tests
#   deploy.sh upgrade        deploy everything that is not on chain yet, in order, then set up the
#                            three DAOs. Asks for your key password ONCE. Safe to run again.
#   deploy.sh status         show which packages are on chain
#   deploy.sh balance        show your balance
#   deploy.sh <name>         deploy one package: power ledger view daokit checker open guarded playground
#   deploy.sh story <dao> <step>
#       dao:  open | guarded
#       step: setup | propose | vote | ann | di | undo | execute
#   deploy.sh film           run the whole takeover in both DAOs for the demo video (password once)
#   deploy.sh play <Function> [args...]
#                            call any function of the open Playground DAO, for example:
#                            deploy.sh play Reset      deploy.sh play Hand ann bob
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
ORDER="power ledger view daokit checker open guarded playground"
PW=""
FEE_PKG=2000000ugnot
FEE_CALL=2000000ugnot
NET=testnet
if [ "${1:-}" = "mainnet" ]; then
  shift
  NET=mainnet
  CHAIN=gnoland-1
  RPC=https://rpc.gno.land:443
  WEB=https://gno.land
  # Mainnet floor is 0.001 ugnot per gas; these fees are about 5x that, to stay safe under load.
  FEE_PKG=500000ugnot
  FEE_CALL=300000ugnot
fi

pkgpath() {
  case "$1" in
    power|ledger|view|daokit)  echo "gno.land/p/$ADDR/sway/$1" ;;
    checker)                   echo "gno.land/r/$ADDR/sway/checker" ;;
    open|guarded|playground)   echo "gno.land/r/$ADDR/sway/dao/$1" ;;
    *) echo "unknown package: $1" >&2; exit 1 ;;
  esac
}
pkgdir() {
  case "$1" in
    power|ledger|view|daokit) echo "p/$1" ;;
    checker)                  echo "r/checker" ;;
    *)                        echo "r/dao/$1" ;;
  esac
}

# gnokey reads the password from stdin when PW is set (upgrade), otherwise it asks.
key() {
  if [ -z "$PW" ]; then "$GNOKEY" "$@" "$KEY"; return; fi
  # A slow connection can time out while gnokey reads the account, BEFORE anything is sent.
  # Only that case is retried (up to 5 tries), so a transaction is never sent twice.
  local try out rc
  for try in 1 2 3 4 5; do
    out="$(printf '%s\n' "$PW" | "$GNOKEY" "$@" -insecure-password-stdin "$KEY" 2>&1)"; rc=$?
    if [ $rc -ne 0 ] && printf '%s' "$out" | grep -q "unable to call RPC method abci_query"; then
      echo "(slow connection, trying again: $try of 5)"; sleep 3; continue
    fi
    printf '%s\n' "$out" | grep -v '^Enter password' ; return $rc
  done
  printf '%s\n' "$out"; return 1
}

live() { "$GNOKEY" query vm/qfile -data "$1" -remote "$RPC" >/dev/null 2>&1; }

check() {
  local out
  if out="$("$GNOKEY" query vm/qfile -data "$1" -remote "$RPC" 2>&1)"; then
    echo "--- YES: $1 is live."
  else
    echo "--- NO: $1 is not on chain. The reply was:"
    echo "$out" | tail -n 5
    return 1
  fi
}

addpkg() {
  local path; path="$(pkgpath "$1")"
  if [ ! -d "$OUT/$(pkgdir "$1")" ]; then
    echo "STOP: run 'bash scripts/deploy.sh prepare' first."; exit 1
  fi
  echo "--- Deploying $path"
  if key maketx addpkg -pkgpath "$path" -pkgdir "$OUT/$(pkgdir "$1")" \
    -gas-fee "$FEE_PKG" -gas-wanted 90000000 -broadcast \
    -chainid "$CHAIN" -remote "$RPC"; then
    echo "--- Live: $WEB/${path#gno.land/}"
  else
    echo "--- The reply did not come back cleanly (often a slow connection). Checking the chain..."
    sleep 8
    check "$path"
  fi
}

call() {
  local name="$1" fn="$2"; shift 2
  local path; path="$(pkgpath "$name")"
  echo "--- $name: $fn $*"
  local args=()
  for a in "$@"; do args+=(-args "$a"); done
  key maketx call -pkgpath "$path" -func "$fn" "${args[@]}" \
    -gas-fee "$FEE_CALL" -gas-wanted 60000000 -broadcast \
    -chainid "$CHAIN" -remote "$RPC"
  echo "--- DAO page:   $WEB/${path#gno.land/}"
  echo "--- Sway check: $WEB/r/$ADDR/sway/checker:check/$path"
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

# The whole takeover, for the demo video: Open DAO (guard off), then Guarded DAO (guard on).
# Asks for the key password once. A refused step is expected in the Guarded DAO and does not stop it.
say() { echo; echo "=================================================================="; echo "  $*"; echo "=================================================================="; sleep 2; }
step() { local dao="$1" note="$2"; shift 2; echo; echo ">>> $note"; call "$dao" "$@" || echo ">>> REFUSED ON CHAIN (see the error above)"; sleep 3; }
film() {
  read -rsp "Key password for $KEY (typed once, not shown): " PW; echo
  say "OPEN DAO: Sway guard OFF. 5 members, 100 votes, 1,000 points in the treasury."
  if [ "${FILM_FRESH:-}" = "1" ]; then
    step open "Bob proposes to send all 1,000 points to himself" DemoPropose bob bob 1000
  else
    echo; echo ">>> Bob's proposal #1 (send all 1,000 points to himself) is already open on chain"; sleep 3
  fi
  step open "Bob votes yes with his own 30 votes" DemoVote 1 bob
  step open "Ann hands her 20 votes to Bob (Bob: 50)" DemoDelegate ann bob
  step open "Di hands her 15 votes to Bob (Bob: 65, he can decide alone)" DemoDelegate di bob
  step open "Bob executes his proposal" Execute 1
  say "RESULT: the Open DAO paid all 1,000 points to Bob. Sway shows RED."
  say "GUARDED DAO: Sway guard ON. Same members, same treasury, same takeover."
  step guarded "Bob proposes to send all 1,000 points to himself" DemoPropose bob bob 1000
  step guarded "Bob votes yes with his own 30 votes" DemoVote 1 bob
  step guarded "Ann hands her 20 votes to Bob (Bob: 50)" DemoDelegate ann bob
  step guarded "Di tries to hand her 15 votes to Bob" DemoDelegate di bob
  step guarded "Bob tries to execute his proposal" Execute 1
  say "RESULT: the guard refused the hand-over. The Guarded DAO kept its 1,000 points."
  PW=""
  echo "Sway checker: $WEB/r/$ADDR/sway/checker"
}

upgrade() {
  if [ ! -d "$OUT/r/checker" ]; then
    echo "STOP: run 'bash scripts/deploy.sh prepare' first."; exit 1
  fi
  echo "--- Network: $NET ($CHAIN, $RPC)"
  "$GNOKEY" query "bank/balances/$ADDR" -remote "$RPC" | grep data || true
  read -rsp "Key password for $KEY (typed once, not shown): " PW; echo
  for p in $ORDER; do
    if live "$(pkgpath "$p")"; then
      echo "--- Already live, skipped: $(pkgpath "$p")"
    elif ! addpkg "$p"; then
      echo
      echo "STOPPED at $(pkgpath "$p")."
      echo "On mainnet, a new package can wait in the GPAS review before it is live, and the next"
      echo "package needs it. Check https://gpas.gno.land , then run this same command again later:"
      echo "packages that are already live are skipped."
      PW=""; exit 1
    fi
  done
  echo "--- Waiting 15 seconds so every RPC node has the new packages"
  sleep 15
  echo "--- Setting up the three DAOs (a DAO that is already set up is skipped)"
  call open Setup || echo "--- open: not set up now (already set up, or still waiting in GPAS review)"
  call guarded Setup || echo "--- guarded: not set up now (already set up, or still waiting in GPAS review)"
  call playground Reset || echo "--- playground: not reset now (maybe still waiting in GPAS review)"
  PW=""
  echo
  echo "DONE. Sway checker: $WEB/r/$ADDR/sway/checker"
}

case "$1" in
  prepare)
    rm -rf "$OUT"
    cp -r "$SRC" "$OUT"
    cd "$OUT"
    find . -type f \( -name '*.gno' -o -name 'gnomod.toml' \) -print0 | xargs -0 sed -i \
      -e "s#gno.land/r/sway/#gno.land/r/$ADDR/sway/#g" \
      -e "s#/r/sway/#/r/$ADDR/sway/#g" \
      -e "s#gno.land/p/sway/#gno.land/p/$ADDR/sway/#g"
    echo "--- Paths now used:"
    grep -h '^module' p/*/gnomod.toml r/*/gnomod.toml r/dao/*/gnomod.toml
    if grep -rn --include='*.gno' -e 'gno.land/r/sway/' -e 'gno.land/p/sway/' -e '"/r/sway/' . ; then
      echo "STOP: some old paths were not replaced"; exit 1
    fi
    echo "--- Running all tests on the renamed copy"
    "$GNO" test ./...
    echo "PREPARED."
    ;;
  upgrade) upgrade ;;
  power|ledger|view|daokit|checker|open|guarded|playground) addpkg "$1" ;;
  status)
    for p in $ORDER; do check "$(pkgpath $p)" || true; done ;;
  balance) "$GNOKEY" query "bank/balances/$ADDR" -remote "$RPC" ;;
  story) story "$2" "$3" ;;
  film)  film ;;
  play)  shift; call playground "$@" ;;
  *) echo "Use: prepare | upgrade | status | balance | <package> | story <dao> <step> | play <Function> [args]"; exit 1 ;;
esac
