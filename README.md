# Seasons Greetings from A Commodore

A tribute to Commodore's 1982 Christmas demo, for a stock PAL Commodore 64.

[![The snowy village](docs/village.png)](https://youtu.be/ttwVVnyY6Cc)

**Watch it on YouTube:** https://youtu.be/ttwVVnyY6Cc

| | |
|---|---|
| Needs | PAL C64, 1541 drive, no expansions |
| Run | `LOAD"*",8,1`, then `RUN`. Leave the drive on; fastload cartridges off |
| Length | about 9 minutes, then it starts again |
| Tested | VICE only, **not yet on real hardware**. Please open an issue if you try it |

**Download:** [seasons-greetings-from-a-commodore.zip](download/seasons-greetings-from-a-commodore.zip) (D64 disk image, README and licenses)

## How it was made

I did not write the code. The idea, the direction and the feedback on every version are mine. The 6502 assembly, the music and the graphics were made by an AI, Claude Opus 5.6.

The village started from the original PETSCII screen: I reworked it with Gemini, and Claude redrew the result as a 320x200 C64 picture. Those two concept images are in `karacsony/falu/art/`.

## Credits

- Idea and supervision: majdnemkocka
- Code, graphics, music: Claude Opus 5.6
- Village sketches: Gemini
- Disk loader and packer: [Bitfire](https://github.com/bboxy/bitfire) by Tobias Bindhammer
- Melodies: traditional carols and J. S. Bach, all in the public domain
- With thanks to the makers of the 1982 original: Stephen Murri, H. Rex Boucher and Wayne Eastwood

Rudolph and Frosty appear without their songs, because those are still under copyright.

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

Comments and notes are in Hungarian. The full development log is in [docs/naplo.hu.md](docs/naplo.hu.md).

## License

MIT (see `LICENSE`), with these exceptions:

- Bitfire is BSD 3-Clause (see `LICENSE-bitfire`).
- The Commodore name and logo belong to their owner.
- The village is based on a screen of the 1982 original; the MIT license does not cover rights in that original.

This is a non-commercial fan work. It is not affiliated with or endorsed by Commodore.
