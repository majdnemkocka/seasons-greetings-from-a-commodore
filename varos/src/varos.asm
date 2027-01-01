; Karacsonyi demo, varosi jelenet: hold, hofedte nemet kisvaros, szan. PAL C64. Belepes: $0810 (I=1), a gyertya fustjebol.
        !cpu 6510
        !src "build/kapcsolok.inc"
        !src "build/lakoB.inc"
        !src "build/veg.inc"
        !src "build/allandok.inc"
; --- a kovetkezo / latszo kocka adatai
c_sx = 0
c_sy = 8
c_sp = 16
c_sa = 24
c_sc = 32
c_sm = 40
c_se = 41
c_tx = 42
c_tm = 49
c_ty = 50
c_ax = 51
c_ay = 52
c_ap = 53
c_ac = 54
c_kx = 55
c_km = 62
c_ky = 63
c_kp = 64
c_kb = 71
c_e8 = 72
c_t8 = 73
c_t6 = 74
c_fv = 75
c_fy = 76
c_l2 = 77
c_l3 = 78
c_x1 = 79
c_l4 = 80
c_x2 = 81
c_l4b = 82
c_l7 = 83
c_hx = 84                       ; az eg finom vizszintes helye
c_szk = 85                      ; NTSC: with this picture the colors move on by a column
NHOSSZ = 85+NTSC
; --- memoria
KA      = $4000                 ; ket varosi kepernyo, a sprite-mutatokkal
KB      = $4400
KC      = $4800                 ; csak az eg; ures mutatok
EGCH    = $5800                 ; az eg karakterei
SAB     = $9000                 ; haz-sablonok
RC      = $e000                 ; korbefutó terkep: karakterek, 15 lap
RM      = $ef00                 ; anyag + alapszin, 15 lap
EGM     = $b800                 ; az eg eredeti karakterei
EGL     = $b400                 ; karakter -> cim
EGH     = $b500
TETO    = $bf00                 ; terkeposzloponkent a legfelso nem ures sor
FKEP    = $be60                 ; az orrfeny kesz szinei, FW x FH
LT      = $b000                 ; orrfeny szintjei, 6 erosseg
Q       = $a000                 ; NTSC: the next picture, ready to be shown (the smoke is over by then)
SOR0    = 10
SOROK   = 15
CR      = $d800+SOR0*40
; --- nulla lap
p1      = $02
p2      = $04
p3      = $06
t1      = $08
t2      = $09
t3      = $0a
t4      = $0b
jel     = $0c                   ; uj kocka
kih     = $0d                   ; kihagyott kockak
ido     = $0e                   ; 16 bit, a zene kezdetetol
pos     = $10                   ; 16 bit, a varos helye kepportban
oszl    = $12                   ; bal szelso terkeposzlop
seb     = $13
kepb    = $14                   ; latszo kepernyo (kovetkezo) 0/1
sl      = $15                   ; a rejtett kepernyo keszultsege
szk     = $16                   ; szinmasolas kell
uth     = $17                   ; hely az utcasorban
ho      = $18                   ; hatralevo oszlop a hazbol
hp      = $19                   ; sablonmutato
gx      = $1b                   ; kovetkezo generalt terkeposzlop
fug     = $1c                   ; varos fuggoleges eltolasa 8.8
fugc    = $1e                   ; celja
tav     = $1f                   ; tavoli reteg 16 bit
kz      = $21                   ; kozeli reteg
sxf     = $23                   ; szan x: tort, also, felso
sx      = $24
sv      = $26                   ; szan sebessege a tavozasnal 8.8
sy      = $28                   ; szan y 8.8
szbe    = $2a                   ; 0 nincs, 1 repul, 2 tavozik
faz     = $2b
fazk    = $2c
gi      = $2d                   ; kovetkezo ajandek
ga      = $2e                   ; 0 nincs; 1.. esik; $80.. szikra
gsx     = $2f
gsy     = $5b
gtx     = $5c
gty     = $5d
hs      = $5e                   ; kigyullado haz: elso oszlop, szelesseg, sor
hw      = $5f
hr      = $60
fp      = $61                   ; orrfeny gyengulese
fo_l    = $62                   ; feny bal oszlopa (elojeles)
fkell   = $63
hf      = $64                   ; holdkelte
tszin   = $65
veg     = $66
kk      = $67
kv      = $68
m1      = $69
m2      = $6a
orrx    = $6b                   ; 16 bit
par     = $6d
csch    = $6e                   ; kovetkezo szabad egkarakter
hb      = $6f                   ; szomszedos anyag
ct      = $70                   ; 40 bajt: $70-$7f nem eleg -> lent
        !if NTSC { ZSEI = 1 }
        !src "src/zene_nl.asm"
        !macro kov .h, .l {
        lda #<.h
        sta irqv+1
        lda #>.h
        sta irqv+2
        lda .l
        sta $d012
        }
        !macro kovi .h, .l {
        lda #<.h
        sta irqv+1
        lda #>.h
        sta irqv+2
        lda #.l
        sta $d012
        }

