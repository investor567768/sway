#!/usr/bin/env bash
# Installs the official Gno tools (gno, gnokey, gnodev, gnoweb) into ~/.gno/bin
# and makes Ubuntu remember where they are. Safe to run again.
set -e
cd ~
echo "--- Installing Gno tools (official installer)"
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh
grep -q '.gno/bin' ~/.bashrc || echo 'export PATH="$HOME/.gno/bin:$PATH"' >> ~/.bashrc
export PATH="$HOME/.gno/bin:$PATH"
echo "--- Checking"
gno version
gnokey version
echo "GNO TOOLS READY"
