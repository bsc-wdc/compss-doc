#!/usr/bin/env bash

# Always run from the repository root, wherever this script is invoked from
cd "$(dirname "$0")/.." || exit 1

python3 -m pip install --upgrade \
                       -r doc/requirements.txt

echo "---- NOTE ----"
echo "Install pandoc, librsvg2-bin, rsvg-view and myspell-en with your package manager"
echo "--------------"
