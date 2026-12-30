# Loading screen, snowfall, village, zoom

Hungarian original: [README.hu.md](README.hu.md).

The first part of the demo, from the boot program to the yellow room behind the window. The other scenes also use its loader.

## Folders

| Folder | Contents |
|---|---|
| `boot/` | start program, installs the loader |
| `keret/` | the loading screen that gets snowed in (`$c400`) |
| `kozos/` | snow engine and bells, shared by the opening and the transition |
| `nyito/` | snowfall and logo, see [its README](nyito/README.md) |
| `hid/` | transition from the logo to the village (`$a400`) |
| `falu/` | the snowy village, see [its README](falu/README.md) |
| `zoom/` | the cat's window and the flight into the room (`$8000`) |
| `betolto/` | configuration and sources used from Bitfire (BSD 3-Clause), and a small raw loader made from it (`nyers.asm`) |
| `tools/` | frame capture through the VICE binary monitor, search for frozen frames |

## How it works

- **Loading screen:** a hires bitmap. Its flakes are drawn into the bitmap, and a sprite layer of double-width flakes falls with them, which costs very little CPU time while the disk loads.
- **One snowfall, two programs:** the opening and the transition compile the same snow source with the same zero-page variables and buffers. That is why the flakes can pass from one program to the next without a jump.
- **Transition:** the snowed-in logo stays on screen while the village is unpacked. The village then rises from below with FLD. A CIA 2 timer NMI writes `$d011` during the rise, and an invalid video mode (ECM and bitmap together) hides the last character row, so the picture appears pixel line by pixel line. At the end the flake positions are handed to the village's own snow.
- **Zoom:** 52 pre-drawn frames in multicolor character mode, each with its own character set and screen. The right half mirrors the left. The frames are packed to about 20 KB and unpacked into three screen buffers. The window frame and the room behind it move at different depths.

## Rules for scenes

- Keep `$00` at `$37` and `$dd02` at `$3f`. Write only `$00`-`$03` to `$dd00`.
- The loader cannot load under `$d000`-`$dfff`. It owns `$3c00`-`$3df8` and `$c0`-`$ca`.
- The village does not load while it plays, because it uses the whole frame.
