; Karacsonyfa. PAL C64, ACME. Belepes: $0810 (a rakozelites vegerol, a sarga szoba kepevel).
; A fa 16 fazisa 16 karakterkeszlet: a forgas csak $d018/$dd00 valtas. A feny viszont valos ideju: kockankent mind a 208
; lombcella ujraszinezodik (alap: melyik ego uralja es mennyire; skala: soronkent valtozo fenyszint).
; A fuzer 40 lathato fenye 8 sprite-bol; a "csavar" uzemben 32 feny valos idoben szamolt terbeli csavarvonalon repul.
        !cpu 6510
        !src "build/kapcsolok.inc"      ; LEMEZ: a 2. csoport lemezrol jon; KOV: van kovetkezo jelenet
        !if LEMEZ { !src "build/lakoB.inc" }
        !src "src/zene_nl.asm"
; --- nulla lap ($30-$59 a zene, $c0-$ca a betolto)
fut     = $02                   ; a kocka munkaja epp tart
kt      = $03                   ; kockaszamlalo
kihagy  = $04                   ; ennyi kocka csuszott
faz     = $05
fazl    = $06
kor     = $07                   ; 0-2: melyik szin melyik fenye most
seb     = $08                   ; 2 forgas sebessege, fazis/kocka 8.8
sebc    = $0a                   ; 2 cel
elso    = $0c                   ; a latszo fenylista kezdete (0/56)
hatso   = $0d
mk      = $0e                   ; sokszorozo: kovetkezo feny
mv      = $0f                   ; lista vege
ivec    = $10                   ; 2
scrp    = $12                   ; 2 sprite-mutatok
u18     = $14
udd     = $15
u16     = $16
nfeny   = $17                   ; fenyek szama a listaban
szinbe  = $18                   ; 1: a szinezo jar
uzem    = $19                   ; 0 fuzer, 1 csavar, 2 semmi, 3 egyetlen pont
lity    = $1a                   ; e sor alatti fenyek egnek
hat     = $1b                   ; e karaktersor feletti lomb sotet
hul     = $1c                   ; hullam helye (0-63; 0 nincs)
huli    = $1d                   ; lepese kockankent, elojeles 4.4
hulf    = $1e
lok     = $1f                   ; lukteto fenyszint 1-3
lokt    = $20
futo    = $21                   ; ez a szin fenylik most jobban (3: egyik sem)
csil    = $22                   ; csillag: 0 nincs, 1 eg
csf     = $23
par     = $94                   ; 14: r0, rs, y0, dy, doles, kozep, forgas
spin    = $60                   ; 2
segp    = $62                   ; 2
segn    = $64
segv    = $65                   ; 1: a palya vegen
prio    = $66
t1      = $67
t2      = $68
t3      = $69
ly      = $6a                   ; 2
lx      = $6c                   ; 2
la      = $6e                   ; 2
lm      = $70                   ; 2
sp      = $72                   ; 2 (fociklus)
dp      = $74                   ; 2 (fociklus)
halvb   = $76                   ; a szoba halvanyitasa: lepes 0-47, 48 kesz, 255 nem indult
halvf   = $77
koi     = $78                   ; fenykorok
kob     = $79                   ; fenyerejuk 0-3
ralap   = $7a                   ; ez a szolam-lap kiolvasando
ra      = $7b
ya      = $7d
v1      = $90                   ; 2
utu     = $81                   ; az utoljara latott utes
prg_b   = $82
udv     = $83
ket     = $84
lk1     = $85
kdx     = $86
alap_lap = $87
bev     = $88
hatt    = $89
kobe    = $8a
lfaz    = $8b                   ; a latszo kep fazisa, uzeme
luzk    = $92
r8      = $a2                   ; 2
y8      = $a4                   ; 2
rk      = $a6                   ; 2
yk      = $a8                   ; 2
cl      = $aa
lprio   = $ab
ujrend  = $ac
toltb   = $ad                   ; hatralevo lemezfajlok
felez   = $8c                   ; 1: a szinezo egy kockan csak minden masodik sort irja
kuz     = $8d
luz     = $8e
knf     = $8f

SZOBA   = $5000
ALAP    = $8800
alap    = ALAP
TAB     = $9800                 ; halvanyito tablak (4 lap), kesobb a szintablak (6 lap)
LUT     = $9800
BSS     = $0200                 ; $0200-$05cf

; --- csak futas kozben hasznalt terulet
rh      = BSS
RC      = $0600                 ; sor*4 + osztaly: egok szine
LX      = BSS+64
LY      = LX+112
LC      = LY+112
LP      = LC+112
LM      = LP+112
XH      = LM+112
KV      = XH+112                ; kullonkent: doles, meret, hatul van-e, y a rendezeshez, sorszam
KM      = KV+8
KH      = KM+8
KY      = KH+8
KR      = KY+8
NPL     = $3700
NPH     = $3800
NML     = $3900                 ; 256-s+r; a ket tabla egymasba csusztatva ($3900-$3a7f, $3a81-$3b7f)
NMH     = $3a00

* = $0810
        sei
        ldx #$ff
        txs
        cld
        lda #$7f
        sta $dc0d
        sta $dd0d
        lda $dc0d
        lda $dd0d
        lda #0
        ldx #2
-       sta $00,x
        inx
        cpx #$c0
        bne -
        sta $d015
        lda #<nmi
        sta $fffa
        lda #>nmi
        sta $fffb
        lda #<irq
        sta $fffe
        lda #>irq
        sta $ffff
        ldx #0                  ; kepernyo es sprite-ok a masik ket bankba; a szintablakhoz negyzettabla
-       !for i, 0, 7 {
        lda $4000+i*256,x
        sta $8000+i*256,x
        sta $c000+i*256,x
        }
        inx
        bne -
        jsr negyzet
        jsr halvtab
        ldx #7
        lda #$10
