; A gyertya vegallapota az onallo futashoz: a valodi vegzona ($a000-$afff) fustje es csillagai, a gyertya nelkul
        !cpu 6510
        !src "build/veg.inc"
* = $c800
        sei
        lda #$35
        sta $01
        ldx #$ff
        txs
        lda #$7f
        sta $dc0d
        sta $dd0d
        lda $dc0d
        lda $dd0d
        lda #0
        sta $d01a
        sta $d015
        sta $d016
        lda #$0b
        sta $d011
        lda #$3f
        sta $dd02
        lda #1
        sta $d01a
        jsr gy_veg_be
        lda #0
        sta gy_hz
        sei
        jsr gy_hang_be
        cli
-       lda gy_vkt+1            ; ennyi ideig szall a fust, mielott a varos atveszi
        cmp #1
        bcc -
        lda gy_vkt
        cmp #FUSTIDO
        bcc -
        sei
        lda #0
        sta $d404
        sta $d40b
        sta $d412
        ldx #$ff
        txs
        jmp $0810
