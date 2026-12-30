# Development log and technical notes

English version of the log kept in Hungarian during the work: [naplo.hu.md](naplo.hu.md). The videos and earlier editions it mentions are not part of this repository.

**State:** 9th edition, 2026-12-29. Stock PAL C64 with a 1541, one disk, eight parts, about 9.3 minutes, then it starts again. **It has only run in an emulator (VICE 3.7.1), not yet on real hardware.**

## New in the 9th edition

- **CP/M:** "Bdos Err On A: Bad Sector" stays for 3.4 seconds instead of 1.3. The silence in the music is 10 beats longer (`KINOS`, `reklam/tools/zene.py`). The beat counter is set back afterwards, so the finale runs on its old beats.
- **Credits:** a scrolling list on the monitor (`reklam/src/gorg.asm`) replaces the two text pages. It ends with "I WISH YOU A MERRY XMAS / AND A HAPPY NEW C=64 YEAR!" and a colour wave. Text, colours and spacing are in `reklam/tools/gorg.py`. More lines mean a longer scroll, 16 frames per line, and there is room for 828 frames.
  - Each row has its own copy routine, written at run time. It moves the bitmap up one pixel every two frames (25 steps per second) and copies only where there is text.
  - Eight flakes fall below, calculated in every frame. With the earlier 32 flakes, the scroll would have moved only every 3.4 frames or so.
  - "VILLAGE SKETCHES: GEMINI": the concept images of the village were made with Gemini from the original PETSCII picture.
- The final fade is one second longer, so the greeting can be read.
- Checked: no new single-frame flashes; the disk ran with sound into its second round.

## New in the 8th edition

- **Tree:** grey is gone from the dark shades of the foliage (`fa/tools/szin.py`).
- **City:**
  - The moon is slightly smaller, and its glow fades out before the edges of the sky (`varos/tools/gen.py`).
  - The sky with the moon, stars and text sways by 0 to 7 pixels, in a rhythm of about 10 seconds (`c_hx`). Seven pixels is the limit of fine scrolling; more would mean rewriting the whole screen.
  - The blue skyline no longer sinks. The cathedral wall covers it (`varos/src/takar.asm`).
  - Santa and the sleigh are drawn with the same curves as the reindeer (`varos/tools/szan.py`, `miksprite`). Their pixels stay double width, because that is how multicolor sprites work and no sprites are left.
- **CP/M:** the sign-on and the error message use the text and layout of the original disk, in our own letters 5 pixels wide (`reklam/tools/cpm.py`). Sources: https://www.pagetable.com/?p=1312 and https://www.pagetable.com/?p=1315.
- **Greetings:** "44 YEARS AND STILL SNOWING". The real ending of BWV 784 (bars 20 to 25) plays instead of repeated bars.
- Checked: no missed frame in the city, no new single-frame flashes.

## New in the 7th edition

- **City:** "RUDOLPH IS HERE." and "HIS SONG IS STILL UNDER COPYRIGHT." light up letter by letter in the sky (`varos/src/fo.asm`, `felirat`).
- **Snowman:** "FROSTY'S SONG MELTED IN LEGAL REVIEW." is written into the snow during the dance (`hoember/src/hoember.asm`, `felir`; it runs at `$cc00`).
- Text, letters and timing are together in `tools/felirat.py`. The city has 11x3 cells with at most 16 different characters; the snowman has one line of at most 38 letters. Run `./ujra.sh varos hoember` afterwards.
- Checked: no missed frame in either scene.

## New in the 6th edition