-       sta $5bf8,x
        dex
        bpl -
        lda #$64
        sta u18
        lda #2
        sta udd
        lda #$18
        sta u16
        lda #$f8
        sta scrp
        lda #$5b
        sta scrp+1
        lda #255
        sta halvb
        lda #96
        sta lity
        lda #1
        sta bev
        sta felez
        sta lok
        lda #3
        sta futo
        lda #23
        sta hat
        lda #255
        sta halvf
        lda #56
        sta hatso
        lda #0                  ; amig nincs kesz lista, a kiiro azonnal vegez (ures listan $d012 atfordulna)
        sta knf
        lda #1
        sta kuz
        lda #ALAP>>8
        sta alap_lap
        lda #4                  ; innen utesenkent erosodik (hgt)
        sta hangero
        jsr music_init
        ldx #111
        lda #0
-       sta LX,x                ; LM nelkul az elozo jelenet maradeka x=256-nal felvillanna
        sta LY,x
        sta LM,x
        sta XH,x
        dex
        bpl -
        ldx #7
        lda #0
-       sta $d000,x
        sta $d008,x
        dex
        bpl -
        lda #0
        sta $d017
        sta $d01d
        sta $d010
        lda #1
        sta $d025
        lda #8
        sta $d026
        lda #$ff
        sta $d015
        lda #<i_kocka
        sta ivec
        lda #>i_kocka
        sta ivec+1
        lda #236
        sta $d012
        lda #1
        sta $d01a
        lda #$ff
        sta $d019
        !if NTSC {
        lda #<20403
        sta $dc06
        lda #>20403
        sta $dc07
        lda #$82
        sta $dc0d
        lda #$11
        sta $dc0f
        }
        cli
        jmp fo

; ===================== megszakitasok =====================
nmi     rti
irq     pha
        txa
        pha
        tya
        pha
        lda $01                 ; a betolto kibontas kozben $34-re valthat
        pha
        lda #$35
        sta $01
        !if NTSC {
        lda $d019
        lsr
        bcc zeneirq
        }
        lda #1
        sta $d019
        jmp (ivec)
!if NTSC {                      ; the music by timer, every 20404 cycles: evenly, 50 times a second
zeneirq lda $dc0d
        cli
        jsr music_play
        sei
        jmp irqv
}
irqv    pla
        sta $01
        pla
        tay
        pla
        tax
        pla
        rti

i_kocka !if MERES { inc $0702 }
        !if NTSC { jmp nt_kocka } else {
        lda fut                 ; kepvaltas elsokent: igy a ket iras a sorok kozti kioltasba esik
        bne +
        ldx u18
        lda udd
        stx $d018
        sta $dd00
+
        lda #<i_csill
        sta ivec
        lda #>i_csill
        sta ivec+1
        lda #48
        sta $d012
        lda fut
        beq +
        inc kihagy              ; nem lett kesz: a regi kep marad
        jmp irqv
+       inc fut
        lda u16
        sta $d016
        lda faz
        sta lfaz
        ldy scrp+1
        lda udd
        ldx u18
        cpx #$64
        beq +
        tax
        ldy scl,x
+       sty scrp+1
        lda hatso
        sta elso
        eor #56
        sta hatso
        lda kuz                 ; amit a lista keszitesekor hasznaltunk
        sta luz
        lda knf
        sta mv
        lda prio
        sta lprio
        jsr atir
        cli
        jsr munka
        sei
        !if MERES {             ; hany sorral a 236. utan lett kesz
        lda $d011               ; fel sorokban, hogy egy bajtba ferjen
        asl
        lda $d012
        ror
        cmp #118
        bcs +
        adc #156
+       sec
        sbc #118
        sta $0700
        }
        dec fut
        inc kt
        jmp irqv
        }
scl     !byte $c3,$83,$43

i_csill !if MERES { inc $0703 }
        lda luz
        cmp #3
        bne +
        jmp .egy                ; a zaro fenypont
+       lda #$3f
        sta $d01c
        lda #$c0
        sta $d01d
        lda lprio
        and #$1f
        ora #$c0
        sta $d01b
        lda csil
        beq +
        lda #180
+       sta $d00a
        beq +
        lda #144
+       sta $d00c
        beq +
        lda #192
+       sta $d00e
        ldx #63
        lda csil                ; a nyujtott fenyudvar x=0-n is kilogna: fuggolegesen rejtjuk el
        bne +
        tax
+       stx $d00b
        stx $d00d
        stx $d00f
        lda #7
        sta $d02c
        ldx udv
        lda udvsz,x
        sta $d02d
        sta $d02e
        ldy #5
        lda csf
        lsr
        lsr
        and #7
        tax
        lda csk,x
        sta (scrp),y
        iny
        ldx udv
        lda udvk,x
        sta (scrp),y
        iny
        clc
        adc #1
        sta (scrp),y
        lda luz
        cmp #2
        bcc +
        lda #0
        sta $d010
        jmp veg2
.egy    ldx #0                  ; egyetlen fenypont marad: sprite 0, x=181, y=123, feher; mar az elso ilyen kockan
        stx $d010
        stx $d01c
        stx $d01d
        stx $d01b
        inx
        stx $d015
        stx $d027
        lda #181
        sta $d000
        lda #123
        sta $d001
        lda #$1f
        sta $c3f8
        jmp veg2
+        ldx #0
.fm     lda LM+4
        and #$1f
        sta $d010
-       jsr egyfeny
        inx
        cpx #5
        bne -
        stx mk
        lda #<i_elso
        sta ivec
        lda #>i_elso
        sta ivec+1
        lda #84
        sta $d012
        jmp irqv
csk     !byte $16,$17,$18,$19,$1a,$19,$18,$17
udvk    !byte $1b,$1b,$1b,$1d,$1d,$1d
udvsz   !byte 9,9,8,8,7,1

        !macro irpar .a, .b, .t {
        lda elso
        clc
        adc #<.t
        sta .a+1
        sta .b+1
        lda #>.t
        adc #0
        sta .a+2
        sta .b+2
        }
        !macro irtab .a, .b, .t {
        lda fuz_l,x
        clc
        adc #<.t
        sta .a+1
        sta .b+1
        lda fuz_h,x
        adc #>.t
        sta .a+2
        sta .b+2
        }
