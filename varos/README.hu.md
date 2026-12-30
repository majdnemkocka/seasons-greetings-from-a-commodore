# Városi jelenet (város és szán), 1. változat (2026-12-28)

> Az első változat leírása, az akkori mérésekkel. A jelenlegi állapotot az angol [README.md](README.md) írja le.

PAL C64, bővítés nélkül. A gyertya füstjéből és csillagaiból indul, egy katedrális sötét falán ér véget. Onnan indulhat a rózsaablak.

| Fájl | Mire jó |
|---|---|
| `varos.prg` | önállóan futtatható jelenet (12,8 KB), a gyertya füstjével kezdődik; a végén a hóesésnél megáll |
| `karacsony-5-proba.d64` | a teljes demó a várossal; a jelenet után a demó elölről indul |
| `varos-telefon.mp4` | telefonra való videó hanggal (3 MB, 72 mp) |
| `varos-forras.zip` | forrás, rajzoló- és mérőeszközök |

## Fordítás
Kell: `acme`, `python3` + `numpy` + `Pillow`, lefordított Bitfire (e22bbde), lefordított `karacsony-2` és lefordított gyertya.

    BITFIRE=... KARACSONY=... GYERTYA=... ./build.sh                         # build/varos.prg, V1.lz, V2.lz
    tools/teljes.sh <karacsony mappa MÁSOLATA> <fa mappa> <gyertya mappa>    # build/teljes.d64

Kapcsolók: `MERES=1` terhelésmérés, `FUSTIDO=2` rövid füst a próbákhoz, `LASSU=1` 5 mp töltési késedelem, `SZEMET=1` (teljes.sh) nagy fájl töltése a végzóna alatt. `proba.sh` mérő változatot hagy a build mappában, átadás előtt kell egy `build.sh`.

## Mi látszik
1. A füst elfogy, a csillagok a helyükön maradnak. A kamera leereszkedik: alulról felemelkedik a távoli városszél, majd a havas kisváros. Közben feljön a hold.
2. Bejön a szán három rénszarvassal. Az első rén orra pirosan világít, és a fénye végigfut a havas tetőkön, falakon.
3. A zene ütemére ajándékok esnek a kéményekbe. Ahol leér egy csomag, a ház emeletről emeletre kivilágosodik.
4. A szán elhúz a hold előtt, majd egy katedrális fala elfedi az eget. Az ablakai egyenként kialszanak.
5. Fekete kép, lassú hóesés, harangszó: ezalatt töltődik a következő jelenet.

## Hogyan működik
- **Város:** 1 bites karakteres kép cellánként saját színnel, 2 képpont/kocka görgetés, két képernyőpufferrel. A színmemóriát a kód a képsugárral versenyezve másolja.
- **Mélység:** távoli városszél (7 sprite, 1 képpont/kocka), város (2), fekete közeli fák és tetők (7 sprite, 4), álló hold és csillagok.
- **Kamera:** FLD, a város így soronként, karakteres ugrás nélkül emelkedik.
- **Orrfény:** 17x9 cellás fényfolt valós időben, anyagonként külön színskálával.
- **Szán:** 8 sprite két sorban, 8 vágtafázis.
- **Átvétel a füsttől:** a gyertya csillag-sprite-jait a kód képpontra azonos karakterekre váltja, így felszabadulnak a sprite-ok.
- **Zene:** Up on the Housetop (B. Hanby, 1864, közkincs), 32 ütem, 2816 kocka (56 mp). A dallam nyilvános betűkottákkal összevetve; az összefűzéskor az első sor ("reindeer pause") egy fölösleges átfutó hangja kikerült. A ritmus fejből: ezt érdemes füllel ellenőrizni.

## Mérés (VICE 3.7.1, zenével)
| Vizsgálat | Eredmény |
|---|---|
| Kihagyott kocka, 2950 kockás önálló futás | 0 |
| Kihagyott kocka a teljes lemezen, a jelenet alatt | 0 |
| Kockánkénti munka vége | medián 63, 95% 149, csúcs 155 félsor a 156-ból: a csúcson nincs tartalék |
| Görgetés, 2020 kocka (`tools/mozgas.py`) | mind pontosan 2 képpont |
| Dallam a hangfelvételen (`tools/dallam.py`) | 98/98 hang egyezik a programozott kottával |
| Teljes lemez a gyertyától az újraindulásig | végigfut, 223 szabad blokk |
| Végzóna nagy fájllal és 5 mp késedelemmel | hibátlan (a látvány utolsó finomítása előtt mérve) |

**Valódi C64-en és valódi meghajtóval nem futott.**

## Csatlakozás
**Be** (`jmp $0810`, I=1): a gyertya README-je szerint. Két lemezfájl: V1 `$0810-$38ff` (a gyertya tölti be), V2 `$4c00-$9ec4` (a város tölti be a füst alatt).

**Ki** (`jmp $0810`, I=1): `$01=$35`, üres verem, 2. bank (`$dd00=1`), `$d011=$1b`, fekete kép, színmemória 0. **A hópelyhek a képen maradnak** (`$d015`, `$d000-$d010` él): a rózsaablak a VIC regisztereiből veszi át a helyüket és a képüket. SID kapui zárva, `$d418=$0f`. `$d01a=1`, a `$fffe` vektor a végzónáé: `cli` előtt át kell írni.

**Végzóna** (a következő jelenet töltése alatt foglalt): `$8000-$8fff`, nulla lap `$80-$84`. Minden más szabad (`$d000-$dfff` alá nem lehet tölteni, `$3c00-$3df8` és `$c0-$ca` a betöltőé).

**Töltés:** egyetlen `link_load_next_comp` a `src/zar.asm`-ben; több fájlhoz ott kell bővíteni. Legalább két harangütés mindenképp elhangzik, lassú lemeznél a hó és a harang tovább megy.

Az ideiglenes újraindítás a `src/ujra.asm` (`$0810`). Ennek a helyére jön a rózsaablak, az újraindító végül a reklám végére.

## Eltérések a tervtől (TERV.md 5.3) és saját döntések
- **Méret: 11 076 bájt a lemezen** a 16 KB-os keret helyett: kb. 5 KB visszakerül a közös tartalékba.
- A szürke, ismétlődő házsor helyett változatos német kisvárosi házak, barnás színekkel, az eredeti hangulatához igazodva. Ezért a színmemória is görög.
- Az előtér sprite-okból áll, nem karakterekből. A közeli sziluettek így a házak alját takarják, nem a teljes képet.
- Az orrfény a házak falára és ablakaira is rávetül, nem csak a hóra. A rénszarvasoknak 8 vágtafázisa van 4 helyett.
- A kép 38 oszlop széles.
- A jelenetet a katedrális zárja, hogy a rózsaablak a belsejében kezdődhessen.

## Helymegtakarítás az összefűzéshez
- A lejátszó kódja (`zene.asm`) minden jelenetben külön benne van: ha egy állandó helyen maradna, jelenetenként megspórolható.
- A fa 12 fázissal kb. 7 KB-tal kisebb lehetne (becslés a karácsonyfa száláról).

## Ismert apróság
- A szán 128 kockánként egyszer egy kockára 1 képpontot rezzen.
