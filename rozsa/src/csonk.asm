; A varos vegallapota az onallo futashoz: fekete kep, 2. bank, a varos README-je szerint
        !cpu 6510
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
        lda #$3f
        sta $dd02
        lda #1
        sta $dd00
        lda #$1b
        sta $d011
        ldx #7
-       lda szin,x
        sta $d027,x
        dex
        bpl -
        ldx #15
-       lda hely,x
        sta $d000,x
        dex
        bpl -
        lda #%10100100
        sta $d010
        lda #$ff
        sta $d015
        lda #0
        tax
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        sta $d020
        sta $d021
        sta $d017
        sta $d01b
        sta $d01c
        sta $d01d
        ldx #$17
-       sta $d400,x
        dex
        bpl -
        lda #$0f
        sta $d418
        lda #<rt
        sta $fffa
        lda #>rt
        sta $fffb
        lda #1
        sta $d01a
        jmp $0810
rt      rti
szin    !byte 15,12,15,11,12,15,11,12
hely    !byte 60,10,110,226,20,196,190,164,230,240,40,150,150,212,10,180
