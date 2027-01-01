; Karacsonyi demo, hoember jelenet. PAL C64. Belepes: $0810 (I=1), feher keppel. Kilepes: feher bitkep, jmp $0810.
; Elv: a test 120 sora kockankent ujrarajzolodik egy futasidoben generalt, kiteritett koddal (alak x eltolas -> kesz sor).
; A mozgast rugok adjak; a doles es a fordulas a magassaggal kesve er oda, ettol hajlik es csavarodik.
        !cpu 6510
        !src "build/kapcsolok.inc"
        !src "build/lakoB.inc"
KEP     = $4400
BM      = $6000
TAB     = $a000                 ; 40 lap: kesz sorok
HS      = $c800                 ; doles multja, 2x256
HR      = $ca00                 ; fordulas multja, 2x256
KULCS   = $cc00                 ; az elotunes sorrendje
BF      = $e000                 ; a bitkep masolata, majd a rajzolo kod
LV      = $9f                   ; fenylista a veremlapon: $01a0-tol lefele (x, sorszam)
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
ujsz    = $0f                   ; NTSC: 1: new colors of the lights at the next step
ido     = $10                   ; 16 bit
xr      = $12                   ; hely a mult-gyuruben
alak    = $13
sp      = $14                   ; doles: hely, sebesseg (8.8)
sv      = $16
rp      = $18                   ; fordulas
rv      = $1a
qp      = $1c                   ; rugalmas alak
qv      = $1e
stg     = $20
rtg     = $21
valt    = $22
ut      = $23                   ; aktualis utes
utu     = $24
fel     = $25                   ; hanyadik fenytol egnek (NF = egy sem)
lyz     = $26                   ; a fenyek y-tablaja
lp      = $28
aktiv   = $29                   ; 1: sprite-ok es test
gakt    = $2a                   ; hogolyo a levegoben
karp    = $2b
fh      = $2c
fhk     = $2d
kesik   = $2e
halv    = $2f                   ; az arc elotunese
gx      = $5b                   ; hogolyo: x/2 es y 8.8
gy      = $5d
gvx     = $5f
gvy     = $61
gido    = $63
gkep    = $64
gszin   = $65
ia      = $66
ix      = $67
iy      = $68
gyc     = $69                   ; ket gyerek: cel, jelen
gyj     = $6b
gyr     = $6d                   ; mit rajzol eppen: 0 semmi
kald    = $6e                   ; a kalap meg ennyi kockaig hull
szem    = $6f                   ; 0 csukva
pis     = $70
hof     = $71
ax      = $72                   ; kiszamolt helyek
bpt     = $74                   ; also resz ket fele
cpt     = $76
veg     = $78
mz      = $79
!if NTSC {
IVEC    = $7a                   ; the raster handler of the moment; $fffe points to nt_irq
hatod   = $7c                   ; 6: the frame in which the movement stands still (50 steps a second)
sbeat   = $7d                   ; beat and tick, counted by the main loop: one tick per step, whatever the timer does
sbeatc  = $7e
hojar   = $7f                   ; steps of the snow still to do
elokesz = $83                   ; 1: the next step has been calculated already (elo_sz)
all     = $80                   ; $40: a frame that stands still has begun, $80: and its last lights have been shown (irqa)
NTI     = $0100                 ; nt_irq: the bottom of the stack page is free
ZSEI    = 1
} else {
IVEC    = $fffe
}
        !src "src/zene_nl.asm"
!if NTSC = 0 {
sbeat   = beat
sbeatc  = beatc
}
        !src "build/konst.asm"
eli     = $84                   ; $84-$a1 eltolas-index, $a2-$bf keppont
elp     = $a2

* = $0810
        !zone be
be      ldx #$ff
        txs
        ldx #$7d
        lda #0
-       sta $02,x
        dex
        bpl -
        ldx #0                  ; hovihar a feher kepen, amig tolt: 1. bank, a kep meg $4000-en
        txa
-       sta $4000,x             ; $4040, $4080: a rozsaablak pelyhei, veluk kezdjuk
        inx
        bne -
        lda #48
        sta $4044
        sta $404d
        sta $4084
        sta $4087
        lda #120
        sta $4047
        sta $404a
        lda #0
        tax                     ; X = 0: a hocsomok ket kepe, $4000 es $40c0
-       ldy .csa,x
        lda .csa+1,x
        sta $4000,y
        ldy .csb,x
        lda .csb+1,x
        sta $40c0,y
        inx
        inx
        cpx #.cse-.csb
        bne -
        lda $d010               ; a pelyhek ott folytatjak, ahol az elozo jelenetben jartak
        sta t5
        ldx #7
-       txa
        and #1
        asl $84                 ; $84: melyik pelyhek jottek mar vissza hocsomokent a vegzonaban
        bcc *+4
        eor #2
        tay
        lda .kp,y
        sta KEP+$3f8,x
        txa
        asl
        tay
        lda $d001,y
        sta vh_y,x
        lda $d000,y
        asl t5
        ror
        sta vh_x,x
        lda #0
        rol
        sta vh_l,x
        dex
        bpl -
-       lda $d012               ; a bankvaltas a kep alatt
        cmp #251
        bcc -
        lda #2
        sta $dd00
        lda #$14-LEMEZ*4        ; a lemezen a hofal jelei: $4000 (rozsa/src/hofal.asm)
        sta $d018
        lda #<rt
        sta $fffa
        lda #>rt
        sta $fffb
        lda #<irq0
        sta $fffe
        lda #>irq0
        sta $ffff
        ldx #$18                ; a csengok (1. szolam) hadd csengjenek ki
-       lda .z-14,x
        sta $d400,x
        dex
        cpx #13
        bne -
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
        !if LEMEZ { jsr link_load_next_comp
        jsr $4206 }             ; a hofal elfogy
        jsr elo
        sei
        jsr music_init
        lda #15
        sta hangero
        lda #0
        sta ido
        sta ido+1
        lda #<irqa
        sta IVEC
        lda #>irqa
        sta IVEC+1
        lda #214
        sta $d012
        lda #2
        sta $dd00
        !if NTSC { jsr nt_ora }
        lda #$18
        sta $d018
        sta $d016
        lda #$3b
        sta $d011
        lda #0                  ; a bitkep meg tele van 11-gyel: feher marad
        sta $d021
        cli
        jsr elotun
        jsr epit
        jsr kezd
        jmp fo
.csa    !byte 1,$18, 3,$30, 4,$18, 6,$78, 9,$30, 14,$0c, 22,$60, 25,$f0, 28,$60, 32,$c0, 35,$c0, 36,$30, 47,$06, 50,$06, 52,$18, 55,$3c, 58,$18, 58,$18, 58,$18, 58,$18, 58,$18
.csb    !byte 0,$06, 3,$06, 5,$18, 8,$3c, 11,$18, 16,$0c, 18,$c0, 21,$c0, 32,$06, 33,$01, 34,$80, 36,$03, 37,$c0, 39,$01, 40,$80, 44,$c0, 46,$01, 47,$e0, 50,$c0, 54,$60, 57,$60
.cse
.kp     !byte 1,2,0,3
.z      !byte NTSC*$3a,$f0-NTSC*9,0,0,$80,$00,$82, 0,70,$b4,$2f
rt      rti
irq0    pha                     ; toltes alatt: gramofonsercegés
        !if NTSC {
        dec hatod
        bpl +
        lda #5
        sta hatod
        bne irq0v
+
        }
        inc ido
        lda ido
        asl
        asl
        adc ido
        eor $dc04
        and #7
        cmp #2
        lda #$80
        bcs *+4
        lda #$81
        sta $d412
        txa
        pha
        tya
        pha
        jsr vihar
        !if LEMEZ { jsr $4203 } ; a hofal is viharra valt
        pla
        tay
        pla
        tax
