; Ideiglenes kovetkezo jelenet a probalemezhez: atveszi a zaro fenypontot, egy ideig mutatja, majd elolrol inditja a demot.
; (Az ujrainditas a rakozelites korabbi vege; vegleges helye a zaro reklam vege.) Belepes: $a000, I=1
        !cpu 6510
        !src "build/lakoB.inc"
        !ifdef SZEMET {         ; proba: a felszabadult savot szemettel toltjuk tele, amig a gyuru forog
* = $4000
        !for i, 0, $5fff { !byte (i*73+(i>>5)*29+(i>>9)*51+$5d)&255 }
        }
* = $a000
        ldx #75
--      lda $d011
        bpl --
-       lda $d011
        bmi -
        dex
        bne --
        lda #0
        sta $d01a
        sta $d011
        sta $d015
        sta $d418
        lda #1
        sta $d019
        ldx #$ff
        txs
        ldx #0                  ; a toltokep sprite-hava az I/O ala
        dec $01
-       lda hokep,x
        sta $de00,x
        lda hokep+256,x
        sta $df00,x
        inx
        bne -
        inc $01
        jsr link_load_next_comp ; a toltokep reszei es a betolto alaphelyzete
        jsr link_load_next_comp
        jsr link_load_next_comp
        jsr link_load_next_comp
        lda #1                  ; fekete valtozat, felirat nelkul
        jmp $c400
hokep   !bin "build/reteg.bin"
