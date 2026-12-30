run     ldx rate
        beq +
        jsr fall
+       jsr drift
        jsr dust
        ldx orb
        bne +
        stx th                  ; a teljes kor vegen pontosan nullara all
        stx th+1
        stx gpos
        stx gpos+1
        rts
+       +add16 th, osl, osh
        ; a hatter a palyan: az eg jobbra, a kozeli talaj balra
        lda hb,x
        sta tmp
        clc
        adc skx
        sta skx
        bcc +
        inc skx+1
+       +sub16 gpos, hc, hch      ; a hotakaro
        rts

fall    +add16 ph, vy0l, vy0h
        +add16 ph+2, vy1l, vy1h
        +add16 sky_y, vsl, vsh
        lda sky_y+1
        cmp #24
        bcc +
        sbc #24
        sta sky_y+1
+       txa                     ; ringas
        asl
        clc
        adc swp
        sta swp
        bcc +
        inc swp+1
+       lda ph+1
        cmp #PITCH
        bcc +
        sbc #PITCH
        sta ph+1
        ldx #0
        ldy roff
        jsr wrap
        sta roff
+       lda ph+3
        cmp #PITCH
        bcc +
        sbc #PITCH
        sta ph+3
        ldx #1
        ldy roff+1
        jsr wrap
        sta roff+1
+       rts

; Vizszintes mozgas: esesnel gyenge, lassan valtozo szel es ringas, keringeskor a kamera mozgasa.
; Oszloponkent mas a sebesseg; ami kilep a 368 keppontos savbol, a tuloldalon jon vissza.
; vt = vbase * fokozat, es a hozza illo elmosas; kockankent ket oszlop, negy kocka alatt mind a nyolc
speeds  lda tick4
        asl
        tax
        ora vsy
        tay
        lda #2
        sta tmp2
-       lda vbase,y             ; elojeles 8 x 4 bites szorzas
        sta tmp
        lda #0
        sta vtl,x
        sta vth,x
        lda vlev
        sta mc
        lda #4
        sta tw
--      asl vtl,x
        rol vth,x
        asl mc
        bcc +
        lda tmp
        bpl ++
        dec vth,x
++      clc
        adc vtl,x
        sta vtl,x
        bcc +
        inc vth,x
+       dec tw
        bne --
        lda vth,x               ; abszolut ertek, fel egysegben
        bpl +
        eor #$ff
+       cmp #1
        bcs .e2
        lda vth,x
        eor vtl,x
        bmi .e1
        lda #0
        beq .e0
.e2     lda #42
        bne .e0
.e1     lda #21
.e0     cpy #8
        bcs +
        lda #0
        !if HID { lda pofs }
+       sta blr,x
        iny
        inx
        dec tmp2
        beq +
        jmp -
+       rts
drift   lda tick4
        cmp #3
        bne +
        ldy #8
        lda orb
        bne .set
        ldy #0
        lda tli                 ; szellokes
        lsr
        lsr
        and #31
        tax
        lda gust,x
        cmp rate
        bcc .set
        lda rate

.set    cpy vsy
        beq ++
        ldx #1
        stx vlev                ; mas tablara valtunk
++      sty vsy
        asl
        asl
        asl
        asl
        cmp vlev                ; csak valtozas utan kell ujraszamolni
        beq +
        sta vlev
        ldy #4
        sty vtodo
+       lda vtodo
        beq +
        dec vtodo
        jsr speeds
+
       lda orb
        bne .move
        lda rate
        bne +
        rts
+
        lda skx                 ; a legtavolabbi ho is sodrodik
        clc
        adc vtl+7
        sta skx
        lda skx+1
        adc vth+7
        sta skx+1
        ldx #7                  ; esesnel felvaltva lep a csatornak ket fele, ringassal
        lda tick4
        lsr
        bcc +
        ldx #15
+       lda rate
        cmp #6
        bcc .m8
-       lda swfr,x
        adc swp+1
        and #63
        tay
        lda wl,x
        clc
        adc svl,y
        sta wl,x
        lda offh,x
        adc svh,y
        sta offh,x
        jsr chan
        txa
        and #7
        cmp #7
        bne -
        rts
.move   ldx #15
-       jsr chan
        cpx #8
        bcs -
.m8
-       jsr chan
        txa
        and #7
        cmp #7
        bne -
        rts
chan    txa
        and #7
        tay
        lda wl,x
        clc
        adc vtl,y
        sta wl,x
        lda offh,x
        adc vth,y
        cmp #WRAP
        bcc ++
        cmp #WRAP+36
        bcs +
        sbc #WRAP-1             ; C=0
        bcs ++
+       adc #WRAP-1             ; C=1: balra lepett ki
++      sta offh,x
        lda wl,x
        asl
        lda #0
        rol
        sta offb,x
        dex
        rts
vlev    !byte 1
vtodo   !byte 0
vsy     !byte 0
swfr    !byte 0,37,11,50,23,5,44,30,20,57,33,8,48,28,2,61

; X = pehelysor, a negy sprite tablai 60 byte-onkent; a kep haromszor, mert a tablak 10-esevel ismetlodnek
!macro img .t, .p {
        lda #4
        sta tw
-       lda #BL
        dec tmp2
        bmi +
        lda .p,y
+       sta .t,x
        sta .t+10,x
        sta .t+20,x
        tya
        clc
        adc #10
        tay
        txa
        adc #60
        tax
        dec tw
        bne -
        lda tmp
        rts
}
; Egy sort leptunk lefele. Az uj, felso sorban a hoeses elejen egyre tobb, a vegen egyre kevesebb pehely van.
wrap    dey
        bpl +
        ldy #ROWS-1
+       lda ent,x
        cmp #40
        bcs +
        inc ent,x
+       cpx #0
        bne +
        lsr                     ; a gyorsabb retegnel ket soronkent
+       cmp #3
        bcc +
        lda #3
+       sta tmp
        sec
        adc #0                  ; 1..4
        !if HID {
        lda fel                 ; a felirat utan a ho megritkul: a falu ennyi pelyhet tud atvenni
        cmp #6
        bcc .suru
        sty tmp
        cpx #0
        beq +
        tya
        clc
        adc #ROWS
        tay
+       lda ritk,y
        ldy tmp
        bpl +
.suru   lda dens,x
+
        }
        sta tmp2                ; ennyi pehely latszik a sor negy pelyhebol
        sty tmp
        cpx #0
        bne .wf
        ldx tmp
        +img p00, pimg
.wf     ldx tmp
        +img p04, pimg+40

