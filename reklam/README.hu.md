# Záró reklám jelenet, 1. változat (2026-12-28)

> Az első változat leírása, az akkori mérésekkel. A jelenlegi állapotot az angol [README.md](README.md) írja le.

PAL C64, bővítés nélkül. A hóember végi fehér képből indul (hógolyó a kamerán), és a demó elejének töltőképébe ér vissza.

| Fájl | Mire jó |
|---|---|
| `reklam.prg` | önállóan futtatható jelenet (15,8 KB); a végén a fekete képnél megáll |
| `karacsony-8-proba.d64` | a teljes demó, mind a hat új jelenettel; a reklám után elölről indul |
| `reklam-telefon.mp4` | telefonra való videó hanggal (68 mp, 4 MB) |
| `reklam-forras.zip` | forrás, rajzoló- és mérőeszközök |

## Mi látszik
1. A fehér képről lecsúszik a hó: kiderül, hogy egy kirakat üvegén volt. Mögötte monitor, C64, fenyő, diótörő, ajándékok. Az üveg előtt végig 32 hópehely esik.
2. BASIC kezdőkép, valaki begépeli: RUN. Megszólal Bach (BWV 784, az eredeti demó adataiból).
3. A gép sorban bebizonyítja az 1982-es reklám állításait:
   - **64K MEMORY:** a gép valódi memóriája gördül végig, a számláló 38911-ről 65536-ig megy.
   - **16 COLORS:** plazma mind a 16 színnel.
   - **HI-RES GRAPHICS:** térben forgó, árnyékolt fenyő.
   - **SPRITE ANIMATION:** a kirakat előtt eső hó feltekeredik, és a fa körül kering.
   - **SOUND SYNTHESIS:** a rajzolt hullám a SID 3. hangjának valódi kimenete (`$d41b`, `$d41c`).
   - **CP/M OPTION:** a zene elnémul, "Bdos Err On A: Bad Sector".
4. Finálé: minden egyszerre. "THE PERFECT HOLIDAY GIFT", belóg egy árcédula: "ONLY $595 1982". Megfordul: "MERRY XMAS", a monitoron "THANKS TO THE 1982 TEAM!", majd "MERRY CHRISTMAS!".
5. A kirakat fényei kialszanak, a monitor képe ponttá esik össze, a pont hópehelyként lehull, és elkezdődik a demó elejének havazása.

## Fordítás
Kell: `acme`, `python3` + `numpy` + `Pillow`, a VICE karakter-ROM-ja, lefordított Bitfire (e22bbde), lefordított `karacsony-2`.

    BITFIRE=... KARACSONY=... ./build.sh                                              # build/reklam.prg, R1..R4.lz
    tools/teljes.sh <karacsony MÁSOLATA> <fa> <gyertya> <varos> <rozsa> <hoember>     # build/teljes.d64 (a hat mappa előbb lefordítva)

Kapcsolók: `GYORS=1` kihagyja a képek újrarajzolását, `MERES=1` terhelésmérés, `LASSU=1` 5 mp töltési késedelem. Átadás előtt kell egy kapcsoló nélküli `build.sh`.
Felvétel: `nez.sh` (önálló), `lnez.sh` (teljes lemezről, `KOR=2` a második kör), `ket.sh` (két félben, méréssel).

## Csatlakozás
- **Be:** `jmp $0810`, a hóember README-je szerint. Az első fájl (R1) a hóember végzónája alatt töltődik; a másik hármat a belépő tölti, közben szürke hócsomók csúsznak a fehér képen.
- **Ki:** a `src/veg.asm` betölti a k1, k2, k4, k3 fájlt, a töltőkép sprite-jait (`reteg.bin`, 512 bájt) az I/O alá, `$de00`-ra másolja, majd `lda #1 / jmp $c400`. Ez felülírja a `$0200-$07ff`, `$c400-$c7ff` és `$ff40-$fff9` területet. Az ideiglenes újraindító (`ujra.asm`) így már nem kell.
- **Lemezsorrend:** ... H1, H2, R1, R2, R3, R4, k1, k2, k4, k3.

## Memória
`$0810-$3baf` kód és táblák (R1; `$3c00`-ig 81 bájt szabad), `$4000-$43ff` futásidejű táblák, `$4400` képernyő, `$4800-$5fff` sprite-ok és zene (R2), `$6000` bitkép, `$8000-$cfff` a kirakat képe, színei, fafázisok és zene (R3), `$e000-$ff7f` fafázisok (R4).
Lemezen a négy fájl 16 012 bájt (keret 18 KB). A próbalemezen **69 blokk** maradt szabad.

## Mérés (VICE 3.7.1, PAL)
A zene és a hópelyhek mindig 50 kép/mp-cel mennek. A monitoron lévő effekt frissítése másodpercenként: hócsúszás 39-40, memória 41, plazma 25, fa 43-46 (egy-egy új fázis ennek kb. a fele), szkóp 25, CP/M 50, finálé 31, árcédula 42, zárás kb. 41.
- A dallam a felvett hangból visszamérve: 253 hangból 250 egyezik.
- Teljes lemezről két egymás utáni körben végigfutott; a két kör 500 összevetett kockája legfeljebb 7 képpontban tér el.
- 5 mp-es töltési késedelemmel is hibátlanul indul (önálló változatban próbálva).
- **Valódi C64-en nem futott.**

## Eltérések a tervtől (TERV.md 5.6) és saját döntések
- Az effektek nem kis ablakokban futnak a lista mellett, hanem egymás után kitöltik a monitort: telefonon is látszanak.
- A fa 48x24-es drótváz helyett 96x96-os, árnyékolt, 16 előre rajzolt fázissal.
- Nem az egész kép esik össze, hanem az elsötétült kirakatban a monitoré.
- A 2. bank helyett az 1. bankot használja, így a hóember fehér képe megszakítás nélkül átvehető.
- A kirakat felirata "A COMMODORE 64", az ár mellett ott az évszám: idézet, nem valódi hirdetés.
- A Bach-darabból 13 ütem és egy rövid finálé szól, dúr záróakkorddal, összesen 59 mp.

## Az összefűzéskor javítva
- Az árcédula 12 képponttal feljebb áll meg, így nem takar a feliratból.
- A demó elejének havazásában 22 kockánként kimaradó pelyhek: a `karacsony/keret` hibája volt.
