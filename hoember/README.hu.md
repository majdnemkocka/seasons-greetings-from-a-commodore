# Hóember jelenet, 1. változat (2026-12-28)

> Az első változat leírása, az akkori mérésekkel. A jelenlegi állapotot az angol [README.md](README.md) írja le.

PAL C64, bővítés nélkül. A rózsaablak fehér képéből indul, és ismét teljesen fehér képpel ér véget. Onnan indulhat a záró reklám.

| Fájl | Mire jó |
|---|---|
| `hoember.prg` | önállóan futtatható jelenet (14,7 KB); a végén a fehér képnél megáll |
| `karacsony-7-proba.d64` | a teljes demó a hóemberrel; a jelenet után a demó elölről indul |
| `hoember-telefon.mp4` | telefonra való videó hanggal (57 mp) |
| `hoember-forras.zip` | forrás, rajzoló- és mérőeszközök |

## Fordítás
Kell: `acme`, `python3` + `numpy` + `Pillow`, lefordított Bitfire (e22bbde), lefordított `karacsony-2`.

    BITFIRE=... KARACSONY=... ./build.sh                                          # build/hoember.prg, H1.lz, H2.lz
    tools/teljes.sh <karacsony MÁSOLATA> <fa> <gyertya> <varos> <rozsa>           # build/teljes.d64 (az öt mappa előbb lefordítva)

Kapcsolók: `MERES=1` terhelésmérés, `LASSU=1` 5 mp töltési késedelem, `SZEMET=1` (teljes.sh) nagy fájl töltése a végzóna alatt. Átadás előtt kell egy kapcsoló nélküli `build.sh`.

## Mi látszik
1. A rózsaablak fehérjében szél támad, szürke pelyhek sodródnak (közben tölt a jelenet).
2. A hóvihar közepe kitisztul, és előtűnik az éjszakai udvar: téglaház, lámpa, fenyők, két gyerek, középen a csupasz hóember. Hozzá recsegő gramofonhang.
3. A hóember felöltözik: arc, karok, sál, fényfüzér, kalap.
4. Táncol: hajlik, csavarodik, összenyomódik és kiugrik, a feje és az orra vele fordul. A 34 égő a testén körbefut, elöl jön, hátul eltűnik. A két gyerek vele táncol.
5. Az egyik gyerek hógolyót dob, az a kamerán szétcsattan, és fehérre festi a képet. A hó lassan lecsúszik.

## Hogyan működik
- **Test:** a 120 sor minden kockán újrarajzolódik, induláskor generált, kiterített kóddal (`$e000`-tól). 16 rugalmas alak, mindegyik 16 eltolással (alul 8). A tábla futásidőben készül a `$a000-$c7ff` területre. Az alsó 40 sor két fele felváltva, 25 kép/mp-cel frissül.
- **Rugalmasság:** dőlés, forgás és összenyomás külön-külön rugómodell. A magasabb sorok késve követik az alsókat, ebből lesz a hajlás és a csavarodás.
- **Fényfüzér:** 34 égő, dinamikus sprite-multiplexerrel. A maradék sprite-okból van az arc, a sál, a két kar és a kalap.
- **Hófolt:** képpontos kör, zajos peremmel, logaritmustáblából számolva.
- **Zene:** Deck the Halls (hagyományos, közkincs) electro swing feldolgozásban, 32 ütem, 2560 kocka (51 mp). SID-trükkök: gramofonhang sáváteresztő szűrővel és recsegéssel, kockánként elhangolt fűrészfog („supersaw”), tolósíp. Az utolsó versszak egy hanggal feljebb szól.

## Mérés (VICE 3.7.1, zenével)
| Vizsgálat | Eredmény |
|---|---|
| Kihagyott kocka, 2850 kockán | 0 |
| Kockánkénti munka | gyakorlatilag tele van a gépidő: a félsorszámláló csúcsa 155 a 156-ból, a kockák kb. fele csak a 214. sor után készül el. Új effekt csak valami rovására fér be |
| Egykockás felvillanás a teljes képen (`tools/fekete.py`) | 0 |
| Fényfüzér a tánc alatt (`tools/fenyek.py`) | 31 648 égőből 148 hiányzik (0,5%), 100 kockán |
| Sál, karok a kb. 1820 kockás tánc alatt (`tools/karok.py`) | ép: a 3. fénypár megszakítása a sál és a kar képének végéig vár (`vy+3`); a `karok.py` a várakozás nélküli helyzetet számolja (30 és 10 kocka) |
| Dallam a hangfelvételen (`tools/dallam.py`) | 95 hangból 94 egyezik a programozott kottával; az egy eltérés egy pengetett hang |
| Teljes lemez a belépéstől az újraindulásig | végigfut, 131 szabad blokk |
| 5 mp késedelem és nagy fájl (`$3bff`-ig) a végzóna alatt | a jelenet végigfut, a demó újraindul |

**Valódi C64-en és valódi meghajtóval nem futott.** A dallam ritmusa fejből készült, füllel ellenőrzendő (a mérés csak a hangmagasságot nézi).

## Csatlakozás
**Be** (`jmp $0810`, I=1): a rózsaablak README-je szerint. Két lemezfájl: H1 `$0810-$3bdf` (a rózsa tölti be), H2 `$4800-$b6cf` (a jelenet tölti be a hóvihar alatt). A H1 végén csak 33 bájt szabad a betöltő `$3c00`-ás területéig.

**Ki** (`jmp $0810`, I=1): `$01=$35`, üres verem, 1. bank (`$dd00=2`), multicolor bitkép `$6000` (csupa `$ff`), képernyő `$4400` (csupa `$11`), színmemória 1, `$d018=$18`, `$d016=$18`, `$d011=$3b`, `$d020=1`, `$d021=0`. **A hócsomók a képen maradnak, a szél tovább fúj**: képük `$4300`, számláló `$80`, helyük `$84-$8b` (alsó) és `$8c-$93` (felső bájt); a reklám innen folytatja. `$d01a=1`, a `$fffe` vektor a végzónáé: `cli` előtt át kell írni.

**Végzóna** (a következő jelenet töltése alatt foglalt): `$4000-$7fff`, nulla lap `$80-$93`. Minden más szabad (`$d000-$dfff` alá nem lehet tölteni, `$3c00-$3df8` és `$c0-$ca` a betöltőé).

**Töltés:** egyetlen `link_load_next_comp` a `src/zaro.asm`-ben; több fájl esetén a belépő tölti be a sajátját. A zóna legalább 128 kockáig tart; a hócsomók soronként rajzolódnak ki, és a kilépéskor a képen maradnak.

Az ideiglenes újraindítás a `src/ujra.asm` (`$0810`). Ennek a helyére jön a reklám, az újraindító pedig a reklám végére.

## Eltérések a tervtől (TERV.md 5.5) és saját döntések
- **Méret: 14 702 bájt a lemezen**, a 16 KB-os kereten belül.
- A digitális dob (`$d418`) kimaradt, mert nincs rá gépidő. Helyette gramofonhang és szűrős dobok szólnak.
- 40 helyett 34 égő: ennyi fér el sprite-ütközés nélkül.
- Az alsó 40 sor 25 kép/mp-cel frissül, a többi 50-nel.
- Bekerült: forgó arc és orr, karok, sál, a ház, a lámpa, a fenyők, a két gyerek 8-8 tánclépéssel.
- A töltés alatt nem áll a kép: hóvihar fúj a fehéren.
