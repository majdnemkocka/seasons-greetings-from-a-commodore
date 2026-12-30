#!/bin/sh
# Forditas: python3 (numpy, pillow) es acme kell hozza.
set -e
cd "$(dirname "$0")"; mkdir -p build
if [ -z "$SKIP_ART" ]; then python3 tools/tiles.py; python3 tools/logo.py; fi
acme -f cbm -l build/labels.txt src/main.asm
