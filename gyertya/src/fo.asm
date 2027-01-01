; ===================== fociklus =====================
        !zone fo
fo      ldx #1
        stx szki                ; uj szikra mar nem indul
        dex                     ; a pont felszokken, es a kanocra hullik
.ut     lda ut_x,x
        sta px
        lda ut_y,x
        sta py
        lda pvill,x
        sta kszin
        lda #0
        sta kt
-       lda kt
        beq -
        inx
        cpx #48
        bne .ut
        sei
        jsr music_init          ; gyujtas: a zene a langgal egyutt indul
        lda #64
        sta hmag
        lda #240
        sta hcel
        lda #18
        sta alap
        lda #64
        sta acel
        lda #1
        sta uzem
        sta lobog
        lda #0
        sta kesz
        sta kihagy
        !if NTSC { jsr nt_ora }
        cli
        jsr lang                ; az elso langkep, mielott latszana
.kor    lda kesz
        beq .kor
        cmp #2
        bcc +
        inc kihagy
+       lda #0
        sta kesz
        !if MERES { inc $0710 }
        jsr utes
        jsr mozgas
        jsr lang
        jsr mezok
        !if MERES {
        lda $d011               ; hany sorral a 156. utan lett kesz, felsorokban
        asl
        lda $d012
        ror
        sec
        sbc #78
        bcs +
        adc #156
+       sta $0711
        }
        lda vege
        beq .kor
        lda fenyero             ; elaludt: a zarokep veszi at
        ora lidx
        bne .kor
-       lda kesz                ; meg egy kor, hogy minden cella fekete legyen
        beq -
        lda #0
        sta kesz
        jsr mezok
        inc utok
        lda utok
        cmp #4
        bne -
        jmp veg_fo
acel    !byte 0
vege    !byte 0
utok    !byte 0
pvill   !byte 1,1,1,1,15,1,1,1,1,1,15,1,1,1,1,1,1,15,1,1,1,1,1,1,1,1,1,1,7,1,1,1,1,1,7,1,1,1,7,1,1,7,1,7,1,7,1,1
lang    ldx hull
        ldy didx
        jmp LANGK
; negy kockas kor: a kozeli cellak minden masodik, a tavoliak minden negyedik kockan
mezok   lda fenyero
        !for i, 0, 6 { sta v_t0+i*2 }
        inc fazis
        lda fazis
        and #1
        tax
        jsr .hiv
        lda fazis
        and #3
        tax
        inx
        inx
.hiv    lda be_l,x
        sta p1
        lda be_h,x
        sta p1+1
        ldx valt
        jmp (p1)

; --- a lang es a feny mozgasa
        !zone mozgas
mozgas  inc fz1
        lda kt
        and #3
        bne +
        inc fz1
+       lda fz2
        clc
        adc #2
        sta fz2
        lda alap                ; a fenyero kozepe lassan kovet
        cmp acel
        beq ++
        bcs +
        inc alap
        bne ++
+       sbc alej
        bcs *+4
        lda #0
        cmp acel
        bcs *+4
        lda acel
        sta alap
++      ldy lobog
        ldx fz1
        lda lob,x
        jsr zajm
        sta t1                  ; magassag- es fenyzaj
        ldx fz2
        lda lob+256,x
        jsr zajm
        tay
        clc
        adc szel
        bcc +
        cpy #$80                ; tulcsordulas pozitiv zajnal: a szelso allas marad
        bcs +
        lda #250
+       sta dcel
        lda ugr                 ; megrezzenes: lecseng
        beq +
        dec ugr
+       lda hcel                ; magassag
        beq .h0
        clc
        adc t1
        ldx t1
        bmi .n1
        bcc .n2
        lda #255
        bne .n2
.n1     bcs .n2
        lda #0
.n2     sec
        sbc ugr
        bcs .h0
        lda #0
