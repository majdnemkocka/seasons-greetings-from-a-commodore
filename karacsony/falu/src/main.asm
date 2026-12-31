; Havas falu, 5. valtozat: a jelenet a fenyrol szol. PAL C64, bovites nelkul. Fordito: ACME.
;
; Egyetlen rajz van, a ket VIC-bankban (A: $4000, B: $c000) azonos bitmappel es azonos szinekkel:
; egyetlen cella szine sem valtakozik kockankent (a szinparok emulatorban, 60 Hz-es kijelzon vibraltak).
; A hopelyheket mindig az eppen nem lathato bankba rajzoljuk (kettos puffer).
; $8000: szinterkepek (A/B), $8800: ablakarnyek, fust-sprite-ok, kis animaciok.

!cpu 6510
!source "../build/gep.asm"
!source "build/tables_const.asm"
SCR_A   = $6000
SCR_B   = $6400
SNOW    = $6800
PTR0    = (SNOW - $4000) / 64
ROW0    = 15                    ; az elso ho-sor Y-ja; a kep a 16. soron kezdodik
D018_A  = $80
D018_B  = $90
SMOKE_X1 = 53                   ; bal oldali kemeny
SMOKE_Y1 = 42
SMOKE_X2 = 0                    ; masodik fust most nincs
SMOKE_Y2 = 60

p       = $02                   ; munka-mutato
rowk    = $04
ready   = $05
seed    = $06
lag     = $07
songlo  = $08
songhi  = $09
evend   = $0a                   ; a forgatokonyv vegen jarunk
jobi    = $0b                   ; legutobb atrajzolt kis animacio
shpos   = $0c                   ; arnyek helye, $80: all
shdir   = $17
kidact  = $0d                   ; 1: a gyerek az egesz falut lekapcsolja
curt    = $0e
cola    = $0f
colb    = $16
step    = $5b
bark    = $5e                   ; a szinatmenet savja
q0      = $60
q1      = $62
q2      = $64
q3      = $66
evp     = $68                   ; kovetkezo esemeny
evtl    = $6a                   ; az utolso esemeny kockaja
evth    = $6b
fidx    = $6c
msk     = $70
grp     = $71
kidgo   = $72                   ; 1: a gyerek mar meghuzta a zsinort
lidx    = $6d                   ; innen folytatjuk a szinezest
lleft   = $6e
budget  = $6f
rndb    = $9f                   ; kepenkent friss veletlen a CIA szamlalobol
cend    = $5c
bank    = $18                   ; ezt a bankot rajzoljuk (0: A, 1: B)
frame   = $19
flip    = $1a                   ; 1: a rajzolt bank kesz, mutathato
cellp   = $4b                   ; 2 bajt: a kovetkezo atszinezendo cella
cellcnt = $4d
cellofs = $4e
irqjmp  = $f0
smoketm = $11
ptr7a   = $12
ptr7b   = $13
tmp     = $14
raw     = $15
v_ptr   = $20                   ; 3 x 2 bajt

!src "../hid/build/lakoB.inc"
* = $0801
        !fill 15, 0
* = $0810
; Az atvezeto (hid.asm) inditja harom lepesben, igy a hoeses egy kockara sem szakad meg:
; 1. nulla lap; ezutan o ulteti at a pelyheket  2. az elso kocka a rejtett B bankba  3. kepvaltas, kep vegen
FALU_be1 lda #0
        sta lag
        sta ready
        jsr setup
        lda #$4c
        sta irqjmp
        lda #<irq_row
        sta irqjmp+1
        lda #>irq_row
        sta irqjmp+2
        rts
FALU_be2 dec $01
        jsr near_1
        jsr mid_1
        jsr far_1               ; a tavoliak negyedelve rajzolodnak: itt mind a negy kell
        inc frame
        inc frame
        jsr far_1
        inc $01
        rts
FALU_be3 lda #0                 ; a B bank latszik
        sta $dd00
        lda #D018_A
        sta $d018
        jsr setupr
        lda #irqjmp
        sta $fffe
        lda #0
        sta $ffff
        sta bank                ; kovetkezik az A
        lda #<nmi
        sta $fffa
        lda #>nmi
        sta $fffb
        !if NTSC {              ; the first row is already behind the beam (it is above the visible picture)
        lda #ROW0+15
        } else {
        lda #ROW0
        }
        sta $d012
        lda #$3b
        sta $d011
        lda #1
        sta $d01a
        sta $d019
        dec $01                 ; a foprogram I/O nelkul fut: a B bank bitmapje az I/O alatt van
        cli
        ldx #48                 ; az atvezeto pelyheinek kepei az A bankban: soronkent egy bajt
        lda #0
