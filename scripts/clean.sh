#!/usr/bin/env bash

# Always run from the repository root, wherever this script is invoked from
cd "$(dirname "$0")/.." || exit 1

# Clean the virtual environment
if [ -f "documentation-builder/bin/activate" ]; then
  source documentation-builder/bin/activate
  make clean
  deactivate
fi

rm -rf documentation-builder
rm -rf build
