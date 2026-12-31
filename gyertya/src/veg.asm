; VEGZONA: $a000-$afff es $c000-$c7ff (futas kozben). Kialudt gyertya: valos idoben szamolt fustcsik, csillagok, izzo kanoc, tavoli csengok.
; Kozben toltodik a kovetkezo jelenet ($0810), a kep addig vegtelenul mozog.
* = $a000
        jmp indul
VKEP    = $c3f8
; --- nulla lap ($80-$bf)
vg      = $80                   ; racs eltolasa 0-20
vgf     = $81
vroll   = $82                   ; ennyi savot emelkedett a kamera
vseb    = $83                   ; emelkedes, 1/256 keppont/kocka
vido      = $a5
vfej    = $85                   ; a fust teteje (7 soros egysegben a kanoctol)
vfel    = $86                   ; rajzolas fele
vbuf    = $87                   ; rajzolt puffer 0/1
vkep    = $88                   ; latszo puffer
vr2     = $89                   ; rajzolashoz rogzitett emelkedes
vt2     = $8a
vsav      = $8b                   ; latszo sav gyurubeli helye
vy      = $8c
vi_     = $8d
z1      = $8e
z2      = $90
rph     = $92
rk1     = $93
rk2     = $94
rk3     = $95
rk4     = $96
vkt     = $97                   ; kockaszamlalo 16 bit
hz      = $99                   ; 1: a zene meg szol
hszur   = $9a
hsz2    = $9b
rkoz    = $a3
rn      = $9d
z3      = $9e
viz     = $a0                   ; az izzo kanoc y-ja
hut     = $a1
hkap    = $a2
rajzban = $9c
vmod    = $a4
vkmod   = $a6

        !zone veg
veg_be  sei                     ; a kep mar fekete; I/O latszik
        lda #0
        ldx #$27
-       sta $80,x
        dex
        bpl -
        tax
-       sta $c000,x
        sta $c100,x
        sta $c200,x
        sta $c300,x
        sta $c400,x
        sta $c500,x
        sta $c600,x
        sta $c700,x
        sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        ldx #NCS1+NCS2-1        ; csillagok es az izzo kanoc kepe
-       ldy csh,x
        lda csb,x
        cpx #NCS1
        bcs +
        sta $c200,y
        bcc ++
+       sta $c300,y
++      dex
        bpl -
        lda #14
        sta vg
        lda #146
        sta viz
        lda #1
        sta hz
        sta vkep
        lda #30
        sta hszur
        lda #<i_v
        sta $fffe
        lda #>i_v
        sta $ffff
        lda #251
        sta $d012
        lda #1
        sta $d019
        cli
        rts
i_v     pha
        txa
        pha
        tya
        pha
        lda $01
        pha
        lda #$35
        sta $01
        !if NTSC {              ; not the raster: the timer of the music
        lda $d019
        lsr
        bcs +
        lda $dc0d
        cli
        jsr music_play
        sei
        jmp vki
vhatod  !byte 6                 ; every sixth frame (6) stands still: 50 steps a second
+
        }
        lda #1
        sta $d019
.iv     jmp i_also
vki     pla
        sta $01
        pla
        tay
        pla
        tax
        pla
        rti
; 251: a kepmezo alatt
i_also  lda #$0b                ; DEN=0 a 48. sorban: nincs rossz sor, a sprite-savok valtasa mindig belefer
        sta $d011
        lda #0
        sta $d015
        sta $dd00
        sta $d01b
        sta $d01c
        sta $d017
        sta $d020
        sta $d021
        lda #2                  ; a halvany fustkod ketszeres szelessegu
        sta $d01d
        lda #$02
        sta $d018
        !if NTSC {
        dec vhatod
        bne +
        lda #6
        sta vhatod
        jmp .g5
+
        }
        lda vgf                 ; a kamera emelkedik
        clc
        adc vseb
        sta vgf
        bcc .g1
        inc viz
        inc vg
        lda vg
        cmp #21
        bcc .g1
        lda #0
        sta vg
        inc vroll
.g1     lda vfel                ; kesz a puffer: csere
        bne .g2
        lda vbuf
        sta vkep
        eor #1
        sta vbuf
        lda vroll
        sta vr2
        lda vmod                ; allandosult fust: 3 savonkent ismetlodik, eleg harom kepet rajzolni
        sta vkmod
        ldx #0
        lda vroll
        cmp #13
        bcc *+3
        inx
        stx vmod
        lda vido
        clc
        adc #2
        cmp #63
        bcc *+4
        sbc #63
        sta vido
        sta vt2
