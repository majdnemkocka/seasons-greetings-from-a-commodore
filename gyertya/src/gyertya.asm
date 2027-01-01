; Gyertyafeny. PAL C64, ACME. Belepes: $a000 (a karacsonyfa vegerol: fekete kep, egyetlen feher fenypont).
; Feny: ECM karakterkep, 16 suruseg x 4 hatterszin = 64 fokozat. Minden cella fenyet PC-n kovetett mezo adja (3 gyertyamagassag x
; 5 langhelyzet), ehhez adodik a lang pillanatnyi ereje. A rajzolo kodot es az atrendezett mezot inditaskor epitjuk fel.
; Lang: 42 sor x 3 reteg, soronkent szamolt eltolassal (hullam + dolés), kockankent ujrarajzolva.
        !cpu 6510
        !src "build/kapcsolok.inc"
        !if LEMEZ { !src "build/lakoB.inc" }
        !if NTSC { ZSEI = 1 }
        !src "src/zene_nl.asm"
        !src "build/gen.inc"
; --- nulla lap ($30-$59 zene, $c0-$ca betolto)
kesz    = $02                   ; a megszakitas jelzi: uj kocka johet
kt      = $03
kihagy  = $04
uzem    = $05                   ; 0 csak a pont, 1 szoba
px      = $06                   ; a fenypont helye
py      = $07
alap    = $08                   ; a fenyero kozepe (64 = teljes)
fenyero = $09
hmag    = $0a                   ; a lang magassaga, 4.4
hcel    = $0b
lidx    = $0c                   ; magassag 0-15
dol     = $0d                   ; dolés, 16 a fuggoleges, 5.3
dcel    = $0e
didx    = $0f
szel    = $10                   ; a dolés kozepe
lobog   = $11                   ; lobogas ereje: 0 nyugodt, 1 kozepes, 2 eros
hull    = $12                   ; a hullam fazisa
hseb    = $13
fz1     = $14
fz2     = $15
fog     = $16                   ; ennyi keppontot egett le
mh      = $17                   ; mezo magassag-sorszama * 5
valt    = $18                   ; mezovaltozat
fazis   = $19
all     = $1a                   ; allapotgep
allt    = $1b
p1      = $1c
p2      = $1e
p3      = $20
kod     = $22
tab     = $24
t1      = $26
t2      = $27
sor     = $28
osz     = $29
men     = $2a
utl     = $2b                   ; utoljara latott utes
fszin   = $2c                   ; a targyak szinlepcsoje
ugr     = $2d                   ; megrezzenes
fogk    = $2e
kszin   = $2f
v_t0    = $5a                   ; 10: mutatok a fenytablakra (5 kod)
v_c0    = $64                   ; 4: 2 szin
sh      = $70                   ; 42: a lang soronkenti eltolasa * 16
csat    = $9a
ixl     = $b0                   ; a fuggo gomb kiterese (32 = 1 keppont) es sebessege
ixh     = $b1
inl     = $b2
inv     = $b3
ink     = $b4                   ; kiteres + 4
t_ing   = $b5
!if NTSC { IVEC = $b7 } else { IVEC = $fffe }

SCR     = $4000
CS1     = $4800
CS2     = $5000
LUT     = $6000                 ; 7 lap: 4 tapeta, gyertya; szin: fal, gyertya
DOLT    = $6a00                 ; 42 x 32
PIX     = $7000
LANGK   = $7300
MEZO    = $6000
KODH    = $0810
PSP     = 40                    ; az elso kesz sprite
PL      = 16                    ; a lang 6 kepe: also 3, felso 3
LS      = $4000+PL*64
TETO    = 84                    ; a gyertya teteje a kepen
BX      = 164+24-12             ; a gyertya es a lang sprite-jainak x-e

* = $4400
anyag   !bin "build/anyag.bin"
        !if * > CS1 { !error "tabla1 ", * }
* = CS1
        !bin "build/cs1.bin"
        !bin "build/sprite.bin"
        !if * > CS2 { !error "sprite ", * }
* = CS2
        !bin "build/cs2.bin"
lob     !bin "build/lob.bin"
        !if * > $5400 { !error "cs2 ", * }
