# Havas falu, 7. változat

PAL C64, bővítés nélkül. Emulátorban (VICE 3.7.1) tesztelt, valódi gépen még nem.

Az 5b változathoz képest: a falakon és a havon nincs kockánkénti színváltás, új ablakalakok (táncoló pár, hegedűs), gyorsabb fénymotor.
A teljes demó része, önállóan nem indul (az átvezető, `hid/`, indítja).

## Fordítás
`./build.sh` - kell hozzá `acme`, `python3`, Pillow és numpy. Eredmény: `build/falu.prg`.

## Felépítés
- `tools/draw.py`: a grafika. Egy bitmap, cellánként két szín. A téglák vörös/barna/narancs tarkasága cellánként
  tér el (árnyékban több a barna), a mélységet a fuga és a szórt árnyék adja. A korábbi, kockánként váltott színpárok kikerültek, mert vibráltak.
- `tools/convert.py`: színtérképek, fényátmenetek, fényudvarok, füst- és ablakanimációk (`job`).
- `tools/score.py`: a fények forgatókönyve ütemenként, a dallam és a lábdob hangjaiból is (`build/score.bin`). A tempót, sorrendet itt kell átírni.
- `src/tricks.asm`: forgatókönyv-lejátszó, fénymotor (minden fénynek saját szintje, célja és tempója van), gyertyaláng (`flames`, `candle`), sétáló árnyék, kis animációk.
- `src/main.asm`: hó, sprite-sorok, keret, füst. A hó törlését kiterített kód végzi, amelynek címeit a kirajzolás írja át.
- A főprogram I/O nélkül fut ($01=$34), mert a B bank bitmapje a $d000 alá nyúlik; a megszakítások kapcsolják vissza.

## Fények és ablakok gépideje
- Egy cella csak akkor íródik ki, ha tényleg új színt kap (`c_sz`), és a négy színtérképet közvetlen címzéssel írjuk.
- Ha a hó későn készül el, vagy sok fény mozog, a színezés a következő kockán folytatódik (`rowk` vizsgálata a `lights`-ban). A zenére villanó fény kapja az első helyet.
- Fényátmenet az üvegen: 11 fokozat. Minden második két szomszédos szín kockánkénti váltása (`ramp_a`, `ramp_b`), de csak amíg a fény mozog; álló fénynél a `NYUG` tábla állandó színre lép. A gyertyás ablakok és a lámpák lobbanásai rövidek, az aljukról azonnal visszatérnek.
- Kockánként legfeljebb három kis animáció rajzolódik át (`JOBMAX`), a kép aljáig.

## Mérés (a teljes lemezen, a falu 3600 kockája; `tools/meres_falu.py` a zip gyökerében)
Kihagyott képváltás: 0, több futásban is. Kockánként váltakozó képpont: mediánban a kép 0,2%-a, legfeljebb 2%, csak ablakokban és lámpákban (az 5b-ben kb. 10%, falakon és havon is).
Ablakanimációk: hintaszék, táncolók, hegedűs kb. 5-7 átrajzolás másodpercenként végig, a dobos résznél is.
A zenére felvillanó ablakok a hang után 3-6 kockával (60-120 ms) sárgák.
