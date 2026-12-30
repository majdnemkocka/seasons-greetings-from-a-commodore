# Hóesés: nyitójelenet, 3. változat (PAL C64, bővítés nélkül)

Futtatás: `hoeses3.prg` vagy `hoeses3.d64`, `RUN`. 39 másodperc, aztán elölről kezdi.
Fordítás: `./build.sh` (python3, numpy, pillow, acme). `SKIP_ART=1` csak a programot fordítja újra.

- `src/main.asm`: idővonal, pelyhek, embléma, átalakulás, háttér, megszakítások
- `src/sound.asm`: hang; `src/setup.asm`, `src/setup2.asm`: egyszer futó kezdeti beállítás
- `tools/logo.py`: a 3D-s embléma kockái, a tiszta és a behavazott állapot, a havasodás sorrendje
- `tools/tiles.py`: háttérminták, hó-sprite-ok, pályatáblák, idővonal, események

## Hogyan működik
- **Megjelenés, behavazódás, eltűnés:** a szemből látható emblémának saját karakterkészlete van. A `morph` rutin ezt írja át
  képpontpáronként, minden második képkockán 16-18 karakternyi szeletet. Egy karakter 16 lépésben alakul át. A megjelenés és
  az eltűnés rácsos szórással megy, a hó pedig alulról felfelé nő, abban a sorrendben, ahogy a 3D modellen megjelenik.
- **Hóesés:** 80 pehely két, külön sebességgel eső csoportban (4-4 sprite, 10 sor, 27 vonalanként), nyitott alsó-felső kerettel.
  Mind a 8 sprite-oszlop más mélység: más méret, szín és vízszintes sebesség. Egy oszlop tíz pelyhe egyenletesen teríti be a
  368 képpont széles sávot, ami oldalt kilép, a túloldalon jön vissza. A szél lassan változik, a ringás 16 csatornán fut.
  Mögöttük a távoli hó 64x24 képpontos, mindkét irányban gördülő karakterminta, amelynek a határa felülről halad lefelé.
- **Megállt idő:** a két csoport a megálláskor pontosan egy vonalba ér, így a körbefordulás alatt egyetlen megszakítás-lánc elég.
- **Körbefordulás:** az elülső négy oszlop balra, a hátsó négy jobbra úszik, oszloponként más sebességgel. A pelyhek képe a
  kockánként megtett út hosszától függően elmosódik (álló, rövid, hosszú csík). Az embléma 49 kockája -90 és 90 fok közötti,
  a kör másik fele tükrözött karakterkészlettel készül a másik VIC-bankból.
- **Hang:** halk, szűrt szél, harangok (In dulci jubilo) oktávval feljebb szóló visszhanggal. Lassuláskor a hangmagasság is lecsúszik.