irq0v   lda #1
        sta $d019
        pla
        rti
vihar   lda vh_r                ; 64 kocka alatt ered fel a szel
        cmp #64
        bcs *+5
        inc vh_r
        ldx #7
.p      lda vh_r
        cmp #64
        bcs +
        lda vh_vy,x
        adc .ay,x
        sta vh_vy,x
        bcc *+5
        inc vh_vyh,x
        lda vh_vx,x
        clc
        adc .ax,x
        sta vh_vx,x
        bcc +
        inc vh_vxh,x
+       txa
        asl
        tay
        clc
        lda vh_yl,x
        adc vh_vy,x
        sta vh_yl,x
        lda vh_y,x
        adc vh_vyh,x
        sta vh_y,x
        sta $d001,y
        bcc +
        txa                     ; aki alul kiert, viharos csomokent ter vissza
        and #1
        beq *+4
        lda #3
        sta KEP+$3f8,x
        clc
+       lda vh_xl,x
        adc vh_vx,x
        sta vh_xl,x
        lda vh_x,x
        adc vh_vxh,x
        sta vh_x,x
        asl
        ora vh_l,x
        sta $d000,y
        rol t5
        dex
        bpl .p
        lda t5
        sta $d010
        stx $d015
        rts
.ay     !byte 8,12,4,16,8,12,4,8        ; vegsebesseg: 3,4,2,5,3,4,2,3 keppont/kocka
.ax     !byte 20,12,16,8,12,4,8,12      ; 5,3,4,2,3,1,2,3 x 2 keppont
vh_r    !byte 0
vh_x    !fill 8, 0
vh_y    !fill 8, 0
vh_l    !fill 8, 0
vh_xl   !fill 8, 0
vh_yl   !fill 8, 0
vh_vx   !fill 8, 0
vh_vxh  !fill 8, 0
vh_vy   !fill 8, 0
vh_vyh  !fill 8, 1

vk      lda jel                 ; varas a kovetkezo kockara
-       cmp jel
        beq -
        rts

; ---------- a sortablak kibontasa es a rajzolo kod
        !zone epit
epit    lda #>TBF               ; a forras felre: $e000
        sta p1+1
        lda #>BF
        sta p2+1
        ldy #0
        sty p1
        sty p2
        ldx #15
-       lda (p1),y
        sta (p2),y
        iny
        bne -
        inc p1+1
        inc p2+1
        dex
        bne -
        lda #<TAB
        sta p2
        lda #>TAB
        sta p2+1
        lda #0
        sta t1                  ; z
.z      lda #0
        sta t2                  ; oszlop
.o      ldy #0                  ; azonosito
.i      tya
        ldx t1
        cpx #2
        bcs .also
        lsr
        lsr
        and #3
        sec
        sbc #2
        jmp +
.also   lsr
        lsr
        and #1
        sec
        sbc #1
+       sta t3                  ; bajteltolas
        lda t2
        sec
        sbc t3
        cmp #10
        bcs .kint
        ldx t1
        cpx #2
        bcs .f2
        lsr                     ; oszlop*64 + tipus*4 + reszeltolas
        sta p3+1
        lda #0
        ror
        lsr p3+1
        ror
        sta p3
        tya
        lsr
        lsr
        and #$3c
        jmp .f3
.f2     lsr                     ; oszlop*128 + ...
        sta p3+1
        lda #0
        ror
        sta p3
        tya
        lsr
        and #$7c
.f3     ora p3
        sta p3
        tya
        and #3
        ora p3
        clc
        adc .tl,x
        sta p3
        lda p3+1
        adc .th,x
        sta p3+1
        ldx #0
        lda (p3,x)
        jmp .be
.kint   ldx t1
        lda .hb,x
.be     sta (p2),y
        iny
        bne .i
        inc p2+1
        inc t2
        lda t2
        cmp #10
        beq *+5
        jmp .o
        inc t1
        lda t1
        cmp #4
        beq *+5
        jmp .z
; --- a rajzolo kod: soronkent lda eli+j / ora ALAP+16y,x / tay / (lda TABn,y / sta bitkep) x oszlop
        lda #<BF
        sta p1
        sta p3
        lda #>BF
        sta p1+1
        lda #<ALAP
        sta p2
        lda #>ALAP
        sta p2+1
        lda #0
        sta t1                  ; sor
.s      lda t1
        cmp #FELSO
        bne +
        lda #$60
        jsr .ir
        lda p1
        sta bpt
        lda p1+1
        sta bpt+1
+       lda t1
        cmp #100
        bne +
        lda #$60
        jsr .ir
        lda p1
        sta cpt
        lda p1+1
        sta cpt+1
+       lda #$a5
        jsr .ir
        lda t1
        lsr
        lsr
        clc
        adc #eli
        jsr .ir
        lda #$1d
        jsr .ir
        lda p2
        jsr .ir
        lda p2+1
        jsr .ir
        lda #$a8
        jsr .ir
        lda p2
        clc
        adc #16
        sta p2
        bcc *+4
        inc p2+1
        ldx t1
        lda t1                  ; cel: bitkep + sor(40+y) + (15+oszlop)*8
        clc
        adc #40
        tay
        lda o_be,x
        asl
        asl
        asl
        adc #120
        adc sorlo,y
        sta p3
        lda sorhi,y
        adc #>BM
        sta p3+1
        lda t1                  ; lap: TAB + z*10 + oszlop
        and #1
        cpx #FELSO
        bcc *+4
        ora #2
        tay
        lda .tz,y
        clc
        adc o_be,x
        sta t2
        lda o_n,x
        sta t3
        beq .ks
.b      lda #$b9
        jsr .ir
        lda #0
        jsr .ir
        lda t2
        jsr .ir
        inc t2
        lda #$8d
        jsr .ir
        lda p3
        jsr .ir
        lda p3+1
        jsr .ir
        lda p3
        clc
        adc #8
        sta p3
        bcc *+4
        inc p3+1
        dec t3
        bne .b
.ks     inc t1
        lda t1
        cmp #120
        beq *+5
        jmp .s
        lda #$60
.ir     ldy #0
        sta (p1),y
        inc p1
        bne *+4
        inc p1+1
        rts
.tl     !byte <BF,<(BF+640),<(BF+1280),<(BF+2560)
.th     !byte >BF,>(BF+640),>(BF+1280),>(BF+2560)
.hb     !byte 0,0,HB0,HB1
.tz     !byte >TAB,(>TAB)+10,(>TAB)+20,(>TAB)+30

; ---------- a mozgas kezdete
        !zone kezd
kezd    !if NTSC = 0 {          ; still 0 since be
        lda #0
        sta sp
        sta sp+1
        sta qp
        sta szem
        }
        lda #5
        sta qp+1
        lda #NF
        sta fel
        lda #9
        sta $d025
        lda #2
        sta $d026
        lda #0
        sta gyj
        sta gyj+1
        sta $d017
        sta $d01d
        sta $d01b
        sta $d010
        ldx #7
