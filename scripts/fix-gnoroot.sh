#!/usr/bin/env bash
# Downloads only the parts of the official Gno v1.8.1 source that the tools need
# (built-in libraries + example packages) into ~/.gno/src. Safe to run again.
set -e
SRC="$HOME/.gno/src"
if [ ! -d "$SRC/.git" ]; then
  echo "--- Downloading Gno v1.8.1 libraries (only the needed folders)"
  rm -rf "$SRC"
  git clone --depth 1 --branch v1.8.1 --filter=blob:none --sparse https://github.com/gnolang/gno.git "$SRC"
fi
cd "$SRC"
git sparse-checkout set gnovm/stdlibs gnovm/tests/stdlibs examples
echo "--- Check: built-in testing library present?"
ls -d gnovm/stdlibs/testing
echo "LIBRARIES READY"