* = $5400
szeles  !bin "build/szel.bin"
hullam  !bin "build/hullam.bin"
s_hul   !bin "build/sor_hul.bin"
s_dol   !bin "build/sor_dol.bin"
        !if * > MEZO { !error "tabla2 ", * }
* = MEZO
        !bin "build/mezo.bin"
        !src "build/zene_adat.asm"
        !src "src/fk.asm"
        !if NTSC {
hatod   !byte 6                 ; every sixth frame (6) the movement stands still: 50 steps a second
nt_irq  pha
        txa
        pha
        tya
        pha
        lda $d019
        lsr
        bcc +
        lda #1
        sta $d019
        jmp (IVEC)
+       lda $dc0d               ; not the raster but the music's timer, every 20404 cycles: evenly, 50 times a second
        cli
        jsr music_play
        sei
        jmp irqv
nt_ora  lda #<20403
        sta $dc06
        lda #>20403
        sta $dc07
        lda #$82
        sta $dc0d
        lda #$11
        sta $dc0f
        rts
        }
Z1V:
        !if * > $a000 { !error "zene ", * }
        !src "src/veg.asm"
VVEG:
; --- szikrak: amig a gyertya felepul, a lebego fenypont aljarol az also fordulonal apro szikrak valnak le, ket oldalra egyenletesen, es lehullva elhalvanyulnak
        !zone szikra
szikra  ldx #6
.c      lda .kor,x
        bmi .var
        inc .kor,x
        cmp #62
        bcc .el
        lda #$80
        sta .kor,x
.var    lda szki
        bne .rejt
        lda kt
        and #63                 ; a lebeges fazisa; 16-25 kozott van legalul
        cmp .ind,x
        beq .uj
.rejt   lda #0
        tay
        beq .ki
.uj     lda #0
        sta .kor,x
        sta .xl,x
        lda px                  ; a szikra a sajat sprite-janak kozepen van, a fenypont a sarokban
        sec
        sbc #8
        sta .x,x
        lda $d001
        sec
        sbc #4                  ; a gomb also pereme
        sta .y,x
        lda #0
.el     tay
        lda .xl,x
        clc
        adc .vl,x
        sta .xl,x
        lda .x,x
        adc .vh,x
        sta .x,x
        lda .y,x
        clc
        adc .iv,y
        pha
        tya
        lsr
        lsr
        lsr
        tay
        lda .sz,y
        tay
        pla
.ki     sta .cy+1
        lda #PSP+S_SPAR
        sta SCR+$3f9,x
        tya
        sta $d028,x
        lda .x,x
        pha
        txa
        asl
        tay
        pla
        sta $d002,y
.cy     lda #0
        sta $d003,y
        dex
        bmi *+5
        jmp .c
        lda #$ff
        sta $d015
        rts
szki    !byte 0                 ; 1: tobb szikra nem indul
.kor    !fill 7, $80
.ind    !byte 22,16,18,20,24,26,29
.vl     !byte <6,<34,<-36,<62,<-60,<-18,<16
.vh     !byte >6,>34,(>-36)&255,>62,(>-60)&255,(>-18)&255,>16
.sz     !byte 1,7,7,10,8,8,9,9
.iv     !for i, 0, 63 { !byte int(0.10 * i + 0.0105 * i * i + 0.5) }
.x      !fill 7, 0
.y      !fill 7, 0
.xl     !fill 7, 0
; a lengo gomb: x'' = -x/256 (kb. 100 kockas ingas), kis csillapitassal; a meglokes a forgatokonyvbol jon (inv)
inv_ki  sta t_ing               ; sebesseg -= A (elojeles)
        ldy #0
        asl
        bcc +
        dey
+       sty t_ing+1
        lda inl
        sec
        sbc t_ing
        sta inl
        lda inv
        sbc t_ing+1
        sta inv
        rts
f6x     !byte 91,91,91,92,92,92,93,93 ; a fonal ket darabja a kiteres szerint (-4..3)
f7x     !byte 89,90,91,91,92,93,93,94
        !if * > $b000 { !error "szikra ", * }

