; --- sprite-ho: 8 x 10 ketszeres szeles sprite racsa esik egyutt; a pontszeru pelyhek mogott es elott surit -----------
; A bitmapes pelyhekkel ellentetben alig kerul gepidobe, ezert a toltes nem lassul. $ff40-tol, a bitmap vege utan.
r_tab   !byte $78,$7a,$7c,$79,$7b,$78,$7a,$7c,$79,$7b,$78,$7a   ; suru
r_tab2  !byte $7d,$7e,$7f,$7d,$7e,$7f,$7d,$7e,$7f,$7d,$7e,$7f   ; ritka: a nyito fele
r_van   !byte 0                 ; felulrol ennyi sor ritka
fut     !byte 0                 ; 1 minden mozog, 2 csak a sprite-ok
fogl    !byte 0
r_ph    !byte 0
r_id    !byte 0
r_y     !byte 0
r_n     !byte 0                 ; 2 x sor + csoport
r_g     !byte 0
r_t     !byte 0
r_alj   !byte 2                 ; ennyi fel sor erkezett mar meg felulrol
r_irq   pha
        txa
        pha
        lda $01
        pha
        lda #$35
        sta $01
        lsr $d019
        lda $d012
        cmp #252
        bcs .kep
        jsr r_sor
        cmp #248
        bcc +
        lda #252
        sta $d012
+
r_ki    pla
        sta $01
        pla
        tax
        pla
        rti
.kep    jmp r_kep
