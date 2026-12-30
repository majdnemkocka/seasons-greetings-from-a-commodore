# Karácsonyfa jelenet, 1. változat (2026-12-28)

> Az első változat leírása, az akkori mérésekkel. A jelenlegi állapotot az angol [README.md](README.md) írja le.

PAL C64, bővítés nélkül. A ráközelítés (zoom) utolsó képéből indul, és egyetlen fehér fényponttal zár, amelyből a gyertya lángja lesz.

| Fájl | Mire jó |
|---|---|
| `karacsonyfa.prg` | önállóan futtatható jelenet (az átadott szobaképpel együtt), a végén a fényponton megáll |
| `karacsony-3-proba.d64` | a teljes demó a karácsonyfával; a jelenet után a demó elölről indul |
| `karacsonyfa-telefon.mp4` | telefonra való videó hanggal, 25 kép/mp (két-két kocka átlaga) |

## Fordítás
Kell: `acme`, `python3` + `numpy` + `Pillow`, lefordított Bitfire (e22bbde; a `make`-hez `hexdump` is kell, különben a `dali --sfx` elszáll), a kibontott `osszefuzes-2/karacsony-2-forras.zip`.

    KARACSONY=... BITFIRE=... ./build.sh            # önálló .prg és F*.lz lemezfájlok
    tools/teljes.sh <a karacsony mappa MÁSOLATA>    # build/teljes.d64 (a másolat zoom/zaro.asm fájlját módosítja)

Kapcsolók (környezeti változók): `MERES=1` terhelésmérés, `LASSU=1` 5 másodperces töltési késedelem próbához, `KOV=1` a jelenet végén betölti és elindítja a következőt.

## Mi látszik
1. A sárga szoba 48 lépésben, pontmintával sötétedik, közben alulról felfelé kigyullad a fényfüzér (40 fény).
2. A lomb a füzér fényétől színeződik ki. Csillag, ajándékok, háttér-fénykörök, a fa forogni kezd.
3. Refrén: ütemre végigfutó fényhullámok, futófény, villanások.
4. A füzér lerepül a fáról: 24 fény valós időben számolt térbeli csavarvonalon kering, a hátsók a fa mögött.
5. Tetőpont, majd a csavar lefelé húzódva kioltja a fát, gyűrűvé, végül egyetlen fehér ponttá zsugorodik.

## Hogyan működik
- **Forgás:** 16 kész fázis = 16 karakterkészlet (22,5 fok után önmagába ér). A forgás csak `$d018`/`$dd00` átírása.
- **Fény:** mind a 208 lombcella színe kockánként újraszámolódik: cellánként tárolt "melyik égő uralja, mennyire" x soronkénti fényszint x színkör. Az átmeneti árnyalat két hasonló fényességű szín kockánkénti váltása.
- **Fények:** 8 többszínű sprite többszörözve. Kész táblából (füzér) vagy számolva (csavar: 8 küllő x 3 fordulat, négyzettáblás szorzás).
- **Zene:** Jingle Bells (J. Pierpont, 1857, közkincs), a falu lejátszójával. 1 negyed = 11 kocka, 112 ütés = 2464 kocka (49 mp).

## Mérés (VICE 3.7.1, zenével, `tools/teszt.sh`)
A kockánkénti munka a 236. rasztersorban indul; a táblázat azt mutatja, hány sornyi ideig tart, a közbeékelődő sprite-váltásokkal együtt. A keret 312 sor.

| Szakasz | Kihagyott kocka | Medián | Csúcs |
|---|---|---|---|
| Csavar, 64–72. ütés | 0 | 278 | 298 |
| Csavar, 72–80. ütés | 0 | 276 | 304 |
| Füzér, 80. ütéstől | 0 | 148 | 282 |
| Zárás, 96–104. ütés | 0 | 266 | 292 |
| Zárás, 104–112. ütés | 0 | 146 | 240 |

- Teljes lemezes futás a belépéstől a kilépésig: 0 kihagyott kocka.
- A képváltás a sorközi kioltásba esik: 0 csíkozódó kocka (`tools/csik.py`).
- 5 másodperces töltési késedelem: a kép és a zene megy tovább, a lomb később gyullad ki; a jelenet hibátlanul végigfut.
- A demó második körében a csatlakozás körüli 420 kocka képpontra azonos az elsővel.
- A dallam hangmagassága a hangfelvételen mérve a versszakban 22/22, a két refrénben 102/102 hangon egyezik a kottával.
- A végzóna próbája: a `$4000-$bfff` szeméttel felülírva a gyűrű és a pont hibátlan (`UJRA=-DSZEMET=1`).
- **Valódi C64-en és valódi meghajtóval nem futott.**

Ismert apróság: a füzér 0. fázisában egy, éppen a fa mögé forduló fény (x=212, y=119) nem jelenik meg, mert a sprite-ja még foglalt. A csavarnál 6100 fényből 11 maradt ki egy-egy kockára (részben a mérőprogram téves találata lehet).

## Csatlakozás
A lemezen a jelenet után most `src/ujra.asm` áll (`$a000`): ez indítja újra a demót. A gyertya kerül a helyére, az újraindító kód pedig végül a reklám végére.

**Be** (`$0810`, I=1): 1. bank, képernyő `$5800`, készlet `$5000`, multicolor. A `zoom/zaro.asm` végét a `tools/csatol.py` írja át: a szoba képe alatt F1, F1b, F2, F3 töltődik (kb. 200 kocka), aztán `jmp $0810`.
F1 `$0810-$36ff`, F1b `$4000-$4fff`, F2 `$6000-$7fff`, F3 `$9e00-$bfff` | a jelenet közben F4 `$8800-$97ff`, F5 `$c800-$cfff`, F6 `$e000-$ffef` | sötétben F7 `$5000-$5fff`.

**Ki** (`jmp $a000`, I=1): fekete kép, 3. bank, `$d018=$02`, csak a 0. sprite látszik: fehér, 7x7-es pont, x=181, y=123 (a képernyő közepe: 160, 76), mutató `$c3f8=$1f`, képe `$c7c0`. A SID kapui zárva, `$d418=$0f`. A raszter-megszakítás még engedélyezve van (`$d01a=1`), a vektorok a jelenetéi: a belépő `sei` alatt állítsa át.

**Végzóna** (a következő jelenet töltése alatt foglalt): `$0200-$06ff`, `$0810-$3bff`, `$c000-$c7ff`, nulla lap `$02-$bf`. A `$4000-$bfff`, `$c800-$cfff`, `$e000-$ffef` szabad. Töltés közben a fénygyűrű forog.

## Eltérések a tervtől (TERV.md 5.1)
- **Méret: 28,7 KB** a tervezett 22 helyett. Ez elviszi a 6 KB tartalékot. Ha a végén szűk a lemez, 12 fázissal kb. 7 KB visszanyerhető (`tools/fa.py`, `gen.py`), darabosabb forgás árán.
- 1 negyed 11 kocka 10 helyett; a jelenet 49 mp.
- A csavar 24 fényből áll 32 helyett: ennyi fér a gépidőbe.
- A lomb színezése kockánként valós időben fut, nem két kész szín-változat váltása. A csavar alatt fél ütemben (a sorok fele kockánként).
- A készletek zömét már a szoba képe alatt betöltjük, mert a jelenet közben a töltés csak kb. 45 bájt/kocka.
