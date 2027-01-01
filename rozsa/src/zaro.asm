; VEGZONA ($a000-$a7ff): feher kep, halvanyszurke hopelyhek, csengok. Kozben toltodik a kovetkezo jelenet ($0810).
; Kilepes: $d011=$0b, $d020=1, sprite-ok ki, SID kapui zarva, jmp $0810 (I=1).
        !cpu 6510
        !src "build/kapcsolok.inc"
        !src "build/lakoB.inc"
zvkt    = $80
zu      = $82
zn      = $83
z_p     = $86
z_kesz  = $85                   ; 1: all a hofal
z_cso   = $84                   ; hocsomokent visszaterok
        !zone zar
* = $a000                       ; a kepernyo is itt van: minden cella feher, barmi all benne
        sei
        ldx #$ff
        txs
        jmp z_be
z_hk    !src "src/hofal.asm"
z_ho    !byte 16,22,1,29,15,3,10,23,30,15,24,6,0,13,26,17,11,24,4,8,28,0,13,18,24,1,10,16,4,21,0,11,3,16,22,1,26,11,7,15
        !fill $a300-*, 0
z_be    !if NTSC {
        lda #$7f                ; no more music
        sta $dc0d
        lda $dc0d
        }
        ldx #7                  ; a porszemek helyerol indulnak, a leng nullarol
-       txa
        asl
        tay
        lda $d000,y
        sta z_x,x
        lda $d001,y
        sta z_y,x
        txa
        and #1
        beq *+4
        lda #3
        ora #12
        sta $d027,x
        dex
        bpl -
        lda #0
        sta $d01d
        sta $d017
        sta $d01b
        sta $d01c
        sta zvkt
        sta zn
        sta z_cso
        sta z_kesz
        lda #1
        sta zu
        sta $d020
        sta $d021
        lda #$1b                ; karakteres kep, feher hatter es feher szin: a valtas nem latszik
        sta $d011
        lda #$08
        sta $d016
        lda #1
        sta $dd00
        lda #$84                ; kepernyo $a000
        sta $d018
        ldx #$18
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
        lda #1
        sta $d01a
        sta $d019
        jmp z_fo
        !fill $a3f8-*, 0
        !for i, 0, 7 { !byte (z_kep-$8000)/64+(i&1) }
z_fo    cli
        ldx #0                  ; hofal az 1. bankban: szalag, kod, pelyhek, kepernyo; a hoember is ezt viszi tovabb
-       lda #0
        sta $4100,x
        lda z_hk,x
        sta $4200,x
        lda z_kep,x
        sta $4300,x
        inx
        bne -
        lda #<$4400
        sta z_p
        lda #>$4400
        sta z_p+1
        ldx #0                  ; cella: 32 + ((sor + z_ho[oszlop]) & 31)
--      ldy #0
-       txa
        clc
        adc z_ho,y
        and #31
        ora #32
        sta (z_p),y
        iny
        cpy #40
        bne -
        lda z_p
        clc
        adc #40
        sta z_p
        bcc *+4
        inc z_p+1
        inx
        cpx #25
        bne --
        ldx #7
-       txa
        and #1
        ora #12
        sta $47f8,x
        dex
        bpl -
        lda zvkt
-       cmp zvkt
        beq -
        lda #2
        sta $dd00
        lda #$10
        sta $d018
        lda #15
        ldx #0
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $dae8,x
        inx
        bne -
        inc z_kesz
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
-       lda zn                  ; legalabb ket csengohang
        cmp #2
        bcc -
        lda zvkt                ; kepkocka hatarara: a kovetkezo jelenet a VIC-bol olvassa ki a pelyhek helyet
-       cmp zvkt
        beq -
        sei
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
        jmp .kv
z_6     !byte 6
+       }
        inc zvkt
        ldx #7
.p      lda z_yl,x
        clc
        adc z_v,x
        sta z_yl,x
        lda z_y,x
        adc #1
        sta z_y,x
        bcc +
        txa                     ; aki alul kiert, hocsomokent ter vissza: a kovetkezo jelenet is igy viszi tovabb
        and #1
        clc
        adc #14
        sta $47f8,x
        lda z_cso
        ora z_bit,x
        sta z_cso
+       txa
        asl
        tay
        lda z_y,x
        sta $d001,y
        lda zvkt
        lsr
        and #63
        cmp #32
        bcc *+4
        eor #63
        lsr
        lsr
        clc
        adc z_x,x
        sta $d000,y
        dex
        bpl .p
        lda #%10100100
        sta $d010
        lda #$ff
        sta $d015
        dec zu
        bne .nu
        lda #66
        sta zu
        inc zn
        lda zn                  ; csengok: G-dur harmas, felfele
        and #3
        tay
        lda z_hl,y
        sta $d400
        lda z_hh,y
        sta $d401
        lda #$15
        sta $d404
        bne .ki
.nu     lda zu
        cmp #50
        bne .ki
        lda #$14
        sta $d404
.ki     lda z_kesz
        beq *+5
        jsr $4200
.kv     pla
        sta $01
        pla
        tay
        pla
        tax
        pla
        rti
z_sid   !byte 0,$20-NTSC,0,0,$14,$0b,$0b, 0,0,0,0,0,0,0, $10+NTSC*$47,$2f-NTSC*2,0,0,0,0,0, 0,0,0,$0f
        !if NTSC {              ; the clock is 3.8 % faster
z_hl    !byte $19,$01,$80,$f8
z_hh    !byte $2c,$43,$34,$4a
        } else {
z_hl    !byte $c6,$8c,$7f,$d1
z_hh    !byte $2d,$45,$36,$4d
        }
z_y     !fill 8, 0
z_bit   !byte 1,2,4,8,16,32,64,128
z_yl    !fill 8, 0
z_v     !byte 40,120,20,90,160,60,140,10
z_x     !fill 8, 0
        !align 63, 0
z_kep   !byte 0,0,0, 0,48,0, 0,120,0, 0,120,0, 0,48,0
        !fill 49, 0
        !byte 0,0,0, 0,48,0, 0,48,0
        !fill 55, 0
        !byte $00, $18, $00, $30, $18, $00, $78, $00, $00, $30, $00, $00, $00, $00, $0c, $00, $00, $00, $00, $00, $00, $00, $60, $00, $00, $f0, $00, $00, $60, $00, $00, $00, $c0, $00, $00, $c0, $30, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $06, $00, $00, $06, $00, $18, $00, $00, $3c, $00, $00, $18, $00, $00, $00, $00,0
        !byte $06, $00, $00, $06, $00, $18, $00, $00, $3c, $00, $00, $18, $00, $00, $00, $00, $0c, $00, $c0, $00, $00, $c0, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $06, $01, $80, $00, $03, $c0, $00, $01, $80, $00, $00, $00, $c0, $00, $01, $e0, $00, $00, $c0, $00, $00, $00, $60, $00, $00, $60, $00, $00, $00, $00, $00,0
ZVEG
