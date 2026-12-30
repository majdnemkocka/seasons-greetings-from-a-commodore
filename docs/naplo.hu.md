# Fejlesztési napló és műszaki leírás

A munka közben írt magyar nyelvű napló; a benne említett videók és korábbi kiadások nem részei ennek a tárolónak.

## Karácsonyi demó, teljes változat, 9. kiadás: gördülő stáblista (2026-12-29)

PAL C64 bővítés nélkül, 1541-es meghajtóval. Egy lemez, nyolc rész, kb. 9,3 perc, a végén magától elölről indul. **Csak emulátorban (VICE 3.7.1) futott, valódi gépen még nem.**

Futtatás: `x64sc karacsony-teljes.d64`, valódi gépen `LOAD"*",8,1`, majd `RUN`. A meghajtó végig maradjon bekapcsolva; gyorstöltő-cartridge nélkül ajánlott.

## Fájlok
- `karacsony-teljes.d64`: a teljes demó. `teljes-forras.zip`: minden forrás, egy paranccsal fordul.
- `reszek/`: a jelenetek önállóan futtatható `.prg`-i.
- `teljes-demo-telefon.mp4`: az egész demó hanggal (25 kép/mp; a gépen 50).

## Újdonságok a 9. kiadásban
- **CP/M:** a "Bdos Err On A: Bad Sector" 1,3 helyett 3,4 mp-ig látszik. A zene csendje 10 ütéssel hosszabb (`KINOS`, `reklam/tools/zene.py`), a számláló utána visszaáll, így a finálé a régi ütemeken megy.
- **Vége-főcím:** a két szövegoldal helyett gördülő stáblista a monitoron (`reklam/src/gorg.asm`), a végén megálló és színhullámmal futó "I WISH YOU A MERRY XMAS / AND A HAPPY NEW C=64 YEAR!". Szöveg, színek, sorközök: `reklam/tools/gorg.py`; több sor hosszabb görgetést jelent (soronként 16 kocka), a hely 828 kocka.
  - A bitképet soronként saját, futáskor megírt másoló tolja fel két kockánként egy képponttal (25 lépés/mp), és csak ott másol, ahol szöveg van.
  - Alatta nyolc hópehely esik kockánként számolva. A korábbi 32 pelyhes havazás mellett a görgetés kb. 3,4 kockánként lépett volna.
  - "VILLAGE SKETCHES: GEMINI": a falu kiinduló képei Geminivel készültek az eredeti PETSCII-kép alapján. A sor a `gorg.py`-ból egy tétel törlésével kivehető.
- A záró sötétedés egy másodperccel hosszabb, hogy a jókívánság olvasható legyen.
- Ellenőrizve (VICE 3.7.1): új egykockás villanás nincs, a lemez hanggal végigfutott a második körbe. Új felvétel a reklám, a többi rész képe a 8. kiadásból való, ott a program nem változott.

## Újdonságok a 8. kiadásban
- **Karácsonyfa:** a lomb sötét árnyalataiból kikerült a szürke (`fa/tools/szin.py`).
- **Város:**
  - A Hold kicsit kisebb, a fénye fent és lent is elhal az ég széle előtt (`varos/tools/gen.py`).
  - Az égbolt a Holddal, a csillagokkal és a felirattal együtt kb. 10 mp-es ritmusban 0-7 képpontot leng (`c_hx`). Hét képpont a finom görgetés határa, többhöz a teljes képernyőt át kellene írni.
  - A kék városszelet nem süllyed le, hanem a katedrális fala takarja ki (`varos/src/takar.asm`).
  - A Mikulás és a szán ugyanazzal a görbe vonalú rajzolással készül, mint a szarvasok (`varos/tools/szan.py`, `miksprite`). A képpontjai dupla szélesek maradnak, mert a háromszínű sprite-nál ez a gép korlátja, és több sprite nincs.
