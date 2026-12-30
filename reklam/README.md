# The commercial, credits and restart

Hungarian original: [README.hu.md](README.hu.md). It describes the first version of the scene, with the measurements of that time; this page describes the current one.

The white picture of the snowman turns out to be snow on a shop window. Behind it a C64 proves the claims of the 1982 commercial, and the scene ends where the demo began.

## What you see

| On the monitor | What the machine does |
|---|---|
| `RUN` | someone types on the BASIC start screen, and Bach starts |
| 64K MEMORY | the real contents of RAM scroll by, and a counter goes up to 65536 |
| 16 COLORS | a plasma with all 16 colours, two per cell |
| HI-RES GRAPHICS | a shaded tree turning in space, 96x96 pixels, 16 pre-drawn phases |
| SPRITE ANIMATION | the snow in front of the shop winds itself around the tree |
| SOUND SYNTHESIS | an oscilloscope drawn from the real output of SID voice 3 (`$d41b`, `$d41c`) |
| CP/M OPTION | the music stops: "Bdos Err On A: Bad Sector" |

Then everything runs at once, a price tag drops in, and the credits scroll. The shop goes dark, the monitor picture shrinks to a point, the point opens into a snowflake, and the demo starts again.

## How it works

- **Mode:** multicolor bitmap. Up to 32 sprite flakes fall in front of the window.
- **Scrolling credits** (`src/gorg.asm`, `tools/gorg.py`): the bitmap moves up one pixel every two frames. The program writes a separate copy routine for each row at run time, and it copies only where there is text. Eight flakes fall below. At the end a colour wave runs through "I WISH YOU A MERRY XMAS AND A HAPPY NEW C=64 YEAR!".
- **Hidden file:** the code of the credits (R5) waits in the RAM under `$d000` until other effects free their memory.
- **CP/M:** the text and layout follow the original Commodore disk; sources: [1](https://www.pagetable.com/?p=1312), [2](https://www.pagetable.com/?p=1315). The letters are 5 pixels wide (`tools/cpm.py`).
- **Music:** J. S. Bach, Invention No. 13 in A minor (BWV 784), as breakbeat. The credits play the real ending of the piece.

Built by the top-level `build.sh`; `./ujra.sh reklam` rebuilds only this part and the disk. Switches for tests: `MERES=1` measures raster load, `LASSU=1` simulates a loading delay of 5 seconds.

## Update rates

The music and the snow run at 50 frames per second. The effects on the monitor are slower, because each fills a large part of a bitmap. The first version measured 25 for the plasma and the oscilloscope and about 40 for the memory scroll; the credits move at 25.

## Joining the other scenes

- **In:** `jmp $0810`, interrupts off, in the state described in the [snowman README](../hoember/README.md). Five disk files, 18,377 bytes packed: R1, R5, R2, R3, R4.
- **Out:** `src/veg.asm` loads the loading screen again and continues with `jmp $c400`, `A=1`.