egyfeny ldy hely1,x             ; X: melyik feny
.e1     lda LC,x
        sta $d027,y
.e2     lda LP,x
        sta (scrp),y
        ldy hely2,x
.e3     lda LX,x
        sta $d000,y
.e4     lda LY,x
        sta $d001,y
        rts
; a kiiro megszakitas adatai: luz 0: a latszo fazis kesz tablai, luz 1: a szamolt lista
atir    ldx luz
        lda varh,x
        sta luzk
        lda luz
        beq +
        +irpar .e3, .k2, LX
        +irpar .e4, .k1, LY
        +irpar .e2, .k5, LP
        jmp ++
+       ldx lfaz
        +irtab .e3, .k2, fuzx
        +irtab .e4, .k1, fuzy
        +irtab .e2, .k5, fuzm
++      lda .k1+1
        sta .t3+1
        sec
        sbc #8
        sta .t1+1
        sta .t2+1
        lda .k1+2
        sta .t3+2
        sbc #0
        sta .t1+2
        sta .t2+2
        +irpar .e1, .k4, LC
        +irpar .k3, .k3, LM
        lda .k3+1
        clc
        adc #4
        sta .fm+1
        lda .k3+2
        adc #0
        sta .fm+2
        lda .k3+1
        clc
        adc #7
        sta .fk+1
        lda .k3+2
        adc #0
        sta .fk+2
        rts
i_elso  lda #0                  ; a csillag savja utan minden sprite feny lesz
        sta $d01d
        lda #$ff
        sta $d01c
        lda lprio
        sta $d01b
        lda #<i_feny
        sta ivec
        lda #>i_feny
        sta ivec+1
        ldx mk
-       jsr egyfeny
        inx
        cpx #8
        bne -
.fk     lda LM+7
        sta $d010
        bcs .kov
; egy sprite akkor vehet fel uj fenyt, ha az elozo 8 sora veget ert; egyszerre annyit intezunk, amennyit lehet
i_feny  ldx mk
.kov    cpx mv
        bcs veg2
        clc
.t1     lda LY-8,x
        adc #8
        cmp $d012
        beq .most
        bcs .alszik
.most   ldy hely2,x
.k2     lda LX,x
        sta $d000,y
.k3     lda LM,x
        sta $d010
.k1     lda LY,x                ; utoljara: a sprite csak a jo helyen jelenhet meg
        sta $d001,y
        ldy hely1,x
.k4     lda LC,x
        sta $d027,y
.k5     lda LP,x
        sta (scrp),y
        inx
        bne .kov
.alszik stx mk                  ; minel kesobb, hogy tobb feny gyuljon ossze, de 4 sorral a feny elott
.t3     lda LY,x
        sec
        sbc #5
        sta t1x
        clc
.t2     lda LY-8,x
        adc luzk
        cmp t1x
        bcc +
        lda t1x
+       sta t1x
        sec
        sbc $d012
        bcc .kov
        cmp #4                  ; sprite-ok es rossz sor mellett 2-3 sor is eltelhet
        bcc .kov
        lda t1x
        sta $d012
        jmp irqv
t1x     !byte 0
varh    !byte 11,11,9,9          ; csavarnal a szomszed feny feljebb is lehet: ott nem varunk
veg2    !if MERES {
        lda $d012
        sta $0701
        }
        lda #<i_kocka
        sta ivec
        lda #>i_kocka
        sta ivec+1
        lda #236
        sta $d012
        jmp irqv
hely1   !for i, 0, 47 { !byte i&7 }
hely2   !for i, 0, 47 { !byte (i&7)*2 }

; ===================== a kocka munkaja (a 236. sortol) =====================
munka   lda szinbe
        beq +
        lda ket                 ; szintabla: szinkor (ket = kor*2) es paritas szerint
        ldx felez
        bne ++
        lda kt
        and #1
        ora ket
++      clc
        adc #>LUT
        jsr szinlap
        lda felez
        beq .mind
        lda ujrend              ; a csavar elso kockaja mindent szamol: a szinezes egyszer kimarad
        bne .szv
        lda kt
        lsr
        bcc .ps
        jsr szinezB
        jmp .szv
.mind   jsr szinezB
.ps     jsr szinezA
.szv
+
        lda felez               ; szukos idoben csak minden masodik kockan
        and kt
        bne .nk
        jsr korok
.nk     !if NTSC = 0 { jsr music_play }
        jsr halvany
        jsr gyujt
        ; --- utesre
        lda beat
        cmp utu
        beq +
        sta utu
        tax
        cpx #HGTH
        bcs .nh
        lda hgt,x
        sta hangero
.nh     jsr utes
+       ; --- csillag
        inc csf
        lda udv
        beq +
        lda csf
        and #3
        bne +
        lda udv
        cmp #2
        beq +
        dec udv
+       ; --- luktetes lecseng
        lda lokt
        beq +
        dec lokt
        bne +
        lda lok
        cmp #2
        bcc +
        dec lok
        lda #3
        sta lokt
+       ; --- hullam
        lda hul
        beq ++
        lda hulf
        clc
        adc huli
        sta hulf
        tay
        lda huli
        bmi .fel
        tya
        cmp #16
        bcc ++
        sbc #16
        sta hulf
        inc hul
        lda hul
        cmp #56
        bcc ++
        bcs +
.fel    cpy #240
        bcc ++
        tya
        adc #15
        sta hulf
        dec hul
        lda hul
        cmp #34
        bcs ++
+       lda #0
        sta hul
++      ; --- sebesseg simitva, fazis
        lda seb                 ; 3-mal no, 2-vel csokken; a celt nem lepi at
        cmp sebc
        lda seb+1
        sbc sebc+1
        bcs +
        lda seb
        adc #3
        sta seb
        bcc *+4
        inc seb+1
        cmp sebc
        lda seb+1
        sbc sebc+1
        bcc .fz
        bcs .cel