* = $b000
indul   sei
        cld
        ldx #$ff
        txs
        lda #$7f
        sta $dc0d
        sta $dd0d
        lda $dc0d
        lda $dd0d
        lda #0
        sta $d01a
        lda #1
        sta $d019
        ldx #2
        lda #0
-       sta $00,x
        inx
        cpx #$c0
        bne -
        ldx #63                 ; az atvett fenypont kepe
-       lda $c7c0,x
        sta CS1+512+S_PONT*64,x
        dex
        bpl -
        ldx #0
        txa                     ; ures kepernyo az 1. bankban
-       sta SCR,x
        sta SCR+$100,x
        sta SCR+$200,x
        sta SCR+$2f8,x
        inx
        bne -
        lda #<nmi
        sta $fffa
        lda #>nmi
        sta $fffb
        lda #<i_a
        sta IVEC
        lda #>i_a
        sta IVEC+1
        !if NTSC {
        lda #<nt_irq
        sta $fffe
        lda #>nt_irq
        sta $ffff
        }
        lda ut_x
        sta px
        lda ut_y
        sta py
        lda #PSP+S_PONT
        sta SCR+$3f8
        lda #1
        sta kszin
        lda #16*8/8*8           ; 16.0 az 5.3-ban
        sta dol
        sta szel
        lda #2
        sta hseb
        lda #13                 ; a tobbi jelenethez merve (LUFS)
        sta hangero
        lda #253                ; a bankvaltas a kep alatt
-       cmp $d012
        bne -
        lda #$02
        sta $d018
        sta $dd00
        lda #$5b
        sta $d011
        lda #$08
        sta $d016
        lda #0
        sta $d020
        sta $d021
        lda #9
        sta $d022
        lda #8
        sta $d023
        lda #10
        sta $d024
        lda #230
        sta $d012
        lda #1
        sta $d01a
        lda #$ff
        sta $d019
        cli
        jsr felepit
-       lda kt                  ; a lebeges nullpontjan indul a pont utja
        and #30
        bne -
        jmp fo

; ===================== megszakitasok =====================
nmi     rti
        !if NTSC {
        !macro be { }           ; nt_irq has done this
        } else {
        !macro be { pha
        txa
        pha
        tya
        pha
        lda #1
        sta $d019 }
        }
        !macro kov .c, .l { lda #<.c
        sta IVEC
        lda #>.c
        sta IVEC+1
        lda #.l
        sta $d012
        jmp irqv }
        !macro sorra .l { lda #.l
-       cmp $d012
        bne - }
irqv    pla
        tay
        pla
        tax
        pla
        rti
; 230. sor: zene, majd a felso ov sprite-jai (a kep mar elhagyta oket)
i_a     +be
        !if NTSC {
        dec hatod
        bne .nt1
        lda #6
        sta hatod
        lda uzem
        bne .nt2
        +kov i_a, 230
.nt1
        }
        inc kt
        lda uzem
        bne .szoba
        jsr pont                ; csak a fenypont es a szikrai
        jsr szikra
        +kov i_a, 230
.szoba  !if NTSC = 0 { jsr music_play }
        jsr inga
.nt2
-       lda $d011               ; a kep aljaig a felso ovet nem szabad bantani
        bmi +
        lda $d012
        cmp #251
        bcc -
+       lda #$02
        sta $d018
        lda dol                 ; eros huzatban a lang el is mozdul a kanocrol
        lsr
        lsr
        lsr
        lsr
        lsr
        clc
        adc #BX-4
        sta $d000
        sta $d002
        sta $d004
        ldx #2                  ; lang felso fele
