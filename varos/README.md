# Santa over the city

Hungarian original: [README.hu.md](README.hu.md). It describes the first version of the scene, with the measurements of that time; this page describes the current one.

Starts in the smoke and stars of the candle and ends at the dark wall of a cathedral.

## What you see

1. The camera comes down from the stars to a small snowy town, and the moon rises.
2. Santa arrives with the reindeer. The first one's red nose lights the roofs below.
3. Presents fall into the chimneys on the beat, and each house they reach lights up floor by floor.
4. Two lines appear in the sky: "RUDOLPH IS HERE." and "HIS SONG IS STILL UNDER COPYRIGHT."
5. The cathedral wall covers the sky, snow falls and three bells ring while the next scene loads.

## How it works

- **Mode:** hires characters with a separate colour for each cell, 38 columns, two screen buffers.
- **Scrolling:** the city moves 2 pixels per frame. Colour RAM cannot be double buffered, so the code copies it racing the beam.
- **Depth:** a distant blue skyline from 7 sprites, the city, and black silhouettes in front from sprites again. The sky with the moon and stars sways slowly by 0 to 7 pixels, the limit of the fine-scroll register.
- **Camera:** FLD lowers the camera line by line, without character-sized jumps.
- **Nose light:** a patch of 17x9 cells with real shadows (`src/fo.asm`, `feny`). The code knows the roofline of each map column and follows the steepest blocking ray outwards from the nose, so a house behind a taller one stays dark. The calculation takes three frames and appears together with the next colour copy.
- **Sleigh:** 8 sprites in two rows, with 8 gallop phases.
- **Skyline and cathedral:** the wall covers the sprite skyline by erasing it from the sprite images (`src/takar.asm`).
- **Music:** Up on the Housetop (B. Hanby, 1864).

Built by the top-level `build.sh`; `./ujra.sh varos` rebuilds only this part and the disk. Switches for tests: `MERES=1` measures raster load, `LASSU=1` simulates a loading delay of 5 seconds.

## Measured in VICE 3.7.1

No missed frame during the music. The heaviest frame uses 146 of 156 units, where one unit is two raster lines. Not tested on real hardware.

## Joining the other scenes

- **In:** `jmp $0810`, interrupts off, in the state described in the [candle README](../gyertya/README.md). Two disk files, 12,450 bytes packed. V1 fills memory exactly up to `$3c00`, where the loader starts.
- **Out:** `jmp $0810`, interrupts off, `$01=$35`, VIC bank 2, black picture. **The falling flakes stay on screen:** the next scene reads their positions from the VIC registers.