+       lda seb
        sec
        sbc #2
        sta seb
        bcs *+4
        dec seb+1
        lda seb+1
        bmi .cel
        lda seb
        cmp sebc
        lda seb+1
        sbc sebc+1
        bcs .fz
.cel    lda sebc
        sta seb
        lda sebc+1
        sta seb+1
.fz     lda fazl
        clc
        adc seb
        sta fazl
        lda faz
        adc seb+1
        cmp #16
        bcc +
        sbc #16
        dec kor
        bpl +
        ldx #2
        stx kor
+       sta faz
        tax
        ldy szinbe              ; amig a szoba latszik, a kep marad
        beq +
        lda d18,x
        sta u18
        lda bnk,x
        sta udd
        lda #$08
        sta u16
        txa
        clc
        adc #>ALAP
        sta alap_lap
+       lda kor
        asl
        sta ket
        lda felez
        beq +
        lda kt
        lsr
        bcs ++
+       jsr egoszin
++      lda szinbe              ; toltes kozben takarekosan: a lista ket kockan keszul el (mindket peldany), ketton pihen
        bne +
        lda bev
        beq +
        lda kt
        and #2
        beq .pih
+       !if NTSC {              ; the row colors of the spiral only when the spokes are not sorted (csavar)
        lda felez
        and kt
        and #1
        bne +
        }
        jsr sorszint
+
        lda uzem
        sta kuz
        bne +
        jmp fuzer
+       cmp #1
        bne +
        jmp csavar
+       rts
.pih    lda #1                  ; a bevezeto szamolt listat mutat
        sta kuz
        rts

; --- soronkenti fenyszint: 0 sotet, 1 alap, 2-3 vilagos
sorszint
        lda hul                 ; hullamtabla helye: 40: nincs hullam; fenyszintenkent kulon tabla
        beq +
        lda #55
        sec
        sbc hul
        jmp ++
+       lda #40
++      ldx lok
        clc
        adc lok63-1,x
        tay
        !for r, 4, 22 {
        ldx htab+r,y
        lda x16,x
        sta rh+r
        lda egoc,x
        sta RC+r*4
        lda egoc+1,x
        sta RC+r*4+1
        lda egoc+2,x
        sta RC+r*4+2
        }
        sta RC+23*4+2
        lda egoc+1,x
        sta RC+23*4+1
        lda egoc,x
        sta RC+23*4
        ldx hat
        cpx #5
        bcc +
        cpx #24
        bcc *+4
        ldx #23
        lda #0
-       dex
        sta rh,x
        cpx #4
        bne -
+       rts
lok63   !byte 0,63,126
x16     !byte 0,0,0,0,64,0,0,0,128,0,0,0,192
; --- az egok szine: 4*fenyszint + osztaly (0-2)
egoszin ldx #2
.e      txa
        clc
        adc kor
        cmp #3
        bcc +
        sbc #3
+       tay
        lda sz1,y
        cpy futo
        bne +
        lda sz2,y
+       sta egoc+4,x
        lda sz2,y
        sta egoc+8,x
        dex
        bpl .e
        rts
sz1     !byte 10,7,14
sz2     !byte 15,1,3
egoc    !byte 0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1

; --- fuzer: a helyek kesz tablak, csak a szineket kell a hatso listaba irni
fuzer   lda #0
        sta prio
        lda #40
        sta knf
        ldx faz
        lda fuz_l,x
        clc
        adc #<fuzr
        sta .f1+1
        sta la
        lda fuz_h,x
        adc #>fuzr
        sta .f1+2
        sta la+1
        lda #<LC
        clc
        adc hatso
        sta .f2+1
        lda #>LC
        adc #0
        sta .f2+2
        ldx hatso
        ldy #5
        lda #0
-       sta LM,x
        sta LM+1,x
        sta LM+2,x
        sta LM+3,x
        sta LM+4,x
        sta LM+5,x
        sta LM+6,x
        sta LM+7,x
        txa
        clc
        adc #8
        tax
        lda #0
        dey
        bne -
        lda bev
        bne .lassu
        ldy #39
.f1     ldx fuzr,y
        lda RC,x
.f2     sta LC,y
        dey
        bpl .f1
        rts
.lassu  !macro mut .p, .t {     ; bevezeto: a meg nem ego fenyek a kepen kivul allnak, ezert szamolt listat adunk at
        lda fuz_l,x
        clc
        adc #<.t
        sta .p
        lda fuz_h,x
        adc #>.t
        sta .p+1
        }
        inc kuz
        ldx faz
        +mut ly, fuzy
        +mut lx, fuzx
        +mut lm, fuzm
        ldx hatso
        ldy #0
-       lda (ly),y
        sta LY,x
        lda (lm),y
        sta LP,x
        sty t2
        lda (la),y
        tay
        lda RC,y
        sta LC,x
        cpy lity
        ldy t2
        lda #0
        bcc +
        lda (lx),y
+       sta LX,x
        inx
        iny
        cpy #40
        bne -
        rts

        !zone
; --- csavar: 32 feny, 8 kullo x 4 fordulat, terben. x = kozep + r*sin, y = y0 + k*dy + doles*cos
csavar  lda segn
        bne +
        ldy #0
        lda (segp),y
        bne .uj
        lda #1
        sta segv
        bne .all
.uj     sta segn
        iny
-       lda (segp),y
        sta lepk-1,y
        iny
        cpy #15
        bne -
        tya
        clc
        adc segp
        sta segp
        bcc +
        inc segp+1
+       dec segn
        ldx #12
-       lda par,x
        clc
        adc lepk,x
        sta par,x
        lda par+1,x
        adc lepk+1,x
        sta par+1,x
        dex
        dex
        bpl -
.all    lda nfeny
        sta knf
        lda spin
        clc
        adc par+12
        sta spin
        lda spin+1
        adc par+13
        sta spin+1
        lda #0
        sta prio
        ; 1. menet: kullok dolese es merete. A szemkozti kullo ellentett, ezert eleg negyet szamolni
        ldx #3