- **Vége, CP/M:** a bejelentkezés és a "Bdos Err On A: Bad Sector" az eredeti lemez szövege és elrendezése, saját 5 képpont széles betűkkel (`reklam/tools/cpm.py`); a kurzor a hibasor végén villog. Forrás: https://www.pagetable.com/?p=1312 és https://www.pagetable.com/?p=1315.
- **Vége, greetings:** a kosz-felirat "44 YEARS AND STILL SNOWING"; alatta a BWV 784 valódi befejezése szól (20-25. ütem) az ismételt ütemek helyett (`reklam/tools/zene.py`).
- Ellenőrizve (VICE 3.7.1): a városban 0 kihagyott kocka, új egykockás villanás nincs, a lemez hanggal végigfutott a második körbe. A fa, a város, a rózsaablak és a reklám képe új felvétel, a többi a korábbi kiadásokból való, ott a program nem változott.

## Újdonságok a 7. kiadásban
- **Város:** az égen, a szán alatt betűnként gyullad ki: "RUDOLPH IS HERE.", majd "HIS SONG IS STILL UNDER COPYRIGHT." (`varos/src/fo.asm`, `felirat`).
- **Hóember:** a tánc alatt a hóba íródik: "FROSTY'S SONG MELTED IN LEGAL REVIEW." (`hoember/src/hoember.asm`, `felir`; futás közben `$cc00`-n). A kifehéredésig marad.
- A szövegek, betűképek és időzítések egy helyen: `tools/felirat.py`. A város 11x3 cellát kap, legfeljebb 16-féle jellel; a hóember egy sort, legfeljebb 38 betűt. Utána `./ujra.sh varos hoember`.
- Ellenőrizve (VICE 3.7.1): mindkét jelenetben 0 kihagyott kocka, új egykockás villanás nincs, a teljes lemez hanggal végigfutott a második körbe. A töltőképtől a gyertyáig a felvétel a 6. kiadásból való, ott a program nem változott.

## Újdonságok a 6. kiadásban
| Jelenet | Változás |
|---|---|
| Töltőkép | a "FROM A COMMODORE" A betűje egyszer felragyog, aztán sárga marad; a betűkre 1-3 képpont hó rakódik (`karacsony/keret`) |
| Falu | a kép alja egyenletesen emelkedik, a karaktersoros ugrálás eltűnt; az ablakalakok a lámpa előtt úsznak be, és az utolsó lekapcsolás után tűnnek el; a hegedűs kikerült |
| Ráközelítés, karácsonyfa | a ráközelítés akkordja halkabb, a fenyő zenéje kb. 16 mp alatt ér fel teljes hangerőre; a lomb végig zöld (a legerősebb villanásoknál is) |
| Gyertya | a szikrák a fénypont alól, mindkét oldalra egyformán hullanak; a bal gömb a második felében kétszer kileng |
| Város | a hold a kék tornyok mögött és a hátsó szarvasok mögött van, az orr sötét égen látszik; új orrfény árnyékkal; mindhárom harangütés hallatszik |
| Rózsaablak | víz helyett márványpadló; a hangnemváltásnál fénygyűrűk; utána a fehérben sűrűsödő, majd felerősödő havazás a korábbi nyolc pehely helyett (`rozsa/src/hofal.asm`) |
| Hóember | a hangnemváltástól a ház és a lámpa felváltva villog, a gyerekek ugrálnak |
| Reklám | a diótörő ütemre tátog, a kis fa égői felváltva világítanak; vége-főcím két oldalon (greetings, credits), hat új ütem zenével; a kép végén a fénypont hópehellyé nyílik |