.g2     inc vkt
        bne *+4
        inc vkt+1
     lda vkt
        and #3
        bne .g4
        lda vfej
        cmp #250
        beq .g4
        inc vfej
.g4     lda vkt+1               ; kis szunet utan indul el a kamera
        bne .gy
        lda vkt
        cmp #70
        bcc .g5
.gy     lda vseb
        cmp #240
        beq .g5
        inc vseb
.g5     ; elso sav: B = -roll, gyuru = B mod 12
        lda vroll
-       cmp #12
        bcc +
        sbc #12
        bcs -
+       sta rn
        lda #12
        sec
        sbc rn
        cmp #12
        bcc +
        lda #0
+       sta vsav
        lda vg
        clc
        adc #29
        sta vy
        jsr v_ys
        jsr v_px
        ldy vsav
        lda (z3),y
        sta VKEP
        sta VKEP+1
        jsr v_cs
        lda #164+24-11
        sta $d000
        lda #164+24-22
        sta $d002
        lda #12
        sta $d027
        lda #11
        sta $d028
        ldx #4                  ; a csillagok egyenkent, fokozatosan gyulnak ki
.cs     lda vkt+1
        bne .cb
        lda vkt
        cmp cs_be,x
        bcs .cb
        lda #0
        beq .cc
.cb     sbc cs_be,x             ; (C=1)
        ldy vkt+1
        bne .cd
        cmp #24
        bcs .cd
        lda #11
        bne .cc
.cd     lda cs_sz,x
.cc     sta $d029,x
        dex
        bpl .cs
        ldx vkt+1
        beq +
        lda vkt                 ; hunyorgas
        lsr
        lsr
        lsr
        and #15
        tax
        cpx #5
        bcs +
        lda #1
        sta $d029,x
+       lda vkt+1               ; izzo kanoc: hul
        bne .nk
        lda vkt
        lsr
        lsr
        lsr
        tax
        lda izz,x
        sta $d02e
        beq .nk
        lda #164+24-12
        sta $d00e
        lda viz
        sta $d00f
        lda #12
        sta VKEP+7
        lda #$ff
        bne .en
.nk     lda #$7f
.en     sta $d015
        lda #<i_den
        sta .iv+1
        lda #>i_den
        sta .iv+2
        lda #43
        sta $d012
        lda #1                  ; ha a 251. sort varva ertuk el, a jelzes ujra all
        sta $d019
        !if NTSC {
        lda vhatod
        cmp #6
        bne +
        jmp vki
+       lda hz
        bne .rz
        } else {
        lda hz
        beq .hg
        jsr music_play
        jmp .rz
        }
.hg     jsr hang
.rz     cli                     ; a rajzolas hosszu: a savvaltok kozben is jonnek
        jsr rajzol
        sei
        jmp vki
cs_be   !byte 90,30,60,45,110
cs_sz   !byte 11,12,15,12,11
izz     !byte 7,7,10,10,10,8,10,8,8,8,2,8,2,2,2,9,2,9,9,9,9,9,0,0,0,0,0,0,0,0,0,0
i_den   lda vg                  ; a 0. sav a 29+vg. sorban indult; utana johet az 1. sav y-ja
        cmp #13
        bcs +
        lda vy
        jsr v_yb
+       lda #49
-       cmp $d012
        beq *+4
        bcs -
        lda #$1b
        sta $d011
        lda vg
        cmp #13
        bcc +
        lda #50
-       cmp $d012
        beq *+4
        bcs -
        lda vy
        jsr v_yb
+
        lda #<i_sav
        sta .iv+1
        lda #>i_sav
        sta .iv+2
        lda vy                  ; = a kovetkezo sav utolso elotti sora
        sec
        sbc #3
        sta $d012
        sec
        sbc #2
        cmp $d012
        beq i_sav
        bcc i_sav
        jmp vki
; savhatar: vy a kovetkezo sav y-ja; az elozo sav utolso soraban valtanak a mutatok
i_sav   inc vsav
        ldy vsav
        cpy #12
        bne +
        ldy #0
        sty vsav
+       lda (z3),y
        tax
        lda vy