.v      stx kdx
        jsr szog
        lda sint+64,y           ; melyseg
        pha
        ldx par+9
        jsr szor
        ldx kdx
        sta KV,x
        eor #$ff
        clc
        adc #1
        sta KV+4,x
        lda kt                  ; a meret es a takaras a rendezessel felvaltva frissul
        and #1
        eor #1
        ora ujrend
        bne +
        pla
        jmp .vk
+       lda #$11                ; meret: elol nagy, hatul kicsi es a fa mogott van
        sta KM,x
        sta KM+4,x
        pla
        cmp #$80
        ldy #0
        bcs +
        ldy #4
+       sty t2                  ; a hatso kullo: x vagy x+4
        cmp #$c0
        bcs +
        cmp #$40
        bcc +
        ldy #$10
        cmp #$80
        lda #$12
        bcs .hatul
        sta KM+4,x
        tya
        sta KM,x
        jmp +
.hatul  sta KM,x
        tya
        sta KM+4,x
+       txa
        ora t2
        tay
        lda #1
        sta KH,y
        tya
        eor #4
        tay
        lda #0
        sta KH,y
.vk     dex
        bmi +
        jmp .v
+
        ; 2. a fordulaton belul y szerint rendezve kapnak sprite-ot, hogy a kiiro idoben odaerjen
        lda #0
        sta prio
        lda kt                  ; a sorrend lassan valtozik: eleg minden masodik kockan
        and #1
        ora ujrend
        beq .rendbe
        ldx #0
        stx ujrend
        stx ra
        lda par+7
        sta ra+1
        lda #0
        clc
-       tay                     ; i*dy
        adc KV,x
        clc
        adc #128
        sta KY,x
        lda #0
        sta KR,x
        lda ra
        adc par+6
        sta ra
        tya
        adc par+7
        clc
        inx
        cpx #8
        bne -
        ldx #7
--      txa
        tay
        dey
-       lda KY,x
        cmp KY,y
        bcc +
        inc KR,x
        bcs ++
+       lda KR,y                ; KR+1,y
        adc #1
        sta KR,y
++      dey
        bpl -
        dex
        bne --
.rendbe ; 3. fordulatonkenti lepesek: 8*r-lepes, 8*y-lepes
        ldx #1
        lda par+2
        sta r8
        lda par+3
        sta r8+1
        lda par+6
        sta y8
        lda par+7
        sta y8+1
        ldx #3
-       asl r8
        rol r8+1
        asl y8
        rol y8+1
        dex
        bne -
        lda hatso
        clc
        adc knf
        sta t3
        lda par
        sta rk
        lda par+1
        sta rk+1
        lda par+4
        sta yk
        lda par+5
        sta yk+1
        ; 4. kullonkent a fenyek
        ldx #0
.kul    stx kdx
        jsr szog
        lda sint,y
        php
        bpl +
        eor #$ff
        clc
        adc #1
+       sta .p1+1               ; |s|: negyzettablak cime
        sta .p2+1
        eor #$ff
        clc
        adc #1                  ; 256-|s|; s=0: a kovetkezo lap
        sta .m1+1
        sta .m2+1
        ldy #0
        cmp #1
        bcs +
        iny
+       tya
        clc
        adc #>NML
        sta .m1+2
        tya
        adc #>NMH
        sta .m2+2
        ldy #$18                ; clc / sec: elojel
        plp
        bpl +
        ldy #$38
+       sty .el
        lda KM,x
        sta .me+1
        lda KV,x
        sta v1
        lda h3,x
        sta cl
        ldy KR,x
        lda bitt,y
        sta .bi+1
        lda KH,x
        beq +
        lda bitt,y
        ora prio
        sta prio
+       lda rk
        sta ra
        lda rk+1
        sta ra+1
        lda yk
        sta ya
        lda yk+1
        sta ya+1
        tya
        ora hatso
        tax
.sor    ldy ra+1
.p1     lda NPL,y
.m1     cmp NML,y
.p2     lda NPH,y
.m2     sbc NMH,y
.el     clc
        bcc .plusz
        eor #$ff                ; kozep - v
        adc par+11
        sta LX,x
        lda #0
        beq .xh
.plusz  adc par+11
        sta LX,x
        lda #0
        bcc .xh
.bi     lda #0
.xh     sta XH,x
.me     lda #0
        sta LP,x
        lda ya+1
        clc
        adc v1
        sta LY,x
        lsr                     ; (y-48)/8*4 + osztaly
        and #$fc
        ldy cl
        ora h3,y
        dey
        bpl +
        ldy #2
+       sty cl
        tay
        lda RC-24,y
        sta LC,x
        txa
        clc
        adc #8
        tax
        cpx t3
        bcs .kv
        lda ra                  ; C=0
        adc r8
        sta ra
        lda ra+1
        adc r8+1
        sta ra+1
        clc
        lda ya
        adc y8
        sta ya
        lda ya+1
        adc y8+1
        sta ya+1
        jmp .sor
.kv     lda rk
        clc
        adc par+2
        sta rk
        lda rk+1
        adc par+3
        sta rk+1
        lda yk
        clc
        adc par+6
        sta yk
        lda yk+1
        adc par+7
        sta yk+1
        ldx kdx
        inx
        cpx #8
        beq +
        jmp .kul
+       ldx hat                 ; a mar sotet fa nem takar
        cpx #20
        bcc +
        lda #0
        sta prio
+       ldx hatso               ; $d010 futo erteke
        ldy #0
.ms     tya
        !for i, 0, 7 {
        and #$ff-(1<<i)
        ora XH+i,x
        sta LM+i,x
        }
        tay
        txa
        clc
        adc #8
        tax
        cpx t3
        bcc .ms
        rts
szog    txa                     ; Y = forgas + X*32
        asl
        asl
        asl
        asl
        asl
        clc
        adc spin+1
        tay
        rts