-       sta $d000,x
        sta $d008,x
        dex
        bpl -
        lda beat
        sta utu
        lda ido
        jsr szamol
        jsr vk
        lda #$ff
        sta $d015
        lda #1
        sta aktiv
        !if NTSC {
        lda beat
        sta sbeat
        lda beatc
        sta sbeatc
        }
        lda #0
        sta jel
        rts

; ===================== fociklus =====================
        !zone fo
        !if NTSC {
; 50 steps in 60 frames. A step with everything needs more than a frame of 263 lines. So the body always comes first and in time,
; the snow is done in the sixth frame, which has no step, and before it.
fo      lda jel
        beq .ho
        lda $d011               ; a step must begin after the lights of the last picture (irq_vege), and early enough
        bmi .lep                ; for the body to be ready before the beam gets there
        lda $d012
        cmp #10
        bcc .lep
        cmp #214
        bcs .lep
        lda IVEC
        cmp #<irqa
        beq .lep
.ho     bit all                 ; no step in this frame: but the lights have used the sprites of the hat
        bpl +
        asl all
        jsr kalap
+       ldx hatod               ; first hatod, then jel: irq_vege changes both
        lda jel
        bne fo
        dex
        beq .hoe                ; the next frame has no step (and needs the hat as it is now)
        jsr elo_sz
        ldx hatod
        cpx #6
        bne fo                  ; this one has a step to come
        lda $d012
        cmp #HOK
        bcc .hoe
        cmp #195
        bcc fo
.hoe    lda hojar
        beq fo
        dec hojar
        jsr hoeses
        jmp fo
.lep    dec jel
        lda #0
        sta all
        jsr elo_sz
        dec elokesz
HOK     = 130                   ; the snow may start until this line
        } else {
fo      lda jel
        beq fo
        cmp #2
        bcc +
        inc kih
+       lda #0
        sta jel
        }
        lda veg
        beq +
        jmp feherit
+       !if NTSC { jsr szamol2 } else { jsr szamol }
        ldx alak
        jsr BF
        !if NTSC {
        jsr also
        } else {
        lda valt
        eor #1
        sta valt
        beq +
        jsr .b
        jmp ++
+       jsr .c
        }
++      jsr felir               ; felirat, hoeses, vagy a hangnemvaltas fenyei
        jsr gyerek
        !if MERES {
        lda $d011
        asl
        lda $d012
        ror
        sec
        sbc #107
        bcs +
        adc #156
+       sta $0711
        }
        jmp fo
!if NTSC {
also    ldx alak                ; the drawing code needs the shape in X
        lda valt
        eor #1
        sta valt
        beq .c
        }
.b      jmp (bpt)
.c      jmp (cpt)

        !if NTSC {
; what a step calculates (dance, spine: 36 lines) does not show, so it is done as soon as the last step has been drawn
elo_sz  lda elokesz
        ora all
        bne elo_ki
        inc elokesz
        jsr nt_ut
elore   jsr esemeny
        jsr fizika
        jmp gerinc
elo_ki  rts
        }
szamol  !if NTSC {
        jsr elore
szamol2 jsr lyz_be
        } else {
        jsr esemeny
        jsr fizika
        jsr gerinc
        }
        !if NTSC {
        jsr fenyek
        lda aktiv
        beq +
-       lda IVEC                ; until line 214 the last lights still use the sprites of the hat, and irqa must see
        cmp #<irqa              ; the ball before it moves
        beq -
+       jsr golyo
        } else {
        jsr golyo
        jsr fenyek
        }
        !if NTSC { jsr kalap }
        jmp fejek

; --- utesenkenti esemenyek
        !zone es
esemeny ldx sbeat
        dex
        stx ut
        cpx utu
        bne *+5
        jmp .nem
        stx utu
        lda e_sw,x
        sta stg
        lda e_ro,x
        clc
        adc rtg
        sta rtg
        lda e_fl,x
        lsr
        lsr
        lsr
        sta karp
        lda e_gy,x
        jsr .gy
        lda e_fl,x
        and #7
        tay
        lda .imp,y
        beq +
        sta qv+1
        lda #0
        sta qv
+       cpx #40                 ; tanc: minden labdobra rugozik egyet
        bcc .n
        cpx #120
        bcs .n
        cpy #0
        bne .n
        lda #$fe
        sta qv+1
        lda #$60
        sta qv
.n      cpx #34
        bne *+6
        lda #0
        sta kald
        cpx #32
        bne *+6
        lda #40
        sta kald
        cpx #36
        bne *+6
        lda #1
        sta szem
        !if NTSC {
        inc ujsz                ; the colors at the start of the step
        } else {
        jsr szinek
        ldx ut
        }
        cpx #124
        bne .ki
        lda #2
        sta gakt
        lda #0
        sta gx
        sta gy
        lda #54
        sta gx+1
        lda #188
        sta gy+1
        lda #0
        sta gido
.ki     rts
.bal    ldy #0
        beq +
.jobb   ldy #1
+       lda .x0,y
        sta gx+1
        lda .vl,y
        sta gvx
        lda .vh,y
        sta gvx+1
        lda #0
        sta gx
        sta gy
        sta gido
        lda #188
        sta gy+1
        lda #$f5                ; -10.45
        sta gvy+1
        lda #$8c
        sta gvy
        lda #1
        sta gakt
        rts
.nem    lda sbeatc               ; a kesleltetett nyolcad
        cmp #7
        beq .gz
        cmp #4                  ; hogolyok: 4 kockaval az utes elott indulnak, igy 44 kocka mulva pont utesre csapodnak be
        bne .ki
        cpx #20
        beq .bal
        cpx #26
        beq .bal
        cpx #23
        beq .jobb
        rts
.gz     lda e_gz,x
.gy     pha
        and #15
        sta gyc+1
        pla
        lsr
        lsr
        lsr
        lsr
        sta gyc
        rts
.imp    !byte 0,4,$fc,4,5,5,5,5
.x0     !byte 54,125
.vl     !byte <413,<(-413)
.vh     !byte >413,>(-413)

; a fuzer szinei: utesenkent korbelep, ritkan fehren felvillan
        !zone szi
!macro szinek {
szinek  lda ut
        and #3
        tay
        ldx #NF-1
-       lda .c,y
        sta lszin,x
        iny
        tya
        and #3
        tay
        dex
        bpl -
        rts
.c      !byte 10,7,13,14
}
        !if NTSC = 0 { +szinek }  ; NTSC: at $0400, there is no room here

; --- rugok. p += v, v += (cel-p)>>k, v -= v>>c
!macro asr .n { !for i, 1, .n {
        cmp #$80
        ror
        ror t1 } }
!macro rugo .p, .v, .cel, .felt, .k, .c {
        sec
        lda #.felt
        sbc .p
        sta t1
        lda .cel
        sbc .p+1
        +asr .k
        tay
        clc
        lda t1
        adc .v
        sta .v
        tya
        adc .v+1
        sta .v+1
        lda .v
        sta t1
        lda .v+1
        +asr .c
        tay
        sec
        lda .v
        sbc t1
        sta .v
        tya
        eor #$ff
        adc .v+1
        sta .v+1
        clc
        lda .p
        adc .v
        sta .p
        lda .p+1
        adc .v+1
        sta .p+1
}
        !zone fiz