### Az orrfény (`varos/src/fo.asm`, `feny`)
Minden térképoszlophoz megvan a tetővonal (`TETO`). Az orr alól kifelé haladva a program a legmeredekebb takaró sugarat követi, ebből jön ki oszloponként, meddig ér le a fény. A havat felülről, a falat csak az orr felé néző szélén világítja; ami egy magasabb ház mögött van, árnyékban marad. A sugarak eredete az orr valódi helyénél alacsonyabb, hogy az árnyékok látsszanak. A számolás három kockára oszlik, a kép a színmásolással egyszerre vált, ezért a csúcsterhelés csökkent (zene közben 155-ről 146 félsorra a 156-ból).

### A vége-főcím (`reklam/src/vegfo.asm`, `gorg.asm`)
Az R5 lemezfájl a jelenet elején a `$d000` alatti RAM-ba kerül: `$d000` vezérlés és oldalsó mozgások, `$d300` a zene vége, `$d700` a CP/M-képernyő sorai, `$db00` a gördülő stáblista. Onnan másolódnak a felszabaduló helyekre (`$1155`, `$a000`, `$a400`; a sormásolók `$a900`-n készülnek). A zene betoldásánál a `beat` számláló 48-cal visszaugrik. Az oldalsó mozgások adatai: `tools/oldal.py`.

## Újdonságok az 5. kiadásban
| Jelenet | Változás |
|---|---|
| Falu | 7. változat: a falak és a hó színe állandó, színváltás csak az ablakokban és a lámpákban van, amíg a fény változik; 11 fényfokozat. Részletek: `karacsony/falu/README.md` |
| Karácsonyfa | Jingle Bells új feldolgozásban (Supremacy hangulat): zenedoboz, majd könnyű, végül teljes vágta; a dallam a jelenet végéig kitart, a gyertya gyújtása előtti kb. 12 mp csend megszűnt |
| Gyertya | Csendes éj, Supremacy hangulat, dob nélkül |
| Város | Up on the Housetop, Supremacy hangulat; az első hat ajándék becsapódását csengő jelzi, a többi lábdobra vagy pergőre esik |
| Hóember | a zene marad. Eddig a három hógolyóból csak egy látszott (a másik kettő ideje alatt a gép még bontotta a jelenetet): most mindhárom látszik, és pontosan ütésre csapódik be, puffanással |
| Rózsaablak | az első kockán szétesett ablakkeret javítva |
| Ráközelítés | a kitartott akkord kb. 7 LU-val halkabb: hangosabb volt a zenéknél |

Választás: `zene/stilus.txt` (`S` = új, `eredeti` = 4. kiadás), utána `./ujra.sh fa gyertya varos`. A dalok: `zene/suprem.py`.

### Hangerő (LUFS, ugyanaz az emulátoros felvétel)
| Rész | 4. kiadás | 5. kiadás |
|---|---|---|
| Falu | -28,5 | -28,4 |
| Ráközelítés | -27,5 | -35,1 |
| Karácsonyfa | -30,0 | -29,6 |
| Gyertya | -27,8 | -30,7 |
| Város | -28,3 | -28,8 |
| Rózsaablak | -29,5 | -29,0 |
| Hóember | -30,6 | -29,6 |
| Reklám | -30,0 | -29,1 |

A gyertya szándékosan a leghalkabb. Mérés: `tools/hangido.py`, majd `tools/hangmeres.py hang.wav hang.idok`. Kép és ütés viszonya: `tools/film_zene.py`, majd `tools/illesz.py`.

## Átmenetek a 4. kiadásban
A zenei adatok nem változtak a 3. kiadás óta.

