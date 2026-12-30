# Rózsaablak jelenet, 1. változat (2026-12-28)

> Az első változat leírása, az akkori mérésekkel. A jelenlegi állapotot az angol [README.md](README.md) írja le.

PAL C64, bővítés nélkül. A katedrális sötétjéből indul, teljesen fehér képpel ér véget. Onnan indulhat a hóember.

| Fájl | Mire jó |
|---|---|
| `rozsaablak.prg` | önállóan futtatható jelenet (9,3 KB); a végén a fehér képnél, lassú hóesésnél megáll |
| `karacsony-6-proba.d64` | a teljes demó a rózsaablakkal; a jelenet után a demó elölről indul |
| `rozsaablak-telefon.mp4` | telefonra való videó hanggal (65 mp) |
| `rozsaablak-forras.zip` | forrás, rajzoló- és mérőeszközök |

## Fordítás
Kell: `acme`, `python3` + `numpy` + `Pillow`, lefordított Bitfire (e22bbde), lefordított `karacsony-2`.

    BITFIRE=... KARACSONY=... ./build.sh                                  # build/rozsaablak.prg, R1.lz, R2.lz
    tools/teljes.sh <karacsony MÁSOLATA> <fa> <gyertya> <varos>           # build/teljes.d64 (a négy mappa előbb lefordítva)

Kapcsolók: `MERES=1` terhelésmérés, `LASSU=1` 5 mp töltési késedelem, `SZEMET=1` (teljes.sh) nagy fájl töltése a végzóna alatt. Átadás előtt kell egy kapcsoló nélküli `build.sh`.

## Mi látszik
1. Sötét templom, orgonapont. A két oldalablak alulról felfelé kigyullad, tükörképük megjelenik a nedves padlón.
2. A versszak alatt az ablak szilánkonként áll össze, kívülről befelé; vele melegszik fel a téglafal. Végül az angyal gyullad ki középen (az eredeti demó angyala nyomán).
3. „Gloria”: orgonából trance. Fénysugarak forognak az üvegen és kifutnak a falra, a dallam minden hangjára két átellenes rozetta felvillan és körbejár.
4. A színek is elindulnak: négyszeresen tükrözött kaleidoszkóp, majd forgó színkerék.
5. Minden tábla fehéren izzik, a fény kifelé terjedve feloldja az ólmot és a falat, a kép és a keret fehér lesz.

## Hogyan működik
- **Üvegtáblák:** a kép álló multicolor bitkép, 245 számozott táblával (üveg, kő, falszeletek). Minden tábla fényereje valós időben számolódik: két hullám (szög és távolság szerint) + saját fényerő + lábdob, ebből 16 fokozatú színskála.
- **Cellák:** a cellánként legfeljebb 3 táblát egy induláskor generált, 9,6 KB-os kiterített kód írja a szín- és képernyőmemóriába.
- **Ütemezés:** az üveg fele az egyik, fele a másik kockán frissül (egy tábla 25/mp), a fal, az oldalablakok és a padló negyedenként (12,5/mp).
- **Tükörkép:** ugyanazok a táblák, 4:1 arányban összenyomva, sötétebb színekkel, 4 soronként más `$d016`-eltolással.
- **Zene:** Angels We Have Heard on High (francia hagyományos, közkincs), 30 ütem, 2640 kocka (53 mp). SID-trükk: kockánként más elhangolású fűrészfog („supersaw”), lábdobra lebukó szűrő.

## Mérés (VICE 3.7.1, zenével)
| Vizsgálat | Eredmény |
|---|---|
| Kihagyott kocka az effektek alatt (0–113. ütés) | 0 |
| Kihagyott kocka a kifehéredés alatt (116–118. ütés) | 0 (az összefűzéskor javítva, korábban 8) |
| Kockánkénti munka vége | medián 127, 95% 142, csúcs 153 félsor a 156-ból |
| Egykockás felvillanás, 3250 kocka (`tools/fekete.py`) | 0 |
| Dallam a hangfelvételen (`tools/dallam.py`) | az ének mind a 104 hangja egyezik a programozott kottával; a záró harangszó 7 hangjából 1 (a gyűrűmodulált harangot a mérés nem ismeri fel) |
| Teljes lemez a belépéstől az újraindulásig | végigfut, 188 szabad blokk |
| 5 mp késedelem és nagy fájl a végzóna alatt | a jelenet végigfut, a demó újraindul |

**Valódi C64-en és valódi meghajtóval nem futott.** A dallam ritmusa fejből készült, füllel ellenőrzendő.

## Csatlakozás
**Be** (`jmp $0810`, I=1): a város README-je szerint. Két lemezfájl: R1 `$0810-$3a78` (a város tölti be), R2 `$6000-$7f3f` (a jelenet tölti be a sötétben, orgonapont alatt).

**Ki** (`jmp $0810`, I=1): `$01=$35`, üres verem, 2. bank (`$dd00=1`), `$d018=$84`, `$d016=$08`, `$d020=$d021=1`, színmemória 1: fehér kép. **A szürke pelyhek a képen maradnak** (`$d015`, `$d000-$d010` él), és a csengők is tovább szólnak: a hóember onnan folytatja őket. `$d418=$0f`. `$d01a=1`, a `$fffe` vektor a végzónáé: `cli` előtt át kell írni.

**Végzóna** (a következő jelenet töltése alatt foglalt): `$a000-$a5ff` (a terv `$a000-$afff` sávján belül), nulla lap `$80-$83`. Minden más szabad (`$d000-$dfff` alá nem lehet tölteni, `$3c00-$3df8` és `$c0-$ca` a betöltőé).

**Töltés:** egyetlen `link_load_next_comp` a `src/zaro.asm`-ben; több fájlhoz ott kell bővíteni, vagy a belépő tölti be a sajátját. Közben fehér képen szürke hópelyhek esnek, csengők szólnak.

Az ideiglenes újraindítás a `src/ujra.asm` (`$0810`). Ennek a helyére jön a hóember, az újraindító végül a reklám végére.

## Eltérések a tervtől (TERV.md 5.4) és saját döntések
- **Méret: 8986 bájt a lemezen** a 14 KB-os keret helyett: kb. 5 KB visszakerül a tartalékba.
- A 4x4-es kockákból álló kaleidoszkóp és a sprite-csipke helyett igazi ólomüveg: rajzolt táblák, egyenként számolt fénnyel. Ez jóval részletesebb kép, a szerkezet viszont áll, csak a fény és a szín mozog rajta.
- Bekerült a két oldalablak (az eredeti hármas ablaka nyomán), a téglafal és a falra kifutó fény.
- Az angyal az ablak állandó közepe, nem adja át a helyét a kaleidoszkópnak.
- A sprite-ok csak lebegő porszemek.
- 32 ütem helyett 30.
