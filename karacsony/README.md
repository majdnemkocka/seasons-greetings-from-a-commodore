# Karácsonyi demó, 2. változat: töltőkép, hóesés, falu, ráközelítés az ablakra

PAL C64, bővítés nélkül, 1541-es meghajtóval. Emulátorban (VICE 3.7.1) tesztelt, valódi gépen még nem.

## Futtatás
`x64sc karacsony.d64`, vagy valódi gépen `LOAD"*",8,1`, majd `RUN`. A meghajtó maradjon bekapcsolva végig, a demó menet közben is tölt.
Kikapcsolt gyorstöltő-cartridge ajánlott, mert a demónak saját betöltője van.

## Fordítás
1. Bitfire: `git clone https://github.com/bboxy/bitfire`, a `betolto/config.inc`-et másold a gyökerébe, majd fordítsd le (dali, d64write, loader).
2. `BITFIRE=/az/utvonal ./build.sh`. Kell hozzá acme, python3, numpy, Pillow. Eredmény: `build/karacsony.d64`.

## Felépítés
- `boot/`: indítóprogram, telepíti a betöltőt. `keret/`: a behavazódó töltőkép ($c400 és $05e0).
- `kozos/`: a hóesés motorja és a harang. A nyitó és az átvezető ugyanazt a forrást fordítja, ugyanazokkal a nulla lapos változókkal és pufferekkel, ezért adható át a hó.
- `nyito/`: hóesés és embléma. Az eltűnés előtt már a háttérben tölt. Töltés közben (`nest`) a kocka munkáját a megszakítás végzi, a főprogram a betöltőé.
- `hid/`: átvezető ($a400). A behavazott logó és a felirat (`felirat.asm`, `betu.py`) kint marad, amíg a falu készül, majd FLD-vel alulról emelkedő falu. A `$d011`-et a CIA2 időzítő NMI-je írja 5 soronként. A végén a pelyhek helye átkerül a falu saját havába (`vetes`).
- `falu/`: a havas falu 5b, átvezetőből indítható belépéssel (`FALU_be0`-`be3`) és a dal végén a `src/veg.asm` betölti a zárót.
- `zoom/`: a falu zárása ($8000). A macskás ablak felgyullad, a macska kiugrik, a kamera az ablakon át a szobába repül. `zoom.py` rajzolja és tömöríti a kockákat (a jobb oldal a bal tükörképe), `bont.asm` bontja ki őket három váltott képernyőre, `helyez.py` osztja el a memóriában. A végén ideiglenesen újraindul a demó.
- `betolto/`: a Bitfire (Tobias Bindhammer, BSD 3-Clause, lásd LICENSE) forrásai és a belőle kivont kis nyers betöltő (`nyers.asm`).
- `tools/`: `felvetel.py` (minden képkocka a VICE bináris monitorán át), `elemez.py` (álló kockák keresése), `film.py`, `toro.py`.

## A lemez fájljainak sorrendje (ez a forgatókönyv)
Két nyitófájl, a talapzat nélküli logó, a falu rajza és színei csomagolva ($e000), betöltő $3c00-ra, átvezető, a falu programja, a záró fájljai (`Z1`-`Z3`), végül a töltőkép részei és a betöltő az újrakezdéshez. A pontos lista a `build2.sh` végén van.

## Szabályok új jelenethez
- `$00` értéke $37, `$dd02` értéke $3f maradjon. `$dd00`-ba csak $00-$03 írható.
- $d000-$dfff alá nem lehet tölteni. A $3c00-$3df8 és a $c0-$ca a betöltőé.
- A falu lejátszás közben nem tölt, mert a gépideje betelik.