!macro lyzk {
        lsr                     ; LYP + alak*64
        lsr
        clc
        adc #>LYP
        sta lyz+1
        lda alak
        ror
        ror
        ror
        and #$c0
        sta lyz
}
fizika  +rugo sp, sv, stg, 0, 5, 4
        +rugo rp, rv, rtg, 0, 5, 3
        +rugo qp, qv, .ny, $80, 3, 3
        inc xr
        ldx xr
        lda sp+1
        clc
        adc #16
        bpl *+4
        lda #0
        cmp #32
        bcc *+4
        lda #31
        sta HS,x
        sta HS+256,x
        lda rp+1
        and #63
        sta HR,x
        sta HR+256,x
        lda qp+1
        bpl *+4
        lda #0
        cmp #16
        bcc *+4
        lda #15
        sta alak
        !if NTSC = 0 { +lyzk }     ; NTSC: at the start of the step, the lights of the last picture still need the old one
        rts
.ny     !byte 5

gerinc  ldx xr
        +gerinc_m
        rts

; --- a fuzer elol levo fenyei a verem tetejere: x, sorszam
        !zone fny
fenyek  lda ut                  ; a 24-31. utesben alulrol felfele gyullad ki
        cmp #24
        bcc +
        lda fel
        beq +
        inc kesik
        lda kesik
        and #3
        bne +
        dec fel
+       lda fel                 ; belepes: fel*15
        asl
        asl
        asl
        asl
        sta t1
        lda fel
        lsr
        lsr
        lsr
        lsr
        sta t2
        lda t1
        sec
        sbc fel
        bcs *+4
        dec t2
        clc
        adc #<.f
        sta .j+1
        lda t2
        adc #>.f
        sta .j+2
        tsx
        stx .v+1
        ldx #LV+1
        txs
        ldx xr
.j      jmp .f
.f      +feny_m
        lda #NF                 ; vege
        pha
        pha
        pha
        pha
.v      ldx #0
        txs
        rts

; --- kalap, arc, sal, karok helye
        !zone fej
        !if NTSC {
kalap                           ; the hat by itself: needed in every frame
        } else {
fejek
        }
        ldy xr
        ldx alak
        lda y_kal,x
        sta t1
        lda ut
        cmp #32
        bcs +
        lda #0                  ; meg nincs kalap
        sta t1
+       ldx #0                  ; a doles sebessege billenti
        lda sv+1
        cmp #$ff
        bcc .bal
        beq .koz
        cmp #0
        beq .koz
        ldx #6
        bne .koz2
.bal    ldx #2
        bne .koz2
.koz    ldx #4
.koz2   lda kald
        beq .all
        dec kald
        asl                     ; hullik: 3 keppont/kocka, ringva
        adc kald
        sta t2
        lda t1
        sec
        sbc t2
        bcs *+4
        lda #0
        cmp #22
        bcs *+4
        lda #0
        sta t1
        lda kald
        and #31
        cmp #16
        bcc *+4
        eor #31
        ldx #0
        cmp #5
        bcc +
        ldx #4
        cmp #11
        bcc +
        ldx #8
+       clc
        adc #160-8
        bne .kx
.all    lda elp+J_KAL
        clc
        adc #160
.kx     sta $d006
        clc
        adc #24
        sta $d008
        lda t1
        sta $d007
        sta $d009
        txa
        clc
        adc #S_KALAP
        sta KEP+$3fb
        adc #1
        sta KEP+$3fc
        lda #8
        sta $d02a
        sta $d02b
        lda #%00111000
        sta $d01c
        !if NTSC {
        rts
fejek
        }
; arc es orr
        ldx HR+256-T_ARC,y
        lda arckt,x
        bpl +
        lda #S_URES             ; hatulrol
        sta vkep+2
        sta vkep+1
        bne .kar
+       tax
        clc
        adc #S_ORR
        sta vkep+1
        txa
        clc
        adc #S_ARC
        sta vkep+2
        lda szem
        beq .csuk
        lda ido                 ; pislogas
        cmp #6
        bcs +
.csuk   cpx #7
        bcc +
        cpx #10
        bcs +
        lda #S_CSUK
        sta vkep+2
+       lda elp+J_ARC
        clc
        adc #172
        pha
        adc orrxt,x
        sta vx+1
        pla
        clc
        adc arcxt,x
        sta vx+2
.kar    ldx alak
        lda y_orr,x
        sta vy+1
        lda y_arc,x
        sta vy+2
        lda y_sal,x
        sta vy+5
        lda y_kar,x
        sta vy+6
        sta vy+7
        adc #18                 ; eddig tart a sal es a kar kepe (C=0 vagy 1: mindegy)
        sta vy+3
        lda elp+J_SAL
        clc
        adc #172
        sta vx+5
        ldx HR+256-T_SAL,y
        lda salkt,x
        sta vkep+5
        ldx HR+256-T_KAR,y
        jsr .egy
        sta vkep+6
        lda karxt,x
        clc
        adc elp+J_KAR
        sta vx+6
        txa
        eor #32
        tax
        jsr .egy
        sta vkep+7
        lda karxt,x
        clc
        adc elp+J_KAR
        sta vx+7
        lda halv                ; elotunes a feherbol
        cmp #31
        bcs +
        inc halv
+       lsr
        lsr
        lsr
        tax
        lda .hf,x
        sta vszin+2
        lda .ho,x
        sta vszin+1
        lda .hk,x
        sta vszin+6
        sta vszin+7
        lda .hs,x
        sta vszin+5
        rts
.egy    lda karkt,x
        cmp #S_URES
        beq +
        ldy karp
        clc
        adc .h3,y
        ldy xr
+       rts
.h3     !byte 0,3,6,6
.hf     !byte 15,12,11,0
.ho     !byte 7,10,10,8
.hk     !byte 15,12,8,8
.hs     !byte 10,10,2,2

; --- hogolyo
        !zone gol
golyo   lda gakt
        bne +
        rts
+       cmp #2
        beq .kam
        cmp #3
        bcs .pukk
        inc gido
        clc
        lda gx
        adc gvx
        sta gx
        lda gx+1
        adc gvx+1
        sta gx+1
        clc
        lda gvy
        adc #122                ; nehezsegi ero
        sta gvy
        bcc *+4
        inc gvy+1
        clc
        lda gy
        adc gvy
        sta gy
        lda gy+1
        adc gvy+1
        sta gy+1
        lda #S_GOLYO+1
        sta gkep
        lda #1
        sta gszin
        lda gido
        cmp #44
        bcc .ki
        lda #3
        sta gakt
        lda #0
        sta gido
.ki     rts
.pukk   inc gido
        lda gido
        lsr
        lsr
        cmp #3
        bcs +
        adc #S_PUKK
        sta gkep
        rts
+       lda #0
        sta gakt
        rts
.kam    ldx gido                ; a kamera fele: no, kozepre tart
        inc gido
        lda gx+1
        clc
        adc .kx,x
        sta gx+1
        lda gy+1
        sec
        sbc .ky,x
        sta gy+1
        txa
        lsr
        lsr
        tax
        lda .kk,x
        sta gkep
        lda #1
        sta gszin
        cpx #4
        bcc .ki
        sta $d017
        sta $d01d
        cpx #7
        bcc .ki
        sta veg
        rts
