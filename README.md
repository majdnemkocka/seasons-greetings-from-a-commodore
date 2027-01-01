# Seasons Greetings from A Commodore

A tribute to Commodore's 1982 Christmas demo, for a stock PAL Commodore 64.

[![The snowy village](docs/village.png)](https://youtu.be/ttwVVnyY6Cc)

**Watch it on YouTube:** https://youtu.be/ttwVVnyY6Cc

| | |
|---|---|
| Needs | PAL C64, 1541 drive or an accurate emulation of one, no expansions |
| Run | `LOAD"*",8,1`, then `RUN`. Leave the drive on; fastload cartridges off |
| Length | about 9 minutes, then it starts again |
| Tested | VICE only, **not yet on real hardware**. Please open an issue if you try it |

**Download:** [seasons-greetings-from-a-commodore.zip](download/seasons-greetings-from-a-commodore.zip) (D64 disk image, README and licenses)

> **Drive:** the disk loader (Bitfire) runs its own code inside the 1541. It needs a real 1541 or an accurate emulation of its processor, such as an Ultimate cartridge, Pi1541 or VICE. **SD2IEC and similar SD card readers are not expected to work:** the demo would probably stop after the first text. We have not tested this ourselves.
>
> **Magyarul:** a demó gyorstöltője saját kódot futtat az 1541-es meghajtóban, ezért valódi 1541 vagy annak pontos emulációja kell hozzá (például Ultimate, Pi1541 vagy VICE). SD2IEC-ről és hasonló SD-kártyaolvasóról várhatóan nem fut: valószínűleg az első felirat után megáll. Ezt mi magunk nem próbáltuk ki.

## How it was made

I did not write the code. The idea, the direction and the feedback on every version are mine. The 6502 assembly, the music and the graphics were made by an AI, Claude Opus 5.6.

**Working from the original:** we did not work from a video. Claude ran the 1982 disk image in VICE, and used the BASIC listing and disassembly in TroZ's [C64ChristmasWeb](https://github.com/TroZ/C64ChristmasWeb) project as a reference. The scenes were redesigned and the code was written from scratch. The loading screen repeats the original's text, and the notes of the Bach invention were read from its data.

**The Commodore logo** was not copied from the original. A script, [`logo.py`](karacsony/nyito/tools/logo.py), draws it from geometric shapes in 3D and adds the snow.

**The village** started from the original PETSCII screen: I reworked it with Gemini, and Claude redrew the result as a 320x200 C64 picture. Those two concept images are in `karacsony/falu/art/`.

## Credits

- Idea and supervision: majdnemkocka
- Code, graphics, music: Claude Opus 5.6
- Village sketches: Gemini
- Disk loader and packer: [Bitfire](https://github.com/bboxy/bitfire) by Tobias Bindhammer
- Melodies: traditional carols and J. S. Bach, all in the public domain
- With thanks to the makers of the 1982 original: Stephen Murri, H. Rex Boucher and Wayne Eastwood

Rudolph and Frosty appear without their songs, because those are still under copyright.

## The scenes, for sceners

Everything runs on a stock PAL machine: no REU, no second SID, one side of a 1541 disk. Each folder's README has more detail.

| Scene | Graphics mode | What is going on |
|---|---|---|
| [Loading screen](karacsony/README.md) | hires bitmap | snow in the bitmap plus a cheap sprite layer, falling while the disk loads; it settles on the letters |
| [Snowfall and logo](karacsony/nyito/README.md) | multicolor characters | 80 sprite flakes in 8 depths, open top and bottom borders; the logo morphs inside its character set; "bullet time" turn from 49 pre-rendered frames, the other half mirrored; motion blur on the flakes |
| [Village](karacsony/falu/README.md) | hires bitmap, double buffered | rises with FLD, `$d011` written from a CIA 2 NMI; 46 software flakes; 17 windows and 3 lamps follow a light score tied to the music; second bitmap under `$d000` |
| [Zoom into the window](karacsony/README.md) | multicolor characters | 52 pre-drawn frames, one character set each, half mirrored, unpacked into 3 buffers while playing |
| [Christmas tree](fa/README.md) | multicolor characters | 16 rotation phases as 16 character sets, so turning is only `$d018`/`$dd00`; 208 foliage cells lit in real time by the bulbs; 24-light spiral in real-time 3D |
| [Candlelight](gyertya/README.md) | ECM characters | 4 background colours x 16 dither densities = 64 light levels; the light field is stored as logarithms, so flame strength is one addition; flame and smoke calculated line by line |
| [Santa over the city](varos/README.md) | hires characters, double buffered | 2 pixels per frame with a colour per cell, colour RAM copied racing the beam; sprite skyline and foreground for parallax; FLD camera; Rudolph's nose casts real shadows between the roofs |
| [Rose window](rozsa/README.md) | multicolor bitmap | a still bitmap where only colours move: 245 panes with their own real-time brightness, written by about 9.8 KB of generated unrolled code; mirrored in a marble floor |
| [Snowman](hoember/README.md) | multicolor bitmap | 120 lines redrawn by generated code, 16 shapes x 16 positions; three spring models bend, twist and squash it; 34 lights on a dynamic sprite multiplexer; the frame is practically full |
| [The commercial](reklam/README.md) | multicolor bitmap | the C64 proves the claims of 1982: real RAM scrolling, 16-colour plasma, 3D tree (pre-drawn phases), oscilloscope read back from SID voice 3, CP/M error; credits scrolled by copy routines written at run time |

**Between the scenes:** Bitfire loads while the picture and the music keep going, with short waiting stages built into the transitions. Falling flakes keep their places from one program to the next. The order of the files on the disk is the script.

**Pre-calculated or real time?** The logo turn, the zoom and the rotation of both trees are pre-drawn frames. The lighting, flame, smoke, nose shadows, window colours, snowman movement and spiral are calculated on the C64.

**Sound:** one SID. The tree, candle, city and rose window use the shared player in `zene/zene2.asm`, about 1,180 cycles per frame at most. The other scenes use an older player.

**Measured in VICE 3.7.1:** no missed frames in the village, city, rose window and snowman while the music plays, apart from a 3-frame stop when the village takes over from the transition. On the commercial's monitor, effects run below 50 frames per second.

## Building

On Linux you need `acme`, `python3` with `numpy` and `Pillow`, `hexdump`, `c1541`, a C compiler, and the C64 character ROM at `/usr/share/vice/C64/chargen-901225-01.bin`.

```sh
git clone https://github.com/bboxy/bitfire
git -C bitfire checkout e22bbde
cp karacsony/betolto/config.inc bitfire/
make -C bitfire
BITFIRE=$PWD/bitfire ./build.sh
```

The result is `ki/karacsony-teljes.d64`, byte for byte the same as the released disk image. After changing one part, `./ujra.sh hoember` rebuilds only that part and the disk.

If the character ROM is somewhere else (on a Mac, for example), set `CHARGEN` to its path.

### NTSC version

```sh
NTSC=1 BITFIRE=$PWD/bitfire ./build.sh
```

This makes `ki/karacsony-teljes-ntsc.d64`, a separate disk for NTSC machines with 263 lines of 65 cycles. The PAL disk does not change. Set `NTSC=1` for `ujra.sh` too, and run a full `build.sh` when you change from one version to the other.

In the assembly sources, look for `NTSC`; the scripts that make tables read the same variable. The picture makes 50 steps in 60 frames and the music is called 50 times a second, so speed and length stay close to PAL.

## Where things are

| Folder | Part |
|---|---|
| `karacsony` | loading screen, snowfall and logo, village, zoom |
| `fa` | Christmas tree |
| `gyertya` | candlelight |
| `varos` | Santa over the city |
| `rozsa` | rose window |
| `hoember` | snowman |
| `reklam` | the commercial, credits, restart |
| `zene` | shared music player and tunes |
| `tools` | measuring and recording scripts |

Every folder's README is in English, with the Hungarian original next to it as `README.hu.md`. The development log is in [docs/devlog.md](docs/devlog.md) ([Hungarian](docs/naplo.hu.md)). Comments in the source code are in Hungarian.

## License

MIT (see `LICENSE`), with these exceptions:

- Bitfire is BSD 3-Clause (see `LICENSE-bitfire`).
- The Commodore name and logo belong to their owner.
- The village is based on a screen of the 1982 original; the MIT license does not cover rights in that original.

This is a non-commercial fan work. It is not affiliated with or endorsed by Commodore.
