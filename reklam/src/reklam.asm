; Karacsonyi demo, zaro reklam jelenet. PAL C64. Belepes: $0810 (I=1), teljesen feher bitkeppel (1. bank, a hoember README-je szerint).
; Kilepes: az ujraindito betolti a toltokepet, es jmp $c400 (A=1). Egy karacsonyi kirakat, benne monitor es C64: a gep maga bizonyitja be az 1982-es reklam sorait.
; Szerkezet: fokep (251. sor) = zene + hopelyhek szamolasa, kozben sorvaltok (sprite-csoportok); a foprogram rajzolja az effektet a monitorra.
        !cpu 6510
        !src "build/kapcsolok.inc"
        !src "build/lakoB.inc"
        !src "build/sprite.inc"
KEP     = $4400
BM      = $6000
FOR     = $8000                 ; a kirakat kepe, amig le nem csuszik a ho
FSZ     = $9f40                 ; es a cellaszinei
CH      = $0200                 ; betuk a gep karakter-ROM-jabol
SIN     = $0400                 ; 0..63, 256 lepes
SZT     = $0500                 ; szkop: burkolo | minta -> y
XL      = $4000                 ; vizszintes hely -> sprite x
XH      = $4100
RA      = $4200                 ; szinatmenetek (eloter | hatter)
RB      = $4300
SUG     = $80                   ; 32 lap: szinusz x sugar
BO      = BM + 3 * 320 + 56     ; a monitor bal felso sarka
KO      = KEP + 3 * 40 + 7
OSZ     = 26
SOR     = 12
; nulla lap
p1      = $02
p2      = $04
p3      = $06
p4      = $08
t1      = $0a
t2      = $0b
t3      = $0c
t4      = $0d
jel     = $0e
kih     = $0f
ido     = $10                   ; 16 bit
elo     = $12                   ; elozo jel
fz      = $13                   ; jelenetresz sorszama
fk      = $14                   ; kocka a reszen belul (255-nel megall)
sprm    = $15                   ; 0 nincs, 1 pelyhek, 2 cedula
buf     = $16                   ; 0/32: amit a kep mutat
gr      = $17                   ; kovetkezo csoport
fazis   = $18                   ; 0..6 keppont
elt     = $19                   ; gyuru eltolasa
seb     = $1a                   ; eses sebessege
hm      = $1b                   ; 0 hoeses, 1 kup, 2 hullamzo vaza
morf    = $1c
fdo     = $1d                   ; forgas
i1      = $1e
i2      = $1f
i3      = $20
i4      = $21
i5      = $22
mp      = $23                   ; memoriamutato
ms      = $25
fl      = $26                   ; felirat
fi      = $28
fc      = $29
faf     = $2a                   ; a fa fazisa
faa     = $2b
pt1     = $2c
pt2     = $2d
pt3     = $2e
rk      = $2f
ut      = $5b
vge     = $5c
bh      = $5d                   ; a keret holtvonala
kesz    = $5e
csn     = $5f
c0      = $60
c1      = $61
c2      = $62
c3      = $63
lk      = $64                   ; leng
lv      = $65
lt      = $66
ur      = $67                   ; uj pelyhek: 0 ures, 1 van
q1      = $68
q2      = $69
munka   = $6a
xx1     = $6b
xx2     = $6c
sj      = $6d
si      = $6e
st      = $6f
sb      = $70
zf      = $71
bf      = $76
dt      = $77
ts      = $78
szog    = $7a
szs     = $7b
xh8     = $7c
t8      = $7d
elzo    = $7e
fazk    = $7f
rs      = $80
fef     = $81
csyl    = $84                   ; hocsomok: hely (also, felso bajt)
csy     = $8c
csv     = $94                   ; zuhanas sebessege, 8 also + 8 felso bajt
pa_a    = $72
pa_az   = $72
pa_b    = $74
pa_bz   = $74
        !src "src/zene_nl.asm"
