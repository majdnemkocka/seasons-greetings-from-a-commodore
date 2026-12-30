; Ideiglenes kovetkezo jelenet a probalemezhez: atveszi a fustos zarokepet, es elolrol inditja a demot.
; (Az ujrainditas a rakozelites korabbi vege; vegleges helye a zaro reklam vege.) Belepes: $0810, I=1
        !cpu 6510
        !src "build/lakoB.inc"
* = $0810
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
        !ifdef SZEMET {         ; toltesproba: a fust alatt toltott fajl a $3bff-ig er
        * = $0b00
        !bin "build/szemet.bin", $3c00 - $0b00
        }