-       ldy fogx,x
        lda #TETO-43+50
        clc
        adc fog
        sta $d001,y
        txa
        clc
        adc #PL+3
        sta SCR+$3f8,x
        lda lszin,x
        sta $d027,x
        dex
        bpl -
        lda #BX
        sta $d006
        sta $d008
        lda #TETO-4+50
        clc
        adc fog
        sta $d007
        sta $d009
        lda #PSP+S_TETO2
        sta SCR+$3fb
        lda #PSP+S_TETO
        sta SCR+$3fc
        ldx fszin
        lda sz_t,x
        sta $d02b
        lda sz_p,x
        sta $d02a
        lda sz_f,x
        sta $d02c
        lda sz_k,x
        sta $d026
        lda #0
        sta $d025
        sta $d010
        sta $d01b
        ldx ink                 ; fonal: ket nyujtott sprite egymas alatt
        lda f6x,x
        sta $d00c
        lda f7x,x
        sta $d00e
        lda #49
        sta $d00d
        lda #91
        sta $d00f
        lda #0
        sta $d02d
        sta $d02e
        lda #PSP+S_FONAL
        sta SCR+$3fe
        sta SCR+$3ff
        lda #$c0
        sta $d017
        lda #0
        sta $d01d
        lda #$10
        sta $d01c
        lda dol                 ; a gomb csillanasa a lang fele huz
        lsr
        lsr
        lsr
        lsr
        clc
        adc #92+24-12+7-8-4
        adc ink
        sta $d00a
        lda fog
        lsr
        lsr
        clc
        adc #135+13
        sta $d00b
        lda lidx
        lsr
        lsr
        lsr
        clc
        adc #PSP+S_CSILL
        sta SCR+$3fd
        lda #$ff
        sta $d015
        lda fog
        clc
        adc #106
        sta .bl
        lda #<i_b
        sta IVEC
        lda #>i_b
        sta IVEC+1
.bl = *+1
        lda #0
        sta $d012
        jmp irqv
fogx    !byte 0,2,4
agx     !byte 164+24-60,164+24-36,164+24+12
lszin   !byte 1,7,10
; a targyak szinei fenylepcsonkent (0 sotet .. 7 teljes)
sz_v    !byte 0,0,0,9,9,2,2,2   ; voros
sz_k    !byte 0,0,9,9,8,8,10,10 ; vilagos
sz_t    !byte 0,9,9,2,2,2,2,2   ; viasz
sz_p    !byte 0,9,8,8,7,7,7,7   ; viaszto
sz_f    !byte 0,0,0,9,8,10,7,7  ; csillanas
sz_z    !byte 0,0,0,0,11,11,5,5 ; fenyoag
sz_r    !byte 0,0,0,0,9,9,8,8   ; rezgomb
; 106+fog: a lang also fele; pontosan a savhatar elotti sorban a mutatok
i_b     +be
        lda #TETO-43+50+21
        clc
        adc fog
        sta $d001
        sta $d003
        sta $d005
        lda #112
        clc
        adc fog
-       cmp $d012
        bne -
        lda #PL
        ldx #PL+1
        ldy #PL+2
        sta SCR+$3f8
        stx SCR+$3f9
        sty SCR+$3fa
        +kov i_c, 132
; 132: a fuggo gomb
i_c     +be
        +sorra 133
        clc
        lda #0
        sta $d017
        lda #135
        sta $d00d
        sta $d00f
        lda ink
        adc #88                 ; C=0
        sta $d00c
        adc #24
        sta $d00e
        lda #$d0
        sta $d01c
        ldx fszin
        lda sz_v,x
        sta $d02d
        sta $d02e
        lda #PSP+S_G1
        sta SCR+$3fe
        lda #PSP+S_G1+1
        sta SCR+$3ff
        lda #$ff
        sta $d015
        +kov i_d, 150
i_d     +be
        lda #156
        sta $d00d
        sta $d00f
        +sorra 156
        lda #PSP+S_G1+2
        ldx #PSP+S_G1+3
        sta SCR+$3fe
        stx SCR+$3ff
        !if NTSC {
        lda hatod
        cmp #6
        beq +
        }
        inc kesz                ; a lang savja elmult: johet a kovetkezo kocka
+
        +kov i_e, 178
; 178: az asztalon allo gomb, es a lang tukorkepe a lapon
i_e     +be
        lda #244
        sta $d00c
        lda #268-256
        sta $d00e
        lda #$80
        sta $d010
        lda #181
        sta $d00d
        sta $d00f
        lda #PSP+S_G2
        sta SCR+$3fe
        lda #PSP+S_G2+1
        sta SCR+$3ff
        ldx #2                  ; fenyoag: 0-2. es 4. sprite, a 3. a bogyok
