; VEGZONA ($8000-$8fff): fekete kep, a katedralis elott lassan szallingozo ho, harangszo. Kozben toltodik a kovetkezo jelenet ($0810).
ZK      = $8c00                 ; csak a sprite-mutatok miatt
        !zone zar
zvkt    = $80
zu      = $82                   ; harangutesig hatralevo
zn      = $83
zar_be  sei
        !if NTSC {
        lda #$7f                ; no more music
        sta $dc0d
        lda $dc0d
        }
        ldx #$ff
        txs
        lda #$0b
        sta $d011
        inx
        txa
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        sta $d015
        sta $d01d
        sta $d017
        sta $d01b
        sta $d01c
        sta $d010
        sta $d020
        sta $d021
        sta zvkt
        sta zn
        lda #1
        sta zu
        sta $dd00
        lda #$30
        sta $d018
        ldx #7
-       lda z_p,x
        sta ZK+$3f8,x
        dex
        bpl -
        ldx #$18                ; harang: gyurumodulalt haromszog es egy melyebb kisero
-       lda z_sid,x
        sta $d400,x
        dex
        bpl -
        lda #<z_irq
        sta $fffe
        lda #>z_irq
        sta $ffff
        lda #251
        sta $d012
        lda #$1b                ; a kep be, hogy a keret ne takarja a sprite-okat (minden betu fekete)
        sta $d011
        lda #1
        sta $d01a
        sta $d019
        cli
        !if LASSU {
        ldx #250
--      lda zvkt
-       cmp zvkt
        beq -
        dex
        bne --
        }
        !if KOV {
        jsr link_load_next_comp ; ha a kovetkezo jelenet tobb fajl, itt bovitendo
-       lda zn                  ; harom harangutes
        cmp #3
        bcc -
        lda zvkt
        cmp #75                 ; ... es a harmadik is kicseng
        bcc -
        lda zvkt                ; kepkocka hatarara: a pelyhek helyet a kovetkezo jelenet a VIC-bol olvassa ki, es viszi tovabb
-       cmp zvkt
        beq -
        sei
        lda #0
        sta $d404
        sta $d40b
        sta $d412
        ldx #$ff
        txs
        jmp $0810
        } else {
        jmp *
        }
z_irq   pha
        txa
        pha
        tya
        pha
        lda $01
        pha
        lda #$35
        sta $01
        lda #1
        sta $d019
        !if NTSC {              ; every sixth frame stands still: 50 steps a second
        dec z_6
        bne +
        lda #6
        sta z_6
        jmp .ki
z_6     !byte 6
+
        }
        inc zvkt
        ldx #7
.p      lda z_w,x               ; felulrol, egyenkent erkeznek
        beq +
        dec z_w,x
        lda #0
        sta z_yl,x
        lda #40                 ; a kep teteje folott varakozik
        sta z_y,x
+       lda z_yl,x              ; esik
        clc
        adc z_v,x
        sta z_yl,x
        lda z_y,x
        adc #1
        sta z_y,x
        txa
        asl
        tay
        lda z_y,x
        sta $d001,y
        lda zvkt                ; ringas
        lsr
        clc
        adc z_f,x
        and #63
        cmp #32
        bcc +
        eor #63
+       lsr
        lsr
        clc
        adc z_x,x
        sta $d000,y
        lda z_c,x
        sta $d027,x
        dex
        bpl .p
        lda #$ff
        sta $d015
        lda #%10100100
        sta $d010
        dec zu
        bne .nu
        lda #110
        sta zu
        inc zn
        lda #0
        sta zvkt
        lda #$15
        sta $d404
        lda #$11
        sta $d40b
        bne .ki
.nu     lda zu
        cmp #20
        bne .ki
        lda #$14
        sta $d404
        lda #$10
        sta $d40b
.ki     pla
        sta $01
        pla
        tay
        pla
        tax
        pla
        rti
        !if NTSC {              ; the clock is 3.8 % faster
z_sid   !byte $7c,$1e,0,0,$14,$0c,$0c, $40,$09,0,0,$10,$0d,$0d, $88,$42,0,0,0,0,0, 0,0,0,$0f
        } else {
z_sid   !byte $a5,$1f,0,0,$14,$0c,$0c, $9a,$09,0,0,$10,$0d,$0d, $10,$45,0,0,0,0,0, 0,0,0,$0f
        }
z_y     !fill 8, 0
z_w     !byte 1,50,10,35,60,22,75,42        ; ennyi kockaval kesobb indul
z_yl    !fill 8, 0
z_v     !byte 40,120,20,90,160,60,140,10
z_x     !byte 60,110,20,190,230,40,150,10
z_f     !byte 0,20,40,9,33,50,14,27
z_c     !byte 15,12,15,11,12,15,11,12
z_p     !byte (z_kep-$8000)/64, (z_kep-$8000)/64+1, (z_kep-$8000)/64, (z_kep-$8000)/64+2, (z_kep-$8000)/64+1, (z_kep-$8000)/64, (z_kep-$8000)/64+2, (z_kep-$8000)/64+1
        !align 63, 0
z_kep   !byte 0,0,0, 0,16,0, 0,56,0, 0,16,0
        !fill 52, 0
        !byte 0,0,0, 0,48,0, 0,48,0
        !fill 55, 0
        !byte 0,0,0, 0,16,0
        !fill 58, 0
ZARVEG  !if * > ZK+$3f8 { !error "vegzona ", * }
