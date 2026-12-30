; A hoember vegallapota az onallo futashoz: feher bitkep, 1. bank, a hoember README-je szerint
        !cpu 6510
* = $0200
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
        lda #$3f
        sta $dd02
        lda #0
        sta $80
        sta $d011
        sta $d01b
        sta $d01c
        sta $d021
        ldx #7
-       sta $84,x
        lda cy,x
        sta $8c,x
        txa
        and #3
        ora #12
        sta $47f8,x
        lda #15
        sta $d027,x
        lda #0
        dex
        bpl -
        ldx #14
        ldy #7
-       lda cx,y
        sta $d000,x
        dex
        dex
        dey
        bpl -
        lda #$ff
        sta $d015
        sta $d017
        sta $d01d
        lda #%10010000
        sta $d010
        ldy #$20
        ldx #0
        lda #$ff
-       sta $6000,x
        inx
        bne -
        inc *-4
        dey
        bne -
        ldx #0
-       lda #$11
        sta $4400,x
        sta $4500,x
        sta $4600,x
        sta $46e8,x
        lda #1
        sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        lda #2
        sta $dd00
        lda #$18
        sta $d018
        sta $d016
        lda #$3b
        sta $d011
        lda #1
        sta $d020
        ldx #$17
        lda #0
-       sta $d400,x
        dex
        bpl -
        ldx #9
-       lda cs,x
        sta $d40f,x
        dex
        bpl -
        lda #1
        sta $d01a
        jmp $0810
cs      !byte $18,0,0,$81,$aa,$a8, 0,8,$84,$1a
cy      !byte 96,140,80,170,120,200,150,66
cx      !byte 90,140,176,205,20,60,232,50