| Átmenet | 3. kiadás | Most |
|---|---|---|
| Töltőkép → embléma | az ég sávokban váltott feketére, a hó megritkult, majd minden pehely máshová ugrott | az ég és a keret szemcsézve, több fázisban sötétedik; a régi pelyhek kihullanak, közben az embléma saját pelyhei érkeznek, és azok esnek tovább. Az embléma kb. 1 mp-cel később jelenik meg |
| Töltőkép talaja (körbeéréskor is) | a talaj hava előbb jelent meg, mint a hó | akkor kezd hízni, amikor a hó odaér |
| Falu → ablak | 1,5 mp alatt sötétedett el, utána kb. 1,6 mp hó nélkül | kb. 2,2 mp-ig sötétedik, a hó kb. 1,2 mp múlva visszatér |
| Karácsonyfa → gyertya | kb. 4,5 mp-ig csak egy fehér pont | a pontból elhalványuló szikrák pattannak a gyújtásig; a zene lecsengése 0,6 mp-cel rövidebb |
| Város → rózsaablak | a párkányok hava 4 ugrással tűnt el, kb. 8 mp csaknem üres kép, az ablakkeretek beugrottak | szemcsénként sötétül, a hó hamarabb érkezik, az ablakkeretek alulról felfelé rajzolódnak ki a zene előtt |
| Rózsaablak → hóember | a keret 4 lépésben fehéredett, utána 6,5 mp csaknem üres fehér | középről kifelé nyíló fehér sáv; rövidebb várakozás, egyre sűrűbb hó |
| Hóember → reklám | a keret 4 lépésben fehéredett, a hócsomók alig mozogtak | középről nyíló fehér sáv; a csomók hamarabb jelennek meg és érezhetően csúsznak |

Új szabály a kódban: sorra várni nem egyenlőséggel kell (`cpy $d012 / bne`), mert pelyhek és képsorolvasás mellett egy sor kimaradhat, és a program megállhat. Ez a rózsaablak végén egyszer elő is jött, javítva.

## Zenék a 3. és 4. kiadásban
| Jelenet | Dallam | Mi változott |
|---|---|---|
| Nyitány, falu | In dulci jubilo; lo-fi | semmi |
| Karácsonyfa | Jingle Bells | új lejátszó: kötött dallam, akkordonként nyíló szűrő, erősebb dob, a 2. refrénben elhangolt szóló |
| Gyertya | Csendes éj | lágyabb szeptim- és szextakkordok, hosszabb lecsengés (a régi lejátszón) |
| Város | Up on the Housetop | semmi: a zene azonos a 2. kiadáséval |
| Rózsaablak | Angels We Have Heard on High | az orgona marad; a refrénben új lejátszó: kötött dallam, nyíló szűrő, erősebb dob |
| Hóember | Deck the Halls | semmi: a zene azonos a 2. kiadáséval |
| Reklám | Bach: 13. invenció | erősebb láb- és pergődob, teltebb basszus (a régi lejátszón) |

**Csere a városnál és a hóembernél:** a `zene/stilus.txt` két sorában kell átírni a változatot, utána `./ujra.sh varos hoember`.
`eredeti` = a mostani; `K` = ugyanezek a közkincs dallamok lendületesebb, új hangzással. (A fejlesztés közben készült, jogvédett dallamú változatok nincsenek a nyilvános forrásban.)

A közös lejátszó: `zene/zene2.asm` (kockánként legfeljebb kb. 1150 ciklus, a régi 1200-1270), a hangszerek és a dalok: `zene/stilus.py`, önálló próba: `zene/proba.py`.