-       lda agx,x
        ldy fogx,x
        sta $d000,y
        lda #203
        sta $d001,y
        txa
        clc
        adc #PSP+S_AG
        sta SCR+$3f8,x
        dex
        bpl -
        lda #164+24+36
        sta $d008
        lda #203
        sta $d009
        lda #BX
        sta $d006
        lda #205
        sta $d007
        lda #PSP+S_AG+3
        sta SCR+$3fc
        lda #PSP+S_BOGYO
        sta SCR+$3fb
        lda #$c8
        sta $d01c
        ldx fszin
        lda sz_z,x
        sta $d027
        sta $d028
        sta $d029
        sta $d02b
        lda sz_v,x
        sta $d02a
        lda sz_r,x
        sta $d02d
        sta $d02e
        lda dol
        lsr
        lsr
        lsr
        lsr
        clc
        adc #244+24-12-7-8
        sta $d00a
        lda fog
        lsr
        lsr
        clc
        adc #181+13
        sta $d00b
        +kov i_f, 191
; 191: also keszlet a 18. karaktersortol
i_f     +be
        lda #202
        sta $d00d
        sta $d00f
        +sorra 194
        ldx #7
-       dex
        bne -
        lda #$04
        sta $d018
        +kov i_g, 200
i_g     +be
        +sorra 202
        lda #PSP+S_G2+2
        ldx #PSP+S_G2+3
        sta SCR+$3fe
        stx SCR+$3ff
        +kov i_h, 226
i_h     +be
        lda dol                 ; tukorkep
        lsr
        lsr
        lsr
        clc
        adc #BX-16
        sta $d006
        lda #229
        sta $d007
        lda hull
        lsr
        lsr
        lsr
        and #3
        clc
        adc #PSP+S_TUK
        sta SCR+$3fb
        lda #$c0
        sta $d01c
        ldx fszin
        lda sz_f,x
        sta $d02a
        +kov i_a, 230

; a fenypont: lassan lelegzik, majd a kanocra ereszkedik
pont    lda px
        sta $d000
        lda kt                  ; varakozas kozben fel-le lebeg (a szamlalo 0-nal indul)
        lsr
        and #31
        tax
        lda leb,x
        clc
        adc py
        sta $d001
        lda kszin
        sta $d027
        lda #1
        sta $d015
        lda #PSP+S_PONT
        sta SCR+$3f8
        lda #0
        sta $d010
        sta $d01c
        sta $d01d
        sta $d017
        sta $d01b
        rts

leb     !byte 0,1,2,2,3,3,4,4,4,4,4,3,3,2,2,1,0,255,254,254,253,253,252,252,252,252,252,253,253,254,254,255
; ===================== felepites =====================
        !zone
felepit ; 1. mezok visszaallitasa a kulonbsegekbol: eloszor a 3 magassag, aztan az oldalhelyzetek
        ldx #0
.dl     lda dl_be,x
        jsr mcim
        sta p1+1
        sty p1
        lda dl_al,x
        jsr mcim
        sta p2+1
        sty p2
        lda #4
        sta t1
        ldy #0
.d1     lda (p1),y
        clc
        adc (p2),y
        sta (p1),y
        iny
        bne .d1
        inc p1+1
        inc p2+1
        dec t1
        bne .d2
        beq .dv
.d2     lda t1                  ; 1000 = 3*256 + 232
        cmp #1
        bne .d1
.d3     lda (p1),y
        clc
        adc (p2),y
        sta (p1),y
        iny
        cpy #232
        bne .d3
.dv     inx
        cpx #14
        bne .dl
        ; 2. rajzolo kod es soros mezotabla: 6 menet (kozeli cellak 2, tavoliak 4 reszletben)
        lda #<KODH
        sta kod
        lda #>KODH
        sta kod+1
        ldx #0
        stx csat
        jsr ujtab
        lda #0
        sta men
.men    ldx men
        lda kod
        sta be_l,x
        lda kod+1
        sta be_h,x
        lda #0
        sta sor
        sta osz
        sta p2
        sta p3
        lda #>SCR
        sta p2+1
        lda #>anyag
        sta p1+1
        lda #<anyag
        sta p1