| Scene | Change |
|---|---|
| Loading screen | the A in "FROM A COMMODORE" shines once and stays yellow; 1 to 3 pixels of snow settle on the letters (`karacsony/keret`) |
| Village | the bottom of the picture rises evenly, without jumps of a character row; the window figures fade in before the lamp and leave after the last light goes out; the fiddler was removed |
| Zoom, tree | the chord of the zoom is quieter, and the tree's music takes about 16 seconds to reach full volume; the foliage stays green, even in the strongest flashes |
| Candle | the sparks fall evenly on both sides from under the point of light; the left glass ball swings twice in the second half |
| City | the moon is behind the blue towers and the rear reindeer, and the nose is seen against dark sky; new nose light with shadows; all three bell strokes are heard |
| Rose window | marble floor instead of water; rings of light at the key change; the snow in the white afterwards gets denser and then stronger, instead of the earlier eight flakes (`rozsa/src/hofal.asm`) |
| Snowman | from the key change on, the house and the lamp blink in turn and the children jump |
| Commercial | the nutcracker moves its mouth on the beat; the bulbs of the small tree light in turn; greetings and credits, with six new bars of music; at the end the point of light opens into a snowflake |

### The nose light (`varos/src/fo.asm`, `feny`)

Every map column has its roofline (`TETO`). Going outwards from under the nose, the program follows the steepest blocking ray, which tells for each column how far down the light reaches. Snow is lit from above, and a wall only on the edge that faces the nose. Anything behind a taller house stays in shadow. The origin of the rays is lower than the real place of the nose, so that the shadows can be seen. The calculation is spread over three frames and the picture changes together with the colour copy. This lowered the peak load during the music from 155 to 146 of 156 units (one unit is two raster lines).

### The credits (`reklam/src/vegfo.asm`, `gorg.asm`)

Disk file R5 goes into the RAM under `$d000` at the start of the scene: control code and side animations at `$d000`, the end of the music at `$d300`, the rows of the CP/M screen at `$d700`, the scrolling credits at `$db00`. From there they are copied to places that become free (`$1155`, `$a000`, `$a400`; the row copiers are built at `$a900`). Where the extra music is inserted, the `beat` counter jumps back by 48. The data of the side animations comes from `tools/oldal.py`.

## New in the 5th edition

| Scene | Change |
|---|---|
| Village | 7th version: walls and snow have constant colours, and colours alternate only in windows and lamps while the light changes; 11 light levels |
| Tree | new arrangement of Jingle Bells, inspired by the mood of the game Supremacy: music box, then light, then full gallop. The tune lasts to the end of the scene, so about 12 seconds of silence before the candle are gone |
| Candle | Silent Night in the same mood, without drums |
| City | Up on the Housetop in the same mood; a bell marks the landing of the first six presents, the others land on a kick or snare |
| Snowman | same music. Only one of the three snowballs used to be visible, because the scene was still being unpacked during the other two. Now all three are visible and hit exactly on the beat, with a thud |
| Rose window | the window frame no longer falls apart in the first frame |
| Zoom | the held chord is about 7 LU quieter; it was louder than the music |

The choice of arrangement is in `zene/stilus.txt` (`S` = new, `eredeti` = 4th edition). Run `./ujra.sh fa gyertya varos` afterwards. The songs are in `zene/suprem.py`; no note of the game's own music is used.

### Loudness (LUFS, same emulator recording)

| Part | 4th edition | 5th edition |
|---|---|---|
| Village | -28.5 | -28.4 |
| Zoom | -27.5 | -35.1 |
| Tree | -30.0 | -29.6 |
| Candle | -27.8 | -30.7 |
| City | -28.3 | -28.8 |
| Rose window | -29.5 | -29.0 |
| Snowman | -30.6 | -29.6 |
| Commercial | -30.0 | -29.1 |

The candle is the quietest on purpose. To measure: `tools/hangido.py`, then `tools/hangmeres.py hang.wav hang.idok`. For picture against beat: `tools/film_zene.py`, then `tools/illesz.py`.

## Transitions in the 4th edition