.h0     sta t2
        lda hmag                ; kovetes: negyed-lepes
        lsr
        lsr
        sta p3
        lda hmag
        sec
        sbc p3
        sta p3
        lda t2
        lsr
        lsr
        clc
        adc p3
        sta hmag
        lsr
        lsr
        lsr
        lsr
        sta lidx
        lda dol
        lsr
        lsr
        sta p3
        lda dol
        sec
        sbc p3
        sta p3
        lda dcel
        lsr
        lsr
        clc
        adc p3
        sta dol
        lsr
        lsr
        lsr
        sta didx
        tax
        lda dtab,x
        clc
        adc mh
        sta valt
        lda alap                ; fenyero = kozep + a lang magassaganak ingasa
        beq .f0
        lda t1
        cmp #$80
        ror
        cmp #$80
        ror
        cmp #$80
        ror
        clc
        adc alap
        sec
        sbc ugr3
        bpl .fv
        lda #0
.f0
.fv     sta cfeny
        cmp fenyero             ; kockankent legfeljebb 4 fokozat, kulonben a felvaltva frissulo sorok kulonvalnak
        beq .fk
        bcc .fl
        sbc #4
        bcc .fj
        cmp fenyero
        bcs .fi
.fj     lda cfeny
        bcc .fk
.fi     lda fenyero
        adc #3
        bcc .fk
.fl     adc #4
        cmp fenyero
        bcc .fm
        lda cfeny
        bcs .fk
.fm     lda fenyero
        sbc #3
.fk     sta fenyero
        lsr
        lsr
        lsr
        cmp #8
        bcc +
        lda #7
+       sta fszin
        lda ugr
        lsr
        lsr
        sta ugr3
        lda hull
        clc
        adc hseb
        and #63
        sta hull
        rts
ugr3    !byte 0
cfeny   !byte 0
alej    !byte 5
zajm    cpy #2                  ; lobogas ereje szerint skalaz
        beq .z2
        cpy #1
        beq .z1
        cmp #$80
        ror
.z1     cmp #$80
        ror
.z2     rts
; dolés -> a feny oldalhelyzete
dtab    !byte 0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,2,2,2,3,3,3,4,4,4,4,4,4,4,4,4,4,4

; --- forgatokonyv: (utes, valtozo, ertek)
        !zone utes
utes    lda beat
        cmp utl
        bne *+3
        rts
        sta utl
.k      ldy fkp
        lda fk,y
        cmp utl
        beq +
        bcs .vege
+       lda fk+1,y
        cmp #255
        beq .kv
        tax
        lda fk+2,y
        sta $00,x
        jmp .lep
.kv     lda fk+2,y              ; nem nulla lapos valtozok
        bmi .ki
        sta acel
        jmp .lep
.ki     sta vege
        lda #0
        sta acel
.lep    lda fkp
        clc
        adc #3
        sta fkp
        bne .k
.vege   lda beat                ; leegés: 4 utesenkent egy keppont
        cmp #10
        bcc .nv
        and #3
        cmp #2
        bne .nv
        ldx fog
        cpx #16
        bcs .nv
        inx
        cpx #3                  ; itt a lang sprite-hatara rossz sorra esne
        beq .meg
        cpx #11
        bne +
.meg    inx
+       stx fog
        cpx #5
        bne +
        lda #5
        sta mh
        ldx #0
        jmp fallesz
+       cpx #13
        bne .nv
        lda #10
        sta mh
        ldx #3
; a leegett gyertyasor harom cellaja ezentul fal
fallesz lda #28
        sta ugr
        lda #3
        sta t1
.f      lda at_l,x
        sta p1
        lda at_h,x
        sta p1+1
        ldy #4
        lda at_t,x
        sta (p1),y
        ldy #9
        lda #v_c0
        sta (p1),y
        inx
        dec t1
        bne .f
.nv     rts
fkp     !byte 0
        !src "build/ut.asm"
at_t    !byte v_t0+AT0, v_t0+AT1, v_t0+AT2, v_t0+AT3, v_t0+AT4, v_t0+AT5