bitt    !byte 1,2,4,8,16,32,64,128
h3      !byte 0,1,2,0,1,2,0,1
lepk    !fill 14, 0

        !zone
; A (elojeles) * X (0-127) / 128
szor    cpx #0
        bne +
        txa
        rts
+       tay                     ; elojel
        php
        bpl +
        eor #$ff
        clc
        adc #1
+       stx .s1+1
        sta lk1
        txa                     ; f(a+x) - f(a-x)
        clc
        adc lk1
        tay
        lda NPL,y
        sta .q1+1
        lda NPH,y
        sta .q2+1
        lda lk1
        sec
.s1     sbc #0
        bcs +
        eor #$ff
        adc #1
+       tay

.q1     lda #0
        cmp NPL,y
.q2     lda #0
        sbc NPH,y
        plp
        bpl +
        eor #$ff
        clc
        adc #1
+       rts

        !zone
; --- a szoba elhalvanyitasa: 48 lepes, lepesenkent a pontminta egy helyen eggyel sotetebb. Negy kocka egy lepes.
halvany lda halvb
        cmp #48
        bcs .hv
        inc halvf
        lda halvf
        and #3
        tax
        lda halvb
        and #15
        tay
        lda hsor,y
        sta t1
        lda hosz,y
        cpx #2                  ; a jobb fel karakterei a balnak a tukorkepei: a pontminta is legyen az
        bcc +
        eor #3
+       clc
        adc #>TAB
        sta .ht+2
        lda hlap,x
        sta .h1+2
        sta .h2+2
        ldx #2
        stx t2
--      ldy t1
.h1     ldx SZOBA,y
.ht     lda TAB,x
.h2     sta SZOBA,y
        tya
        clc
        adc #4
        tay
        bcc .h1
        inc .h1+2
        inc .h2+2
        dec t2
        bne --
        lda halvf
        and #3
        cmp #3
        bne .hv
        inc halvb
.hv     rts
hlap    !byte >SZOBA,>(SZOBA+$200),>(SZOBA+$400),>(SZOBA+$600)
; a 4x4-es pontminta sorrendje a legnagyobb kuszobtol
hsor    !byte 3,1,3,1,2,0,2,0,3,1,3,1,2,0,2,0
hosz    !byte 0,2,2,0,1,3,3,1,1,3,3,1,0,2,2,0

        !zone
; --- bevezeto: a fuzer, majd a lomb alulrol felfele gyullad ki
gyujt   lda bev
        beq .gv
        lda halvb
        cmp #10
        bcc .gv
        lda halvf
        lsr
        bcs +
        lda lity
        beq +
        dec lity
+       lda szinbe
        beq .gv
        dec hatt
        bpl .gv
        lda #3
        sta hatt
        dec hat
        lda hat
        cmp #3
        bne .gv
        lda #0
        sta bev
        sta felez
.gv     rts

        !zone
; --- hatter-fenykorok: kockankent egy legzik
korok   lda kobe
        beq .kv
        ldx koi
        inx
        cpx #NKOR
        bcc +
        ldx #0
+       stx koi
        inc kor_f,x
        lda kor_l,x
        sta ly
        lda kor_h,x
        sta ly+1
        lda kor_f,x
        and #63
        and #31
        lsr
        lsr                     ; 0-7
        tay
        lda kleg,y
        clc
        adc kob
        sec
        sbc #2
        bcs +
        lda #0
+       sta t1
        lda kor_c,x
        asl
        asl
        ora t1
        tay
        lda ksk,y
        tax
        !for j, 0, 2 {
        txa
        ldy #j*40
        sta (ly),y
        iny
        sta (ly),y
        iny
        sta (ly),y
        }
.kv     rts
kleg    !byte 0,0,1,1,2,2,1,1
ksk     !byte 0,9,9,8, 0,6,6,14, 0,9,2,2, 0,11,11,12

        !zone
; --- utesenkent: mi villanjon
utes    tax
        lda utt,x
        beq .uv
        lsr
        bcc +
        ldy #2                  ; 1: luktetes
        sty lok
        ldy #5
        sty lokt
+       lsr
        bcc +
        ldy #32+2               ; 2: hullam lefele
        sty hul
        ldy #13
        sty huli
+       lsr
        bcc +
        ldy #32+23              ; 4: hullam felfele
        sty hul
        ldy #256-13
        sty huli
+       lsr
        bcc +
        ldy #3                  ; 8: villanas
        sty lok
        ldy #6
        sty lokt
+       lsr
        bcc +
        ldy futo                ; 16: futofeny
        iny
        cpy #3
        bcc *+4
        ldy #0
        sty futo
+       lsr
        bcc .uv
        ldy #5                  ; 32: a csillag felfenylik
        sty udv
.uv     rts
        !macro sav .n, .a, .b, .c, .d { !for i, 1, .n { !byte .a,.b,.c,.d } }
utt     !byte 0                 ; (az utesszamlalo eggyel elobb jar)
        +sav 1, 0,0,0,0
        +sav 3, 0,0,0,0
        +sav 3, 48,16,16,16             ; vers
        +sav 1, 48,16,48,20
        +sav 3, 42,17,17,17             ; refren
        +sav 1, 49,17,49,21
        +sav 3, 50,17,49,17
        +sav 1, 50,20,50,20
        +sav 3, 41,17,33,17             ; repulo fenyek
        +sav 1, 34,17,49,20
        +sav 3, 58,21,50,21             ; tetopont
        +sav 1, 50,52,50,52
        +sav 12, 0,0,0,0                ; a zene utocsengese alatt nincs esemeny
        !src "build/szinezo.asm"

        !zone
; ===================== fociklus: forgatokonyv es toltes =====================
fo      lda #0                  ; a szoba halvanyul, a fuzer alulrol felfele gyullad ki
        sta halvb
        ldx #30
        jsr var
        !if LEMEZ {
        ldx #3                  ; keszletek a szobat es a futo reszeket kikerulve (F4-F6)
        stx toltb
        !if LASSU {             ; proba: 5 masodperces kesedelem
        ldx #250
        jsr var
        }
-       jsr link_load_next_comp
        dec toltb
        bne -
        }
