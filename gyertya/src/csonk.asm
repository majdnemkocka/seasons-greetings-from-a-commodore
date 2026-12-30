; A karacsonyfa vegallapota az onallo futashoz: fekete kep, 3. bank, egyetlen feher fenypont
        !cpu 6510
* = $c800
        sei
        lda #$35
        sta $01
        lda #$7f
        sta $dc0d
        sta $dd0d
        lda $dc0d
        lda $dd0d
        lda #0
        sta $d01a
        sta $d020
        sta $d021
        sta $d015
        sta $d010
        sta $d01c
        sta $d01d
        sta $d017
        sta $d01b
        ldx #$18
-       sta $d400,x
        dex
        bpl -
        tax
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        ldx #63
-       lda kep,x
        sta $c7c0,x
        dex
        bpl -
        lda #$1f
        sta $c3f8
        lda #1
        sta $d027
        lda #181
        sta $d000
        lda #123
        sta $d001
        lda #0
        sta $dd00
        lda #$3f
        sta $dd02
        lda #$02
        sta $d018
        lda #$1b
        sta $d011
        lda #$08
        sta $d016
        lda #$0f
        sta $d418
        ldx #1
        stx $d015
        ldx #50
--      lda $d011
        bpl --
-       lda $d011
        bmi -
        dex
        bne --
        jmp $a000
kep                             ; a fa feher pontja, 7x7
        !byte $38,$00,$00,$7c,$00,$00,$fe,$00,$00,$fe,$00,$00
        !byte $fe,$00,$00,$7c,$00,$00,$38,$00,$00,$00,$00,$00
        !byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        !byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        !byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        !byte $00,$00,$00,$00
