; --- a kezdeti beallitas vege: a sajat keszlet uresen indul --------------------------------
setup3  ldx #0
        txa
-
        !for i, 0, 7 { sta $4800+i*256,x }
        inx
        bne -
        jsr skyall
        cli
        jmp main

; --- hang: 1. halk szel (szurt zaj), 2. visszhang egy oktavval feljebb, 3. harang --------
; A harang magassaga az ido sebesseget koveti: lassulaskor lecsuszik, mint egy leallo szalag.
sound   lda orb
        lsr
        lsr
        sta stm
        lda rate
        lsr
        lsr
        cmp stm
        bcs +
        lda stm
+       asl
        asl
        asl
        sta stm                 ; cel 0..24
        ldx #0                  ; lassan koveti
        lda smooth
        cmp stm
        beq ++
        lda lfo
        and #3
        bne ++
        bcc +
        dec smooth
        !byte $2c
+       inc smooth
++      inc lfo
        lda lfo                 ; ket haromszoghullam osszege: gyenge szelllokesek
        bpl +
        eor #$ff
+       lsr
        lsr
        sta lfoa
        lda lfo
        asl
        clc
        adc lfo
        bpl +
        eor #$ff
+       lsr
        lsr
        lsr
        clc
        adc lfoa                ; 0..46
        adc smooth
        adc #6
        sta $d416
        lda smooth
        lsr
        adc #5
        sta $d401
        lda #$71
        sta $d417
        lda vol
        ora #$30
        sta $d418
        lda #$a8
        sta $d405
        lda #$5a
        sta $d406
        ldx #$81
        lda stm
        bne +
        ldx #$80
+       stx $d404

        lda rate                ; hajlitas: 15-rate, allo idoben nincs
        beq .zero
        ldx #0
        stx frz
        eor #15
        sta bend
        asl
        clc
        adc bend
        lsr
        sta bend
        beq .seq
        jmp .freq               ; lassul vagy gyorsul: uj hang nem indul
.zero   sta bend
        lda frz
        bne .seq
        inc frz                 ; megallt az ido: a dallam elolrol
        lda #0
        sta bidx
        lda #30
        sta bcnt
.seq    lda ecnt
        beq +
        dec ecnt
        bne +
        lda bcur
        sta ecur
        lda #$0a                ; visszhang
        sta $d40c
        lda #$08
        sta $d40d
        lda #$10
        sta $d40b
        lda #$11
        sta $d40b
+       lda bcnt
        beq .note
        dec bcnt
        jmp .freq
.note   ldx bidx
        lda bseq,x
        bpl +
        lda #0
        sta bidx
        lda #40
        sta bcnt
        bne .freq
+       inc bidx
        pha
        lsr
        lsr
        lsr
        lsr
        sta bcur
        pla
        and #15
        tax
        lda bdur,x
        sta bcnt
        lda #13
        sta ecnt
        lda #$0b
        sta $d413
        lda #$09
        sta $d414
        lda #$10
        sta $d412
        lda #$11
        sta $d412
.freq   ldx bcur
        lda bfl,x
        sta $d40e
        lda bfh,x
        sec
        sbc bend
        sta $d40f
        ldx ecur
        lda bfl,x
        asl
        sta $d407
        lda bfh,x
        rol
        sec
        sbc bend
        sbc bend
        sta $d408
        rts
; F5 A5 Bb5 C6 D6
bfl     !byte <11897, <14990, <15881, <17826, <20009
bfh     !byte >11897, >14990, >15881, >17826, >20009
bdur    !byte 0,15,31,47
bseq    !byte $01,$02,$01,$12,$21,$32,$41,$33,$01,$02,$01,$12,$21,$32,$41,$33,$ff   ; In dulci jubilo, 14. szazad