-       lda halvb
        cmp #48
        bcc -
        lda #0                  ; minden fekete: johet a hires fa, egyelore sotet lombbal
        tax
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        ldy #0
        jsr epit
        lda #1
        sta szinbe
        ldx #3
        jsr var
        !if LEMEZ { jsr link_load_next_comp } else {
        sei                     ; az onallo valtozatban a ket keszlet az I/O alatt var
        lda #$34
        sta $01
        ldx #0
        ldy #16
.m1     lda $d000,x
.m2     sta $5000,x
        inx
        bne .m1
        inc .m1+2
        inc .m2+2
        dey
        bne .m1
        lda #$35
        sta $01
        cli
        }
        lda #1                  ; padlo, ajandekok, hatterfenyek
        sta kob
        sta kobe
        ldx #0
-       lda allo_l,x
        sta dp
        lda allo_h,x
        sta dp+1
        lda allo_c,x
        ldy #0
        sta (dp),y
        txa
        and #1
        bne +
        txa
        pha
        ldx #1
        jsr var
        pla
        tax
+       inx
        cpx #NALLO
        bne -
        lda #12
        jsr vbeat
        lda #1                  ; a csillag kigyullad, indul a forgas
        sta csil
        lda #5
        sta udv
        lda #64
        sta sebc
        ldy #4                  ; teljes fenyu szintablak
        jsr epit
        lda #2
        sta kob
        lda #16
        jsr vbeat
        lda #110
        sta sebc
        lda #32                 ; refren
        jsr vbeat
        lda #0
        sta sebc
        lda #1
        sta sebc+1
        lda #48
        jsr vbeat
        lda #180
        sta sebc
        lda #0
        sta sebc+1
        lda #64                 ; a fuzer leszall a farol
        jsr vbeat
        ldx #0
        jsr palya
        lda #80
        jsr vbeat
        lda #0
        sta uzem
        sta felez
        lda #1
        sta sebc+1
        lda #0
        sta sebc
        lda #95
        jsr vbeat
        lda #90
        sta sebc
        lda #0
        sta sebc+1
        lda #96                 ; befejezes: a fenyek elhagyjak a fat
        jsr vbeat
        ldx #2
        jsr palya
        lda #3
        sta lok
        lda #8
        sta lokt
        lda #5
        sta udv
        lda #1
        sta kob
        lda #0
        sta sebc
-       jsr var1                ; a lomb a leszallo csavar mogott alszik el
        lda par+5
        lsr
        lsr
        lsr
        sec
        sbc #8
        bcc +
        cmp hat
        bcc +
        sta hat
+       lda segv
        beq -
        lda #0
        sta kob
        sta csil
-       jsr var1
        jsr var1
        inc hat
        lda hat
        cmp #25
        bne -
        ldx #NALLO-1            ; padlo es ajandekok
-       lda allo_l,x
        sta dp
        lda allo_h,x
        sta dp+1
        lda #0
        tay
        sta (dp),y
        txa
        and #1
        bne +
        txa
        pha
        ldx #1
        jsr var
        pla
        tax
+       dex
        bpl -
        ldx #6
        jsr var
        lda #0                  ; innen csak a vegzona el: $0810-$3bff, $c000-$c7ff
        sta kobe
        sta szinbe
        tax
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        lda #$02
        sta u18
        lda #0
        sta udd
        ldx #2
        jsr var
        !if LASSU {
        ldx #250
        jsr var
        }
        !if KOV { jsr link_load_next_comp } ; a kovetkezo jelenet; kozben a gyuru forog tovabb
        ldx #4
        jsr palya
        ldx #20
        jsr var
-       ldx #3                  ; alulrol sorra kihunynak, vegul egyetlen fordulat marad
        jsr var
        dec nfeny
        lda nfeny
        cmp #8
        bne -
-       jsr var1
        lda segv
        beq -
        sei                     ; egyetlen fenypont marad: sprite 0, x=181, y=123, feher
        lda #3
        sta uzem
        cli
        jsr var1
        jsr var1
-       jsr var1                ; a zene lecseng
        lda kt
        and #1
        bne -
        lda hangero
        cmp #5
        beq +
        dec hangero
        jmp -
+       !if KOV {
        sei
        ldx #2
        ldy #0
-       lda+2 vw,y              ; csak a kapu zar: a hang a gyertya gyujtasaig magatol cseng le
        and #$fe
        sta $d404,y
        tya
        clc
        adc #7
        tay
        dex
        bpl -
        !if NTSC {
        lda #$7f
        sta $dc0d
        lda $dc0d
        }
        jmp $a000
        } else {
-       jmp -
        }

var1    ldx #1
var     lda kt
-       cmp kt
        beq -
        dex
        bne var
        rts
vbeat   clc                     ; megvarja az A-adik utes elejet
        adc #1
        sta .vb+1
        ldx #0
-       jsr var1
        lda beat
.vb     cmp #0
        bcc -
        rts
; hangero utesenkent: a rakozelites elhalo akkordja utan halkrol indul, es a versszak vegere er fel; 13 = a tobbi jelenethez merve (LUFS)
hgt     !byte 4,4,4,5,5,5,5,6,6,6,7,7,7,8,8,8, 8,8,9,9,9,10,10,10,11,11,11,12,12,12,13,13, 13
HGTH    = *-hgt
palya   sei
        lda pal,x
        sta segp
        lda pal+1,x
        sta segp+1
        ldy #13
-       lda (segp),y
        sta par,y
        dey
        bpl -
        lda segp
        clc
        adc #14
        sta segp
        bcc +
        inc segp+1
+       lda #0
        sta segn
        sta segv
        lda #24
        sta nfeny
        lda #1
        sta uzem
        sta felez
        sta ujrend
        cli
        rts
pal     !word repul, vege, ossze

        !zone