-       !for .i, 0, 20 { sta $7941+.i*64,x }
        dex
        dex
        dex
        bpl -
        ldx #0                  ; az A bank masodik szinterkepe
-       !for .i, 0, 3 {
        lda MAPS+.i*250,x
        sta SCR_B+.i*250,x
        }
        inx
        cpx #250
        bne -
        inc frame
        inc frame
        inc frame
        jsr far_0
        dec frame
        dec frame
        dec frame
; --- foprogram: kepenkent egyszer -----------------------------------------
main    lda vegm
        beq +
        jmp vegprg
+       lda ready
        beq main
        !if NTSC {
        lda flip                ; the last picture is not shown yet
        bne main
        }
        jsr kocka
        jmp main
kocka   lda ready
        !if NTSC {              ; ready: pictures owed. What is late is made up in the sixth frame.
        beq ++
        ldx vegm
        bne +
        cmp #3
        bcc ++
        inc lag
+       lda #1
++      sec
        sbc #1
        bcs +
        lda #0
+
        } else {
        cmp #2
        bcc +
        inc lag                 ; kimaradt kep (csak ellenorzeshez)
+       lda #0
        }
        sta ready
t_start inc frame
        lda bank
        bne .b1
        jsr near_0
        jsr mid_0
        jsr far_0
        jmp +
.b1     jsr near_1
        jsr mid_1
        jsr far_1
+       lda #1
        sta flip
        jsr surit
t_events lda vegs
        bne +
        jsr events
        jsr lights
        jmp ++
+       jsr elsotet
++      jsr szegely
t_shadow jsr shadow
t_anims jsr anims
t_end   lda vegz
        beq +
        jmp ZARO+3
+       rts
nmi     rti
        !src "src/veg.asm"

setupr
        ldx #6
        lda #1
-       sta $d027,x
        dex
        bpl -
        lda #12
        sta $d02e
        ldx #0                  ; X: 24 + 48*n
        ldy #0
        lda #24
-       sta $d000,x
        clc
        adc #48
        bcc +
        ldy #1
+       inx
        inx
        cpx #14
        bne -
        lda #%01100000          ; 5. es 6. sprite: X >= 256
        sta $d010
        lda #$7f
        sta $d01d
        lda #0
        sta $d01b
        sta $d01c
        jsr row0_setup
        !if NTSC { sta rowk }
        lda #$ff
        sta $d015
        rts
setup   lda #0
        sta frame
        sta flip
        sta jobi
        sta fidx
        sta kidgo
        sta lidx
        jsr score_init
        sta songlo
        sta songhi
        lda #$80
        sta shpos
        lda #1
        sta bank
        jmp music_init

; 0. lepes: pelyhek veletlen helyen; csak a seed es az rndb nulla lapos, az atvezeto kozben is futhat
FALU_be0 lda #$a5
        sta seed
        lda #0                  ; az also szegely meg fekete
        ldx #2*NBAR-1
-       sta bar_col,x
        dex
        bpl -
        rts
; Az atvezeto annyi pelyhet ad at, amennyi nala latszik (n_tol, m_tol: az utolso elo pehely; fg_end: a tavoliak vege).
; A tobbi egyenkent, felulrol erkezik.
surit   dec kapuk
        bne .kr
        lda #16
        sta kapuk
        ldx n_tol
        cpx #NSIZE-6
        bcs +
        txa
        adc #6
        sta n_tol
        tax
        jmp near_new
+       ldx m_tol
        cpx #MSIZE-6
        bcs +
        txa
        adc #6
        sta m_tol
        tax
        jmp mid_new
+       jmp suritt
.kr     rts

rnd     lda seed                ; 8 bites LFSR a CIA2 szamlaloval keverve
        asl
        bcc +
        eor #$1d
+       sta seed
        eor rndb
        rts

        !fill $0eab - *, 0      ; az also keret idozitese a lapon beluli helyzetre erzekeny: innen minden maradjon a helyen
row0_setup                      ; a kovetkezo kep 0. sora
        ldx #6
        lda #PTR0+6
-       sta SCR_A+$3f8,x
        sta SCR_A+$83f8,x
        sec
        sbc #1
        dex
        bpl -
        lda #$7d
        sta ptr7a
        lda #$7e                ; ures
        sta ptr7b
        lda ptr7a
        sta SCR_A+$3ff
        sta SCR_A+$83ff
        lda #SMOKE_X1
        sta $d00e
        lda #SMOKE_Y1
        sta $d00f
        lda #0
        sta $d017
        lda #8                  ; 40 oszlop, gorgetes nelkul
        sta $d016
        lda #ROW0
        jsr set_y
        lda #0
        !if NTSC = 0 { sta rowk }
        rts