.kk     !byte S_GOLYO+1,S_GOLYO+2,S_GOLYO+3,S_GOLYO+5,S_GOLYO+3,S_GOLYO+4,S_GOLYO+5,S_GOLYO+5
.kx     !for i, 0, 15 { !byte 1 }
        !byte $fa
        !for i, 17, 31 { !byte 1 }
.ky     !for i, 0, 15 { !byte 6 }
        !byte 11
        !for i, 17, 31 { !byte 0 }

; --- hoeses az eg fekete cellaiban: oszloponkent egy pehely, kockankent a fele lep
        !zone hoe
hoeses  lda hof
        eor #1
        sta hof
        tax
.c      lda ho_pl,x
        sta p1
        lda ho_ph,x
        sta p1+1
        ldy #0
        tya
        sta (p1),y
        lda ho_y,x
        clc
        adc ho_v,x
        cmp ho_al,x
        bcc +
        lda #0
+       sta ho_y,x
        tay
        clc
        lda ho_lo,x
        adc sorlo,y
        sta p1
        sta ho_pl,x
        lda ho_hi,x
        adc sorhi,y
        sta p1+1
        sta ho_ph,x
        tya
        lsr
        adc ho_f,x
        lsr
        lsr
        and #7
        tay
        lda .min,y
        ldy #0
        sta (p1),y
        inx
        inx
        cpx #NH
        bcc .c
        rts
.min    !byte $30,$30,$0c,$0c,$0c,$0c,$30,$30
ho_pl   !fill NH, <$03f0        ; elso torles: artalmatlan hely
ho_ph   !fill NH, >$03f0

; --- gyerekek: valtozaskor ket kocka alatt rajzolodnak at
        !zone gye
gyerek  lda gyr
        bne .foly
        ldx #1
-       lda gyc,x
        cmp gyj,x
        bne .uj
        dex
        bpl -
        rts
.uj     sta gyj,x
        asl
        asl
        asl
        asl
        asl
        sta mz
        inx
        stx gyr
        ldy #31
        bne .rajz
.foly   ldy #15
.rajz   sty t2                  ; y: cel, x: forras
        tya
        clc
        adc mz
        tax
        lda gyr
        lsr
        bcs .g0
!macro gyr .g {
.c      !for r, 0, 4 {
        lda GYF+.g*$500+r*256,x
        sta (.g=0)*GYC0+(.g=1)*GYC1+r*320,y
        }
        dex
        dey
        cpy #15
        beq .ki
        cpy #$ff
        bne .c
.ki
}
        +gyr 1
        jmp .v
.g0     +gyr 0
.v      cpy #15
        beq +
        lda #0
        sta gyr
+       rts

; ===================== zaras: a hogolyo szetkenodik a kameran =====================
        !zone feher
feherit lda #0
        sta gakt
        sta $d01d
        sta $d017
        sta fhk
        lda #S_URES
        sta gkep
        lda #$ff
        sta $d01b
        ldx #200                ; soronkent a folt bal es jobb szele (mc keppont)
-       lda #CX
        sta PL-1,x
        sta PR-1,x
        dex
        bne -
        lda #10
        sta fh                  ; sugar / 2
.lep    jsr vk
        ldx fhk                 ; lepesenkent minden masodik sor
        lda fh                  ; a folt eleri a kep szelet: a keretben is szetnyilik a feher
        cmp #52
        bne *+5
        jsr savbe
        txa
        and #1
        tax
.sor    txa                     ; w = sqrt((r-dy)(r+dy)) logaritmustablaval
        sec
        sbc #CY
        bcs *+6
        eor #$ff
        adc #1
        lsr
        sta t1
        lda fh
        sec
        sbc t1
        bcc .k
        beq .k
        tay
        lda LOGT,y
        sta t2
        lda fh
        clc
        adc t1
        bcs .k
        tay
        lda LOGT,y
        clc
        adc t2
        ror
        tay
        lda EXPT,y
        sta t3
        clc                     ; jobb szel
        adc ZAJ,x
        bcs +
        adc #CX-7
        bcs +
        cmp #160
        bcc *+4
+       lda #160
        cmp PR,x
        bcc +
        beq +
        ldy PR,x
        sta PR,x
        jsr folt
+       lda t3                  ; bal szel
        clc
        adc ZAJ+50,x
        bcs +
        sbc #7-1
        sta t4
        lda #CX
        sec
        sbc t4
        bcs *+4
+       lda #0
        cmp PL,x
        bcs .k
        tay
        lda PL,x
        pha
        tya
        sta PL,x
        pla
        jsr folt
.k      inx
        inx
        cpx #200
        bcc .sor
        inc fhk
        lda fh
        clc
        adc #6
        sta fh
        cmp #146
        bcs *+5
        jmp .lep
-       lda kny2
        cmp #SAVV
        bcc -
        jsr vk
        ldx #0
        lda #$ff
-       !for i, 0, 31 { sta BM+i*256,x }
        inx
        bne -
        ldx #0
-       lda #$11
        !for i, 0, 3 { sta KEP+i*256-(i=3)*24,x }
        lda #1
        !for i, 0, 3 { sta $d800+i*256-(i=3)*24,x }
        !for i, 0, (ZVEG-1-$4000)/256 {
        lda ZFORR+i*256,x
        sta $4000+i*256,x
        }
        inx
        bne -
        sta $d020
        lda #1
        sta $d020
        jmp $4000
; a keret: feher sav a 107. sortol +-kny2 sorig, haromlepcsos szelekkel; irqk utan a kocka munkaja: a zene
SAVV    = 181-NTSC*41           ; NTSC: the last line is 262
kny2    !byte 8                 ; a felso szel 9 soros: ennyi hely kell az also elott
savbe   sei
        lda #0
        sta $d015
irqt_be lda #<irqt
        sta IVEC
        lda #>irqt
        sta IVEC+1
        lda #107
        sec
        sbc kny2
        bcc *+6
        cmp #8
        bcs *+4
        lda #8
        sta $d012
        lda #$3b
        sta $d011
        lda #1
        sta $d019
        cli
        rts
savszel sta .so+1               ; negy szin, haromsoronkent
        ldx #3
        ldy $d012
.sl
.so     lda .fel,x
        sta $d020
        dex
        bmi .sv
        iny
        iny
        iny
-       tya                     ; pelyhek es kepsorolvasas mellett egy sor kimaradhat: nem egyenloseget varunk
        sec
        sbc $d012
        beq .sl
        bpl -
        bmi .sl
.sv     rts
.fel    !byte 1,15,12,11
.le     !byte 0,11,12,15
        !if >.fel != >(.le+3) { !error "a sav szinei laphataron" }
irqt    !if NTSC { lda ia }
        pha
        txa
        pha
        tya
        pha
        lda #<.fel
        jsr savszel
        lda #<irqk
        sta IVEC
        lda #>irqk
        sta IVEC+1
        lda #107
        clc
        adc kny2
        sta $d012
        lda #$3b
        bcc *+4
        lda #$bb
        sta $d011
        lda #1
        sta $d019
        bne .vi
irqk    !if NTSC { lda ia }
        pha
        txa
        pha
        tya
        pha
        lda kny2
        cmp #SAVV
        bcs +
        lda #<.le
        jsr savszel
        !if NTSC {
        jsr nt_lep
        bcc *+7
        jsr irqt_be
        bne .vi
        }
        lda kny2
        clc
        adc #4
        sta kny2
        cmp #SAVV
        bcs +
        !if NTSC = 0 { inc jel }
        jsr irqt_be
        jmp ++