| Transition | 3rd edition | 4th edition |
|---|---|---|
| Loading screen to logo | the sky turned black in bands, the snow thinned out, then every flake jumped | sky and border darken in a grain, in several phases; the old flakes fall out while the logo's own flakes arrive, and those keep falling. The logo appears about 1 second later |
| Ground of the loading screen (also after the restart) | snow on the ground appeared before the snowfall | it starts to grow when the snow gets there |
| Village to window | dark in 1.5 seconds, then about 1.6 seconds without snow | darkens for about 2.2 seconds, and the snow returns about 1.2 seconds later |
| Tree to candle | only a white point for about 4.5 seconds | fading sparks jump from the point until it lights; the music fades 0.6 seconds sooner |
| City to rose window | snow on the ledges vanished in 4 jumps, about 8 seconds almost empty, window frames popped in | it darkens grain by grain, snow arrives sooner, and the frames draw themselves upwards before the music |
| Rose window to snowman | the border turned white in 4 steps, then 6.5 seconds of almost empty white | a white band opens from the middle; shorter wait and denser snow |
| Snowman to commercial | the border turned white in 4 steps, and the lumps of snow hardly moved | a white band opens from the middle; the lumps appear sooner and slide visibly |

A new rule in the code: never wait for a raster line with an equality test (`cpy $d012 / bne`). With sprites and character fetches a line can be missed, and the program may hang. This happened once at the end of the rose window and was fixed.

## Music in the 3rd and 4th editions

| Scene | Tune | What changed |
|---|---|---|
| Opening, village | In dulci jubilo, lo-fi | nothing |
| Tree | Jingle Bells | new player: legato tune, a filter that opens on each chord, stronger drums, detuned solo in the second chorus |
| Candle | Silent Night | softer seventh and sixth chords, longer decay (old player) |
| City | Up on the Housetop | nothing, same as the 2nd edition |
| Rose window | Angels We Have Heard on High | the organ stays; new player in the chorus: legato tune, opening filter, stronger drums |
| Snowman | Deck the Halls | nothing, same as the 2nd edition |
| Commercial | Bach, Invention No. 13 | stronger kick and snare, fuller bass (old player) |

For the city and the snowman, `zene/stilus.txt` also accepts `K`: the same public domain tunes with a livelier, newer sound. Versions made during development with copyrighted tunes are not in the public source.

The shared player is `zene/zene2.asm`. Instruments and songs are in `zene/stilus.py`; `zene/proba.py` makes a standalone test.

## Earlier transition fixes (2nd edition)

| Transition | Before | After |
|---|---|---|
| Start of the loading screen | all the snow appeared at once, and the blue flashed grey | snow arrives from above, and the picture darkens evenly |
| Snowed-in logo to village | flakes jumped, snow suddenly got denser, and the cat, rocking chair and tree popped into the windows | every flake continues from its place; snow thins out, then slowly gets denser; the figures are there from the start |
| Village to zoom | the vertical bars of the window frame flickered | continuous |
| Room to tree | the left and right halves faded differently | mirror symmetrical |
| Tree to candle | scattered dots for three frames when the lights met | they run into a single point |
| City to rose window | flakes vanished, about 2.5 seconds of empty black, then different flakes | the same flakes keep falling and slow down into specks of dust |
| Rose window turning white | the border jumped in four steps, black strip at the bottom left | the border brightens with the edge of the picture |
| Rose window to snowman | flakes vanished, and different, faster ones popped in | the same flakes speed up, and the wind grows gradually |
| Start of the snowman | the white border switched to grey at once | the border opens from the middle, with a colour transition |
| Snowman to commercial | the lumps of snow vanished, and others appeared after 64 empty frames | the same lumps stay, then fall, and all the snow follows them |
| Start and end of the commercial | the border jumped; the snow of the loading screen appeared at once | the border moves with the snow; the snow arrives from above |

Also found and fixed: at the end of the village, the start of loading could delay an interrupt, and one frame fell apart. Whether it showed depended on timing.

## Checked

**6th edition, VICE 3.7.1**

- All ten sections were captured frame by frame, including the start of the second round. The sound was recorded from the full disk in real time, into the second round.
- Snowman: the lights no longer cut off the images of the scarf and arms, because their sprites are taken only after the image ends (`hoember/src/hoember.asm`, `kovpar`). The number of missing lights did not grow, and no frame is missed.
- No missed frame in the village and the city during the music.
- Single-frame flashes (`tools/villan.py`): only the lights of the tree that flash to the music. One black frame was found in the transition and fixed.
- Loudness (LUFS): village -28.5, zoom -37.0, tree -29.5, candle -30.7, city -29.0, rose window -29.0, snowman -29.6, commercial -29.0.
- Built from a clean copy, the source gives the same disk, byte for byte.

