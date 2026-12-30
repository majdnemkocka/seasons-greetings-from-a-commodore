; A kezdeti beallitas masodik fele ($4900)
setup2  ldx #3
-       lda scrs,x
        sta rp2,x
        dex
        bpl -
        ldx #0                  ; ket kepernyo feltoltese hatter-karakterekkel
        stx row
.sr     ldx row
        lda rowpat,x
        cmp #3
        php
        asl
        asl
        asl
        sta tmp
        ldx #7
        plp
        bcc +
        ldx #15                 ; a hotakaro teteje 16 karakter szeles
        bne ++
+       clc
++      stx tmp2
        lda #0
        rol
        sta lim
        ldy #39
-       tya
        and tmp2
        clc
        adc tmp
        ldx lim
        beq +
        ldx tmp
        cpx #32
        bcc +
        lda #40                 ; alatta tomor
+       sta (rp2),y
        sta (rp2+2),y
        dey
        bpl -
        ldx #2
-       lda rp2,x
        clc
        adc #40
        sta rp2,x
        bcc +
        inc rp2+1,x
+       dex
        dex
        bpl -
        inc row
        lda row
        cmp #25
        bne .sr
        ldx #3                  ; a tobbi valtozot mar nullaztuk
-       lda y0,x
        sta ph,x
        dex
        bpl -
        lda #40                 ; a pelyhek mar teljes surusegben esnek, csak a tavoli ho erkezik felulrol
        sta ent
        sta ent+1
        lda #1
        jsr dst2
        lda #$ff
        sta tli
        sta tli+1
        lda #$48
        sta tilehi
        lda #14
        ldx #0
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $dae8,x
        inx
        bne -
        lda #255                ; a lathato kepernyo ege uresen indul
        ldx #0
-       sta $4000,x
        sta $4100,x
        sta $4200,x
        sta $4270,x
        inx
        bne -
        lda #49                 ; a piros cellak szine elore a helyere kerul
        sta want
        sta cur
        jsr colors
        jsr blast
        jmp setup3
scrs    !word $4000,$4400
