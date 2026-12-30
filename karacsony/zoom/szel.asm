; --- szel a 3. szolamon, a dal vegetol. A falu programja es a zarokep is ezt forditja, mert az elobbi menet kozben felulirodik.
szel    inc lfo
        lda lfo
        bpl +
        eor #$ff
+       lsr
        lsr
        sta tmpz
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
        adc tmpz
        adc nyit
        sta $d416
        lda lfo
        and #7
        bne +
        lda hero
        cmp hcel
        beq +
        inc hero
+       lda hero
        ora #$30
        sta $d418
        rts
nyit    !byte 26
hero    !byte 0
hcel    !byte 9
lfo     !byte 0
tmpz    !byte 0
szelbe  ldx #$14
        lda #0
-       sta $d400,x
        dex
        bpl -
        sta $d402
        sta $d409
        lda #$75                ; az 1. es a 3. szolam szurve
        sta $d417
        lda #13
        sta $d40f
        lda #$a8
        sta $d413
        lda #$5a
        sta $d414
        lda #$81
        sta $d412
        rts