+       lda #1                  ; kesz: a keret vegig feher, mar csak a zene kell
        sta $d020
        sta $d019
        lda #251
        sta $d012
        lda #$3b
        sta $d011
        !if NTSC { inc jel }
        !if NTSC = 0 {
        inc jel
++      inc ido
        bne *+4
        inc ido+1
        cli
        jsr music_play
        }
        !if NTSC {
++      }
.vi     pla
        tay
        pla
        tax
        pla
        rti
CX      = 76
CY      = 56
PL      = $0200
PR      = $0300
; az X. sor Y..A-1 keppontjai feherek
folt    sta .ve+1
        tya
        and #3
        sta .m1+1
        tya
        lsr
        lsr
        sta t1                  ; elso bajt
        sta t2
        lda #0
        sta p1+1
        lda t1
        asl
        asl
        asl
        rol p1+1
        clc
        adc sorlo,x
        sta p1
        lda p1+1
        adc sorhi,x
        adc #>BM
        sta p1+1
.ve     ldy #0
        dey
        tya
        and #3
        sta .m2+1
        tya
        lsr
        lsr
        sec
        sbc t1
        sta t1                  ; hany bajt meg
        tay
        lda p1                  ; a cellak 11-es szine feher
        sta p3
        lda p1+1
        sbc #>BM
        lsr
        ror p3
        lsr
        ror p3
        lsr
        ror p3
        ora #$d8
        sta p3+1
        lda #1
-       sta (p3),y
        dey
        bpl -
.m1     ldy #0
        lda .eleje,y
        ldy t1
        beq .ut
        ldy #0
        ora (p1),y
        sta (p1),y
-       lda p1
        clc
        adc #8
        sta p1
        bcc *+4
        inc p1+1
        dec t1
        beq .u2
        lda #$ff
        sta (p1),y
        bne -
.u2     lda #$ff
.ut
.m2     ldy #0
        and .vege,y
        ldy #0
        ora (p1),y
        sta (p1),y
        rts
.eleje  !byte $ff,$3f,$0f,$03
.vege   !byte $c0,$f0,$fc,$ff

; ===================== megszakitasok =====================
        !zone irq
!if NTSC {
MENTH   = 4
!macro ment { stx ix            ; nt_irq has saved A
        sty iy }
!macro vissza { jmp nt_vi }
} else {
MENTH   = 6
!macro ment { sta ia
        stx ix
        sty iy }
!macro vissza { ldy iy
        ldx ix
        lda ia
        rti }
}
; 214. sor: zene, a kep teteje (pelyhek a test savja folott)
irqa    +ment
        !if NTSC {
        lda aktiv               ; then irq_vege has counted the step already
        bne .akt
        jsr nt_lep
        bcs +
        jsr vihar
+       jmp .z
        } else {
        inc jel
        inc ido
        bne *+4
        inc ido+1
        lda aktiv
        bne *+8
        jsr vihar
        jmp .z
        }
.akt    !if NTSC { asl all }
        ldx #4
.p      ldy .sp,x
        !if NTSC {
        lda hatod
        cmp #6
        beq +
        }
        lda ido
        and .ses,x
        bne +
        inc p_y,x
        lda p_y,x
        cmp #74
        bcc +
        lda #28
        sta p_y,x
        lda p_x,x
        adc #22
        cmp #213
        bcc *+4
        sbc #66
        sta p_x,x
+       lda p_y,x
        pha
        lsr
        lsr
        lsr
        tay
        lda .sz-3,y
        sta t5
        ldy .sp,x
        lda t5
        sta $d027,y
        lda .kp,x
        sta KEP+$3f8,y
        tya
        asl
        tay
        pla
        sta $d001,y
        lda p_x,x
        sta $d000,y
        dex
        bpl .p
        ldx gakt                ; hogolyo: 0. sprite
        beq +
        lda gx
        asl
        lda gx+1
        rol
        sta $d000
        lda #0
        rol
        sta $d010
        lda gy+1
        sta $d001
        lda gkep
        sta KEP+$3f8
        lda gszin
        sta $d027
        bne ++
+       stx $d001
        stx $d010
++      lda #<irqb
        sta IVEC
        lda #>irqb
        sta IVEC+1
        lda #91
        sta $d012
.z      !if NTSC { jmp irq_ack } else {
        lda #1
        sta $d019
        jsr music_play
        +vissza
        }
t5      !byte 0
.sp     !byte 1,2,5,6,7
.ses    !byte 0,1,1,0,1
.kp     !byte S_PEHELY+1,S_PEHELY,S_PEHELY+2,S_PEHELY+1,S_PEHELY
.sz     !byte 1,1,15,15,12,11,11
p_y     !byte 30,41,52,60,70
p_x     !byte 150,200,170,186,160
; 91. sor: orr, arc, sal, karok
irqb    +ment
        !for i, 1, 7 { !if i != 3 & i != 4 {
        lda vy+i
        sta $d001+i*2
        lda vx+i
        sta $d000+i*2
        lda vkep+i
        sta KEP+$3f8+i
        lda vszin+i
        sta $d027+i
        } }
        ldx #LV
        stx lp
        ldy $0100,x
        cpy #NF
        bcs irq_vege
        lda #<par0
        sta IVEC
        lda #>par0
        sta IVEC+1
        lda (lyz),y
        sbc #ELO-1              ; C=0
        sta $d012
        !if NTSC { jmp irq_ack } else {
        lda #1
        sta $d019
        +vissza
        }
irq_vege
        !if NTSC { jsr nt_lep }
        lda #<irqa
        sta IVEC
        lda #>irqa
        sta IVEC+1
        lda #214
        sta $d012
irq_ack lda #1
        sta $d019
        +vissza
; fenyparok: a sprite-ok a felszabadulas sorrendjeben: 0 / 3,4 / 2,1 / 5,6 / 7,0 ...
!macro kovpar .kov, .var {            ; X = a kovetkezo par helye a listaban
        stx lp
        ldy $0100,x
        cpy #NF
        bcc .ok
        jmp irq_vege
.ok     lda (lyz),y
        sbc #ELO-1
        !if .var {              ; a sal es a kar sprite-jat csak a kepuk utan veszi el
        cmp vy+3
        bcs *+5
        lda vy+3
        }
        sta $d012
        ldx #1
        stx $d019
        clc                     ; ha mar ott tart, egybol folytatja
        sbc $d012
        bcs .kesobb
        jmp .kov+MENTH
.kesobb lda #<.kov
        sta IVEC
        lda #>.kov
        sta IVEC+1
        +vissza
}
!macro par .a, .b, .elso, .mc, .kov {
        +ment
        ldx lp
        ldy $0100,x             ; elobb a ket y: arra van a legkevesebb ido
        lda (lyz),y
        sta $d001+.a*2
        ldy $00fe,x
        !if .b = 0 {
        lda gakt
        bne +
        }
        lda (lyz),y             ; a lista vegen 255: nem latszik
        sta $d001+.b*2
        lda lszin,y
        sta $d027+.b
        lda $00ff,x
        sta $d000+.b*2
+       ldy $0100,x
        lda lszin,y
        sta $d027+.a
        lda $0101,x
        sta $d000+.a*2
        !if .elso {
        lda #S_EGO
        sta KEP+$3f8+.a
        sta KEP+$3f8+.b
        lda #.mc
        sta $d01c
        }
        txa
        sec
        sbc #4
        tax
        +kovpar .kov, .a = 2 & .elso
}
ELO     = 7
par0    +ment                   ; az elso feny egyedul: igy a sal es a karok kepe elobb veget er
        ldx lp
        lda gakt
        bne +
        ldy $0100,x
        lda (lyz),y
        sta $d001
        lda lszin,y
        sta $d027
        lda $0101,x
        sta $d000
        lda #S_EGO
        sta KEP+$3f8
