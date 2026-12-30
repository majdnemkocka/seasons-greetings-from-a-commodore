        !zone takar
; a tavoli kek hazsor halad tovabb: a katedralis fala takarja ki, vagyis ami a falon tul lenne, kitorlodik a sprite-ok kepebol
takar   lda p3
        clc
        adc #<(88+23)
        sta p1
        lda p3+1
        adc #>(88+23)
        sta p1+1                ; a fal ele sprite-koordinataban (egy keppontnal korabban vag)
        lda ido                 ; kockankent minden masodik sprite: a vagas ket kockankent lep egy oszlopot
        and #1
        tax
.ts     lda .tl,x               ; ami mar teljesen takarva van, azzal nincs dolog
        bne +
        jmp .tk
+       txa                     ; a sprite helye: tav + 48*x, 360-tol 384-gyel kevesebb
        asl
        tay
        lda tav
        clc
        adc .t48,y
        sta p2
        lda tav+1
        adc .t48+1,y
        sta p2+1
        beq .t1
        lda p2
        cmp #<360
        lda p2+1
        sbc #>360
        bcc .t1
        lda p2
        sbc #<384
        sta p2
        lda p2+1
        sbc #>384
        sta p2+1
.t1     lda p1                  ; meddig latszik: fal - sprite, 0-47
        sec
        sbc p2
        tay
        lda p1+1
        sbc p2+1
        bmi .t0
        bne .tk
        cpy #48
        bcs .tk
        tya
        lsr
        bpl .tv                 ; mindig
.t0     lda #0
.tv     cmp .tl,x               ; csak ha valtozott
        bcs .tk
        sta t1                  ; egyszerre legfeljebb egy bajtoszlop: ami egyszerre tunik el, az meg a kepen kivul van
        lda .tl,x
        sbc #7                  ; C=0: -8
        bcc .tj
        cmp t1
        bcs +
.tj     lda t1
+       sta .tl,x
        pha
        lda tavp,x              ; a kep cime: $4000 + 64*mutato
        lsr
        lsr
        ora #$40
        sta p2+1
        lda tavp,x
        ror
        ror
        ror
        and #$c0
        sta p2
        pla
        pha
        and #7
        tay
        lda .tm,y
        sta t1
        pla
        lsr
        lsr
        lsr
        tay
.tc     lda (p2),y              ; a keposzlop maszkolasa, tole jobbra nulla
        and t1
        sta (p2),y
        iny
        iny
        iny
        cpy #63
        bcc .tc
.tk     inx
        inx
        cpx #7
        bcs *+5
        jmp .ts
        jmp lass
.t48    !for i, 0, 6 { !word i*48 }
.tl     !fill 7, 24
.tm     !byte 0,$80,$c0,$e0,$f0,$f8,$fc,$fe
