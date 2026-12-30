; HOFAL ($4200-$42ff): a kepernyo minden oszlopa ugyanazt a 256 sornyi szalagot ($4100, 32-63. jel) mutatja, oszloponkent
; mas, veletlen eltolassal (z_ho). Tiz pehely a szalagon = kb. 300 a kepen. A rozsaablak vegzonaja es a hoember toltese alatt is ez fut.
HN      = 10
        !pseudopc $4200 {
        jmp h_lep               ; csendes havazas
        jmp h_vih               ; feltamad a szel
        lda #6                  ; elfogy
        sta h_fogy
        rts
h_vih   lda h_r
        cmp #63
        bcs h_lep
        inc h_r
h_lep   lda h_n                 ; 8 kockankent egy uj pehely
        cmp #HN*8
        bcs *+5
        inc h_n
        lsr
        lsr
        lsr
        sta h_db
        ldx #HN-1
-       ldy h_y,x
        lda #0
        sta $4100,y
        iny
        sta $4100,y
        dex
        bpl -
        ldx h_fogy
        beq +
        dex
        beq h_ki
        stx h_fogy
+       ldx h_db
        bne h_kov
h_ki    rts
h_p     lda h_r                 ; csendben kockankent egy, viharban negy lepes
        lsr
        lsr
        lsr
        lsr
        tay
-       clc
        lda h_yl,x
        adc h_vy,x
        sta h_yl,x
        bcc *+5
        inc h_y,x
        clc
        lda h_xl,x
        adc h_vx,x
        sta h_xl,x
        bcc +
        inc h_x,x               ; ide-oda leng a sajat oszlopaban
+       dey
        bpl -
        lda h_x,x
        and #15
        cmp #8
        bcc +
        eor #15
+       sta h_t
        ldy h_y,x
        txa
        lsr                     ; C=1: kozeli, 2x2-es
        ldx h_t
        lda h_fogy
        bne h_kis
        bcc h_kis
        lda h_m2,x
        ora $4100,y
        sta $4100,y
        iny
        lda h_m2,x
        bne h_ir
h_kis   lda h_m1,x
h_ir    ora $4100,y
        sta $4100,y
        ldx h_db
h_kov   dex
        stx h_db
        bpl h_p
        rts
h_m1    !byte 128,64,32,16,8,4,2,1
h_m2    !byte 192,96,48,24,12,6,3,1
h_y     !byte 12,140,75,201,33,170,108,236,55,187
h_x     !byte 3,6,1,4,7,2,5,0,6,3
h_vy    !byte 120,250,150,205,95,225,135,240,110,190
h_vx    !byte 90,210,120,170,70,230,140,185,100,160
h_n     !byte 0
h_r     !byte 0
h_fogy  !byte 0
h_yl  = $88                     ; nulla lap: a vegzona es a hoember toltese sem hasznalja
h_xl  = h_yl+HN
h_db  = h_xl+HN
h_t   = h_db+1
        !if * > $4300 { !error "hofal hosszu ", * }
        }
