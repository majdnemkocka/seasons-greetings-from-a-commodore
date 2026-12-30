# Snowman

Hungarian original: [README.hu.md](README.hu.md). It describes the first version of the scene, with the measurements of that time; this page describes the current one.

Starts from the white of the rose window and ends white again, when a snowball hits the camera.

## What you see

1. A snowstorm on white clears in the middle: a yard at night, a house, a lamp, two children and a bare snowman.
2. The snowman gets a face, arms, a scarf, a string of lights and a hat.
3. It dances, bends, twists and jumps, and the children dance with it. Three snowballs hit it on the beat. The snow in front reads "FROSTY'S SONG MELTED IN LEGAL REVIEW."
4. At the end a snowball bursts on the camera and paints the picture white.

## How it works

- **Mode:** multicolor bitmap.
- **Body:** 120 lines, redrawn by unrolled code that the C64 generates from `$e000`. Each line comes from a table of 16 elastic shapes in 16 horizontal positions. The top 80 lines are redrawn in every frame. The bottom 40 have 8 positions and are redrawn in two halves, at 25 frames per second.
- **Movement:** lean, twist and squash are three separate spring models. Higher lines follow the lower ones with a delay, and this makes the body bend and twist.
- **Lights:** 34 bulbs run around the body, in front and behind, with a dynamic sprite multiplexer. The remaining sprites make the face, scarf, arms and hat.
- **Snow on the camera:** a pixel-exact circle with a noisy edge, calculated with logarithm tables.
- **Music:** Deck the Halls (traditional) as electro swing, with the sound of an old gramophone at the start.

Built by the top-level `build.sh`; `./ujra.sh hoember` rebuilds only this part and the disk. Switches for tests: `MERES=1` measures raster load, `LASSU=1` simulates a loading delay of 5 seconds.

## Measured in VICE 3.7.1

No missed frame, but the machine is practically full: the peak is 155 of 156 units, where one unit is two raster lines. A new effect only fits if something else goes. Not tested on real hardware.

## Joining the other scenes

- **In:** `jmp $0810`, interrupts off, in the state described in the [rose window README](../rozsa/README.md). Two disk files, 16,117 bytes packed. H1 ends at `$3bf8`, 8 bytes below the loader.
- **Out:** `jmp $0810`, interrupts off, VIC bank 1, multicolor bitmap at `$6000`, all white. **The lumps of snow stay on screen:** the commercial continues them from the same variables.