+       dex
        dex
        +kovpar par1, 0
par1    +par 3, 4, 1, %00100000, par2
par2    +par 2, 1, 1, %00100000, par3
par3    +par 5, 6, 1, 0, par4
par4    +par 7, 0, 1, 0, par5
par5    +par 3, 4, 0, 0, par6
par6    +par 2, 1, 0, 0, par7
par7    +par 5, 6, 0, 0, par4
vx      !fill 8, 0
vy      !fill 8, 0
vkep    !fill 8, S_URES
vszin   !fill 8, 0
lszin   !fill NF+1, 7

        !src "src/zene.asm"
        !src "build/zene_adat.asm"
        !src "build/adat.asm"
        !src "build/tanc.asm"
ZFORR
        !bin "build/zona.bin"
H1VEG
        !if H1VEG > $3c00 { !error "H1 hosszu ", H1VEG }
* = $4800
        !bin "build/h2.bin"
; ---------- elotunes a feherbol: cellankent harom lepcso, kifele terjedo, szort front. 4 kocka = egy lepes
        !zone tun
elotun  lda #1
        sta fh
        sei                     ; kulon megszakitasok: a keret kozeprol kifele sotetedik
        lda #150
        sta $d012
        lda #<irqf
        sta IVEC
        lda #>irqf
        sta IVEC+1
        lda #1
        sta $d019
        cli
.cik    jsr vk
        lda fhk
        and #3
        tax
        jsr mutat
.c      lda fh
        sec
        sbc (p1),y
        cmp #8
        bcc .l
.k      lda p2
        clc
        adc #8
        sta p2
        sta p4
        bcc *+6
        inc p2+1
        inc p4+1
        iny
        cpy #250
        bne .c
        inc fhk
        lda fhk
        and #3
        bne .cik
        inc fh
        lda fh
        cmp #27                 ; a kep szele itt sotetul el
        bne +
        inc kny
+       cmp #42
        beq *+5
        jmp .cik
-       lda kny                 ; a keret is kesz
        cmp #KNYV
        bcc -
        jsr vk
        sei
        lda #0
        sta $d020
        lda #<irqa
        sta IVEC
        lda #>irqa
        sta IVEC+1
        lda #$3b
        sta $d011
        lda #214
        sta $d012
        lda #1
        sta $d019
        cli
        ldx #0                  ; a felirat kodja a KULCS helyere: $a000-$c7ff az epit-tol a kesz soroke
-       lda fel_t,x
        sta KULCS,x
        lda fel_t+$100,x
        sta KULCS+$100,x
        inx
        bne -
        rts
.l      sty t4                  ; 0-7: egyre kevesebb feher keppont
        tax
        lda .st,x
        sta t2
        txa
        asl
        asl
        asl
        adc #<maszk
        sta .mm+1
        lda #>maszk
        adc #0
        sta .mm+2
        lda (p3),y              ; kepernyo: ket szin, vilagositva
        pha
        lsr
        lsr
        lsr
        lsr
        ora t2
        tax
        lda .vil,x
        asl
        asl
        asl
        asl
        sta t3
        pla
        and #15
        ora t2
        tax
        lda .vil,x
        ora t3
.ks     sta KEP,y
.sd     lda SZD,y
        ora t2
        tax
        lda .vil,x
.kd     sta $d800,y
        ldy #7
-       lda (p4),y
.mm     ora maszk,y
        sta (p2),y
        dey
        bpl -
        ldy t4
        jmp .k
.st     !byte 0,0,16,16,16,32,32,32
; X = negyed: p1 kulcs, p2 bitkep, p4 a masolata, p3 szinek
mutat   lda .lo,x
        sta p1
        sta .ks+1
        sta .kd+1
        clc
        adc #<SZK
        sta p3
        lda .hi,x
        adc #>SZK
        sta p3+1
        clc
        lda .lo,x
        adc #<SZD
        sta .sd+1
        lda .hi,x
        adc #>SZD
        sta .sd+2
        lda .hi,x
        clc
        adc #>KULCS
        sta p1+1
        lda .hi,x
        adc #>KEP
        sta .ks+2
        lda .hi,x
        adc #$d8
        sta .kd+2
        lda .lo,x
        sta p2
        lda .hi,x
        asl p2
        rol
        asl p2
        rol
        asl p2
        rol
        pha
        adc #>BM
        sta p2+1
        pla
        clc
        adc #>BF
        sta p4+1
        lda p2
        sta p4
        ldy #0
        rts
.lo     !byte <0,<250,<500,<750
.hi     !byte >0,>250,>500,>750
.vil    !byte 15,1,15,1,15,1,15,1,15,10,1,15,1,1,1,1
        !byte 11,1,10,1,10,13,14,1,10,8,15,12,15,1,15,1
        !byte 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15

; a keret: fekete sav a kepernyo kozepetol (150. sor) +-kny sorig, negylepcsos szelekkel.
; irqf: a sav teteje, utana a zene (megszakithatoan); irqg: a sav alja, utana a pelyhek
kny     !byte 0
KNYV    = 150-NTSC*46           ; NTSC: the last line is 262
.fel    !byte 0,11,12,15
.le     !byte 1,15,12,11
irqf    !if NTSC { lda ia }
        pha
        txa
        pha
        tya
        pha
        lda kny
        beq .f0
        ldx #3
        ldy $d012
-       lda .fel,x
        sta $d020
        iny
        iny
        dex
        bmi +
        tya
        sec
        sbc $d012
        beq -
        bpl *-7
        bmi -
+       lda kny
        cmp #KNYV
        bcs .f0
        !if NTSC {
        ldx hatod
        dex
        beq .f0
        }
        adc #3
        sta kny
.f0     lda kny
        beq .f1
        cmp #KNYV
        bcs .f1                 ; kesz: a keret vegig fekete
        lda #150
        clc
        adc kny
        jmp .f2
.f1     lda #251
        clc
.f2     sta $d012
        lda #$3b
        bcc *+4
        lda #$bb
        sta $d011
        lda #<irqg
        sta IVEC
        lda #>irqg
        sta IVEC+1
        lda #1
        sta $d019
        !if NTSC {
        jsr nt_lep
        jmp .ki
        }
        inc jel
        inc ido
        bne *+4
        inc ido+1
        !if NTSC = 0 {
        cli
        jsr music_play
        }
        jmp .ki
irqg    !if NTSC { lda ia }
        pha
        txa
        pha
        tya
        pha
        lda kny
        beq .g0
        cmp #KNYV
        bcs .g0
        ldx #3
        ldy $d012
-       lda .le,x
        sta $d020
        iny
        iny
        dex
        bmi .g0
        tya
        sec
        sbc $d012
        beq -
        bpl *-7
        bmi -