.c      ldy #0
        lda (p1),y
        bne *+5
        jmp .nx
        bpl .tavol
        lda men                 ; kozeli
        cmp #2
        bcc *+5
        jmp .nx
        lda sor
        and #1
        cmp men
        beq .ez
        jmp .nx
.tavol  lda men
        cmp #2
        bcs *+5
        jmp .nx
        sbc #2
        sta t1
        lda sor
        clc
        adc osz
        and #3
        cmp t1
        beq .ez
        jmp .nx
.ez     jsr cella
.nx     inc p1
        bne +
        inc p1+1
+       inc p2
        bne +
        inc p2+1
+       inc osz
        lda osz
        cmp #40
        beq *+5
        jmp .c
        lda #0
        sta osz
        inc sor
        lda sor
        cmp #25
        beq *+5
        jmp .c
        lda #$60                ; rts
        jsr ki
        inc men
        lda men
        cmp #6
        beq *+5
        jmp .men
        ; 3. a mezok helyere tablak: fenyskala, dolés, keppontok, lang kodja
        ldx #0
.l0     txa                     ; fokozat = x - NUL - 64, 0-63
        sec
        sbc #NUL+64
        bcs +
        lda #0
+       cmp #64
        bcc +
        lda #63
+       sta t1
        tay
        lsr
        lsr
        lsr
        lsr
        tay
        lda sk_f,y
        sta LUT+$500,x
        lda t1                  ; gyertya: fekete-voros, voros-vilagos, vilagos-sarga
        cmp #16
        bcs +
        ldy #2
        bne .gy
+       cmp #32
        bcs +
        eor #$0f
        and #$0f
        ora #$c0
        ldy #2
        bne .gy
+       cmp #48
        bcc +
        lda #47
+       and #$0f
        ora #$c0
        ldy #7
.gy     sta LUT+$400,x
        tya
        sta LUT+$600,x
        inx
        beq +
        jmp .l0
+       ; a tapeta kodja: also 4 bit suruseg, 4-5. bit minta, 6-7. bit hatterszin
        ldx #0
.l1     txa
        sec
        sbc #NUL+64
        bcs +
        lda #0
+       cmp #64
        bcc +
        lda #63
+       sta t1
        and #$30
        asl
        asl
        sta t2
        lda t1
        and #$0f
        ora t2
        sta LUT,x
        ora #$10
        sta LUT+$100,x
        lda LUT,x
        ora #$20
        sta LUT+$200,x
        ora #$10
        sta LUT+$300,x
        inx
        bne .l1
        ; dolés: 42 sor x 32 allas, 8*16 a kozep
        lda #<DOLT
        sta p1
        lda #>DOLT
        sta p1+1
        ldx #0
.do     lda s_dol,x
        sta t1
        lda #0                  ; -16*k/16 .. +15*k/16
        sta p2
        lda #128
        sec
        sbc t1
        sta p2+1
        lda #0                  ; lepes: k/16
        sta p3
        lda t1
        lsr
        ror p3
        lsr
        ror p3
        lsr
        ror p3
        lsr
        ror p3
        sta p3+1
        ldy #0
.d5     lda p2+1
        sta (p1),y
        lda p2
        clc
        adc p3
        sta p2
        lda p2+1
        adc p3+1
        sta p2+1
        iny
        cpy #32
        bne .d5
        lda p1
        clc
        adc #32
        sta p1
        bcc +
        inc p1+1
+       inx
        cpx #42
        bne .do
        ; keppontok: index = eltolas*16 + szelesseg; bal szel = 4 + eltolas - szelesseg/2
        ldx #0
.px     lda #0
        sta PIX,x
        sta PIX+256,x
        sta PIX+512,x
        txa
        and #15
        sta t1
        beq .pv
        lsr
        sta t2
        txa
        lsr
        lsr
        lsr
        lsr
        clc
        adc #4
        sec
        sbc t2
        bcs +
        lda #0
+       tay                     ; elso keppont
.pp     cpy #24
        bcs .pv
        tya
        lsr
        lsr
        lsr
        sta p1+1                ; bajt sorszama = lap
        lda #0
        sta p1
        lda p1+1
        clc
        adc #>PIX
        sta p1+1
        sty t2
        tya
        and #7
        tay
        lda bitek,y
        sta p2
        txa
        tay
        lda (p1),y
        ora p2
        sta (p1),y
        ldy t2
        iny
        dec t1
        bne .pp
