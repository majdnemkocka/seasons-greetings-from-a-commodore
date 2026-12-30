# Christmas tree

Hungarian original: [README.hu.md](README.hu.md). It describes the first version of the scene, with the measurements of that time; this page describes the current one.

Starts from the last picture of the zoom and ends in a single white point, which becomes the candle flame.

## What you see

1. The yellow room darkens in a dither pattern while a string of lights comes on from the bottom up.
2. The lights colour the green foliage, and the tree starts to turn.
3. Waves of light run along the tree on the beat.
4. The lights leave the tree and circle it as a spiral in space.
5. The spiral closes to a ring, then to one white point.

## How it works

- **Mode:** multicolor characters.
- **Rotation:** 16 phases are 16 character sets. After 22.5 degrees the tree matches itself again, so turning it only means changing `$d018` and `$dd00`.
- **Light on the tree:** the colours of all 208 foliage cells are calculated again in every frame (half of the rows per frame during the spiral). Each cell stores which bulb dominates it and how strongly; this is combined with a light level for each row.
- **String of lights:** 40 visible lights from 8 multiplexed multicolor sprites, with positions from a table.
- **Spiral:** 24 lights (8 spokes, 3 turns), calculated in 3D in real time with table-of-squares multiplication. Lights at the back go behind the tree.
- **Music:** Jingle Bells (J. Pierpont, 1857) in a new arrangement on the shared player in `../zene`.

Built by the top-level `build.sh`; `./ujra.sh fa` rebuilds only this part and the disk. Switches for tests: `MERES=1` measures raster load, `LASSU=1` simulates a loading delay of 5 seconds.

## Joining the other scenes

- **In:** `jmp $0810`, interrupts off. VIC bank 1, screen `$5800`, characters `$5000`, multicolor. Files F1, F1b, F2 and F3 load under the picture of the room, F4 to F7 during the scene.
- **Out:** `jmp $a000`, interrupts off. Black picture, VIC bank 3, `$d018=$02`. Only sprite 0 is visible: the white point at the centre of the screen.
- About 29 KB on disk, the largest of the six later scenes.