.g0     lda #$3b
        sta $d011
        lda #150
        sec
        sbc kny
        cmp #8
        bcs *+4
        lda #8
        sta $d012
        lda #<irqf
        sta IVEC
        lda #>irqf
        sta IVEC+1
        lda #1
        sta $d019
        !if NTSC {
        lda hatod
        cmp #6
        beq .ki
        }
        jsr vihar
.ki     pla
        tay
        pla
        tax
        pla
        rti
        !if NTSC {
; interrupts come from the raster and from CIA 1 timer B: the music, 5 calls in 6 frames, evenly spaced
FAZ     = 1                     ; where in the cycle of six frames the music starts: chosen so that it seldom meets the drawing
nt_ora  lda $d012
        cmp #100
        bne nt_ora
        lda #FAZ
        sta hatod
        ldx #nt_v-nt_k-1
-       lda nt_k,x
        sta NTI,x
        dex
        bpl -
        stx hojar               ; (0 below)
        lda #1
        sta sbeat               ; for the first call in kezd
        inc hojar
        inx
        stx elokesz
        stx ujsz
        lda #<NTI
        sta $fffe
        lda #>NTI
        sta $ffff
        lda #<20513
        sta $dc06
        lda #>20513
        sta $dc07
        lda #$82
        sta $dc0d
        lda #$11
        sta $dc0f
        rts
nt_k    !pseudopc NTI {
nt_irq  sta ia
        lda $d019
        lsr
        bcc +
        jmp (IVEC)
+       lda ia
        pha
        txa
        pha
        tya
        pha
        lda $dc0d
        cli
        jsr music_play
        pla
        tay
        pla
        tax
        pla
        rti
nt_vi   ldy iy
        ldx ix
        lda ia
        rti
nt_ut   dec sbeatc              ; the main loop's own count of the beat
        bne +
        lda #UTEM
        sta sbeatc
        lda sbeat
        cmp #UTESEK
        beq +
        inc sbeat
+       rts
nt_lep  dec hatod               ; 50 steps in 60 frames; C = 1: the sixth frame
        bne +
        lda #6
        sta hatod
        lda #$40
        sta all
        sec
        rts
+       inc jel
        inc ido
        bne *+4
        inc ido+1
        clc
        rts
lyz_be  lda alak
        +lyzk
        lsr ujsz
        bcc +
        jmp szinek
+       rts
NTVEG
        !if * > $0170 { !error "nt ", * }
        }
nt_v
        }
; ---------- elokeszites a feher kep alatt
        !zone elo
elo     lda #>BM                ; bitkep biztonsagba
        sta p1+1
        lda #>BF
        sta p2+1
        ldy #0
        sty p1
        sty p2
        ldx #$1f
-       lda (p1),y
        sta (p2),y
        lda #$ff
        sta (p1),y
        iny
        bne -
        inc p1+1
        inc p2+1
        dex
        bne -
-       lda (p1),y              ; az utolso lap: $7f00-$7f3f
        sta (p2),y
        lda #$ff
        sta (p1),y
        iny
        cpy #$40
        bne -
        ldx #0
-       lda #$11
        sta KEP,x
        sta KEP+$100,x
        sta KEP+$200,x
        sta KEP+$2e8,x
        lda #1
        sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $dae8,x
        lda #0
        sta HR,x
        sta HR+$100,x
        lda #16
        sta HS,x
        sta HS+$100,x
        inx
        bne -
; az elotunes sorrendje: tavolsag a kep kozepetol + szoras
        lda #<KULCS
        sta p1
        lda #>KULCS
        sta p1+1
        lda #0
        sta t4
        lda #$5a
        sta t3
.k1     lda t4
        sec
        sbc #11
        bcs *+6
        eor #$ff
        adc #1
        sta t1
        ldy #0
.k2     tya
        sec
        sbc #20
        bcs *+6
        eor #$ff
        adc #1
        cmp t1
        bcs +
        lsr
        adc t1
        bne ++
+       sta t2
        lda t1
        lsr
        adc t2
++      sta t2
        lda t3
        asl
        bcc *+4
        eor #$1d
        sta t3
        and #3
        clc
        adc t2
        adc #1
        sta (p1),y
        iny
        cpy #40
        bne .k2
        lda p1
        clc
        adc #40
        sta p1
        bcc *+4
        inc p1+1
        inc t4
        lda t4
        cmp #25
        bne .k1
        ldx #0                  ; a hangnemvaltas programja a $0400-as lapokra
-       lda kap_t,x
        sta $0400,x
        lda kap_t+$100,x
        sta $0500,x
        lda kap_t+$200,x
        sta $0600,x
        lda kap_t+$300,x
        sta $0700,x
        inx
        bne -
        rts
; --- 104-120. utes: a haz es a lampa fenye utesenkent felvaltva, a fuzer nyolcadonkent lep. Amikor dolga van, a havazas egy kockat kihagy
        !zone kap
kap_t
        !pseudopc $0400 {
kapcs   ldy ut
        cpy #104
        bcc .ho
        cpy #121
        bcs .ho
.volt   cpy #0
        beq .fel
        sty .volt+1
        cpy #104
        beq kap_a
        cpy #120
        beq +
        jsr kap_a
+       jmp kap_b
.fel    lda sbeatc
        cmp #10
        bne .ho
        iny                     ; a nyolcadon a kovetkezo szinek, ket hellyel odebb
        iny
        ldx #NF-1
-       tya
        and #3
        tay
        lda .c,y
        sta lszin,x
        iny
        dex
        bpl -
        rts
.ho     !if NTSC {
        inc hojar               ; the main loop does it
        rts
        } else { jmp hoeses }
.c      !byte 1,7,13,10
        !src "build/kapcs.asm"
        !if NTSC { +szinek }
KAPVEG
        }
        !if KAPVEG > $0800 { !error "kapcs hosszu ", KAPVEG }

; --- felirat a hoba, a 44. utestol 4 kockankent egy betu; abban a kockaban a havazas all (tools/felirat.py)
        !zone felir
fel_t   !pseudopc KULCS {
felir   lda ut
        cmp #44
        bcc .ho
        lda ido
        and #3
        bne .ho
        ldx .hol
        cpx #HOSZUNET
        bne +
        lda ut                  ; a ket fel kozott szunet az 54. utesig
        cmp #54
        bcc .ho
+       ldy hf_f,x
        cpy #254
        beq .ho
        inc .hol
        cpy #255
        beq .ho
        txa                     ; 187-193. keppontsor, az 1. oszloptol
        asl
        asl
        rol .t
        asl
        rol .t
        sta p1
        lda .t
        and #3
        sta .t
        lda p1
        clc
        adc #<(BM+23*320+8+3)
        sta p1
        lda .t
        adc #>(BM+23*320+8+3)
        sta p1+1
        lda p1
        clc
        adc #<(320-8)
        sta p2
        lda p1+1
        adc #>(320-8)
        sta p2+1
        tya
        tax
        ldy #0
-       lda hf_b,x
        and (p1),y
        sta (p1),y
        inx
        iny
        cpy #5
        bne -
-       lda hf_b,x
        and (p2),y
        sta (p2),y
        inx
        iny
        cpy #7
        bne -
        rts
.ho     jmp kapcs
.hol    !byte 0
.t      !byte 0
        !src "build/felirat.inc"
        !if * > KULCS+$200 { !error "felirat hosszu ", * }
        }

        !if * > $c000 { !error "H2 hosszu ", * }
