#!/bin/sh
set -e
cd "$(dirname "$0")"; mkdir -p build
python3 tablak.py; python3 betu.py
acme -f cbm -l build/hid.lab -o build/hid.prg hid.asm