; --- szintablak: 3 szinkor x 2 paritas, egy lap = 4 szint x 4 osztaly x 16 fokozat. Y: beallitas
epit    sty .be+1
        lda #0
        sta .lp
.l      lda .lp
        clc
        adc #>LUT
        sta dp+1
        lda #0
        sta dp
        sta .bl
.b      lda .bl                 ; blokk = szint*4 + osztaly; a 0. szint fekete
        cmp #4
        bcs .nz
        lda #0
        beq .kesz
.nz     and #3
        cmp #3
        bne +
        lda .bl                 ; lomb
        lsr
        lsr
        clc
.be     adc #0
        tax
        lda lsz,x
        jmp ++
+       clc                     ; ego: osztaly + kor
        sta t4
        lda .lp
        lsr
        clc
        adc t4
        cmp #3
        bcc +
        sbc #3
+       sta t4
        asl
        adc t4
        asl                     ; *6
        adc #8
        sta t4
        lda .bl
        lsr
        lsr
        clc
        adc .be+1
        tax
        lda fsz,x
        clc
        adc t4
.kesz
++      sta sp                  ; skala + sorszam*16
        lda #0
        sta sp+1
        ldx #4
-       asl sp
        rol sp+1
        dex
        bne -
        lda sp
        clc
        adc #<skala
        sta sp
        lda sp+1
        adc #>skala
        sta sp+1
        ldy #15
-       lda .lp                 ; paros es paratlan kocka szine egy bajtban
        lsr
        lda (sp),y
        bcc +
        lsr
        lsr
        lsr
        lsr
+       and #15
        sta (dp),y
        dey
        bpl -
        lda dp
        clc
        adc #16
        sta dp
        inc .bl
        lda .bl
        cmp #16
        beq *+5
        jmp .b
        inc .lp
        lda .lp
        cmp #6
        beq *+5
        jmp .l
        rts
.lp     !byte 0
.bl     !byte 0
t4      !byte 0
lsz     !byte 0,1,2,4, 0,3,5,7  ; lomb szintjei
fsz     !byte 0,1,2,3, 0,3,4,5

        !zone
; --- indulo tablak
halvtab lda #0                  ; TAB+o*256: a bajt o-adik keppontja eggyel kisebb, ha nem nulla
        tax
.h      stx t1
        !for o, 0, 3 {
        txa
        and #$c0>>(o*2)
        beq +
        txa
        sec
        sbc #$40>>(o*2)
        jmp ++
+       txa
++      sta TAB+o*256,x
        }
        inx
        bne .h
        rts
; negyzet: NP[n] = n*n/2 (n 0-255), NM[256-s+r] = (r-s)^2/2; a ket tabla kulonbsegenek felso bajtja r*s/128
negyzet lda #0
        sta sp
        sta sp+1
        tax
-       lda sp
        sta NPL,x
        lda sp+1
        sta NPH,x
        inx
        beq +
        txa
        and #$fe                ; n*n/2 egeszresze: az elozo + n (parosnal), + n-1 (paratlannal)
        clc
        adc sp
        sta sp
        bcc -
        inc sp+1
        bne -
+       ldx #0
        ldy #0
-       lda NPL,x               ; r - s >= 0: NM+256+x
        sta NML+256,x
        lda NPH,x
        sta NMH+256,x
        lda NPL,x
        sta NML,y               ; 256-x
        lda NPH,x
        sta NMH,y
        dey
        inx
        cpx #128
        bne -
        lda #0
        sta NML
        sta NMH
        rts

        !src "build/adat.asm"
skala   !bin "build/skala.bin"
KODVEG:
        !if * > ZENE { !error "a kod belelog a zenebe: ", * }
* = ZENE
        !if NTSC { ZSEI = 1 }
        !src "src/zene.asm"
        !src "build/zene_adat.asm"
        !if NTSC {
        !zone nt
; 50 updates in 60 frames, called on line 236. A frame is 263 lines and the spiral needs up to 1.1 of it, so an update
; may also end late: until line 36 of the next picture the result is still shown at once and the next update starts.
; What does not fit is made up in the sixth frame, which has no update of its own.
hatod   !byte 6
jar     !byte 0                 ; updates owed
kesz    !byte 1                 ; 1: an update is ready to be shown
nt_kocka
        lda #<i_csill
        sta ivec
        lda #>i_csill
        sta ivec+1
        lda #48
        sta $d012
        dec hatod
        bne +
        lda #6
        sta hatod
        bne ++
+       inc jar
++      lda fut
        beq .valt
.ki     jmp irqv
.valt   lda kesz
        beq .uj
        ldx u18
        lda udd
        stx $d018
        sta $dd00
        dec kesz
        lda u16
        sta $d016
        lda faz
        sta lfaz
        ldy scrp+1
        lda udd
        ldx u18
        cpx #$64
        beq +
        tax
        ldy scl,x
+       sty scrp+1
        lda hatso
        sta elso
        eor #56
        sta hatso
        lda kuz
        sta luz
        lda knf
        sta mv
        lda prio
        sta lprio
        jsr atir
.uj     lda jar
        beq .ki2
        dec jar
        inc fut
        cli
        jsr munka
        sei
        dec fut
        inc kt
        inc kesz
        lda jar                 ; line 236 has passed meanwhile
        beq .ki2
-       bit $d011
        bmi .sor
        lda $d012
        cmp #36
        bcc .sor
        cmp #236
        bcc .keso
        cmp #251                ; the change must not fall into the last two rows of the picture
        bcc -
.sor    lda $d012               ; nor into the middle of a line
-       cmp $d012
        beq -
        jmp .valt
.keso   inc kihagy
        lda jar                 ; not more than one frame can be made up
        cmp #3
        bcc .ki2
        lda #2
        sta jar
.ki2    jmp irqv
        }
ZVEG:
        !if * > NPL { !error "zene hossz ", * }
* = $9e00
        !src "build/adat2.asm"
        !if * > $a000 { !error "adat2 ", * }
