; Az elozo jelenet vegallapota az onallo futashoz: sarga szoba a fa sziluettjevel (1. bank, $5800/$5000, multicolor), kitartott akkord
        !cpu 6510
* = $5c00
        sei
        lda #$2f
        sta $00
        lda #$35
        sta $01
        lda #$7f
        sta $dc0d
        sta $dd0d
        lda $dc0d
        lda $dd0d
        lda #0
        sta $d01a
        sta $d015
        sta $d011
        sta $d020
        sta $d021
        ldx #$18
-       sta $d400,x
        dex
        bpl -
        lda #$37
        sta $00
        lda #$3f
        sta $dd02
        lda #2
        sta $dd00
        lda #$64
        sta $d018
        lda #$18
        sta $d016
        ldx #0
        lda #15
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        lda #9
        sta $d022
        lda #8
        sta $d023
        ldx #13
-       lda szol,x
        sta $d400,x
        dex
        bpl -
        lda #$1d
        sta $d418
        lda #$1b
        sta $d011
        ldx #50
--      lda $d011
        bpl --
-       lda $d011
        bmi -
        dex
        bne --
        lda #$40
        sta $d404
        sta $d40b
        ldx #$ff
        txs
        jmp $0810
szol    !word 2973, $0700
        !byte $41, $cc, $ca
        !word 4460, $0500
        !byte $41, $dc, $ca