## Korábbi átmenet-javítások (2. kiadás)
| Átmenet | Eddig | Most |
|---|---|---|
| Töltőkép eleje | a teljes havazás egyszerre jelent meg, a kék közben szürkén felvillant | a hó felülről érkezik, a kép egyenletesen sötétedik |
| Behavazott logó → falu | a pelyhek helye megugrott, a hó hirtelen besűrűsödött, a cica, a hintaszék és a fa az ablakban később ugrott be | minden pehely onnan esik tovább, ahol volt; a hó előbb ritkul, majd lassan sűrűsödik; az alakok kezdettől ott vannak |
| Falu → ráközelítés | az ablakkeret függőleges lécei villogtak | folyamatos |
| Szoba → karácsonyfa | az elhalványulás bal és jobb fele eltért | tükörszimmetrikus |
| Karácsonyfa → gyertya | a fények összeérésekor három kockán szétszórt pontok | egyetlen pontba futnak össze |
| Város → rózsaablak | a pelyhek eltűntek, kb. 2,5 mp üres fekete, majd más pelyhek | ugyanazok a pelyhek esnek tovább, és porszemmé lassulnak |
| Rózsaablak kifehéredése | a keret négy lépcsőben ugrott, bal alul fekete csík | a keret a kép szélével együtt világosodik |
| Rózsaablak → hóember | a pelyhek eltűntek, más, gyorsabb hármas pelyhek ugrottak be | ugyanazok a pelyhek gyorsulnak fel, a szél fokozatosan erősödik |
| Hóember eleje | a fehér keret egyszerre szürkére váltott | a keret középről nyílik, színátmenettel |
| Hóember → reklám | a hócsomók eltűntek, 64 üres kocka után mások jelentek meg | ugyanazok a csomók maradnak, majd lezuhannak, és utánuk indul az egész hó |
| Reklám eleje és vége | a keret ugrott; a töltőkép hava egyszerre jelent meg | a keret együtt mozog a hóval; a hó felülről érkezik |

Közben kiderült és javítva: a falu végén a töltés indulása elkéstethetett egy megszakítást, és egy kocka szétesett (a program időzítésétől függött, hogy látszik-e).

## Ellenőrizve (6. kiadás, VICE 3.7.1)
- Mind a tíz rész kockánként felvéve, a második kör eleje is; a hang a teljes lemezről, valós időben, a második körbe is átfutva.
- Hóember: a sál és a karok képét az égők már nem vágják le, mert a sprite-jukat csak a kép után veszik el (`hoember/src/hoember.asm`, `kovpar`); a hiányzó égők száma nem nőtt, kihagyott kocka nincs.
- A falunál és a városnál a zene alatt nem maradt ki kocka.
- Egykockás villanás (`tools/villan.py`): csak a karácsonyfa zenére villanó fényei. Az átvezetőben talált egy fekete kockát, ez javítva.
- Hangerő (LUFS): falu -28,5, ráközelítés -37,0, karácsonyfa -29,5, gyertya -30,7, város -29,0, rózsaablak -29,0, hóember -29,6, reklám -29,0.
- A forrás tiszta kicsomagolásból fordítva bájtra ugyanezt a lemezt adja.
- Valódi gépen nem futott.

## Ellenőrizve (5. kiadás, VICE 3.7.1)
- Mind a tíz rész és a második kör eleje kockánként felvéve; a hang a teljes lemezről, valós időben.
- A városnál, a rózsaablaknál és a hóembernél a zene alatt nem maradt ki kocka.
- Egykockás villanás: csak a karácsonyfa szándékos villanásai, és a falu ablakain a mozgó fény színváltásai.
- Valódi gépen nem futott.

## Ellenőrizve (4. kiadás, VICE 3.7.1)
- A teljes lemez mind a 10 darabja kockánként felvéve, a második kör elejével együtt; valós időben, hanggal is lefutott.
- Egykockás villanás: a karácsonyfa zenére villanó fényein kívül nincs (`tools/villan.py`).
- A zip tiszta kicsomagolásból fordítva bájtra ugyanezt a lemezt adja.
- Valódi gépen nem futott.

## Fordítás
1. Kell: `acme`, `python3` + `numpy` + `Pillow`, `hexdump` (bsdextrautils), `c1541`, és a VICE karakter-ROM-ja (`/usr/share/vice/C64/chargen-901225-01.bin`).
2. Bitfire: `git clone https://github.com/bboxy/bitfire`, `git checkout e22bbde`, a `karacsony/betolto/config.inc`-et másold a gyökerébe, majd `make`.
3. `BITFIRE=/az/utvonal ./build.sh` (kb. 20 mp). Eredmény: `ki/karacsony-teljes.d64` és a jelenetek önálló `.prg`-i.