* = $0810
        !zone be
be      ldx #$ff
        txs
        cli                     ; a fust es a csillagok tovabb elnek
        !if LEMEZ { jsr link_load_next_comp }
        jsr elokeszit
; a kamera fekez, a fust szetoszlik
        lda #$a5                ; inc vseb -> lda vseb
        sta gy_gyors
        lda #0
        sta t3                  ; menet
        lda #<gy_fu_p0
        sta p1
        lda #>gy_fu_p0
        sta p1+1
.f1     jsr vk
        lda gy_vseb
        beq +
        sec
        sbc #3
        bcs *+4
        lda #0
        sta gy_vseb
+       lda t3
        cmp #8
        beq .f3
        ldx #63                 ; 63 bajt kockankent, 8 menet
.f2     ldy #0
        lda p1
        eor #$5a
        asl
        eor p1
        lsr
        lsr
        eor p1
        clc
        adc t3
        and #7
        tay
        lda bitki,y
        ldy #0
        and (p1),y
        sta (p1),y
        inc p1
        bne *+4
        inc p1+1
        dex
        bne .f2
        lda p1+1
        cmp #>(gy_fu_p0+504)
        bcc .f1
        lda p1
        cmp #<(gy_fu_p0+504)
        bcc .f1
        lda #<gy_fu_p0
        sta p1
        lda #>gy_fu_p0
        sta p1+1
        inc t3
.f3     lda gy_vseb
        bne .f1
        lda t3
        cmp #8
        bne .f1
be_fo   jsr csillagok           ; a megallt csillagok atirasa karakterbe, az alsok kihunynak
        jsr atvesz
        jmp fo
bitki   !byte $7f,$ef,$fd,$bf,$f7,$fe,$df,$fb
vk      lda gy_vkt
-       cmp gy_vkt
        beq -
        rts

; ---------- elokeszites a fust alatt
        !zone elo
elokeszit
        ldx #0
        lda #>RC
        sta p1+1
        ldy #0
        sty p1
        ldx #30
        tya
-       sta (p1),y
        iny
        bne -
        inc p1+1
        dex
        bne -
        !for i, 0, 3 { 
-       lda egmap+i*100,x       ; az eg mindharom kepernyore
        sta KA+i*100,x
        sta KB+i*100,x
        sta KC+i*100,x
        inx
        cpx #100
        bne -
        ldx #0
        }
        txa
-       !for i, 0, 5 { !if i < 6 {
        sta KA+400+i*100,x
        sta KB+400+i*100,x
        } }
        inx
        cpx #100
        bne -
        ldx #7
        lda #255
-       sta KC+$3f8,x
        sta KA+$3f8,x
        sta KB+$3f8,x
        dex
        bpl -
        lda #0                  ; nulla lap: a zene es a vegzona valtozoit nem bantja
        ldx #$24
-       sta $5b,x
        dex
        bpl -
        ldx #$2d
-       sta $02,x
        dex
        bpl -
        ldx #0                  ; az eg kepe felre, a hold kesobb pontonkent gyullad ki
-       !for i, 0, 7 {
        lda EGCH+i*256,x
        sta EGM+i*256,x
        lda #0
        sta EGCH+i*256,x
        }
        inx
        bne -
        !for i, 0, 3 {
-       lda egszin+i*100,x
        sta $d800+i*100,x
        inx
        cpx #100
        bne -
        ldx #0
        }
        ldx #0
-       txa
        asl
        asl
        asl
        sta EGL,x
        txa
        lsr
        lsr
        lsr
        lsr
        lsr
        clc
        adc #>EGCH
        sta EGH,x
        inx
        bne -
; fenyszintek: 6 erosseg
        ldx #0
-       lda feny0,x
        !for i, 0, 5 {
        sta LT+i*FW*FH,x
        sec
        sbc #1
        bcs *+4
        lda #0
        }
        inx
        cpx #FW*FH
        bne -
; valtozok
        lda #ECSIL
        sta csch
        lda #126
        sta fug+1
        lda #11
        sta fugc
        lda #6
        sta tszin
        lda #<(-190)
        sta sx
        lda #>(-190)
        sta sx+1
        lda #64
        sta sy+1
        lda #2
        sta seb
        lda #15
        sta hr                  ; nincs kigyullado haz
        jsr ujhaz
        ldx #41
