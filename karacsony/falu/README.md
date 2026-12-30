# The snowy village

Hungarian original: [README.hu.md](README.hu.md).

Part of the full demo; the transition in `hid/` starts it, so it does not run alone.

- **Mode:** 320x200 hires bitmap, two colours per cell. Both VIC banks hold the same picture. Flakes are always drawn into the hidden one.
- **Memory:** the second bitmap lies under `$d000`, so the main program runs with I/O switched off (`$01=$34`) and the interrupts switch it back on.

## Light

- There are 17 windows and 3 street lamps. Each light has its own level, target and speed. `tools/score.py` holds the light score, tied to the melody and the kick drum.
- A light fades in fine steps. On window glass, every second step alternates two neighbouring colours frame by frame, but only while the light is changing. A steady light always moves to a solid colour. Walls and snow never alternate.
- A cell is written only if its colour changes. If the frame runs out of time, colouring continues in the next frame, and lights that flash to the music go first.
- Small animations (rocking chair, dancers, cat, smoke) have their own timing. At most three are redrawn per frame (`JOBMAX`).

## Snow

There are 46 flakes, drawn in software: 28 far, 11 middle and 7 near. Unrolled code erases them, and the drawing routine writes the addresses into that code.

## Source

- `tools/draw.py` draws the picture. The concept images are in `art/`.
- `tools/convert.py` makes colour maps, fades, halos, smoke and window animations.
- `src/tricks.asm` plays the light score; `src/main.asm` handles snow, sprite rows, borders and smoke.

## Measured in VICE 3.7.1

No missed frame in the 3600 frames of the scene, in several runs. A stop of 3 frames remains just before, when the village takes over from the transition. Not tested on real hardware.