.pv     inx
        bne .px
        ; a lang kodja
        lda #<LANGK
        sta kod
        lda #>LANGK
        sta kod+1
        lda #0
        sta sor
        lda #<DOLT
        sta p2
        lda #>DOLT
        sta p2+1
.k1     ldx sor                 ; lda hullam+..,x : clc : adc dolt+..,y : and #$f0 : sta sh+i
        lda s_hul,x
        lsr
        sta p1+1
        lda #0
        ror
        sta p1                  ; osztaly * 128
        txa                     ; a hullam felfele halad: soronkent -2 lepes
        asl
        eor #$ff
        clc
        adc #1
        and #63
        clc
        adc p1
        adc #<hullam
        pha
        lda p1+1
        adc #>hullam
        sta p1+1
        lda #$bd
        jsr ki
        pla
        jsr ki
        lda p1+1
        jsr ki
        lda #$18
        jsr ki
        lda #$79
        jsr ki
        lda p2
        jsr ki
        lda p2+1
        jsr ki
        lda #$29
        jsr ki
        lda #$f0
        jsr ki
        lda #$85
        jsr ki
        lda sor
        clc
        adc #sh
        jsr ki
        lda p2
        clc
        adc #32
        sta p2
        bcc +
        inc p2+1
+       inc sor
        lda sor
        cmp #42
        bne .k1
        lda #$a4                ; ldy lidx
        jsr ki
        lda #lidx
        jsr ki
        lda #<szeles
        sta p1
        lda #>szeles
        sta p1+1
        lda #0
        sta men                 ; reteg
.rt     lda #0
        sta sor
.k2     lda #$b9                ; lda szeles+..,y : ora sh+i : tax : 3x lda pix,x sta
        jsr ki
        lda p1
        jsr ki
        lda p1+1
        jsr ki
        lda #$05
        jsr ki
        lda sor
        clc
        adc #sh
        jsr ki
        lda #$aa
        jsr ki
        ldx men                 ; cel: also kep (20-i)*3, felso (41-i)*3
        lda rkep,x
        ldy sor
        cpy #21
        bcs +
        sta p2
        lda #20
        bne ++
+       clc
        adc #3
        sta p2
        lda #41
++      sec
        sbc sor
        sta t1
        asl
        adc t1
        sta t1
        lda #0                  ; kep*64
        sta p2+1
        ldx #6
-       asl p2
        rol p2+1
        dex
        bne -
        lda p2
        clc
        adc t1
        sta p2
        lda p2+1
        adc #>LS
        sta p2+1
        lda #0
        sta t2
-       lda #$bd
        jsr ki
        lda #0
        jsr ki
        lda t2
        clc
        adc #>PIX
        jsr ki
        lda #$8d
        jsr ki
        lda p2
        clc
        adc t2
        jsr ki
        lda p2+1
        adc #0
        jsr ki
        inc t2
        lda t2
        cmp #3
        bne -
        lda p1
        clc
        adc #16
        sta p1
        bcc +
        inc p1+1
+       inc sor
        ldx men
        lda sor
        cmp rsor,x
        beq *+5
        jmp .k2
        inc men
        lda men
        cmp #3
        beq *+5
        jmp .rt
        lda #$60
        jsr ki
        !if (LS & $ff) { !error "LS" }
        ldx #0
        txa
-       sta LS,x                ; az anyagterkep mar nem kell: ide rajzoljuk a langot
        sta LS+$80,x
        inx
        bne -
        ldx #13                 ; mutatok a tablakra
        ldy #6
-       tya
        clc
        adc #>LUT
        sta v_t0,x
        dex
        lda #0
        sta v_t0,x
        dex
        dey
        bpl -
        rts