-       txa
        pha
        jsr ujoszlop
        pla
        tax
        dex
        bne -
        lda #1                  ; mindket kepernyo a kezdeti allassal
        sta kepb
        jsr hats1
        jsr hats2
        lda #0
        sta kepb
        jsr hats1
        jsr hats2
        lda #4
        sta sl
        rts

; ---------- csillagok: a vegzona sprite-jaibol keppontra ugyanoda karakter
        !zone csill
cy      = p3
cxl     = t1
cxh     = t2
csillagok
        lda gy_vroll
-       cmp #12
        bcc +
        sbc #12
        bcs -
+       sta t3
        sta fp
        lda #12
        sec
        sbc t3
        cmp #12
        bne *+4
        lda #0
        sta m1                  ; a felso sav a gyuruben
        lda gy_vg
        clc
        adc #29
        sta cy
.sav    lda #4
        sta m2                  ; csillagoszlop
.o      ldx m2
        lda m1
        clc
        adc sz12,x
        tay
        lda gy_cs_x0,y
        sta cxl
        ldy m1
        lda gy_cs_d,y
        and d10b,x
        beq *+4
        lda #1
        sta cxh
        lda cxl                 ; -24
        sec
        sbc #24
        sta cxl
        bcs *+4
        dec cxh
        lda m1
        clc
        adc sz12,x
        tay
        lda gy_cs_k0,y          ; kep: $c000 + 64*k
        lsr
        lsr
        ora #$c0
        sta p1+1
        lda gy_cs_k0,y
        lsr
        ror
        ror
        and #$c0
        sta p1
        ldy #0                  ; 63 bajt
        lda cy
        sec
        sbc #50
        sta t4                  ; kepernyo-y (a sprite az y+1. sorban kezd)
.b      lda (p1),y
        beq .n1
        jsr rakb
.n1     iny
        lda (p1),y
        beq .n2
        jsr rakb
.n2     iny
        lda (p1),y
        beq .n3
        jsr rakb
.n3     iny
        inc t4
        cpy #63
        bne .b
        dec m2
        bpl .o
        inc m1
        lda m1
        cmp #12
        bne *+6
        lda #0
        sta m1
        lda cy
        clc
        adc #21
        bcs .ki
        sta cy
        cmp #130
        bcs .ki
        jmp .sav
; ami lejjebb van, egyenkent kihuny
.ki     lda #125
        sta cy
        ldx #60
-       ldy .sorr-1,x
        lda gy_cs_k0,y
        cmp #13
        beq +
        jsr alsoe
        bcc +
        lda #13
        sta gy_cs_k0,y
        jsr vk
        jsr vk
+       dex
        bne -
        rts
.sorr   !for i, 0, 59 { !byte (i*37+11)%60 }
; Y = oszlop*12+sav: a sav lent van-e (C=1). A felso savtol szamitva 5-nel tobbel lejjebb
alsoe   tya
-       cmp #12
        bcc +
        sbc #12
        bcs -
+       adc fp                  ; (sav + roll) mod 12 = hanyadik a kepen
        cmp #12
        bcc *+4
        sbc #12
        cmp #5
        rts
sz12    !byte 0,12,24,36,48
d10b    !byte 4,8,16,32,64
; A = 8 keppont, cxl/cxh + 8*(Y mod 3), t4 sor
rakb    sta t3
        sty kk
        lda t4
        cmp #80
        bcs .v
        tya
-       cmp #3
        bcc +
        sbc #3
        bcs -
+       asl
        asl
        asl
        clc
        adc cxl
        sta p2
        lda cxh
        adc #0
        sta p2+1
        bmi .v
        lda p2
        and #7
        tax
        lda t3
        sta kv
        lda #0
        sta hb
        cpx #0
        beq +
-       lsr kv
        ror hb
        dex
        bne -
+       lda p2+1
        lsr
        lda p2
        ror
        lsr
        lsr
        tax                     ; cellaoszlop
        lda kv
        jsr cella
        inx
        lda hb
        jsr cella
.v      ldy kk
        rts
cella   beq .cu
        cpx #40
        bcc +