**5th edition:** all ten sections captured the same way. No missed frame in the city, rose window and snowman during the music. Single-frame flashes: only the intended ones of the tree, and colour changes of moving light in the village windows.

**4th edition:** all ten sections captured, and the full disk ran in real time with sound. No single-frame flashes except the tree's lights.

None of the editions has run on real hardware.

## Building

1. You need `acme`, `python3` with `numpy` and `Pillow`, `hexdump` (bsdextrautils), `c1541`, and the character ROM of VICE (`/usr/share/vice/C64/chargen-901225-01.bin`).
2. Bitfire: `git clone https://github.com/bboxy/bitfire`, `git checkout e22bbde`, copy `karacsony/betolto/config.inc` into its root, then run `make`.
3. `BITFIRE=/path/to/bitfire ./build.sh` takes about 20 seconds. It makes `ki/karacsony-teljes.d64` and the standalone `.prg` files of the scenes.

After changing one scene, `./ujra.sh hoember` rebuilds only that scene and puts the disk together. The exception is `karacsony`: if it changes, rebuild everything with `./build.sh`.

## Parts, in disk order

| Folder | Part | Disk files |
|---|---|---|
| `karacsony/keret`, `nyito`, `hid` | loading screen, snowfall and logo, transition | n1, n2, veg, e1, e2, lakoB, h |
| `karacsony/falu`, `zoom` | village, zoom into the window | f3, Z1-Z3 |
| `fa` | Christmas tree | F1-F7, F1b |
| `gyertya` | candlelight | GY |
| `varos` | city, sleigh | V1, V2 |
| `rozsa` | rose window | R1, R2 |
| `hoember` | snowman | H1, H2 |
| `reklam` | commercial, credits, restart | R1, R5, R2-R4, then k1, k2, k4, k3 |

No part may change the rules for joining the others: entry address, the memory still in use while the next part loads, and **the positions of the flakes that stay on screen**. The files `tools/teljes.sh` and `src/ujra.asm` in the scene folders were made for earlier test disks and are no longer needed.

## Bugs fixed while joining the parts

- **Loading screen:** the flakes vanished for a whole frame every 22 frames. The interrupt of the last sprite row set the next one, for line 250, after line 250 had already passed. The mark is now line 252.
- **Rose window:** the final fade to white missed 8 frames, and now it misses none. Look and length are the same.
- **Commercial:** the price tag stops 12 pixels higher and no longer covers the text.
- **Commercial:** garbage flashed for one frame under the BASIC screen when the flakes started. Fixed.
- **City:** an extra passing note was removed from the first line of Up on the Housetop.

## Known, still there

- **After the snowman:** for about 5 seconds only lumps of snow slide down the white picture while the commercial loads.

## Watch out for

- `boot.prg` is 4046 of at most 4064 bytes. New code in the loading screen has to replace something.
- The bottom border timing of the village (`falu/src/main.asm`) depends on where its loops lie within a memory page. That is why the address of `row0_setup` is fixed (`$0eab`).
- A stop of 3 frames (60 ms) remains when the village takes over and switches banks.

## Tools (`tools/`)

- `film_teljes.py disk out section [round]`: every frame of one section, captured from the full disk. The 10 sections can be captured in parallel.
- `video_teljes.py`: a continuous video from the sections and a sound recording made in real time (`-soundrate 48000 +autostart-warp`).
- `hang_teljes.py`: matches the sound to the picture, section by section. `hangido.py disk out 0` records the sound in real time (`out.wav`) and writes where each section starts (`out.idok`), so nothing has to be matched by ear.
- `reszvideo.py`: selected sections as a phone video, with the sound from `hangido.py`.
- `atmvideo.py folder sound.wav sound.idok out.mp4`: the transitions one after another. Section 10 is the start of the second round (`film_teljes.py ... 0 2`).
- `villan.py`: finds single-frame flashes. The 3 hits it reports for the tree are intended colour changes.
