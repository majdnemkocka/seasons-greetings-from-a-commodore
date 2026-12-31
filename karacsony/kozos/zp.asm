        !src "../build/gep.asm"
!if NTSC {
KEPVEG  = 12            ; the raster line where the next frame is set up
ntsz    = $be
ntkr    = $bf
ntt     = $ce
; three snow buffers of 9 rows instead of two of 10, so that the program can work one frame ahead. ready: finished frames.
VARO    = 2             ; at most this many wait to be shown
ntq     = $011b         ; +buffer (0, 9, 18): Y of the two groups, rate; the free room behind bmsb
!macro nt_kovetkezo {           ; A: buffer -> the next one
nt_kov  clc
        adc #ROWS
        cmp #3*ROWS
        bcc +
        lda #0
+       rts
}
!macro nt_atvesz {              ; the next finished frame goes on the screen
        lda rbuf
        jsr nt_kov
        sta rbuf
        tax
        lda ntq,x
        sta yirq
        lda ntq+1,x
        sta yirq+1
        lda ntq+2,x
        sta astill
        dec ready
}
}
BLANK   = 64+63
WIN     = 250           ; az ablak bal felso cellaja: 6. sor, 10. oszlop
; nulla lap
th      = $02           ; palyaszog 8.8
vtl     = $04           ; 8 oszloponkenti vizszintes sebesseg, 2 keppontos egyseg 8.8
swp     = $0c           ; 2 ringas fazisa
tmp     = $10
tmp2    = $11
wbuf    = $12
rbuf    = $13
lim     = $14
ready   = $15
rate    = $16           ; az ido sebessege 0..15
orb     = $17
tick4   = $18
tli     = $19           ; 2
lag     = $1b           ; 2 kimaradt kockak
want    = $1d
cur     = $1e
state   = $1f
newscr  = $20
curscr  = $21
flipreq = $22
tilehi  = $23
tilemir = $24
tone    = $25
nset    = $26
nhi     = $27
row     = $28
vol     = $29
evi     = $2a
skx     = $2b           ; 2 az eg vizszintes helye (multicolor keppont 8.8)
sky_y   = $2d           ; 2 fuggoleges, 0..23
gpos    = $2f           ; 3 x 2
osp     = $36
p2      = $38
rp      = $3a           ; 19 x 2 sormutato
ph      = $60           ; 2 x 2 a ket sprite-csoport fuggoleges fazisa 0..PITCH
roff    = $64           ; 2 melyik pehely van a 0. sorban
ent     = $66           ; 2 hany sor lepett be a hoeses eleje, illetve vege ota
fmode   = $68           ; tavoli ho hatara: 1 lefele no, 2 lefele fogy
fcol    = $69
stop    = $6a
blr     = $6b           ; 8 elmosas: sprite-kep eltolasa
vth     = $73           ; 8
fcnt    = $7b           ; 2
wl      = $d0           ; 2 x 8 csatorna (paros es paratlan pelyhek) helye: tort
offb    = $e0           ;       a tort felso bitje: paratlan keppont
offh    = $f0           ;       egesz, 0..WRAP-1
msbt    = $83
ptop    = $84
tw      = $85
; atalakulas
mon     = $88           ; 0 all, 1 megjelenik, 2 behavazodik, 3 eltunik
ms      = $89
mi      = $8a
mn      = $8b
mk      = $8c
mc      = $8d
mlc     = $8e
msrc    = $8f           ; 2
mdst    = $91           ; 2
msh     = $9c
mgc     = $9d
mnn     = $9e
mrow    = $9f
mvc     = $cb
mmsk    = $cc
mzero   = $cd
cmode   = $93
crow    = $94
ccol    = $95
ccnt    = $96           ; 2
cptr    = $98
sptr    = $9a
; megszakitas
evg     = $a0
evs     = $a1           ; 2
evl     = $a3           ; 2
evy     = $a5           ; 2
evn     = $a7
blim    = $a8
rcur    = $a9
rtgt    = $aa
c10     = $ab           ; 2
; hang
smooth  = $b0
lfo     = $b2
lfoa    = $b3
lev     = $b4
stm     = $b5
bidx    = $b6
bcnt    = $b7
bcur    = $b8
ecnt    = $b9
ecur    = $ba
frz     = $bb
bend    = $bc
rp2     = $c0           ; utana a betolto nulla lapja: $c0-$ca
nest    = $bd           ; 1: a fociklus tolt, a kockat a megszakitas szamolja
work    = $ad
busy    = $ae
hand    = $af           ; 1: atadas az atvezetonek
HIDBE   = $a400
; pufferek
bmsb    = $0100
colbuf  = $0130
bx      = $0200         ; 8 x 32
bp      = $0300

!macro rows .d, .n {
        !for r, 0, 18 {
        lda (rp+r*2),y
        !if .n = 1 { sta .d+r*40,y } else { sta .d+r*40,x }
        }
}
!macro add16 .v, .l, .h {
        lda .v
        clc
        adc .l,x
        sta .v
        lda .v+1
        adc .h,x
        sta .v+1
}
!macro sub16 .v, .l, .h {
        lda .v
        sec
        sbc .l,x
        sta .v
        lda .v+1
        sbc .h,x
        sta .v+1
}


!macro enter {
        pha
        txa
        pha
        tya
        pha
        !if HID {
        lda $01
        pha
        lda #$35
        sta $01
        lsr $d019               ; itt nyugtazunk: ami kozben (NMI miatt) mar megjott, nem vesz el
        }
}