.cu     rts
+       sta par
        stx kv
        lda t4
        lsr
        lsr
        lsr
        tay
        lda s40l,y
        clc
        adc kv
        sta p2
        lda #0
        adc s40h,y
        sta p2+1                ; cella sorszama
        ora #>KC
        sta p2+1
        ldy #0
        lda (p2),y
        bne .c1                 ; mar van ott valami (holdudvar): bele; a holdon nem latszik
        lda csch
        inc csch
        sta (p2),y
        pha
        lda p2+1
        eor #>(KC XOR KA)
        sta p2+1
        pla
        pha
        sta (p2),y
        lda p2+1
        eor #>(KA XOR KB)
        sta p2+1
        pla
        pha
        sta (p2),y
        lda p2+1                ; szin: a csillagoszlope
        eor #>(KB XOR $d800)
        sta p2+1
        ldy m2
        lda gy_cs_sz,y
        ldy #0
        sta (p2),y
        ldy cssz                ; a hunyorgashoz megjegyezve
        cpy #32
        bcs +
        sta csc,y
        lda p2
        sta csal,y
        lda p2+1
        sta csah,y
        inc cssz
+       ldy #0
        pla
.c1     sta p2
        lda #0
        asl p2
        rol
        asl p2
        rol
        asl p2
        rol
        ora #>EGCH
        sta p2+1
        lda t4
        and #7
        tay
        lda par
        ora (p2),y
        sta (p2),y
        lda p2+1                ; az eredetibe is, mert a hold abbol gyullad ki
        clc
        adc #>(EGM-EGCH)
        sta p2+1
        lda par
        ora (p2),y
        sta (p2),y
        ldx kv
.cv     rts
cssz    !byte 0
csc     !fill 32, 0
csal    !fill 32, 0
csah    !fill 32, 0
s40l    !for i, 0, 24 { !byte <(i*40) }
s40h    !for i, 0, 24 { !byte >(i*40) }

; ---------- atvetel: a karakteres eg pontosan a sprite-csillagok helyen
        !zone atv
atvesz  lda #0
        sta kk
        sta kv
        sta par
        sta hb
        sta m1
        sta m2
        sta ido
        sta ido+1
        jsr mozg                ; az elso kocka adatai
        lda #0
        sta ido
        sta ido+1
        sta pos
        sta pos+1
        jsr vk
        sei
        lda #0
        sta $d01a
        sta $d015
-       lda $d011               ; a kep teteje elott
        bmi -
-       lda $d012
        cmp #8
        bcc -
        lda #<irq
        sta $fffe
        lda #>irq
        sta $ffff
        lda #2
        sta $dd00
        lda #$06
        sta $d018
        lda #0
        sta $d016
        sta $d020
        sta $d021
        lda #1
        sta $d025
        lda #8
        sta $d026
        lda #$1b
        sta $d011
        +kovi i0, 251
        jsr music_init
        lda #14                 ; a tobbi jelenethez merve (LUFS)
        sta hangero
        !if NTSC {
        jsr nt_at
        lda #<20513             ; exactly 5 calls of the music in 6 frames, like the pictures: the presents fall on the beat
        sta $dc06
        lda #>20513
        sta $dc07
        lda #$82
        sta $dc0d
        lda #$11
        sta $dc0f
        }
        lda #1
        sta $d01a
        sta $d019
        cli
        rts

; ===================== megszakitasok =====================
        !zone irq
irq     pha
        txa
        pha
        tya
        pha
        !if NTSC {
        lda $d019
        lsr
        bcs +
        lda $dc0d               ; the timer: music
        cli
        jsr music_play
        jmp irqki
+
        }
        lda #1
        sta $d019
irqv    jmp i0
irqki   pla
        tay
        pla
        tax
        pla
        rti
; 251: a kep alja. Az uj kocka adatainak ervenyesitese, szan-sprite-ok
i0      lda #$9b-NTSC*$80
        sta $d011
        lda #0
        sta $d01d
        sta $d017
        sta $d01b
        lda #$06
        sta $d01c
        sta $d018
        !if NTSC {
        jsr nt_kep
        } else {
        !for i, 0, NHOSSZ-1 {
        lda N+i
        sta C+i
        }
        }
        lda C+c_hx
        sta $d016
        !for i, 0, 7 {
        lda C+c_sx+i
        sta $d000+i*2
        lda C+c_sy+i
        sta $d001+i*2
        lda C+c_sp+i
        sta KA+$3f8+i
        lda C+c_sa+i
        sta KB+$3f8+i
        lda C+c_sc+i
        sta $d027+i
        }
        lda C+c_sm
        sta $d010
        lda C+c_se
        sta $d015
        !if NTSC {
        +kov i2, C+c_l2
        lda C+c_szk
        beq +
        lda #0
        sta C+c_szk
        cli                     ; the colors before the beam reaches them
        jsr nt_szin
+       jmp irqki
        } else {
        inc jel
        +kovi i1, <295
        jmp irqki
; 295: zene
i1      lda #$1b
        sta $d011
        +kov i2, C+c_l2
        cli
        !if MERES { inc $0710 }
        jsr music_play
        jmp irqki
        }
