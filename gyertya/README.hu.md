# Gyertyafény jelenet, 1. változat (2026-12-28)

> Az első változat leírása, az akkori mérésekkel. A jelenlegi állapotot az angol [README.md](README.md) írja le.

PAL C64, bővítés nélkül. A karácsonyfa záró fehér fénypontjából indul: a pont lánggá nő, a végén elalszik, a kamera a füsttel együtt felemelkedik a csillagos égig. Onnan indulhat a város.

| Fájl | Mire jó |
|---|---|
| `gyertya.prg` | önállóan futtatható jelenet (13,4 KB); a végén a füstnél megáll |
| `karacsony-4-proba.d64` | a teljes demó a gyertyával; a jelenet után a demó elölről indul |
| `gyertya-telefon.mp4` | telefonra való videó hanggal (3 MB, 70 mp) |

## Fordítás
Kell: `acme`, `python3` + `numpy` + `Pillow`, lefordított Bitfire (e22bbde, a karácsonyfa leírása szerint), és az `osszefuzes-2/karacsony-2-forras.zip` kibontva, lefordítva.

    KARACSONY=... BITFIRE=... ./build.sh                       # build/gyertya.prg és build/GY.lz (lemezfájl)
    tools/teljes.sh <karacsony mappa MÁSOLATA> <fa mappa>      # build/teljes.d64; a fa előbb KOV=1-gyel fordítva

Kapcsolók: `MERES=1` terhelésmérés, `LASSU=1` 5 mp töltési késedelem, `KOV=0` a lemezfájl nem lép tovább, `SZEMET=1` (mindkét parancsnak) nagy fájlok töltése a füst alatt.

## Mi látszik
1. A fehér pont lánggá nő, a fénye fokozatosan nyitja ki a szobát: fafal, asztal, két üveggömb, fenyőgally bogyókkal.
2. A láng él, hajladozik; vele mozog a falon a fény, a gömbökben a tükörkép és az asztalon a csillogás. Szól a Csendes éj.
3. A gyertya közben láthatóan leég (három magasság).
4. Az utolsó hangoknál a láng összezsugorodik, elalszik, a kanóc izzik egy kicsit. A kamera a füst mentén felfelé indul a csillagok közé.

## Hogyan működik
- **Fény:** karakteres kép, 4 háttérszínnel (ECM) és 16 pontsűrűséggel, összesen 64 fényszint. A fénymezőt (3 gyertyamagasság x 5 lánghelyzet) PC-n számoljuk ki árnyékkal együtt, logaritmusosan. Így a láng ereje menet közben egy összeadás, és minden cella valós időben világosodik vagy sötétedik.
- **Láng:** 42 sor x 3 réteg, soronként valós időben számolt haladó hullám és dőlés.
- **Tárgyak:** 8 sprite többszörözve, raszter-megszakításokkal.
- **Füst:** valós időben rajzolt szalag 11 sprite-sávban, a képernyő teljes magasságában.
- **Zene:** Csendes éj (F. X. Gruber, 1818, közkincs), a falu lejátszójával. 87 ütés x 32 kocka = 2784 kocka (55,5 mp).

## Mérés (VICE 3.7.1, zenével)
| Vizsgálat | Eredmény |
|---|---|
| Kihagyott kocka, 3500 kockás önálló futás | 0 |
| Kockánkénti munka vége, 1-8. ütés | medián 118, csúcs 119 félsor a 156-ból (kb. 76%) |
| Egykockás felvillanás, 3500 kocka (`tools/fekete.py`) | 0 |
| Dallam a hangfelvételen (`tools/dallam.py`) | 46/46 hang egyezik a kottával |
| A demó 1. és 2. köre a belépéstől, 700 kocka | képpontra azonos |
| Nagy fájlok töltése a füst alatt (`SZEMET=1`) | hibátlan füst mind az 534 vizsgált kockán |
| Ugyanez 5 mp késedelemmel | hibátlan mind a 653 kockán |

A töltéspróba 27,6 KB (tömörítve) adatot kb. 550 kocka alatt hozott be a füst mellett: ez **kb. 50 bájt/kocka** (2,5 KB/mp).
**Valódi C64-en és valódi meghajtóval nem futott.**

## Csatlakozás
**Be** (`jmp $a000`, I=1): a karácsonyfa README-je szerint. A `src/csonk.asm` ezt az állapotot állítja elő az önálló `.prg`-hez. A lemezfájl `$4400-$bf60`.

**Ki** (`jmp $0810`, I=1): `$01=$35`, üres verem, 3. bank (`$dd00=0`), `$d018=$02`. Fekete kép, színmemória 0. Sprite-ok: 0-1 füst, 2-6 csillagok, 7 szabad. A SID kapui zárva, `$d418=$1f`. `$d01a=1`, a `$fffe` vektor a végzónába mutat.
- `cli` után a füst és a csillagok tovább futnak, amíg a város a vektorhoz és a végzónához nem nyúl.
- A `$d011` kockánként `$0b/$1b` között vált (így nincs rossz sor): a város a belépéskor állítsa át.

**Végzóna** (a város töltése alatt foglalt): `$a000-$afff`, `$c000-$c7ff`, nulla lap `$80-$a7`. Szabad: `$0200-$3bff`, `$4000-$9fff`, `$b000-$bfff`, `$c800-$cfff`, `$e000-$ffef` (`$d000-$dfff` alá nem lehet tölteni, `$3c00-$3df8` és `$c0-$ca` a betöltőé).
**Töltés:** a zene végén indul, kb. 170 kockával az elalvás után, egyetlen `link_load_next_comp` hívással (`src/veg.asm`, `KOV`). Ha a város több fájlból áll, ott kell bővíteni. A füst legalább az 512. kockáig látszik, lassú lemeznél tovább.

A lemezen a jelenet után ideiglenesen `src/ujra.asm` áll (`$0810`), ez indítja újra a demót. A helyére a város jön, az újraindító végül a reklám végére.

## Eltérések a tervtől (TERV.md 5.2)
- **Méret: 13,0 KB**, a 14 KB-os kereten belül. A próbalemezen 266 blokk szabad.
- A gyertya tengelye x=164, nem 160, hogy karakterhatárra essen.
- Az átmenetekbe bekerült a világosvörös (10) is, ettől rózsás a fényudvar közepe. A tools/ter.py-ban állítható.
- A láng körüli cellák kétkockánként, a távoliak négykockánként frissülnek.
- Fenyőgally és bogyók kerültek a gyertya tövébe.
- A füst egyetlen, valós időben számolt szalag, a csillagok öt sprite-oszlopban vannak.
- A zene 87 ütés.

## Helymegtakarítás az összefűzéshez
Egy gyertyamagasság elhagyása a fénymezők harmadát viszi el (kb. 1-2 KB, becslés, nem mértem); a leégés cserébe kevésbé finom.