**Egy jelenet finomítása után:** `./ujra.sh hoember` csak azt fordítja újra, és összerakja a lemezt. (A jelenetek saját `build.sh`-ja és mérőeszközei is működnek.) Kivétel: ha a `karacsony` változik, utána a többi részt is fordítsd újra, tehát `./build.sh`.

## Részek, a lemez sorrendjében
| Mappa | Rész | Lemezfájlok |
|---|---|---|
| `karacsony/keret`, `nyito`, `hid` | töltőkép, hóesés és embléma, átvezető | n1, n2, veg, e1, e2, lakoB, h |
| `karacsony/falu`, `zoom` | havas falu, ráközelítés az ablakra | f3, Z1-Z3 |
| `fa` | karácsonyfa | F1-F7, F1b |
| `gyertya` | gyertyafény | GY |
| `varos` | város, szán | V1, V2 |
| `rozsa` | rózsaablak | R1, R2 |
| `hoember` | hóember | H1, H2 |
| `reklam` | záró reklám, vége-főcím, újraindítás | R1, R5, R2-R4, majd k1, k2, k4, k3 |

Minden mappában van README: mérések, memóriatérkép, csatlakozás. A csatlakozási szabályokat (belépési cím, végzóna, **a képen maradó pelyhek helye**) egyik résznek sem szabad megváltoztatnia. A `tools/teljes.sh` és `src/ujra.asm` fájlok a korábbi próbalemezekhez készültek, itt már nem kellenek.

## Az összefűzéskor javított hibák
- **Töltőkép:** 22 kockánként egy teljes képkockán eltűntek a pelyhek. Az utolsó sprite-sor megszakítása már a 250. sor után írta be a következő, 250-es sort, ezért egy kép kimaradt. Most a 252. sor a jelzés.
- **Rózsaablak:** a záró kifehéredés 8 képkockát kihagyott, most egyet sem. A látvány és a hossz változatlan.
- **Reklám:** az árcédula 12 képponttal feljebb áll meg, nem takar a feliratból.
- **Reklám:** a BASIC-kép alatt, a pelyhek indulásakor egy kockára szemét villant fel. Most nem.
- **Város:** az Up on the Housetop első sorából kikerült egy fölösleges átfutó hang.

## Ismert, megmaradt apróság
- **Hóember után:** kb. 5 másodpercig a fehér képen csak a „kamerán” lecsúszó hócsomók látszanak, közben tölt a reklám.

## Amire finomításkor figyelni kell
- A `boot.prg` 4046 bájt a lehetséges 4064-ből: a töltőképbe új kód csak más rovására fér.
- A falu (`falu/src/main.asm`) alsó keretének időzítése érzékeny arra, hogy a ciklusai hol állnak egy memórialapon belül. Ezért a `row0_setup` címe rögzített (`$0eab`).
- A 3 kockás megállás a falu átvételekor megmaradt (v+2..v+4, 60 ms): ekkor cserél bankot a falu.

## Eszközök (`tools/`)
- `film_teljes.py lemez ki darab [kor]`: egy rész minden kockája a teljes lemezről; a 10 darab párhuzamosan is felvehető.
- `video_teljes.py`: a darabokból és egy valós idejű hangfelvételből (`-soundrate 48000 +autostart-warp`) összefüggő videó.
- `hang_teljes.py`: a hang részenkénti illesztése a képhez. `hangido.py lemez ki 0`: valós idejű hangfelvétel (`ki.wav`), a `ki.idok` pedig minden rész kezdete a hangban, így nem kell fülre illeszteni.
- `reszvideo.py`: kiválasztott részek telefonra, a `hangido.py` hangjával.
- `atmvideo.py mappa hang.wav hang.idok ki.mp4`: az átmenetek egymás után, telefonra. A 10. darab a második kör eleje (`film_teljes.py ... 0 2`).
- `villan.py`: egykockás felvillanások keresése. A fánál jelzett 3 találat szándékos színváltogatás.