; a felso sprite-sor kozepen: y a kovetkezo sorhoz
i2      !for i, 1, 7 {
        lda C+c_sy+i
        clc
        adc #21
        sta $d001+i*2
        }
        +kov i3, C+c_l3
        jmp irqki
; atvaltas az also sprite-kepekre: egyetlen iras ($d018), a kepek 3 sora mindkettoben azonos
i3      ldx C+c_x1
        lda #$16
-       cpx $d012
        beq *+4
        bcs -
        sta $d018
        +kov i4, C+c_l4
        jmp irqki
; a szan vege: ures mutatok, a tavoli reteg elokeszitese
i4      ldx C+c_x2
        lda #$26
-       cpx $d012
        beq *+4
        bcs -
        sta $d018
        !for i, 0, 6 {
        lda C+c_tx+i
        sta $d002+i*2
        }
        ldx C+c_ty
        !for i, 0, 6 { stx $d003+i*2 }
        ldx tszin
        !for i, 0, 6 { stx $d028+i }
        lda C+c_tm
        sta $d010
        lda C+c_ax
        sta $d000
        lda C+c_ay
        sta $d001
        lda C+c_ac
        sta $d027
        lda #0
        sta $d01c
        ldy C+c_ap
        lda C+c_kb
        bne +
        !for i, 0, 6 { lda tavp+i
        sta KA+$3f9+i }
        sty KA+$3f8
        jmp ++
+       !for i, 0, 6 { lda tavp+i
        sta KB+$3f9+i }
        sty KB+$3f8
++      +kov i4b, C+c_l4b
        lda C+c_l4b             ; ha kozben odaert
        cmp $d012
        bcc i4c
        beq i4c
        jmp irqki
i4b
i4c     lda C+c_l4b
-       cmp $d012
        beq *+4
        bcs -
        lda #$fe
        sta $d017
        sta $d01d               ; ($d01b meg 0: a tavoli tornyok a hold elott allnak)
        ora #1
        sta $d015
        lda C+c_e8              ; a varosi kepernyo mutatoi, meg az eg keszletevel
        sta $d018
        +kovi i5, 128
        lda #1
        sta $d019
        jmp irqki
; az eg alja: FLD, benne a varos fuggoleges helye
i5      lda #130
-       cmp $d012
        beq *+4
        bcs -
        lda #$19
        sta $d011
        lda #$fe                ; innen a tavoli reteg a haztetok moge kerul
        sta $d01b
        lda #131
-       cmp $d012
        beq *+4
        bcs -
        lda C+c_t8
        ldx C+c_t6
        sta $d018
        stx $d016
-       lda $d012
        cmp C+c_fv              ; az utolso ures sor
        bcs +
        sbc #0
        and #7
        ora #$18
        sta $d011
        jmp -
+       lda C+c_fy
        sta $d011
        lda C+c_ky
        beq +
        +kov i7, C+c_l7
        jmp irqki
+       +kovi i0, 251
        jmp irqki
; a haztetok alatt: a kozeli reteg
i7      !for i, 0, 6 {
        lda C+c_kx+i
        sta $d002+i*2
        }
        lda C+c_km
        sta $d010
        lda #0
        sta $d01b
        !for i, 0, 6 { sta $d028+i }
        ldx C+c_ky
        !for i, 0, 6 { stx $d003+i*2 }
        lda C+c_kb
        bne +
        !for i, 0, 6 { lda C+c_kp+i
        sta KA+$3f9+i }
        jmp ++
+       !for i, 0, 6 { lda C+c_kp+i
        sta KB+$3f9+i }
++      +kovi i0, 251
        jmp irqki

        !src "src/fo.asm"
        !src "src/zene.asm"
        !src "build/zene_adat.asm"
        !src "build/adat.asm"
egmap   !bin "build/eg.map"
egszin  !bin "build/eg.szin"
N       !fill NHOSSZ+NTSC*4, 0
C       !fill NHOSSZ+NTSC*4, 0
        !align 255, 0
SKALF   !bin "build/skala.bin"
F1VEG   !if * > $3c00 { !error "F1 hossz ", * }
* = $4c00
        !bin "build/sp0.bin"
* = $5000
        !bin "build/varos.ch"
* = $5800
        !bin "build/eg.ch"
* = $6000
        !bin "build/sp1.bin"
* = $8000
        !src "src/zar.asm"
* = $9000
        !bin "build/sablon.bin"
        !src "src/takar.asm"
        !if * > $a000 { !error "F2 hossz ", * }