set_y   sta $d001
        sta $d003
        sta $d005
        sta $d007
        sta $d009
        sta $d00b
        sta $d00d
        rts

; --- sorvalto megszakitas: a ROW0+21*k soron, a sor utolso rasztersoran ----
irq_row inc $01                 ; I/O be
        pha
        txa
        pha
        tya
        pha
        ldx rowk
        lda row_d018,x
        sta $d018               ; mind a 8 mutato egyszerre valt
        cpx #3                  ; a felso fust kesz: athelyezzuk a masik kemenyhez
        bne +
        lda #SMOKE_X2
        sta $d00e
        lda #0
        sta $d017
        lda #SMOKE_Y2
        sta $d00f
+       txa                     ; a kovetkezo sor mutatoi a rejtett kepernyore
        lsr
        lda row_ptr,x
        bcc .toB
        clc
        !for .i, 0, 6 {
        sta SCR_A+$3f8+.i
        sta SCR_A+$83f8+.i
        !if .i < 6 { adc #1 }
        }
        ldy row_smoke,x
        lda ptr7a,y
        sta SCR_A+$3ff
        sta SCR_A+$83ff
        jmp .ptrok
.toB    !for .i, 0, 6 {
        sta SCR_B+$3f8+.i
        sta SCR_B+$83f8+.i
        !if .i < 6 { adc #1 }
        }
        ldy row_smoke,x
        lda ptr7a,y
        sta SCR_B+$3ff
        sta SCR_B+$83ff
.ptrok  lda row_nexty,x
        jsr set_y
       lda row_nexty,x
        sta $d012
        inc rowk
        cpx #10                 ; a kovetkezo mar a kepszel
        bne +
        lda #246
        sta $d012
        lda #<irq_border
        sta irqjmp+1
        lda #>irq_border
        sta irqjmp+2
+
        lda #1
        sta $d019
        !if NTSC {              ; the music: 5 calls in 6 frames, each 2 or 3 rows further down, so that they are 20 ms apart
        txa
        ldy hatod
        cmp zsor-1,y
        bne +
        lda vegm
        bne +
        lda $01                 ; the next row may interrupt the music
        pha
        lda #$35
        sta $01
        cli                     ; stays so: the end of the music must not delay the next row
        ldx #24                 ; then the next row does not come between the two halves of a pitch
-       dex
        bne -
        jsr music_play
        pla
        sta $01
+
        }
        pla
        tay
        pla
        tax
        pla
        dec $01
        rti
!if NTSC { zsor !byte 10,7,5,2,0,255 }
; A sprite-ok miatti ingadozas kiegyenlitese a CIA idozitovel (HIST: meres).
!macro sync .base, .id {
        lda #.base
        sec
        sbc $dc04
        !ifdef HIST { !if HIST = .id {
        tay
        pha
        lda #1
        sta $0200,y
        pla
        } }
        and #7
        sta .j+1
.j      bpl *+2                 ; nagyobb ugras, kisebb kesleltetes
        !byte $c9,$c9,$c9,$c9,$c9,$c9,$c5,$ea
}

; --- also kepszel: megnyitas, szinatmenet, utolso ho-sor, zene -------------
irq_border
        inc $01
        pha
        txa
        pha
        tya
        pha
        lda #D018_B             ; 11. ho-sor
        sta $d018
bgcol   lda #0                  ; a szegelyben a hatterszin a ho folytatasa
        sta $d021
        lda #249
-       cmp $d012
        bne -
        +sync SLIDE1, 1
        lda #$33                ; RSEL=0: a keret nem zarul le
        ldx #$93-NTSC*$80       ; bitmap ki, a kovetkezo raszterszam 256 folotti: a szegelyben a $d021 latszik
        sta $d011
        ldy #WAIT1
-       dey
        bne -
        !if PAD1 >= 1 { nop }
        !if PAD1 >= 2 { nop }
        stx $d011
        !if NTSC {              ; 263 lines: this row is the last one, the next is row 0
        jsr row0_setup
        } else {
        clc                     ; az utolso (12.) sor mutatoi es helye
        lda #PTR0+84
        !for .i, 0, 6 {
        sta SCR_A+$3f8+.i
        sta SCR_A+$83f8+.i
        !if .i < 6 { adc #1 }
        }
        lda ptr7b
        sta SCR_A+$3ff
        sta SCR_A+$83ff
        lda #<(ROW0+252)
        jsr set_y
        }
        lda #0
        sta bark
        lda bar_line            ; a szinatmenet savjait kulon megszakitasok valtjak
        sta $d012
        lda #<irq_bar
        sta irqjmp+1
        lda #1
        sta $d019
        lda #>irq_bar
        sta irqjmp+2
        pla
        tay
        pla
        tax
        pla
        dec $01
        rti
; --- also szegely: savonkent egy rovid megszakitas -------------------------
irq_bar inc $01
        pha
        txa
        pha
        ldx bark
        lda bar_d018,x
        sta $d018
.bar    lda bar_col,x
        nop                     ; a valtas a jobb oldali keret ala essen
        nop
        nop
        sta $d021
        inc bark
        lda bar_line+1,x
        sta $d012
        lda #1
        sta $d019
        cpx #NBAR-1
        beq +
        pla
        tax
        pla
        dec $01
        rti
+       tya
        pha
        lda #$3b                ; csak itt: igy a 251. sor sem zarja a keretet
        sta $d011
        lda flip                ; ha kesz a masik kep, arra valtunk
        beq +
        lda #0
        sta flip
        lda bank
        eor #1
        sta bank                ; ezt rajzoljuk legkozelebb, a masik latszik
        asl
        sta $dd00               ; %10: A bank, %00: B bank
        lda bank                ; a szinatmenet is kepenkent valtakozik
        beq ++
        lda #NBAR
++      clc
        adc #<bar_col
        sta .bar+1
        lda #0
        adc #>bar_col
        sta .bar+2
+
        lda #D018_A
        sta $d018
        !if NTSC {
        lda #0
        sta rowk
        } else {
        jsr row0_setup
        }
        lda #ROW0
        sta $d012
        lda #<irq_row
        sta irqjmp+1
        lda #>irq_row
        sta irqjmp+2
        lda #1
        sta $d019
        !if NTSC {              ; 50 pictures in 60 frames
        dec hatod
        bne +
        lda #6
        sta hatod
        jmp .hat
+
        } else {
        lda vegm
        bne +
        jsr music_play
+
        }
        lda $dd04
        sta rndb
        inc ready
        lda vegm
        beq +
        jsr beagy
+
.hat
        pla
        tay
        pla
        tax
        pla
        dec $01
        rti

; --- ho ------------------------------------------------------------------
; Torles: minden pehelynek sajat 'sta cim' utasitasa van, a kirajzolas a cimet irja at.
; Ezert X egyben az utasitas helye is: a tavoliaknal 3-asaval, a tobbinel 6-osaval lep.
; Kirajzolas: Y = kepsor, tmp = X pixel. A pont bajtja a .er+X utasitasba kerul.
!macro plot .tab, .mask, .er, .o {
        lda ytab_hi+.tab,y
        sta p+1
        lda ytab_lo+.tab,y
        ldy tmp
        clc
        adc xtab_lo,y
        sta p
        sta .er+1,x
        lda xtab_hi,y
        adc p+1
        !if .o { ora #.o }
        sta p+1
        sta .er+2,x
        lda .mask,y
        sta msk
        ldy #0
        ora (p),y
        sta (p),y
}
; masodik sor: +3 bajt, ugyanabban a sprite-ban; a sprite-hataron (21 soronkent egyszer) kimarad
!macro plot2 .tab, .mask, .er, .o, .yy {
        +plot .tab, .mask, .er, .o
        ldy .yy,x
        lda second+.tab,y
        tay
        clc
        adc p
        sta .er+4,x
        lda p+1
        sta .er+5,x
        lda msk
        ora (p),y
        sta (p),y
}
; NTSC: the first 22 lines are always outside the visible picture, no need to draw there
!macro fent .ki {
        cpy #22
        bcc .ki
}
far_new jsr rnd_x
        sta f_x,x
        tay
        lda skyline+1,y         ; a hazteto mogott tunik el
        sta f_lim,x
        lda #0
        sta f_y,x
        rts
rnd_x   jsr rnd
        cmp #158
        bcs rnd_x
        rts
mid_new jsr rnd_x
        sta m_x,x
        jsr rnd                 ; valahol az utcan er foldet
        and #31
        adc #196
        sta m_lim,x
        lda #0
        sta m_y,x
        rts
near_new
        jsr rnd_x
        sta n_x,x
        lda #0
        sta n_y,x
        sta n_yh,x
        jsr rnd
        and #1
        clc
        adc #2
        sta n_spd,x
        rts

; Tavoli: 4 kepenkent 1 pixel, negyedelve; az elozo negyedet a masik bankban is potoljuk.
!macro far .o, .er {
        lda frame
        and #3
        sta grp
        tay
        ldx fg_first,y
-       inc f_y,x
        lda f_y,x
        cmp f_lim,x
        bcc +
        jsr far_new
+       inx
        inx
        inx
        txa
        ldy grp
        cmp fg_end,y
        bcc -
        jsr .draw
        lda grp
        sec
        sbc #1
        and #3
        sta grp
        tay
.draw   lda fg_first,y
        tax
        clc
        adc #<.er
        sta .je+1
        lda #>.er
        adc #0
        sta .je+2
        lda fg_end,y
        sta .cmp+1
        lda #0
.je     jsr $ffff
.dl     ldy f_y,x
        !if NTSC { +fent .fk }
        lda sway_far,y
        clc
        adc f_x,x
        sta tmp
        +plot 0, mask1, .er, .o
.fk     inx
        inx
        inx
.cmp    cpx #0
        bcc .dl
        rts
}
!macro mid .o, .er {
        lda #0
        jsr .er
        ldx m_tol
.ml     inc m_y,x
        lda m_y,x
        cmp m_lim,x
        bcc +
        jsr mid_new
+       ldy m_y,x
        !if NTSC { +fent .mk }
        lda sway_mid,y
        clc
        adc m_x,x
        sta tmp
        +plot2 0, mask1, .er, .o, m_y
.mk     txa
        sec
        sbc #6
        tax
        bcs .ml
        rts
}
!macro near .o, .er {
        lda #0
        jsr .er
        ldx n_tol
.nl     lda n_y,x
        clc
        adc n_spd,x
        sta n_y,x
        !if NTSC {              ; the last row ends with picture line 251
        cmp #252
        bcc .low
        jsr near_new
        } else {
        bcc +
        inc n_yh,x
+       lda n_yh,x
        beq .low
        lda n_y,x
        cmp #15                 ; 271. sor: a kep alja
        bcc .high
        jsr near_new
        }
.low    ldy n_y,x
        !if NTSC { +fent .nn }
        lda sway_near,y
        clc
        adc n_x,x
        sta tmp
        +plot2 0, mask2, .er, .o, n_y
        !if NTSC = 0 {
        jmp .nn
.high   ldy n_y,x
        lda sway_near,y
        clc
        adc n_x,x
        sta tmp
        +plot2 256, mask2, .er, .o, n_y
        }
.nn     txa
        sec
        sbc #6
        tax
        bcc +
        jmp .nl
+       rts
}
!macro erasers .n {
        !for .i, 1, .n { sta dummy }
        rts
}
far_0   +far 0, ef0
far_1   +far $80, ef1
mid_0   +mid 0, em0
mid_1   +mid $80, em1
near_0  +near 0, en0
near_1  +near $80, en1
ef0     !for .g, 0, 3 { +erasers FGRP }
ef1     !for .g, 0, 3 { +erasers FGRP }
em0     +erasers NMID*2
em1     +erasers NMID*2
en0     +erasers NNEAR*2
en1     +erasers NNEAR*2
fg_first !byte 0, FGRP*3+1, FGRP*6+2, FGRP*9+3
fg_end   !byte 3, FGRP*3+4, FGRP*6+5, FGRP*9+6
fg_max   !byte FGRP*3, FGRP*6+1, FGRP*9+2, FGRP*12+3
suritt  ldy #3
-       lda fg_end,y
        cmp fg_max,y
        bcs +
        tax
        adc #3
        sta fg_end,y
        jmp far_new
+       dey
        bpl -
        rts
n_tol   !byte 0
m_tol   !byte 0
kapuk   !byte 16
!if NTSC { hatod !byte 6 }

!source "src/tricks.asm"
!zone music
!source "src/music.asm"
!source "build/art_tables.asm"
!source "build/tables.asm"
!source "build/music_data.asm"
!if * > $4000 { !error "a program belelog a bitmapbe: ", * }
PROG_END = *
!if * > $3c00 { !error "a betolto helyen: ", * }
* = $4000
        !binary "build/bitmap.bin"
* = $8000
MAPS    !binary "build/maps.bin"
* = $8800
SHADOWS !binary "build/shadow.bin"
ANIM    !binary "build/anim.bin"
        !source "build/alak.asm"
SCORE   !binary "build/score.bin"
