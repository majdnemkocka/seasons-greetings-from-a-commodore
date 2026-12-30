# Candlelight

Hungarian original: [README.hu.md](README.hu.md). It describes the first version of the scene, with the measurements of that time; this page describes the current one.

Starts from the white point of the tree. It becomes a flame, burns down and goes out, and the camera follows the smoke up to the stars.

## How it works

- **Mode:** extended color mode (ECM) characters. Four background colours and 16 dither densities give 64 light levels.
- **Light field:** the light and shadows of 3 candle heights and 5 flame positions are calculated on a PC and stored as logarithms. The changing strength of the flame is then a single addition per cell, and the room gets brighter or darker in real time.
- **Flame:** 42 lines in 3 layers. Every line is shifted by a travelling wave and the lean of the flame, calculated on the C64.
- **Objects:** 8 multiplexed sprites for the candle, flame, reflections in the glass balls, branch and berries.
- **Smoke:** a ribbon calculated in real time and shown in sprite bands over the full height of the screen. The display is switched off underneath (`$d011=$0b`), so there are no bad lines and the sprite changes always fit.
- **Music:** Silent Night (F. X. Gruber, 1818), without drums and deliberately the quietest part of the demo.

Built by the top-level `build.sh`; `./ujra.sh gyertya` rebuilds only this part and the disk. Switches for tests: `MERES=1` measures raster load, `LASSU=1` simulates a loading delay of 5 seconds.

## Joining the other scenes

- **In:** `jmp $a000`, interrupts off, in the state described in the [tree README](../fa/README.md). One disk file, `$4400`-`$bfe6`, 13,474 bytes packed.
- **Out:** `jmp $0810`, interrupts off, `$01=$35`, VIC bank 3, `$d018=$02`. Black background; the smoke and the stars keep moving from code at `$a000`-`$afff` while the city loads.
