# Snowfall and logo

Hungarian original: [README.hu.md](README.hu.md).

The opening: the logo appears in falling snow, gets covered, time stops, and the camera goes around it. Part of the full demo; it takes over the screen from the loading screen within one frame.

- `src/main.asm`: timeline, flakes, logo, morphing, background, interrupts
- `src/atkot.asm`, `src/atvet.asm`, `src/motor.asm`: handover from the loading screen's snow
- `src/sound.asm`: sound
- `tools/logo.py`: frames of the 3D logo and the order in which snow covers it
- `tools/tiles.py`: background patterns, snow sprites, path tables, timeline

## How it works

- **Logo:** multicolor characters. Seen from the front it has its own character set, and the `morph` routine rewrites that set a few characters at a time. Each character changes in 16 steps. Snow grows upwards in the order it lands on the 3D model.
- **Snow:** 80 flakes from 8 sprites, in two groups of four that fall at different speeds. There are 10 rows, 27 raster lines apart, and the top and bottom borders are open. Each of the 8 sprite columns is a different depth, with its own size, colour and sideways speed. Behind them a 64x24 pixel character pattern scrolls as distant snow.
- **Frozen time:** when the snow stops, the two groups arrive exactly on the same lines, so one interrupt chain is enough during the turn.
- **The turn:** 49 pre-rendered frames cover -90 to 90 degrees. The other half uses mirrored character sets in the other VIC bank. The front four sprite columns drift left and the back four right. Each flake image is blurred by the distance it moves in a frame.
- **Sound:** soft filtered wind and bells (In dulci jubilo) with an echo one octave higher. When time slows down, the pitch drops with it.
