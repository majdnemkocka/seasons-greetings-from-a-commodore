"""Szinskalak. Egy tetel ket szin: a paros es a paratlan kocka szine. Csak azonos fenyessegu szinek keverednek, igy nem villog."""
# fokozat: (paros, paratlan)
ZOLD  = [(0,0),(5,5),(5,5),(5,5),(5,5),(5,5),(5,5),(5,5),(13,13),(13,13),(13,13),(13,13),(1,1)]
PIROS = [(11,2),(2,2),(2,2),(8,4),(10,5),(10,10),(10,10),(10,10),(15,15),(7,7),(1,1)]
SARGA = [(9,9),(11,9),(8,8),(8,8),(5,10),(7,13),(7,7),(7,7),(7,7),(1,1),(1,1)]
KEK   = [(11,6),(6,6),(11,4),(4,4),(14,5),(14,14),(14,14),(14,14),(3,3),(3,3),(1,1)]
FENYEK = [PIROS, SARGA, KEK]
def cella(cls, v, l):
    """l: 0 kialudt, 1 alap, 2 vilagos, 3 villanas"""
    # a lomb vegig zold (2026-12-29): az egok csak vilagositanak rajta
    if cls == 3: i = [v * .30, v * .56, v * .72 + .6, v * .7 + 2.2][l]
    elif l == 0: i = 1 + v * .22
    else: i = [0, 4.4 + v * .2, 5.4 + v * .34, 8 + v * .3][l]
    return ZOLD[min(11, int(i + .5))]