; NTSC: 263 lines of 65 cycles, 60 frames: the picture is set up in every frame, but only five of six count and move (nt_lep).
; The music has its own timer: 5 calls in 6 frames, 20 ms apart. One entry for both interrupts, the raster handler is in IVEC.
!if NTSC {
IVEC    = $a4
hatod   = $a6                   ; 5-0; 0: the frame that stands still
!macro be_irq { }
} else {
IVEC    = $fffe
!macro be_irq {
        pha
        txa
        pha
        tya
        pha
        lda $01
        pha
        lda #$35
        sta $01
}
}
; tablak a $0600-$07ff-en
V       = $0600
hy      = V                     ; 40 oszlop: a ho teteje
hvl     = V+40
hvh     = V+80
hf      = V+120
hk      = V+160
hyl     = V+200                 ; px, py helyen: a plazma csak kesobb indul
px      = V+200                 ; plazma: oszlop, sor
py      = V+226
cur     = $0700                 ; 32: vizszintes hely
jp      = $0720
jc      = $0740
szj     = $07e0                 ; szamjegyek (5) + cel
; a tobbi a kod utan, a "valt" szakaszban

        !macro fsor .r {
        !if .r < 1 { !set .a = 4
          !set .b = 8 }
        !if (.r >= 1) and (.r < 3) { !set .a = 3
          !set .b = 9 }
        !if (.r >= 3) and (.r < 4) { !set .a = 3
          !set .b = 9 }
        !if (.r >= 4) and (.r < 7) { !set .a = 2
          !set .b = 10 }
        !if (.r >= 7) and (.r < 11) { !set .a = 0
          !set .b = 12 }
        !if .r = 11 { !set .a = 4
          !set .b = 8 }
        lda p3
        clc
        adc #<(.r * 96 + .a * 8)
        sta .q+1
        sta .q2+1
        lda p3+1
        adc #>(.r * 96 + .a * 8)
        sta .q+2
        sta .q2+2
        ldy #(.b - .a) * 8 - 1
.q      lda $ffff,y
        sta BO + (FC + .a) * 8 + .r * 320,y
        dey
.q2     lda $ffff,y
        sta BO + (FC + .a) * 8 + .r * 320,y
        dey
        bpl .q
        }
        !macro sz3 .k {
        ldx #6
.a      !for .r, .k, .k + 1 {
        lda px,x
        clc
        adc py+.r
        adc pd+.r,x
        tay
        lda RA,y
        sta KO+.r*40,x
        lda px+19,x
        clc
        adc py+.r
        adc pd+19+.r,x
        tay
        lda RA,y
        sta KO+19+.r*40,x
        }
        dex
        bpl .a
        ldx #11
.b      !for .r, .k, .k + 1 {
        lda px+7,x
        clc
        adc py+.r
        adc pd+7+.r,x
        tay
        lda RB,y
        sta KO+7+.r*40,x
        }
        dex
        bpl .b
        }
        !macro csop .e {
        ldy gr
        lda gy0,y
        clc
        adc fazk
        ldy gd,x
        sty $d010
        !for .i, 0, 3 {
        sta $d001+(.e+.i)*2
        !if .i < 3 { adc #7 }
        }
        !for .i, 0, 3 {
        lda sxl+.i,x
        sta $d000+(.e+.i)*2
        lda spt+.i,x
        sta KEP+$3f8+.e+.i
        lda spc+.i,x
        sta $d027+.e+.i
        }
        rts
        }
* = $0810
        !zone be
be      ldx #$ff
        txs
        lda $80                 ; a hoember hocsomoi es szele itt megy tovabb: $80 szamlalo, $84- a helyek, kepuk $4300-
        pha
        lda #0
        ldx #$80
-       sta $01,x
        dex
        cpx #1
        bne -
        ldx #15
-       sta csv,x
        dex
        bpl -
        pla
        sta ido
        lda #8                  ; a csupa 1-es bitkep hiresben is feher
        sta $d016
        lda #<rt
        sta $fffa
        lda #>rt
        sta $fffb
        !if NTSC {
        lda #<nt_irq
        sta $fffe
        lda #>nt_irq
        sta $ffff
        sta hatod               ; (a larger value counts down first)
        }
        lda #<irq0
        sta IVEC
        lda #>irq0
        sta IVEC+1
        lda #251
        sta $d012
        lda #1
        sta $d01a
        sta $d019
        cli
        !if LASSU {
        ldx #250
--      lda ido
-       cmp ido
        beq -
        dex
        bne --
        }
        !if LEMEZ {
        jsr link_load_next_comp ; R5: a vege-focim, az I/O ala
        ldx #0
        dec $01
-       !for .i, 0, 15 {
        lda $e000+.i*256,x
        sta $d000+.i*256,x
        }
        inx
        bne -
        inc $01
        jsr link_load_next_comp
        jsr link_load_next_comp
        jsr link_load_next_comp
        }
        lda #1                  ; a csomok megindulnak, es lezuhannak az uvegrol: utanuk az egesz ho
        sta vge
        jsr keszul
csv_    ldx #7
-       lda csy,x
        cmp #250
        bcc csv_
        dex
        bpl -
        sei
        lda #0
        sta $d015
        sta $d017
        sta $d01d
        sta $d010
        jsr music_init
        lda #15
        sta hangero
        lda #0
        sta ido
        sta ido+1
        sta jel
        sta elo
        lda #9+NTSC*9           ; az 5. sorban indulo kepbontas mar ne keshessen el a legelso holtvonalrol
        sta bh
        lda #<irqa
        sta IVEC
        lda #>irqa
        sta IVEC+1
        lda #251
        sta $d012
        lda #1
        sta $d019
        !if NTSC {
        lda #<20513
        sta $dc06
        lda #>20513
        sta $dc07
        lda #$82
        sta $dc0d
        lda #$11
        sta $dc0f
        ldx #$ff                ; timer A measures the main loop
        stx $dc04
        stx $dc05
        }
        cli
        jmp fo

irq0    +be_irq
        lda #1
        sta $d019
        !if NTSC {
        jsr nt_lep
        beq .ny
        }
        inc ido
        bne *+4
        inc ido+1
        ldx #7
.p      lda vge
        beq +
        lda csv,x
        clc
        adc .g,x
        sta csv,x
        bcc +
        inc csv+8,x
+       lda ido
        lsr
        clc
        adc .f,x
        and #63
        tay
        lda .cs,y
        clc
        adc csyl,x
        sta csyl,x
        lda csy,x
        adc csv+8,x
        bcs .alul
        cmp #250
        bcc +
.alul   lda #250
+       sta csy,x
        pha
        txa
        asl
        tay
        pla
        sta $d001,y
        dex
        bpl .p
        lda ido                 ; szel
        lsr
        and #63
        cmp #32
        bcc *+4
        eor #63
        lsr
        adc #8
        sta $d416
        !if NTSC {
.ny     jmp irqki
        } else {
        pla
        sta $01
        pla
        tay
        pla
        tax
        pla
        rti
        }
.g      !byte 26,40,22,46,31,58,36,24   ; gyorsulas
.f      !byte 0,20,40,9,33,50,14,27
.cs     !for i, 0, 63 { !byte int(20 + (i > 30) * (i < 58) * 130 * sin((i - 30) * 3.14159 / 28)) }

; ---------- elokeszites a feher kep alatt
        !zone kesz
keszul  lda #$33                ; a gep sajat betui
        sei
        sta $01
        ldx #0
-       lda $d000,x
        sta CH,x
        lda $d100,x
        sta CH+256,x
        inx
        bne -
        lda #$35
        sta $01
        cli
        ldx #0                  ; szinusz: 0..63
-       lda sin4,x
        sta SIN,x
        sta t1
        txa
        eor #$7f
        tay
        lda t1
        sta SIN,y
        txa
        ora #$80
        tay
        lda #63
        sec
        sbc t1
        sta SIN,y
        tya
        eor #$7f
        tay
        lda #63
        sec
        sbc t1
        sta SIN,y
        inx
        cpx #64
        bne -
        ldx #0                  ; vizszintes hely: 184 + (x-128) * 1,375
        lda #<(184*8-128*11)
        sta p1
        lda #>(184*8-128*11)
        sta p1+1
-       lda p1+1
        sta t1
        lda p1
        lsr t1
        ror
        lsr t1
        ror
        lsr t1
        ror
        sta XL,x
        lda t1
        sta XH,x
        lda p1
        clc
        adc #11
        sta p1
        bcc *+4
        inc p1+1
        inx
        bne -
        ldx #0                  ; szkop: y = 47 + (minta-16)*3 * burkolo/8
.s      txa
        and #31
        sec
        sbc #16
        sta t1
        txa
        lsr
        lsr
        lsr
        lsr
        lsr
        tay
        lda #0
-       clc
        adc t1
        dey
        bpl -
        ; -128..112 -> *3/8
        sta t1
        cmp #$80
        ror
        cmp #$80
        ror
        sta t2                  ; /4
        cmp #$80
        ror                     ; /8
        clc
        adc t2
        clc
        adc #46
        sta t1
        and #7
        cmp #6                  ; a 2 keppont magas pont ne logjon at a cellan
        lda t1
        bcc +
        and #$f8
        ora #5
+       sta SZT,x
        inx
        bne .s
        ldx #39                 ; oszlopok
-       lda #0
        sta hy,x
        sta hf,x
        sta hvl,x
        sta hvh,x
        sta hyl,x
        lda kesl,x
        sta hk,x
        dex
        bpl -
        ldx #31
-       lda #S_URES
        sta jp,x
        txa
        asl
        asl
        asl
        sta t1
        txa
        asl
        asl
        adc t1
        asl
        eor t1
        adc #91
        sta cur,x
        dex
        bpl -
; az indulo kep a monitoron (a forraskepbe irva, igy a hoval egyutt bukkan elo)
        ldx #0
        lda #<szalap
        sta p3
        lda #>szalap
        sta p3+1
.t      ldy #0
        lda (p3),y
        bmi .tk
        sta t1                  ; sor
        iny
        lda (p3),y
        sta t2                  ; oszlop
        lda p3
        clc
        adc #2
        sta p3
        bcc *+4
        inc p3+1
.b      ldy #0
        lda (p3),y
        inc p3
        bne *+4
        inc p3+1
        cmp #$ff
        beq .t
        pha
        ldx t1
        ldy t2
        lda #>(FOR-BM)
        jsr hely
        pla
        jsr betu
        inc t2
        bne .b
.tk     rts
; p1 = BM + A*256 + (3+X)*320 + (7+Y)*8
VFH     = $2af                  ; ennyi hely van a vege-focimnek (kl-ig)
hely    sta q1
        tya
        asl
        asl
        asl
        clc
        adc bol,x
        sta p1
        lda boh,x
        adc #0
        adc q1
        sta p1+1
        rts
; A = kepernyokod: 8x8-as betu p1-re
betu    ldy #0
        sty p2+1
        asl
        asl
        rol p2+1
        asl
        rol p2+1
        sta p2
        lda p2+1
        adc #>CH
        sta p2+1
-       lda (p2),y
        sta (p1),y
        iny
        cpy #8
        bne -
        rts
bol     !for i, 0, 13 { !byte <(BO + i * 320) }
boh     !for i, 0, 13 { !byte >(BO + i * 320) }
szalap  !byte 1, 2
        !scr "commodore 64 basic v2"
        !byte 255, 3, 0
        !scr "64k ram"
        !byte 255, 3, 9
        !scr "38911 bytes free"
        !byte 255, 5, 0
        !scr "ready."
        !byte 255, 255
sin4    !for i, 0, 63 { !byte int(31.5 + 31.5 * sin(i * 3.14159265 / 128 ) + .5) }

; ---------- megszakitas: 251. sor
        !zone irq
irqa    +be_irq
        !if NTSC { jsr nt_lep }
        lda sprm
        beq .nincs
        cmp #2
        beq .ced
        bcc +
        !if NTSC {
        ldx hatod
        beq .nincs
        }
        jsr $a409               ; 3: a stablista nyolc pelyhe (src/gorg.asm)
        jmp .nincs
+       !if NTSC {
        lda hatod               ; standing still: the same table again
        beq ++
        }
        lda buf                 ; pelyhek: uj tabla, elso ket csoport
        eor #32
        sta buf
        tax
        lda fazis
        sta fazk
++      !if NTSC { ldx buf }
        lda #0
        sta gr
        jsr csA
        inc gr
        ldx buf
        inx
        inx
        inx
        inx
        jsr csB
        lda #$ff
        sta $d015
        lda #2
        sta gr
        lda fazk
        clc
        adc #30+56-13
        sta $d012
        lda #<irqb
        sta IVEC
        lda #>irqb
        sta IVEC+1
        jmp .kov
.ced    jsr cedki
.nincs  ldx bf                  ; a ho csuszik: a keret is vele
        cpx #8
        bcs .k0
        ldy #1
        lda bh                  ; amig a ho a kepben jar, az also keret feher
        cmp #250
        bcs .also
        sty $d020
        bcc .ve
.also   inc bf                  ; a vegen az also kereten is vegigfut
        lda .ko,x
        sta .cm+1
        ldy #3
.vl     lda $d012
        sec
        sbc #251
.cm     cmp #0
        bcc .vl
        lda .kf,y
        sta $d020
        inc .cm+1
        inc .cm+1
        dey
        bpl .vl
.ve     lda #0
        sta csn
        lda #5+NTSC*9           ; NTSC: until line 12 it is still the lower border
        sta $d012
        lda #<irqc
        sta IVEC
        lda #>irqc
        sta IVEC+1
        bne .kov
.k0     bne .kov
        inc bf
        lda #0
        sta $d020
.kov    lda #1
        sta $d019
        !if NTSC {
        lda hatod
        bne +
        jmp irqki
+       }
        inc ido
        bne *+4
        inc ido+1
        cli
        !if NTSC = 0 {
        lda jel                 ; ha a foprogram nem ert ra, szamoljuk
        cmp elo
        beq +
        lda kih
        cmp #255
        beq +
        inc kih
        }
+       inc jel
        !if NTSC = 0 {
        lda beat
        cmp #UTESEK
        bcs +
        jsr music_play
        }
+       lda sprm
        cmp #1
        bne +
        jsr szam
+       jmp irqki
rt      rti
        !if NTSC {
nt_irq  pha
        txa
        pha
        tya
        pha
        lda $01
        pha
        lda #$35
        sta $01
        lda $d019
        lsr
        bcc +
        jmp (IVEC)
+       lda $dc0d
        cli
        lda beat
        cmp #UTESEK
        bcs +
        jsr music_play
+       jmp irqki
nt_lep  dec hatod               ; Z = 1: this frame stands still
        bpl +
        lda #5
        sta hatod
+       lda hatod
        rts
        }
.kf     !byte 1,15,12,11
        !if NTSC {
.ko     !byte 0,2,4,5,7,8,9,10  ; the picture ends sooner; after line 262 the count starts again 7 lower
        } else {
.ko     !byte 0,6,13,20,27,34,41,48
        }
irqki   pla
        sta $01
        pla
        tay
        pla
        tax
        pla
        rti
; sprite-csoport a kep kozben
irqb    +be_irq
        lda gr
        asl
        asl
        adc buf
        tax
        lda gr
        lsr
        bcs +
        jsr csA
        jmp ++
+       jsr csB
++      inc gr
        lda gr
        cmp #8
        beq .veg
        tay
        lda gy0,y
        clc
        adc fazk
        sec
        sbc #13
        sta $d012
        jmp .ki
.veg    lda #251
        sta $d012
        lda #<irqa
        sta IVEC
        lda #>irqa
        sta IVEC+1
.ki     lda #1
        sta $d019
        jmp irqki
gy0     !for i, 0, 7 { !byte 30 + i * 28 }
csA     +csop 0
csB     +csop 4
; a keret: a ho tetejenel feher, folotte par arnyek
irqc    !if NTSC = 0 {
        pha
        txa
        pha
        }
        lda #1
        sta $d019
        ldx csn
        lda .ks,x
        !if NTSC = 0 {
        ldx #6
-       dex
        bne -
        }
        sta $d020
        ldx csn
        inx
        cpx #5
        bcs .cv
        lda bh
        clc
        adc .kt,x
        bcs .cv
        cmp #249
        bcs .cv
        sta $d012
        stx csn
        !if NTSC { jmp irqki } else {
        pla
        tax
        pla
        rti
        }
.cv     lda #251
        sta $d012
        lda #<irqa
        sta IVEC
        lda #>irqa
        sta IVEC+1
        !if NTSC { jmp irqki } else {
        pla
        tax
        pla
        rti
        }
.ks     !byte 0,11,12,15,1
.kt     !byte 0,0,2,5,10

; ---------- pelyhek: 32 darab, 7 keppontonkent; a hely szamitasa a masik tablaba
        !zone szam
szam    lda buf                 ; a masik tabla cimei
        eor #32
        clc
        adc #<spt
        sta .p1+1
        sta .p2+1
        adc #<(spc-spt)
        sta .q1_+1
        sta .q2_+1
        adc #<(gd-4-spc)
        sta .g+1
        sec
        sbc #<(gd-4-sxl)
        sta .x1+1
        lda hm                  ; eses
        beq +
        lda seb
        beq .all
+       lda fazis
        clc
        adc seb
        cmp #7
        bcc .f
        sbc #7
        pha
        inc elt
        lda #0                  ; ez a pehely most lep be felul
        sec
        sbc elt
        and #31
        tax
        lda ur
        beq *+5
        lda jpa,x
        bne *+4
        lda #S_URES
        sta jp,x
        lda morf                ; atalakulas kozben a helyek is lepnek
        beq +
        ldx #30
-       lda cur,x
        sta cur+1,x
        dex
        bpl -
+       pla
.f      sta fazis
.all    inc fdo
        lda fdo
        lsr
        lsr
        lsr
        and #3
        sta .r1+1               ; a pelyhek fordulasa
        sta .r2+1
        lda szog
        clc
        adc szs
        sta szog
        lda morf
        beq *+4
        dec morf
        ldx #0
        lda hm
        bne .kup
.c      txa                     ; hoeses: alap + ringas
        sec
        sbc elt
        and #31
        tay
        lda jp,y
.r1     ora #0
.p1     sta spt,x
        lda jc0,y
.q1_    sta spc,x
        lda bx,y
        sta .b+1
        tya
        asl
        asl
        asl
        asl
        adc ido
        tay
        lda SIN,y
        lsr
        lsr
        clc
.b      adc #0
        jmp .cel
.kup    cmp #2
        beq .vaza
        txa
        bpl +
.vaza   lda i24,x               ; a sugar hullamzik
        adc ido
        tay
        lda SIN,y
        lsr
+       ora #SUG
        sta .rd+2
        lda i24,x               ; szog: magassag + ido
        clc
        adc szog
        tay
.rd     lda $8000,y
        pha
        tya
        lsr
        lsr
        tay
        lda zs,y
.r2     ora #0
.p2     sta spt,x
        lda zc,y
.q2_    sta spc,x
        pla
.cel    ldy morf
        beq .egy
        sec                     ; atalakulas: a tavolsag nyolcadaval kozelit
        sbc cur,x
        ror
        eor #$80
        cmp #$80
        ror
        cmp #$80
        ror
        adc #0
        clc
        adc cur,x
.egy    sta cur,x
        tay
        lda XL,y
.x1     sta sxl,x
        lda XH,y
        lsr
        ror xh8
        inx
        txa
        and #3
        bne .c2
        lda xh8                 ; 4 bit fent: a csoport felso x bitjei
        and #$f0
        tay
        txa
        and #4
        beq .gt                 ; paros csoport: 0-3. sprite
        tya
        lsr
        lsr
        lsr
        lsr
        tay
.gt     tya
        ora elzo
        sty elzo
.g      sta gd-4,x
.c2     cpx #32
        beq .r
        lda hm
        bne *+5
        jmp .c
        jmp .kup
.r      rts
i24     !for i, 0, 31 { !byte i * 24 & 255 }

; ---------- arcedula
        !zone ced
cedki   lda #$ff
        sta $d015
        lda #%00111111
        sta $d01c
        lda #%11000000
        sta $d017
        lda #9
        sta $d025
        lda #1
        sta $d026
        ldx #5
-       lda #7
        sta $d027,x
        dex
        bpl -
        lda #15
        sta $d02d
        sta $d02e
        lda lk                  ; kilenges -> x
        sta t8
        lda #0
        sta xh8
        ldx #0
.x      ldy .so,x               ; melyik oszlop, teljes vagy reszleges kilenges
        lda t8
        cpx #6
        bcc +
        cmp #$80
        ror
        cpx #7
        beq +
        cmp #$80
        ror
+       clc
        adc .xo,x
        sta $d000,y
        lda t8
        bmi .neg
        lda #0
        beq +
.neg    lda #$ff
+       adc .xh,x
        lsr
        ror xh8
        lda .yo,x               ; cey 128-cal eltolva; a kep folott y=0
        clc
        adc cey
        bcs .nagy
        sbc #127                ; C=0: -128
        bcs .yk
        lda #0
        bcc .yk
.nagy   adc #127                ; C=1: +128
.yk     sta $d001,y
        inx
        cpx #8
        bne .x
        lda xh8
        sta $d010
        ldx ceff
        lda .fz,x
        ldx #0
-       sta KEP+$3f8,x
        clc
        adc #1
        inx
        cpx #6
        bne -
        lda #S_ZSINOR
        sta KEP+$3fe
        sta KEP+$3ff
        rts
.so     !byte 0,2,4,6,8,10,12,14
CX      = 252
.xo     !byte <CX,<(CX+24),<(CX+48),<CX,<(CX+24),<(CX+48),<(CX+24),<(CX+24)
.xh     !byte >CX,>(CX+24),>(CX+48),>CX,>(CX+24),>(CX+48),>(CX+24),>(CX+24)
.yo     !byte 84,84,84,105,105,105,0,42
.fz     !for i, 0, 7 { !byte S_CEDULA + i * 6 }

; ---------- fociklus
        !zone fo
        !if NTSC {
; On PAL a pass that needs more than a frame leaves out a step or two, and the effects are made for that. So measure the pass
; (timer A) and count it as the 1, 2 or 3 steps it takes there; a pass that is late here is made up in the sixth frame.
TH      = 77                    ; a PAL frame / 256
fo      lda $dc05
        eor #$ff
        ldx #0
        sec
-       inx
        sbc #TH
        bcs -
        stx dt
        txa
        adc elo                 ; C = 0
        sta elo
.w      lda #$11                ; starts again until the interrupt with the new step comes
        sta $dc0e
        lda jel
        cmp elo
        bmi .w
        lda dt
        } else {
fo      lda jel
-       cmp jel
        beq -
        lda jel
        sec
        sbc elo
        sta dt                  ; eltelt kockak
        }
        clc
        adc fk
        bcc *+4
        lda #255
        sta fk
        !if NTSC = 0 {
        lda jel
        sta elo
        }
        ldx beat
        beq .nu
        dex
        cpx ut
        beq .nu
        stx ut
        jsr utesre
.nu
        ldx fz
        lda f_lo,x
        sta .j+1
        lda f_hi,x
        sta .j+2
.j      jsr $ffff
        jsr felir
        jsr feny
        lda fz                  ; diotoro, a kis fa egoi, vege-focim (src/vegfo.asm)
        cmp #4
        bcc *+5
        jsr csusz
        !if MERES {
        lda $d011               ; mennyi telt el a kockabol: felsorban
        asl
        lda $d012
        ror
        sec
        sbc #125
        bcs +
        adc #156
+       sta munka
        }
        jmp fo
; uj utes: kovetkezik-e uj resz
utesre  ldy fz
        txa
        cmp f_ut+1,y
        bcc .ego
        inc fz
        iny
        lda #0
        sta fk
        !if MERES { sta kih }
        lda i_lo,y
        sta .i+1
        lda i_hi,y
        sta .i+2
.i      jsr $ffff
.ego    lda ut                  ; a gerenda fuzere utemre lep
        and #3
        bne semmi
        lda kesz
        beq semmi
        ldx #12
-       lda egok,x
        tay
        lda KEP,y
        lsr
        lsr
        lsr
        lsr
        cmp #7
        beq .a
        cmp #10
        beq .b
        lda #$70
        bne +
.a      lda #$a0
        bne +
.b      lda #$d0
+       ora #9
        sta KEP,y
        dex
        bpl -
semmi   rts
egok    !for i, 0, 12 { !byte 3 * i + 2 }

f_ut    !byte 0, 13, 16, 23, 24, 43, 44, 63, 64, 84, 103, 104, 127, 128, 139+KINOS, 140+KINOS, 188, 224, 208, 224, 245, 255
i_lo    !byte <semmi,<ho_be,<g_be,<t_be,<m_be,<t_be,<s_be,<t_be,<fa_be,<h_be,<t_be,<k_be,<t_be,<c_be,<t_be,<v_be,<v2_be,<(csusz+3),<semmi,<semmi,<zar
i_hi    !byte >semmi,>ho_be,>g_be,>t_be,>m_be,>t_be,>s_be,>t_be,>fa_be,>h_be,>t_be,>k_be,>t_be,>c_be,>t_be,>v_be,>v2_be,>(csusz+3),>semmi,>semmi,>zar
f_lo    !byte <csusz,<csusz,<gep,<torl,<mem,<torl,<szi,<torl,<fa,<fa,<torl,<szk,<torl,<cpm,<torl,<fin,<fin2,<semmi,<semmi,<semmi,<semmi
f_hi    !byte >csusz,>csusz,>gep,>torl,>mem,>torl,>szi,>torl,>fa,>fa,>torl,>szk,>torl,>cpm,>torl,>fin,>fin2,>semmi,>semmi,>semmi,>semmi

; ---------- a ho lecsuszik az uvegrol: 40 oszlop, mindegyik a maga sebessegevel
        !zone csu
csusz   lda kesz
        beq *+3
        rts
        lda #0
        sta t3                  ; mozgo oszlopok
        ldx #39
.o      stx i1
        lda hf,x
        bne .kovj
        inc t3
        lda hk,x                ; tapad
        beq .megy
        dec hk,x
.kovj   jmp .kov
.megy   lda hvl,x               ; gyorsul
        clc
        adc #56
        sta hvl,x
        lda hvh,x
        adc #0
        cmp #6
        bcc *+4
        lda #6
        sta hvh,x
        lda hvl,x
        clc
        adc hyl,x
        sta hyl,x
        lda hy,x
        sta t1                  ; regi hely
        adc hvh,x
        cmp nyug,x
        bcs .vege
        sta hy,x
        cmp t1
        beq .kovj
        lsr
        lsr
        lsr
        sta t2
        lda t1
        lsr
        lsr
        lsr
        cmp t2
        beq +
        jsr vissza              ; a kiszabadult cella
        ldx i1
+       jsr el
        jmp .kov
.vege   lda t1                  ; megerkezett: ami alatta van, az mar a kep hava
        lsr
        lsr
        lsr
-       pha
        jsr vissza
        pla
        clc
        adc #1
        cmp #25
        bcc -
        ldx i1
        inc hf,x
        lda nyug,x
        cpx #4                  ; a keret a kep aljaig fut
        beq *+6
        cpx #35
        bne *+4
        lda #212
        sta hy,x
.kov    dex
        bmi *+5
        jmp .o
        lda hy+4                ; a keret az oldalso oszlopokat koveti
        clc
        adc hy+35
        ror
        clc
        adc #46
        bcc *+4
        lda #250
        cmp #250
        bcc *+4
        lda #250
        sec
        sbc bh                  ; legfeljebb 8 sort lep, de az elejen lassan indul
        sta t1
        lda ido+1
        bne .l8
        lda ido
        lsr
        lsr
        lsr
        clc
        adc #1
        cmp #8
        bcc *+4
.l8     lda #8
        cmp t1
        bcc *+4
        lda t1
        clc
        adc bh
        sta bh
        lda t3
        bne +
        lda bh
        cmp #250
        bcc +
        inc kesz
+       rts
; A. sor, i1. oszlop visszaallitasa a kepbol
vissza  tay
        jsr cim
        ldx #7
        ldy #0
-       lda (p3),y
        sta (p1),y
        iny
        dex
        bpl -
        ldy i1
        lda (p4),y
        sta (p2),y
        rts
; Y. sor: p1 bitkep, p3 forras, p2 kepernyo, p4 forrasszin
cim     lda i1
        asl
        asl
        asl
        php
        clc
        adc rl,y
        sta p1
        sta p3
        lda rh,y
        adc #0
        plp
        adc #0
        sta p1+1
        adc #>(FOR-BM)
        sta p3+1
        lda kl,y
        sta p2
        clc
        adc #<(FSZ-KEP)
        sta p4
        lda kh,y
        sta p2+1
        adc #>(FSZ-KEP)
        sta p4+1
        rts
; a ho pereme: X oszlop, hy
el      lda hy,x
        pha
        lsr
        lsr
        lsr
        tay
        jsr cim
        pla
        and #7
        eor #$ff
        clc
        adc #9                  ; 8 - (y&7)
        sta t1
        lda i1
        and #3
        tax
        lda mil,x
        clc
        adc t1
        tax
        ldy i1                  ; felso cella: sotet folott feher
        lda (p4),y
        and #15
        ora #$10
        sta (p2),y
        !for i, 0, 7 {
        ldy #i
        lda minta+i,x
        sta (p1),y
        }
        lda p2                  ; alatta: arnyekos ho
        clc
        adc #40
        sta p2
        bcc *+4
        inc p2+1
        lda p2+1
        cmp #>(KEP+1000)
        bcc +
        lda p2
        clc
        adc i1
        bcs .n
        cmp #<(KEP+1000)
        bcs .n
+       ldy i1
        lda #$1f
        sta (p2),y
        inc p1+1
        lda p1
        clc
        adc #64
        sta p1
        bcc *+4
        inc p1+1
        !for i, 0, 7 {
        ldy #i
        lda minta+8+i,x
        sta (p1),y
        }
.n      ldx i1
        rts
mil     !byte 0,24,48,72
; 8 ures (sotet) sor, a csipkes perem, majd arnyekos ho
minta   !byte 0,0,0,0,0,0,0,0, $18,$7e,$ff,$ff,$ff,$ff,$ff,$ff, $df,$ff,$bb,$ff,$55,$ff,$aa,$ff
        !byte 0,0,0,0,0,0,0,0, $00,$c3,$e7,$ff,$ff,$ff,$ff,$ff, $fd,$ff,$ee,$ff,$55,$ff,$aa,$ff
        !byte 0,0,0,0,0,0,0,0, $3c,$ff,$ff,$ff,$ff,$ff,$ff,$ff, $7f,$ff,$bb,$ff,$55,$ff,$aa,$ff
        !byte 0,0,0,0,0,0,0,0, $00,$81,$db,$ff,$ff,$ff,$ff,$ff, $f7,$ff,$ee,$ff,$55,$ff,$aa,$ff
kesl    !for i, 0, 39 { !byte int(9 + 5 * sin(i * .27 + 1) + 1.8 * sin(i * .8) + 1.1 * sin(i * 2.1)) }
rl      !for i, 0, 24 { !byte <(BM + i * 320) }
rh      !for i, 0, 24 { !byte >(BM + i * 320) }
kl      !for i, 0, 24 { !byte <(KEP + i * 40) }
kh      !for i, 0, 24 { !byte >(KEP + i * 40) }

; ---------- pelyhek inditasa (az uveg elott)
        !zone hob
ho_be   lda #S_URES             ; az elso kockan meg egyik tabla sincs kesz: ures kep, kulonben szemet villan
        ldx #63
-       sta spt,x
        dex
        bpl -
        lda #1
        sta ur
        sta seb
        sta sprm
        lda #0
        sta $d01c
        sta $d01b
        sta $d017
        sta $d01d
        rts

; ---------- az indulokep: a tablak keszulnek, kozben gepeles
        !zone gep
g_be    lda #0
        sta i2
        sta i3
        rts
gep     lda i2                  ; kockankent egy sugar-lap: szinusz * sugar
        cmp #32
        bcs .kurz
        clc
        adc #SUG
        sta .w+2
        ldx i2
        lda sug,x
        sta t1
        ldx #0
.l      lda SIN,x               ; (0..63) * sugar / 32 -> 2*sugar terjedelem
        sta t2
        lda #0
        ldy #6
-       lsr t2
        bcc +
        clc
        adc t1
+       ror
        dey
        bne -
        sta t3                  ; sin*sugar/64: 0..sugar
        asl
        clc
        adc #128
        sec
        sbc t1
.w      sta $8000,x
        inx
        inx
        bne .l
        lda .w+2                ; a paratlan helyek: atlag
        sta .r1+2
        sta .r2+2
        sta .r3+2
        ldx #0
.r1     lda $8000,x
        clc
.r2     adc $8002,x
        ror
.r3     sta $8001,x
        inx
        inx
        cpx #254
        bne .r1
        ldy .r1+2
        sty .r4+2
        sty .r5+2
.r4     lda $80fe
.r5     sta $80ff
        inc i2
.kurz   lda ut                  ; R, U, N a katt hangokra
        ldx i3
        cpx #4
        bcs .r
        lda fk
        cmp .gk,x
        bcc .vil
        lda #0
        jsr .kur
        ldx i3
        ldy i3
        cpy #3
        beq +
        ldx #6
        lda #0
        jsr hely
        ldx i3
        lda .run,x
        jsr betu
+       inc i3
.vil    lda ido
        and #16
        beq +
        lda #$ff
+
.kur    pha
        ldx #6
        ldy i3
        cpy #4
        bcs .rr
        lda #0
        jsr hely
        pla
        ldy #7
-       sta (p1),y
        dey
        bpl -
.r      rts
.rr     pla
        rts
.gk     !byte 30,42,56,78
.run    !scr "run"
sug     !for i, 0, 31 { !byte int(12 + 100 * i / 31) }

; ---------- fuggony: a monitor kepe a szelektol befele elsotetul
        !zone tor
t_be    lda #0
        sta ts
        rts
torl    jsr .egy
.egy    lda ts
        cmp #13
        bcs .v
        inc ts
        bcc .par
.v      rts
.par    sta t1
        tax
        jsr .osz
        lda #25
        sec
        sbc t1
        tax
.osz    cpx #26
        bcs .v
        lda #0                  ; X. oszlop
        !for r, 0, 11 { sta KO+r*40,x }
        txa
        asl
        asl
        asl
        tax
        ldy #8
        lda #0
-
        !for r, 0, 11 { sta BO+r*320,x }
        inx
        dey
        bne -
        rts

; ---------- 64K MEMORY: a gep valodi memoriaja gordul vegig, elotte a szamlalo
        !zone mem
m_be    ldx #0                  ; a hocsuszas kodjanak helyere az oldalso mozgasok es a vege-focim
        dec $01
-       lda $d000,x
        sta csusz,x
        lda $d100,x
        sta csusz+$100,x
        lda $d000+VFH-$100,x
        sta csusz+VFH-$100,x
        inx
        bne -
        inc $01
        ldx #182
        lda #0
-       sta jm-1,x
        dex
        bne -
        sta mp
        sta mp+1
        sta ms
        sta i4
        ldx #4
-       sta szj,x
        dex
        bpl -
        ldx #<sz_mem
        ldy #>sz_mem
        lda #$d0
        jmp uj_f
mem     jsr memsor
; szamlalo: 38911-ig, var, aztan 65536
        ldx i4                  ; 0 szamol, 1 all, 2 tovabb, 3 kesz
        lda fk
        cmp .hat,x
        bcc +
        inc i4
        ldy #0
        lda .ck,x
        tax
        bmi .sk
-       lda .cel,x
        sta szj,y
        inx
        iny
        cpy #5
        bne -
        beq .sk
+       txa
        lsr
        bcs .sk
        beq *+4
        lda #5
        sta t3
-       ldx t3
        jsr .ad
        dec dt
        bne -
        beq .sk
.hat    !byte 96,124,196,255
.ck     !byte 0,255,5,255
.ad     ldy #4
        txa
        clc
        adc #4
        tax
        clc
-       lda szj,y
        adc .lep,x
        cmp #10
        bcc +
        sbc #10
+       sta szj,y
        dex
        dey
        bpl -
        rts
.sk     lda faa
        inc faa
        lda faa                  ; felvaltva: szamjegyek, szinek
        lsr
        bcs *+5
        jmp jegyek
; szinezes: a legfrissebb sor a legvilagosabb
        !for r, 0, 11 {
        !zone {
        lda ms
        sec
        sbc #r+1
        bcs *+4
        adc #12
        tax
        lda mem_k,x
        !if (r < 2) or (r > 8) {
        ldx #25
-       sta KO+r*40,x
        dex
        bpl -
        } else {
        sta .y+1
        eor szjsz
        sta .x+1
        ldx #25
-       lda jm+(r-2)*26,x
.x      and #0
.y      eor #0
        sta KO+r*40,x
        dex
        bpl -
        }
        }
        }
        rts
mem_k   !byte $d0,$d0,$50,$50,$50,$50,$b0,$50,$b0,$b0,$b0,$b0
.cel    !byte 3,8,9,1,1, 6,5,5,3,6
.lep    !byte 0,0,4,0,5, 0,0,3,7,0
; egy cellasor a memoriabol; a mutato a teljes 64 KB-ot bejarja
memsor  ldx ms
        lda bol,x
        sta .d+1
        lda boh,x
        sta .d+2
        dec $01                 ; $34: az I/O alatti RAM is
        ldy #0
-       lda (mp),y
.d      sta $ffff,y
        iny
        cpy #208
        bne -
        inc $01
        inc ms
        lda ms
        cmp #12
        bcc +
        lda #0
        sta ms
+       lda mp
        clc
        adc #<276
        sta mp
        lda mp+1
        adc #>276
        sta mp+1
        rts
; ot szamjegy, 4x7 cellas "pontokbol", a jm maszkba
jegyek  lda #$17
        sta szjsz
        lda fk
        cmp #196
        bcc +
        and #4
        beq +
        lda #$71
        sta szjsz
+       ldx #0
        lda #1
        sta t1
.j      stx t2
        lda szj,x
        asl
        asl
        asl
        sec
        sbc szj,x
        tay                     ; *7
        ldx t1
        !for r, 0, 6 {
        !zone {
        lda szamok+r,y
        !for c, 0, 3 {
        asl
        sta t4
        lda #0
        sbc #0
        eor #$ff
        sta jm+r*26+c,x
        lda t4
        }
        }
        }
        lda t1
        clc
        adc #5
        sta t1
        ldx t2
        inx
        cpx #5
        beq *+5
        jmp .j
        rts
szamok  !byte $60,$90,$90,$90,$90,$90,$60, $20,$60,$20,$20,$20,$20,$70, $60,$90,$10,$20,$40,$80,$f0, $e0,$10,$10,$60,$10,$10,$e0, $10,$30,$50,$90,$f0,$10,$10
        !byte $f0,$80,$e0,$10,$10,$90,$60, $60,$80,$80,$e0,$90,$90,$60, $f0,$10,$10,$20,$20,$40,$40, $60,$90,$90,$60,$90,$90,$60, $60,$90,$90,$70,$10,$10,$60

; ---------- 16 COLORS: plazma, cellankent ket szin, atloban felezve
        !zone szi
s_be    ldx #0
        txa
-       sta RA,x
        sta RB,x
        inx
        bne -
        lda #<sk_a              ; a teljes, vilagossag szerinti szinsor
        sta pa_a
        sta pa_b
        lda #>sk_a
        sta pa_a+1
        sta pa_b+1
        lda #0
        sta rk
        jsr mintaz
        ldx #<sz_szi
        ldy #>sz_szi
        lda #$70
        jmp uj_f
; haromszogminta a teljes kepmezore
mintaz  ldx #0
-       txa
        and #7
        tay
        lda .m,y
        !for r, 0, 11 { sta BO+r*320,x }
        inx
        cpx #208
        bne -
        rts
.m      !byte $80,$c0,$e0,$f0,$f8,$fc,$fe,$ff
szi     jsr nyit
        jsr hullam
        ldx #25
-       !for r, 0, 11 {
        lda px,x
        clc
        adc py+r
        adc pd+r,x
        tay
        lda RA,y
        sta KO+r*40,x
        }
        dex
        bmi *+5
        jmp -
        rts
; a szinsor lassan toltodik fel: a kep szintvonalakban nyilik ki
nyit    ldx #6
.n      lda rk
        clc
        adc #37
        sta rk
        pha
        lsr
        lsr
        lsr
        tay
        pla
        sty t2
        tay
        sty t1
        ldy t2
        lda (pa_az),y
        ldy t1
        sta RA,y
        ldy t2
        lda (pa_bz),y
        ldy t1
        sta RB,y
        dex
        bne .n
        rts
; a hullamok: oszlop, sor, atlo
hullam  inc pt1
        inc pt1
        dec pt2
        lda ido
        and #1
        beq *+4
        inc pt3
        lda pt1
        ldx #25
-       tay
        lda SIN,y
        sta px,x
        tya
        clc
        adc #7
        dex
        bpl -
        lda pt2
        ldx #11
-       tay
        lda SIN,y
        asl
        sta py,x
        tya
        clc
        adc #13
        dex
        bpl -
        lda pt3
        asl
        ldx #37
-       tay
        lda SIN,y
        clc
        adc ido                 ; az egesz szinsor lassan vegigfut
        sta pd,x
        tya
        clc
        adc #9
        dex
        bpl -
        rts
; 32 szinpar, vilagossag szerint oda-vissza: 0 6 9 11 2 4 8 14 12 5 10 3 15 7 13 1
sk_a    !byte $60,$96,$b9,$2b,$42,$84,$e8,$ce,$5c,$a5,$3a,$f3,$7f,$d7,$1d,$11
        !byte $d1,$7d,$f7,$3f,$a3,$5a,$c5,$ec,$8e,$48,$24,$b2,$9b,$69,$06,$00
; ejszakai hatter a fa ket oldalan
sk_b    !byte $60,$60,$60,$b0,$60,$e0,$60,$60,$b0,$60,$60,$40,$60,$60,$e0,$e0
        !byte $30,$e0,$60,$60,$b0,$60,$40,$60,$60,$b0,$60,$60,$60,$60,$b0,$60
; finale: a fa elottere vilagos, a hattere sotet
sk_c    !byte $50,$56,$d6,$d6,$36,$36,$e6,$36,$16,$16,$16,$34,$34,$a4,$a4,$a2
        !byte $72,$79,$79,$19,$19,$79,$79,$a9,$a2,$a2,$74,$74,$d4,$d6,$50,$50
sk_d    !byte $60,$e0,$e0,$30,$30,$10,$30,$e0,$40,$40,$a0,$a0,$70,$70,$10,$70
        !byte $a0,$20,$80,$80,$70,$d0,$d0,$50,$50,$b0,$50,$30,$30,$e0,$60,$60

; ---------- HI-RES GRAPHICS: terben forgo fenyo, 16 fazis, 25 kep/mp; ket oldalt csillagos, lelegzo ejszaka
        !zone fa
FC      = 7                     ; elso oszlop
fa_be   ldx #0
        txa
-       sta RA,x
        inx
        bne -
        sta rk
        sta faf
        sta i4
        lda #<sk_b
        sta pa_a
        lda #>sk_b
        sta pa_a+1
        jsr csill
        ldx #<sz_fa
        ldy #>sz_fa
        lda #$d0
        jmp uj_f
; ritka csillagok a ket oldalso mezoben
csill   lda #$1d
        sta t1
        ldx #0
.c      lda t1
        asl
        bcc *+4
        eor #$1d
        sta t1
        tay
        lda SIN,y
        and #7
        tay
        !for r, 0, 11 {
        lda .cs,y
        and t1
        cpx #56
        bcc +
        cpx #152
        bcs +
        lda #0
+       sta BO+r*320,x
        iny
        }
        inx
        cpx #208
        beq *+5
        jmp .c
        rts
.cs     !byte 0,0,0,8,0,0,64,0,0,0,2,0,0,0,0,16,0,0,0,0,0
fa      jsr falep
        lda i4                  ; fentrol lefele kap szint
        cmp #144
        bcs .o
        ldy #3
-       ldx i4
        lda fsz,x
        pha
        lda fa_h,x
        sta p1+1
        lda fa_l,x
        sta p1
        sty t1
        ldy #0
        pla
        sta (p1),y
        ldy t1
        inc i4
        dey
        bne -
.o      lda faa
        and #3
        bne *+5
        jmp hullam
        lsr
        bcs *+5
        jmp nyit
        beq *+5
        jmp fold
        ldx #6
-       !for r, 0, 5 {
        lda px,x
        clc
        adc py+r
        adc pd+r,x
        tay
        lda RA,y
        sta KO+r*40,x
        lda px+19,x
        clc
        adc py+r
        adc pd+19+r,x
        tay
        lda RA,y
        sta KO+19+r*40,x
        }
        dex
        bmi *+5
        jmp -
        rts
fold    ldx #6
-       !for r, 6, 11 {
        lda px,x
        clc
        adc py+r
        adc pd+r,x
        tay
        lda RA,y
        sta KO+r*40,x
        lda px+19,x
        clc
        adc py+r
        adc pd+19+r,x
        tay
        lda RA,y
        sta KO+19+r*40,x
        }
        dex
        bmi *+5
        jmp -
        rts
fa_l    !for i, 0, 143 { !byte <(KO + FC + (i / 12) * 40 + i % 12) }
fa_h    !for i, 0, 143 { !byte >(KO + FC + (i / 12) * 40 + i % 12) }
fsz     !bin "build/fa_szin.bin"
; egy fel kep masolasa; paros hivas: felso fel, paratlan: also
falep   inc faa
        lda faa
        lsr
        bcc *+5
        jmp .also
        inc faf
        lda faf
        and #15
        tax
        lda fc_l,x
        sta p3
        lda fc_h,x
        sta p3+1
        !for r, 0, 6 { +fsor r }
        rts
.also   lda faf
        and #15
        tax
        lda fc_l,x
        sta p3
        lda fc_h,x
        sta p3+1
        !for r, 7, 11 { +fsor r }
        rts
; a sorok hasznos cellai: a fa korvonala
fc_l    !for i, 0, 6 { !byte <($e000 + i * 1152) }
        !for i, 0, 8 { !byte <($a400 + i * 1152) }
fc_h    !for i, 0, 6 { !byte >($e000 + i * 1152) }
        !for i, 0, 8 { !byte >($a400 + i * 1152) }

; ---------- SPRITE ANIMATION: a havazas a fa kore csavarodik
        !zone hel
h_be    lda #1
        sta hm
        lda #0
        sta seb
        lda #3
        sta szs
        lda #60
        sta morf
        ldx #<sz_spr
        ldy #>sz_spr
        lda #$30
        jmp uj_f

; ---------- SOUND SYNTHESIS: a 3. szolam valodi jele a $d41b-bol
        !zone szk
k_be    lda #0
        sta hm
        lda #1
        sta seb
        lda #60
        sta morf
        lda #0
        ldx #51
-       sta sky,x
        dex
        bpl -
        lda #0
        sta sk0
        lda #52
        sta skn
        lda #0
        sta i4
        ldx #<sz_szk
        ldy #>sz_szk
        lda #$e0
        jmp uj_f
szk     jsr szkop
        lda i4                  ; soronkent szinesedik ki, kozeprol
        cmp #12
        bcs .r
        tax
        ldy .so,x
        lda kl+3,y
        clc
        adc #7
        sta p1
        lda kh+3,y
        sta p1+1
        lda .sz,y
        ldy #25
-       sta (p1),y
        dey
        bpl -
        inc i4
.r      rts
.so     !byte 5,6,4,7,3,8,2,9,1,10,0,11
.sz     !byte $20,$a0,$80,$70,$d0,$10,$10,$d0,$70,$80,$a0,$20
; sk0-tol skn oszlop (2 keppontonkent), 2 keppont vastag; az elozo pont torlese, uj minta, uj pont
szkop   ldx skn
        dex
.p      txa
        lsr
        clc
        adc sk0
        tay                     ; cellaoszlop
        lda o8l,y
        sta t1
        lda o8h,y
        sta t2
        ldy sky,x               ; regi pont
        lda ylo,y
        clc
        adc t1
        sta p1
        lda yhi,y
        adc t2
        sta p1+1
        txa
        and #1
        tay
        lda .m0,y
        sta t3
        ldy #0
        lda (p1),y
        and t3
        sta (p1),y
        iny
        lda (p1),y
        and t3
        sta (p1),y
        lda $d41c               ; burkolo | hullam
        and #$e0
        sta t4
        lda $d41b
        lsr
        lsr
        lsr
        ora t4
        tay
        lda SZT,y
        sta sky,x
        tay
        lda ylo,y
        clc
        adc t1
        sta p1
        lda yhi,y
        adc t2
        sta p1+1
        lda t3
        eor #$ff
        sta t3
        ldy #0
        lda (p1),y
        ora t3
        sta (p1),y
        iny
        lda (p1),y
        ora t3
        sta (p1),y
        dex
        bpl .p
        rts
.m0     !byte $0f,$f0
o8l     !for i, 0, 25 { !byte <(BO + i * 8) }
o8h     !for i, 0, 25 { !byte >(BO + i * 8) }
ylo     !for i, 0, 95 { !byte <((i / 8) * 320 + (i & 7)) }
yhi     !for i, 0, 95 { !byte >((i / 8) * 320 + (i & 7)) }

; ---------- CP/M OPTION: kinos csend
        !zone cpm
c_be    lda #0
        sta i2
        ldx #11
.s      lda kl+3,x
        clc
        adc #7
        sta p1
        lda kh+3,x
        sta p1+1
        lda #$50
        ldy #25
-       sta (p1),y
        dey
        bpl -
        dex
        bpl .s
        ldx #<sz_cpm
        ldy #>sz_cpm
        lda #$50
        jmp uj_f
cpm     ldx i2                  ; a sorok kesz kepek a $d700-as RAM-ban (tools/cpm.py)
        lda cp_t,x
        cmp fk
        bcs .kur
        ldy cp_x,x
        lda cp_y,x
        tax
        lda #0
        jsr hely
        ldx i2
        inc i2
        lda cp_l,x
        sta p2
        lda cp_h,x
        sta p2+1
        lda cp_n,x
        tay
        dec $01
-       dey
        lda (p2),y
        sta (p1),y
        tya
        bne -
        inc $01
        beq cpm
        bne cpm
.kur    ldy ku_x,x
        lda ku_a,x
        beq .kv                 ; nincs kurzor
        lda ku_y,x
        tax
        lda #0
        jsr hely
        ldx i2
        ldy #7
        lda ido
        and #8
        beq .ku0
-       lda (p1),y
        ora ku_a,x
        sta (p1),y
        dey
        bpl -
        ldy #15
-       lda (p1),y
        ora ku_b,x
        sta (p1),y
        dey
        cpy #8
        bcs -
.kv     rts
.ku0    lda ku_a,x
        eor #$ff
        sta p2
        lda ku_b,x
        eor #$ff
        sta p2+1
-       lda (p1),y
        and p2
        sta (p1),y
        dey
        bpl -
        ldy #15
-       lda (p1),y
        and p2+1
        sta (p1),y
        dey
        cpy #8
        bcs -
        rts

; ---------- finale: minden egyszerre
        !zone fin
v_be    lda beat                ; a hosszabb CP/M-csend utan a szamlalo visszaall
        sec
        sbc #KINOS
        sta beat
        lda ut
        sbc #KINOS
        sta ut
        ldx #0
        txa
-       sta RA,x
        sta RB,x
        inx
        bne -
        sta rk
        sta mp
        sta mp+1
        sta ms
        sta i5
        sta seb
        lda #<sk_d
        sta pa_a
        lda #>sk_d
        sta pa_a+1
        lda #<sk_c
        sta pa_b
        lda #>sk_c
        sta pa_b+1
        lda #20
        sta sk0
        lda #12
        sta skn
        ldx #23
        lda #40
-       sta sky,x
        dex
        bpl -
        lda #2
        sta hm
        lda #60
        sta morf
        lda #5
        sta szs
        ldx #<sz_64
        ldy #>sz_64
        lda #$10
        jmp uj_f
; a sorok egyenkent visszaternek a feliratban
fin     lda ut
        sec
        sbc #141
        lsr
        lsr
        lsr
        cmp i5
        beq fin0
        cmp #6
        bcs fin0
        sta i5
        asl
        tay
        ldx f6-2,y
        lda f6-1,y
        tay
        lda i5
        stx t1
        tax
        lda f6c-1,x
        ldx t1
        jsr uj_f
fin0    jsr falep
        ldx rs                  ; a sorok harmada
        inx
        cpx #6
        bcc *+4
        ldx #0
        stx rs
        lda .rl,x
        sta .rj+1
        lda .rh,x
        sta .rj+2
.rj     jmp $ffff
.rl     !byte <.r0,<.r1,<.r2,<.r3,<.r4,<.r5
.rh     !byte >.r0,>.r1,>.r2,>.r3,>.r4,>.r5
.r0     jsr hullam
        +sz3 0
        rts
.r1     jsr szkop
        +sz3 2
        rts
.r2     jsr memcsik
        +sz3 4
        rts
.r3     jsr nyit
        jsr nyit
        +sz3 6
        rts
.r4     jsr szkop
        +sz3 8
        rts
.r5     jsr memcsik
        +sz3 10
        rts
memcsik ldx ms                  ; 6 cella szeles memoriacsik
        lda bol,x
        sta .d+1
        lda boh,x
        sta .d+2
        dec $01
        ldy #47
-       lda (mp),y
.d      sta $ffff,y
        dey
        bpl -
        inc $01
        lda mp
        clc
        adc #48
        sta mp
        bcc *+4
        inc mp+1
        ldx ms
        inx
        cpx #12
        bcc *+4
        ldx #0
        stx ms
        rts
f6      !word sz_mem, sz_szi, sz_fa, sz_spr, sz_szk
f6c     !byte $d0,$70,$50,$30,$e0
; masodik fele: a pelyhek szethullanak, jon az arcedula
v2_be   lda #0
        sta hm
        sta ur
        lda #2
        sta seb
        lda #40
        sta morf
        ldx #<sz_aj
        ldy #>sz_aj
        lda #$70
        jmp uj_f
fin2    lda ut
        cmp #205
        bcc +
        lda sprm
        cmp #2
        beq ++
        lda #2
        sta sprm
        lda #20
        sta cey
        lda #0
        sta ceff
        sta lt
        sta lv
++      lda ut                  ; a vege-focim elott a cedula megfordul
        cmp #216
        bcc ++
        lda jel
        lsr
        bcc ++
        lda ceff
        cmp #7
        bcs ++
        inc ceff
++      jsr leng
+       jmp fin0
; rugos leereszkedes es ingas: cey (y eltolas), lk (kilenges)
CEDY    = 166                   ; nyugalmi magassag: a cedula alja a felirat folott all meg (tools/tablak.py-ban is)
leng    lda cey
        cmp #CEDY
        beq .in
        lda lt
        cmp #40
        bcs .ny
        tax
        lda .es,x
        sta cey
        inc lt
        rts
.ny     lda #CEDY
        sta cey
.in     inc lt
        lda lt                  ; csillapodo inga
        asl
        asl
        tay
        lda SIN,y
        lsr
        lsr
        sec
        sbc #8
        sta lk
        rts
.es     !src "build/rugo.inc"

; ---------- felirat a monitor also ket soraban: betunkent irodik, ketszeres magassaggal
        !zone fel
uj_f    stx fl
        sty fl+1
        sta fc
        lda #0
        sta fi
        rts
.r      rts
felir   lda kesz
        beq .r
        lda ut
        cmp #24
        bcc .r
        ldy fi
        cpy #29
        bcs .r
        cpy #26
        bcs .sz
        lda (fl),y
        pha
        ldx #12
        lda #0
        jsr hely
        pla
        ldy #0
        sty p2+1
        asl
        asl
        rol p2+1
        asl
        rol p2+1
        sta p2
        lda p2+1
        adc #>CH
        sta p2+1
        lda p1
        clc
        adc #<320
        sta p3
        lda p1+1
        adc #>320
        sta p3+1
        ldx #0
        ldy #0
.b      stx t1
        txa
        tay
        lda (p2),y
        pha
        ldy #0
        txa
        and #3
        asl
        tay
        pla
        cpx #4
        bcs .al
        sta (p1),y
        iny
        sta (p1),y
        bcc .bk
.al     sta (p3),y
        iny
        sta (p3),y
.bk     ldx t1
        inx
        cpx #8
        bne .b
        ldx fi
        lda #$10
        sta KO+12*40,x
        sta KO+13*40,x
.sz     lda fi
        sec
        sbc #3
        bcc +
        tax
        lda fc
        sta KO+12*40,x
        sta KO+13*40,x
+       inc fi
        rts

; ---------- a monitor fenye a kavan: a keret mindig a szomszed cella szinet kapja
        !zone feny
feny    lda kesz
        beq *+9
        inc fef
        lda fef
        lsr
        bcs *+3
        rts
        ldx #25
-       lda KO,x
        and #$f0
        sta KO-40,x
        lda KO+13*40,x
        and #$f0
        sta KO+14*40,x
        dex
        bpl -
        !for r, 0, 13 {
        lda KO+r*40
        and #$f0
        sta KO+r*40-1
        lda KO+r*40+25
        and #$f0
        sta KO+r*40+26
        }
        lda KO-1
        sta KO-41
        lda KO+26
        sta KO-14
        lda KO+13*40-1
        sta KO+14*40-1
        lda KO+13*40+26
        sta KO+14*40+26
.r      rts

        !src "src/veg.asm"
        !src "src/zene.asm"
        !src "build/zene_adat.asm"
        !src "build/kep2.inc"
; melyseg: meret es szin a szogbol
zs      !for i, 0, 63 { !byte S_PEHELY + 4 * (1 + (cos(i * 3.14159265 / 32) > .35)*1 - (cos(i * 3.14159265 / 32) < -.35)*1) }
zc      !for i, 0, 63 { !byte (cos(i * 3.14159265 / 32) > .35) * 1 + (cos(i * 3.14159265 / 32) < -.35) * 14 + ((cos(i * 3.14159265 / 32) <= .35) and (cos(i * 3.14159265 / 32) >= -.35)) * 3 }
bx      !for i, 0, 31 { !byte (i * 157 + 40) & 255 }
jpa     !for i, 0, 31 { !byte S_PEHELY + 4 * ((i * 7 % 5) > 1) + 4 * ((i * 7 % 5) > 3) }
jc0     !for i, 0, 31 { !byte 15 - 14 * ((i * 7 % 5) > 1) }
hokep   !bin "build/reteg.bin"
sz_mem  !scr "       64k memory         "
sz_szi  !scr "        16 colors         "
sz_fa   !scr "     hi-res graphics      "
sz_spr  !scr "     sprite animation     "
sz_szk  !scr "     sound synthesis      "
sz_cpm  !scr "       cp/m option        "
sz_64   !scr "      a commodore 64      "
sz_aj   !scr " the perfect holiday gift "
        !src "build/cpm.inc"
        !if kl - csusz != VFH { !error "VFH: ", kl - csusz }
F1VEG
; valtozok az indulokod helyen (a toltes utan az mar nem kell)
sxl     = be                    ; 2x32: x, kep, szin, felso bitek
spt     = sxl+64
spc     = spt+64
gd      = spc+64                  ; 2x32 (minden 4. hely)
jm      = gd+64                ; 7x26
pd      = jm+182                ; 38
sky     = pd+38                 ; 104
szjsz   = sky+104
sk0     = szjsz+1
skn     = sk0+1
cey     = skn+1
ceff    = cey+1
VVEG    = F1VEG
        !if ceff >= hely { !error "valtozok hosszuak" }
        !if VVEG > $3c00 { !error "elso fajl hosszu: ", VVEG }