rkep    !byte 2,1,0             ; kulso reteg a 2. sprite
rsor    !byte SOR0,SOR1,SOR2
bitek   !byte 128,64,32,16,8,4,2,1
sk_f    !byte 9,8,10,7
dl_be   !byte 1,2, 3,4,5,6, 7,8,9,10, 11,12,13,14
dl_al   !byte 0,1, 0,3,0,5, 1,7,1,9, 2,11,2,13
; a soros tabla sorrendje: magassag*5 + helyzet -> melyik mezo
mrend   !byte 4,3,0,5,6, 8,7,1,9,10, 12,11,2,13,14
mcim    tay                     ; A-adik mezo cime: A=felso, Y=also bajt
        lda mc_l,y
        pha
        lda mc_h,y
        sta t2
        pla
        tay
        lda t2
        rts
mc_l    !for i, 0, 14 { !byte <(MEZO+i*1000) }
mc_h    !for i, 0, 14 { !byte >(MEZO+i*1000) }
ki      sty .ky+1
        ldy #0
        sta (kod),y
        inc kod
        bne .ky
        inc kod+1
.ky     ldy #0
        rts
ujtab   ldx csat                ; kovetkezo szabad savja a mezotablanak
        inc csat
        lda ts_l,x
        sta tab
        lda ts_h,x
        sta tab+1
        lda tv_h,x
        sta .tv+1
        lda tv_l,x
        sta .tw+1
        rts
ts_l    !byte <$e000,<$c000,<$0200,<KODVEG
ts_h    !byte >$e000,>$c000,>$0200,>KODVEG
tv_l    !byte <$fef0,<$cff0,<$07f0,<$3bf0
tv_h    !byte >$fef0,>$cff0,>$07f0,>$3bf0
KODVEG  = $3400
cella   ; a mezo 15 valtozata egymas utan a tablaba
        lda p2+1                ; n = p2 - SCR
        sec
        sbc #>SCR
        sta p3+1
        ldx #0
-       ldy mrend,x
        lda p2
        clc
        adc mc_l,y
        sta p3
        lda p2+1
        adc mc_h,y
        sec
        sbc #>SCR
        sta p3+1
        ldy #0
        lda (p3),y
        pha
        txa
        tay
        pla
        sta (tab),y
        inx
        cpx #15
        bne -
        ldy #0
        lda (p1),y
        and #$7f
        sta t1
        lda sor                 ; a leego gyertya ket sora: atirando kodhely
        sec
        sbc #11
        cmp #2
        bcs +
        ldy sor
        cpy #11
        bne .s12
        lda osz
        sec
        sbc #19
        cmp #3
        bcs +
        bcc .fel
.s12    lda osz
        sec
        sbc #19
        cmp #3
        bcs +
        adc #3
.fel    tay
        lda kod
        sta at_l,y
        lda kod+1
        sta at_h,y
+       lda #$bc                ; ldy tabla,x
        jsr ki
        lda tab
        jsr ki
        lda tab+1
        jsr ki
        lda #$b1
        jsr ki
        ldx t1
        lda an_k-1,x
        jsr ki
        lda #$8d
        jsr ki
        lda p2
        jsr ki
        lda p2+1
        jsr ki
        lda #$b1
        jsr ki
        ldx t1
        lda an_c-1,x
        jsr ki
        lda #$8d
        jsr ki
        lda p2
        jsr ki
        lda p2+1
        clc
        adc #$d8-(>SCR)
        jsr ki
        lda tab
        clc
        adc #15
        sta tab
        bcc +
        inc tab+1
+       lda tab                 ; fer-e meg egy
        cmp .tw+1
        lda tab+1
.tv     sbc #0
        bcc +
        jmp ujtab
+       rts
.tw     lda #0                  ; (csak adat)
an_k    !byte v_t0,v_t0+2,v_t0+4,v_t0+6,v_t0+8
an_c    !byte v_c0,v_c0,v_c0,v_c0,v_c0+2
at_l    !fill 6, 0
at_h    !fill 6, 0
be_l    !fill 6, 0
be_h    !fill 6, 0
        !src "src/fo.asm"
        !src "src/zene.asm"
inga    lda ixh
        jsr inv_ki
        lda inv
        asl
        jsr inv_ki
        lda ixl
        clc
        adc inl
        sta ixl
        lda ixh
        adc inv
        sta ixh
        clc
        adc #144
        lsr
        lsr
        lsr
        lsr
        lsr
        sta ink
        rts
VEGE:
        !if * > $c000 { !error "fokod ", * }
