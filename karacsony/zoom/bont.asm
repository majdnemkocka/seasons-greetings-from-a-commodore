!macro tukor .bz {              ; a 2-20. oszlop masa a 39-21. oszlopba
        ldy #21
        ldx #20
-       !for .s, 0, 24 {
        lda .bz+.s*40,x
        eor #$80
        sta .bz+.s*40,y
        }
        iny
        dex
        cpx #1
        beq +
        jmp -
+       rts
}
; --- egy kocka kibontasa: a kep bal fele bajtos LZ-vel, a jobb fele tukrozessel ---------------------------
; Folyam: n karakter szama; kodok: 0 vege, 1-63 szo szerint, 64-127 kitoltes (2-65), 128-255 masolas (2-129) 1 bajt eltolassal.
; Kimenet: n*8 bajt karakter a (128-n)*8-tol, kulon folyamban a kepernyo a puffer + $0800-on, 40-es sorokban.
bont    ldx irando
        lda pufh,x
        sta puf
        ldy #0
        lda (sp),y
        sta tn
        inc sp
        bne +
        inc sp+1
+       lda #128                ; (128-n)*8
        sec
        sbc tn
        sta tn
        lsr
        lsr
        lsr
        lsr
        lsr
        ora puf
        sta dp+1
        sta .kh+2               ; innen indul a karakterek tukrozese
        ora #4
        sta .kt+2
        lda tn
        asl
        asl
        asl
        sta dp
        sta .kx+1
        jsr lz                  ; a karakterek
.kx     ldx #0
.kh     ldy $4000,x
        lda tuk,y
.kt     sta $4400,x
        inx
        bne .kh
        inc .kt+2
        inc .kh+2
        lda .kh+2
        and #7
        cmp #4
        bne .kh
        lda puf                 ; a kepernyo
        ora #7
        sta dp+1
        lda #$ff
        sta dp
        jsr lz1
        ldx irando
        lda irando
        clc
        adc #1
        cmp #3
        bcc +
        lda #0
+       sta irando
        cpx #1
        bne *+5
        jmp tuk1
        bcc *+5
        jmp tuk2
        +tukor $5800
tuk1    +tukor $6800
tuk2    +tukor $4800

lz      lda dp                  ; dp = cel - 1
        bne +
        dec dp+1
+       dec dp
lz1
.tok    ldy #0
        lda (sp),y
        beq .veg
        bmi .mat
        cmp #64
        bcs .rle
        sta tn
        tay
-       lda (sp),y
        sta (dp),y
        dey
        bne -
        lda sp                  ; n+1
        sec
        adc tn
        sta sp
        bcc .dp
        inc sp+1
        clc
.dp     lda dp
        adc tn
        sta dp
        bcc .tok
        inc dp+1
        bcs .tok
.veg    inc sp
        bne +
        inc sp+1
+       rts
.rle    sbc #62
        sta tn
        iny
        lda (sp),y
        ldy tn
-       sta (dp),y
        dey
        bne -
.ket    lda sp
        clc
        adc #2
        sta sp
        bcc .dp
        inc sp+1
        clc
        bcc .dp
.mat    and #127
        clc
        adc #2
        sta tn
        iny
        lda dp
        sec
        sbc (sp),y
        sta mp
        lda dp+1
        sbc #0
        sta mp+1
        ldy tn
-       lda (mp),y
        sta (dp),y
        dey
        bne -
        beq .ket
tuk     !byte 0,64,128,192,16,80,144,208,32,96,160,224,48,112,176,240
        !byte 4,68,132,196,20,84,148,212,36,100,164,228,52,116,180,244
        !byte 8,72,136,200,24,88,152,216,40,104,168,232,56,120,184,248
        !byte 12,76,140,204,28,92,156,220,44,108,172,236,60,124,188,252
        !byte 1,65,129,193,17,81,145,209,33,97,161,225,49,113,177,241
        !byte 5,69,133,197,21,85,149,213,37,101,165,229,53,117,181,245
        !byte 9,73,137,201,25,89,153,217,41,105,169,233,57,121,185,249
        !byte 13,77,141,205,29,93,157,221,45,109,173,237,61,125,189,253
        !byte 2,66,130,194,18,82,146,210,34,98,162,226,50,114,178,242
        !byte 6,70,134,198,22,86,150,214,38,102,166,230,54,118,182,246
        !byte 10,74,138,202,26,90,154,218,42,106,170,234,58,122,186,250
        !byte 14,78,142,206,30,94,158,222,46,110,174,238,62,126,190,254
        !byte 3,67,131,195,19,83,147,211,35,99,163,227,51,115,179,243
        !byte 7,71,135,199,23,87,151,215,39,103,167,231,55,119,183,247
        !byte 11,75,139,203,27,91,155,219,43,107,171,235,59,123,187,251
        !byte 15,79,143,207,31,95,159,223,47,111,175,239,63,127,191,255