-       cmp $d012
        beq *+4
        bcs -
        stx VKEP
        stx VKEP+1
        jsr v_cs
        lda vy
        clc
        adc #21
        bcs .ut
        cmp #250
        bcs .ut
        sta vy
        jsr v_yb
        lda vy
        sec
        sbc #3
        sta $d012
        lda #1                  ; ha a kozvetlen beugras kozben is jelzett
        sta $d019
        jmp vki
.ut     lda #<i_also
        sta .iv+1
        lda #>i_also
        sta .iv+2
        lda #251
        sta $d012
        lda #1
        sta $d019
        lda $d012
        cmp #248
        bcs +
        jmp vki
+
-       lda $d012               ; mar kesoi volna beallitani
        cmp #251
        bcc -
        jmp i_also
v_ys    jsr v_yb                ; elso sav, es vy = a masodik
        lda vy
        clc
        adc #21
        sta vy
        rts
v_yb    sta $d001
        sta $d003
        sta $d005
        sta $d007
        sta $d009
        sta $d00b
        sta $d00d
        rts
v_cs    ldy vsav
        !for c, 0, 4 {
        !if c = 0 { lda cs_x0,y } else if c = 1 { lda cs_x1,y } else if c = 2 { lda cs_x2,y } else if c = 3 { lda cs_x3,y } else { lda cs_x4,y }
        sta $d004+c*2
        !if c = 0 { lda cs_k0,y } else if c = 1 { lda cs_k1,y } else if c = 2 { lda cs_k2,y } else if c = 3 { lda cs_k3,y } else { lda cs_k4,y }
        sta VKEP+2+c
        }
        lda cs_d,y
        sta $d010
        rts
v_px    lda vkmod               ; a latszo puffer mutatotablaja
        asl
        ora vkep
        tax
        lda ptl,x
        sta z3
        lda #>pt0
        sta z3+1
        rts
ptl     !byte <pt0,<pt1,<pt2,<pt3
        !align 63,0
pt0     !byte 16,17,18,19,20,21,22,23,24,25,26,27
pt1     !byte 28,29,30,31,0,1,2,3,4,5,6,7
pt2     !byte 16,17,18,16,17,18,16,17,18,16,17,18
pt3     !byte 28,29,30,28,29,30,28,29,30,28,29,30
; fel puffer (6 sav) kirajzolasa
        !zone rajz
rajzol  lda rajzban             ; ha az elozo adag meg tart, kimarad
        beq +
        rts
+       inc rajzban
        lda vmod
        beq .teli
        lda #1
        sta rkoz
        lda #31
        sta rk2
        lda vfel
        jmp .gyuru
.teli   ldx vfel                ; harom adag: i = -1..2, 3..6, 7..10
        lda kezd,x
        sta vi_
        lda #4
        sta rkoz
.sav    lda vi_                 ; k = 4 + roll - i
        eor #$ff
        sec
        adc vr2
        clc
        adc #4
        sta rk1                 ; k (elojeles, de nagy k-nal levagjuk)
        lda vr2
        cmp #100
        bcs .nagy
        lda rk1
        bpl .van
        lda #255                ; a kanoc alatt: ures
        bne .tv
.nagy   lda #31
        bne .tv
.van    cmp #11
        bcc +
        lda #10
+       sta rk2
        asl
        adc rk2
.tv     sta rk2                 ; tavolsag: also harmad
        lda vi_                 ; gyuru: (i - roll) mod 12
        sec
        sbc vr2
        clc
        adc #240
-       cmp #12
        bcc .gyuru
        sbc #12
        bcs -
.gyuru  tax                     ; fazis: savonkent harmad hullam
        lda f3,x
        clc
        adc vt2
        cmp #63
        bcc *+4
        sbc #63
        sta rph
        txa
        ldx vbuf
        beq +
        clc
        adc #12
+       tax
        lda cel_h,x
        cmp .st+2
        beq +
        jsr atir
+       lda cel_l,x
        tax
        lda #62                 ; masodik, allo hullam
        sec
        sbc vt2
        clc
        adc #<fu_h2
        sta z2
        lda #>fu_h2
        adc #0
        sta z2+1
        ldy #2
        jsr hsz
        !for q, 0, 20 {
        !if q = 7 {
        ldy #1
        jsr hsz
        }
        !if q = 14 {
        ldy #0
        jsr hsz
        }
        ldy rph
        lda (z1),y
        clc
        adc (z2),y
        tay
        lda fu_p0,y
        !if q = 0 {
.st     sta $c400,x } else { sta $c400+q*3,x }
        lda fu_p1,y
        sta $c401+q*3,x
        lda fu_p2,y
        sta $c402+q*3,x
        inc rph
        }
.vk     inc vi_
        dec rkoz
        beq +
        jmp .sav
+       ldx vfel
        inx
        cpx #3
        bcc +
        ldx #0
+       stx vfel
        dec rajzban
        rts
        !if .vk - .st != 21*28-1 { !error "atir ", .vk - .st }
kezd    !byte 255,3,7
f3      !byte 0,21,42,0,21,42,0,21,42,0,21,42
; harmad: Y = 0 also, 2 felso; z1 = a hullam tablaja
hsz     lda rk2
        cmp #255
        beq .u
        sty rk4
        clc
        adc rk4
        cmp vfej
        bcs .u
        cmp #32
        bcc +
        lda #31
+       tay
        lda fu_tav,y
        tay
        lda fu_ol,y
        clc
        adc #<fu_h1
        sta z1
        lda fu_oh,y
        adc #>fu_h1
        sta z1+1
        rts
.u      lda #<fu_ur
        sta z1
        lda #>fu_ur
        sta z1+1
        rts
; a rajzolo 63 tarolasanak felso bajtja (soronkent 28 bajt, a 7. es 14. sor elott 5 bajt)
atir    !for q, 0, 20 { !for j, 0, 2 {
        sta .st+2+q*28+j*6+(q>=7)*5+(q>=14)*5
        } }
        rts
cel_l   !for i, 0, 11 { !byte (i&3)*64 }
        !for i, 0, 11 { !byte (i&3)*64 }
cel_h   !byte $c4,$c4,$c4,$c4,$c5,$c5,$c5,$c5,$c6,$c6,$c6,$c6
        !byte $c7,$c7,$c7,$c7,$c0,$c0,$c0,$c0,$c1,$c1,$c1,$c1

; --- hatterhang: szel a szuron at, egyre kozelebbi csengok
        !zone hang
hang_be !if NTSC {
        lda #$7f                ; no more music
        sta $dc0d
        lda $dc0d
        }
        ldx #$17
        lda #0
-       sta $d400,x
        dex
        bpl -
        lda #$1c-NTSC
        sta $d401
        lda #$b9
        sta $d405
        lda #$4a
        sta $d406
        lda #$81
        sta $d404
        sta $d417
        lda #$1f
        sta $d418
        lda #$66-NTSC*4         ; the clock is 3.8 % faster
        sta $d408
        lda #$f0-NTSC*9
        sta $d40f
        lda #$05
        sta $d40d
        sta $d414
        lda #0
        sta hkap
        lda #1
        sta hut
        rts
hang    lda vkt
        lsr
        lsr
        lsr
        and #63
        tay
        lda fu_h1+7*84,y
        and #31
        sta hsz2
        asl
        adc hsz2
        adc #6
        sta $d416
        lda #$14
        sta $d40b
        lda #$80
        sta $d412
        dec hut
        bne .hv
        lda #12
        sta hut
        lda vkt+1               ; kozeledik: egyre rovidebb felfutas = hangosabb
        cmp #5
        bcc +
        lda #4
+       asl
        tay
        lda kozel,y
        sta $d40c
        lda kozel+1,y
        sta $d413
        lda #$15
        sta $d40b
        lda #$81
        sta $d412
.hv     rts
kozel   !byte $a5,$a3, $85,$83, $65,$63, $55,$53, $45,$43

        !zone vegfo
; --- fociklus: kivarja a zene veget, betolti a kovetkezo jelenetet, atad
veg_fo  jsr veg_be
-       lda beat
        cmp #UTESEK
        bcc -
        lda vkt
.v1     cmp vkt
        beq .v1
        lda #0
        sta hz
        sei
        jsr hang_be
        cli
        !if LASSU {
        ldx #250
--      lda vkt
-       cmp vkt
        beq -
        dex
        bne --
        }
        !if KOV {
        !if SZEMET {            ; toltesproba: elobb $4000-$9fff tele szemettel, ahogy a varos toltene
        jsr link_load_next_comp
        }
        jsr link_load_next_comp
-       lda vkt+1               ; legalabb ennyi ideig latszik
        cmp #2
        bcc -
        sei
        lda #0
        sta $d404
        sta $d40b
        sta $d412
        ldx #$ff
        txs
        jmp $0810
        } else {
-       jmp -
        }
        !src "build/veg_adat.asm"
        !if * > $b000 { !error "vegzona ", * }
