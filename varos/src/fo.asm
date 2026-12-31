; ===================== fociklus =====================
        !zone fo
        !if NTSC {
; 50 pictures in 60 frames. The heaviest ones need more than a frame of 263 lines: the next picture is calculated ahead
; (N), waits in Q, and i0 takes it over; the colors are copied right there, in the interrupt.
hatod   !byte 6
jar     !byte 0                 ; pictures owed
qkesz   !byte 0                 ; 1: a picture waits in Q
fo      lda szk
        beq +
        lda #0
        sta szk
        sta fst
        beq ++
+       jsr feny
++      jsr mozg
        jsr hatso
        jsr hazfeny
        jsr egkep
        jsr hunyor
        jsr felirat
        lda veg
        beq +
        jsr zaras
+       jsr hunyor
        jsr felirat
        lda szk
        sta N+c_szk
-       lda qkesz
        bne -
        jsr nt_at
        jmp fo
nt_at   ldx #17                 ; 5 x 18 bytes
-       !for i, 0, 4 {
        lda N+i*18,x
        sta Q+i*18,x
        }
        dex
        bpl -
        lda #1
        sta qkesz
        rts
; at line 251: the next picture, if there is one and it is due
nt_kep  dec hatod
        bne +
        lda #6
        sta hatod
        bne ++
+       inc jar
++      lda jar
        beq .ki
        lda qkesz
        beq .ki
        dec qkesz
        dec jar
        ldx #17
-       !for i, 0, 4 {
        lda Q+i*18,x
        sta C+i*18,x
        }
        dex
        bpl -
.ki     rts
; the colors of the town, with the light of the nose in one go: rows 0-8 first
nt_szin lda #40
        sta .s
        sta .e
        lda fok
        beq .m
        lda #0
        sta fok
        ldy #0
        lda fbl
        bpl +
        eor #$ff
        tay
        iny
        cpy #FW
        bcs .m
        lda #0
+       cmp #40
        bcs .m
        sta .s
        sty .k
        clc
        adc #FW
        sec
        sbc .k
        cmp #40
        bcc +
        lda #40
+       sta .e
.m      ldx oszl
        ldy #0
        lda .s
        beq .m2
        sta .v
        jsr .sor
.m2     ldx .s
        cpx #40
        beq .m4
        ldy .k
.m3     !for r, 0, FH-1 {
        lda FKEP+r*FW,y
        sta CR+r*40,x
        }
        iny
        inx
        cpx .e
        bne .m3
        cpx #40
        beq .m4
        txa
        tay
        clc
        adc oszl
        tax
        lda #40
        sta .v
        jsr .sor
.m4     ldx oszl
        ldy #0
-       !for r, FH, SOROK-1 {
        lda RM+r*256,x
        sta CR+r*40,y
        }
        inx
        iny
        cpy #40
        bne -
        rts
.sor
-       !for r, 0, FH-1 {
        lda RM+r*256,x
        sta CR+r*40,y
        }
        inx
        iny
        cpy .v
        bne -
        rts
.s      !byte 0
.e      !byte 0
.k      !byte 0
.v      !byte 0
        } else {
fo      lda jel
        beq fo
        cmp #2
        bcc +
        inc kih
+       lda #0
        sta jel
        lda szk                 ; ebben a kockaban mar a kovetkezo oszlop latszik
        beq +
        jsr szinmas
        jsr fenyki
        lda #0
        sta szk
        beq ++
+       jsr feny
++      jsr mozg
        jsr hatso
        jsr hazfeny
        jsr egkep
        jsr hunyor
        jsr felirat
        lda veg
        beq +
        jsr zaras
+
+       jsr hunyor
        jsr felirat
++
        !if MERES {
        lda $d011               ; hany felsorral a 251. utan lett kesz
        asl
        lda $d012
        ror
        sec
        sbc #125
        bcs +
        adc #156
+       sta $0711
        }
        jmp fo
        }

; --- a varos szinei: 40 oszlop x 15 sor egy menetben, a sugar elott
        !zone szin
        !if NTSC = 0 {
szinmas ldx oszl
        ldy #0
-       !for r, 0, SOROK-1 {
        lda RM+r*256,x
        sta CR+r*40,y
        }
        inx
        iny
        cpy #40
        beq *+5
        jmp -
        rts
        }

; --- rejtett kepernyo: kepvaltas utan 0-1. kocka semmi, 2. bal fel, 3. jobb fel
        !zone hatso
hatso   lda sl
        inc sl
        cmp #1
        bcc .g
        beq .ki
        cmp #2
        beq hats1
        cmp #3
        beq hats2
        dec sl
.ki     rts
.g      jmp ujoszlop
hats1   ldy #0
        lda #20
        bne .m
hats2   ldy #20
        lda #40
.m      sta t1
        sty t2
        lda oszl
        sec                     ; +1
        adc t2
        tax
        lda kepb
        bne .b2
.b1     !for r, 0, SOROK-1 {    ; latszik A: B-be
        lda RC+r*256,x
        sta KB+(SOR0+r)*40,y
        }
        inx
        iny
        cpy t1
        beq .kj
        jmp .b1
.b2     !for r, 0, SOROK-1 {
        lda RC+r*256,x
        sta KA+(SOR0+r)*40,y
        }
        inx
        iny
        cpy t1
        beq .kj
        jmp .b2
.kj     rts

; --- egy uj oszlop a korbefuto terkepre
        !zone oszlop
ujoszlop
        ldx gx
        ldy #0
        !for r, 0, SOROK-1 {
        lda (hp),y
        sta RC+r*256,x
        iny
        }
        !for r, 0, SOROK-1 {
        lda (hp),y
        sta RM+r*256,x
        iny
        }
        ldy #SOROK              ; a tetovonal: az elso nem ures sor (az orrfeny arnyekahoz)
-       lda (hp),y
        bne +
        iny
        cpy #2*SOROK
        bne -
+       tya
        sec
        sbc #SOROK
        sta TETO,x
        inc gx
        lda hp
        clc
        adc #2*SOROK
        sta hp
        bcc +
        inc hp+1
+       dec ho
        bne .ki
ujhaz   ldy uth
        inc uth
        lda utca,y
        tay
        lda haz_l,y
        clc
        adc #<SAB
        sta hp
        lda haz_h,y
        adc #>SAB
        sta hp+1
        lda haz_w,y
        sta ho
.ki     rts

; --- az orr fenye: 17x9 cella. A kovetkezo oszlopallasra elore, harom kockan at szamol a FKEP-be: tetovonal + legmeredekebb takaro sugar ->
; oszloponkent meddig ernek le a sugarak. A havat felulrol, a falat csak az orr felole nezo szelen vilagitja; a magasabb hazak arnyekot vetnek.
; A kesz kepet a szinmasolas utan egy menetben teszi ki (fenyki).
        !zone feny
FH0     = 5                     ; az orr latszolagos magassaga a legfelso sor folott (sor)
feny    ldx fst
        cpx #1
        bcc .elok
        beq .e1
        cpx #2
        bne .ki
        inc fst
        ldy #9
        lda #FW
        jsr .osz
        lda #1
        sta fok
.ki     rts
.e1     inc fst
        ldy #0
        lda #9
        jmp .osz
.nincs  lda #3
        sta fst
        rts
; 1. kocka: helyek, erosseg, sugarak
.elok   lda fkell
        beq .nincs
        inc fst
        lda fo_l
        sta fbl
        sec                     ; +1: a kovetkezo oszlopallas
        adc oszl
        sta fbx
        ldy fp
        lda lt_l,y
        clc
        ldx lt_h,y
        !for r, 0, FH-1 {
        sta .r0+19+r*(.r1-.r0)
        stx .r0+20+r*(.r1-.r0)
        !if r < FH-1 {
        adc #FW
        bcc *+4
        inx
        clc
        } }
        lda fbx
        clc
        adc #8
        pha
        tax
        lda #15                 ; az orr alatti oszlop
        sta fhs+8
        lda #0
        sta fff+8
        ldy #9
        jsr .kezd
-       inx
        jsr .sugar
        iny
        cpy #FW
        bne -
        pla
        tax
        ldy #7
        jsr .kezd
-       dex
        jsr .sugar
        dey
        bpl -
        rts
.kezd   lda TETO,x
        sta t1                  ; a belso szomszed teteje
        lda #240
        sta t2                  ; a sugar magassaga, nyolcad sor
        lda #0
        sta t3                  ; lejtese
        sta t4                  ; (tavolsag-1)*16
        rts
.sugar  lda t2
        lsr
        lsr
        lsr
        adc #1
        cmp t1
        bcc +
        lda t1
+       sta fff,y               ; fal: a belso szomszed folott, es ha a sugar eleri
        lda t2
        lsr
        lsr
        lsr
        clc
        adc #3
        sta fhs,y               ; ho: a tetosik felenk dol, 2 sorral lejjebb is eri
        lda TETO,x
        sta t1
        asl
        asl
        asl
        cmp t2
        bcs +
        sta t2                  ; uj takaro
        lda t1
        ora t4
        stx .x+1
        tax
        lda lejt,x
        sta t3
.x      ldx #0
+       lda t2
        clc
        adc t3
        bcc *+4
        lda #248
        sta t2
        lda t4
        clc
        adc #16
        sta t4
        rts
; 2-3. kocka: Y..A-1. racsoszlop
.osz    sta .v+1
        tya
        clc
        adc fbx
        tax
.o      lda fhs,y
        sta t1
        lda fff,y
        sta t2
.r0     !for r, 0, FH-1 { !zone {
        lda RM+r*256,x
        cmp #$30
        lda #r
        bcs .fal
        cmp t1
        bcs .sot
.vil    lda RM+r*256,x
        and #$f0
        ora LT,y
        sta .s+1
.s      lda SKALF+(r&1)*256
        jmp .be
.fal    cmp t2
        bcc .vil
.sot    lda RM+r*256,x
.be     sta FKEP+r*FW,y
        }
        !if r = 0 {
.r1
        } }
        inx
        iny
.v      cpy #0
        beq *+5
        jmp .o
        rts
; a kesz kep a szinmemoriaba, a kep ket szelen vagva
        !if NTSC = 0 {
fenyki  lda #0
        sta fst
        lda fok
        beq .kh
        lda #0
        sta fok
        ldx fbl
        bmi .bal
        ldy #0
        beq .b2
.bal    txa
        eor #$ff
        tay
        iny
        ldx #0
        cpy #FW
        bcs .kh
.b2     cpx #40
        bcs .kh
.m      !for r, 0, FH-1 {
        lda FKEP+r*FW,y
        sta CR+r*40,x
        }
        inx
        cpx #40
        bcs .kh
        iny
        cpy #FW
        bne .m
.kh     rts
        }
lt_l    !for i, 0, 5 { !byte <(LT+i*FW*FH) }
lt_h    !for i, 0, 5 { !byte >(LT+i*FW*FH) }
fst     !byte 3                 ; hol tart a szamolas
fok     !byte 0
fbl     !byte 0                 ; bal oszlop a kepernyon, a terkepen
fbx     !byte 0
fhs     !fill FW, 0
fff     !fill FW, 0
lejt    !for d, 1, 8 { !for t, 0, 15 { 
        !if (t+FH0)*8/d > 127 { !byte 127 } else { !byte (t+FH0)*8/d } } }

; --- a talalat utan sorrol sorra kigyul a haz
        !zone hazfeny
hazfeny lda hr
        cmp #SOROK
        bcs .ki
        inc hr
        clc
        adc #>RM
        sta p1+1
        lda #0
        sta p1
        ldy hs
        ldx hw
-       lda (p1),y
        lsr
        lsr
        lsr
        lsr
        cmp #6
        beq .a
        cmp #3
        beq .f
        cmp #4
        bne .n
.f      lda #$88
        bne .i
.a      lda #$77
.i      sta (p1),y
.n      iny
        dex
        bne -
.ki     rts

; --- a hold gyulladasa: 16 pontsurusegi lepes, lepesenkent 8 kocka
        !zone egkep
egkep   lda hf
        cmp #17
        bcs .ki
        lda #15
        sta t1
.k      lda hk                  ; szort sorrend: 37-es lepes a karaktereken
        clc
        adc #37
        bcs .tul
        cmp #ECSIL-1
        bcc +
.tul    sbc #ECSIL-1
+       sta hk
        tax
        inx
        lda EGL,x
        sta p1
        sta p2
        lda EGH,x
        sta p1+1
        clc
        adc #>(EGM-EGCH)
        sta p2+1
        lda hf
        asl
        asl
        asl
        tax
        ldy #0
.b      lda (p2),y
        and szur,x
        sta (p1),y
        inx
        iny
        cpy #8
        bne .b
        inc hks
        lda hks
        cmp #ECSIL-1
        bcc +
        lda #0
        sta hks
        inc hf
        rts
+       dec t1
        bne .k
.ki     rts
hks     !byte 0
hk      !byte 0

; --- segedek: elojeles A = A * Y/128 kb. (Y: 0-255 nagysag) -> (A*Y)>>8
        !zone szor
szorz   sta m1                  ; A elojeles, Y elojel nelkuli: eredmeny A = (A*Y)>>8
        sty m2
        cmp #$80
        php
        bcc +
        eor #$ff
        adc #0
        sta m1
+       lda #0
        ldx #8
-       lsr m2
        bcc +
        clc
        adc m1
+       ror
        dex
        bne -
        plp
        bcc +
        eor #$ff
        clc
        adc #1
+       rts

; --- 7 nyujtott sprite 384 keppontos korben. Be: p1 = eltolas (0-383); ki: N+X-tol az x-ek, t2 = felso bitek (2-128); kk: rejtett sprite-ok maszkja
        !zone korbe
korbe   lda #0
        sta t2
        sta kk
        lda #7
        sta t1
.c      lda p1+1
        beq .kis
        lda p1
        cmp #<344
        bcc .nagy
        sbc #<(360)             ; 344-383 -> -40..-1; -24-tol latszik
        bcs .neg                ; 360..383: -24..-1 -> 480..503
        lda #<350               ; rejtve
        sec
        ror kk
        bne .t1
.neg    adc #<480+NTSC*8-1      ; NTSC: sprite positions wrap at 512, not 504
        jmp .m1
.nagy
.m1     sta N,x
        clc
        ror kk
        jmp .t1b
.t1     sta N,x
.t1b    sec
        bcs .r
.kis    lda p1
        sta N,x
        clc
        ror kk
        clc
.r      ror t2
        inx
        lda p1
        clc
        adc #48
        sta p1
        lda p1+1
        adc #0
        sta p1+1
        beq .v
        lda p1
        cmp #<384
        bcc .v
        sbc #<384
        sta p1
        dec p1+1
.v      dec t1
        bne .c
        rts

; ===================== mozgas: a kovetkezo kocka minden adata =====================
        !zone mozg
mozg    inc ido
        bne *+4
        inc ido+1
; az eg lengese: 512 kockankent 0-7-0 keppont, a 256. kockatol a 2304.-ig, vegul pontosan a helyen all meg
        ldx #0
        ldy ido+1
        dey
        cpy #8
        bcs +
        tya
        lsr
        lda ido
        ror
        clc
        adc #192
        tay
        lda szin,y
        clc
        adc #128
        lsr
        lsr
        lsr
        lsr
        lsr
        tax
+       stx N+c_hx
; varos vizszintesen
        lda pos
        sta t1
        clc
        adc seb
        sta pos
        bcc *+4
        inc pos+1
        eor t1
        and #8
        beq +
        inc oszl
        lda #0
        sta sl
        lda #1
        sta szk
        eor kepb
        sta kepb
+       lda pos
        and #7
        eor #7
        sta N+c_t6
        lda kepb
        sta N+c_kb
        beq *+4
        lda #$10
        ora #$04
        sta N+c_t8
        ora #$02
        sta N+c_e8
; fuggoleges kamera: a celt kesve koveti (1/32)
        lda ido+1
        lsr
        lda ido
        ror
        lsr                     ; ido/4 mod 128
        ldy ido+1
        cpy #1
        bcc .nc                 ; eleinte csak emelkedik a varos
        tax
        lda szin,x
        jsr .ari4
        jsr .ari1
        jsr .ari1
        clc
        adc #8
        sta fugc
.nc     lda fugc
        sec
        sbc fug+1
        sta t2                  ; a kulonbseg egesze (a tort elhanyagolva)
        lda #0
        sec
        sbc fug
        sta t1
        bcs *+4
        dec t2
        ldx #5
-       lda t2
        cmp #$80
        ror t2
        ror t1
        dex
        bne -
        lda fug
        clc
        adc t1
        sta fug
        lda fug+1
        adc t2
        sta fug+1
        cmp #3
        bcs *+4
        lda #3
        sta kv                  ; o: legalabb 3
        clc
        adc #131
        cmp #249
        bcc *+4
        lda #249
        sta t1
        and #7
        ora #$18
        sta N+c_fy
        ldx t1
        dex
        stx N+c_fv
; tavoli reteg
        lda kv
        sec
        sbc #3
        lsr
        sta t1
        clc
        adc #119
        sta N+c_ty
        lda kv                  ; az elejen a tavoli hazsor is alulrol emelkedik
        sec
        sbc #30
        bcc +
        adc N+c_ty
        bcs *+6
        cmp #251
        bcc *+4
        lda #251
        sta N+c_ty
+       lda N+c_ty
        clc
        adc #43
        sta N+c_l7
        lda #0                  ; kozeli reteg: 1.5-szeres elmozdulas, csak ha belefer
        sta N+c_ky
        lda kv
        cmp #30
        bcs +
        adc #205-3
        adc ksu                 ; a zarasnal ez is elmerul
        bcs +
        cmp #246
        bcs +
        sta N+c_ky
+       lda tszin
        beq .koz                ; a zarasnal mar nem latszik
        lda tav
        bne *+4
        dec tav+1
        dec tav
        lda tav+1
        bpl +
        lda #<383
        sta tav
        lda #>383
        sta tav+1
+       lda tav
        sta p1
        lda tav+1
        sta p1+1
        ldx #c_tx
        jsr korbe
        lda t2
        sta N+c_tm
; kozeli reteg
.koz    lda N+c_ky
        beq .szan
        lda seb
        asl
        sta t1
        lda kz
        sec
        sbc t1
        sta kz
        bcs +
        dec kz+1
        bpl +
        clc
        adc #<384
        sta kz
        lda #1
        sta kz+1
+       lda kz
        sta p1
        lda kz+1
        sta p1+1
        ldx #c_kx
        jsr korbe
        lda t2
        sta N+c_km
        lsr kk                  ; a rejtett sprite uj kepet kap
        ldx #0
-       lsr kk
        bcc +
        txa
        asl
        adc ido
        lsr
        lsr
        lsr
        and #7
        tay
        lda kozp,y
        sta N+c_kp,x
+       inx
        cpx #7
        bne -
.szan   jsr szan
        jmp ajandek
.ari4   cmp #$80
        ror
        cmp #$80
        ror
        cmp #$80
        ror
.ari1   cmp #$80
        ror
        rts

; ===================== szan =====================
        !zone szan
szan    lda szbe
        bne .rep
        lda ido+1
        cmp #>SZANBE
        bcc .nincs
        bne +
        lda ido
        cmp #<SZANBE
        bcc .nincs
+       inc szbe
.nincs  lda #0
        ldx #7
-       sta N+c_sx,x
        dex
        bpl -
        sta N+c_sm
        sta N+c_se
        sta fkell
        lda #60
        jmp .sorok
.rep    lda szbe
        cmp #1
        bne .tav
        lda ido+1
        cmp #>SZANKI
        bcc .kov
        lda ido
        cmp #<SZANKI
        bcc .kov
        inc szbe
        inc veg
        lda #0
        sta sv
        sta sv+1
.kov    lda ido+1               ; x celja: 88 + 14*sin; ido/2
        lsr
        lda ido
        ror
        tax
        lda szin,x
        ldy #28
        jsr szorz
        clc
        adc #88
        sta t1                  ; cel - x, 1/32
        lda #0
        sec
        sbc sxf
        sta t3
        lda t1
        sbc sx
        sta t2
        lda #0
        sbc sx+1
        ldx #5
-       cmp #$80
        ror
        ror t2
        ror t3
        dex
        bne -
        sta t4
        lda sxf
        clc
        adc t3
        sta sxf
        lda sx
        adc t2
        sta sx
        lda sx+1
        adc t4
        sta sx+1
        lda ido                 ; y: 62 + 7*sin
        asl
        tax
        lda szin,x
        ldy #15
        jsr szorz
        clc
        adc #62
        sta sy+1
        jmp .alak
.tav    lda sv                  ; gyorsul es emelkedik
        clc
        adc #10
        sta sv
        bcc *+4
        inc sv+1
        lda sxf
        clc
        adc sv
        sta sxf
        lda sx
        adc sv+1
        sta sx
        bcc *+4
        inc sx+1
        lda sx+1
        bmi +
        cmp #1
        bcc +
        lda sx
        cmp #96
        bcc +
        jmp .nincs
+       lda sy
        sec
        sbc #40
        sta sy
        bcs +
        lda sy+1
        cmp #52
        beq +
        dec sy+1
+
.alak   inc fazk
        lda fazk
        cmp #2
        bcc +
        lda #0
        sta fazk
        inc faz
        lda faz
        cmp #FAZ
        bcc +
        lda #0
        sta faz
+
; vizszintes helyek
        lda #0
        sta t3
        ldx #7
.x      lda eltol,x
        cpx #0
        bne +
        ldy faz
        clc
        adc orr_dx,y
+       clc
        adc sx
        sta t1
        lda sx+1
        adc #0
        sta t2
        beq .kis
        cmp #1
        bne .el
        lda t1
        cmp #<344
        bcs .el
        sec
        bcs .ok
.el     lda #0
        sta t1
.kis    clc
.ok     rol t3
        lda t1
        sta N+c_sx,x
        lda t2                  ; a hold elott sotetebb: ellenfeny
        bne .bar
        lda t1
        sec
        sbc N+c_hx              ; az egen a hold is leng
        sec
        sbc #HOLDX-30+12
        cmp #60
        bcs .bar
        lda #9
        bne *+4
.bar    lda #8
        sta N+c_sc,x
        dex
        bpl .x
        lda t3
        sta N+c_sm
        lda N+c_sx              ; az orr oszlopa
        sta orrx
        lda t3
        and #1
        sta orrx+1
        lda #2
        sta N+c_sc+1
        sta N+c_sc+2
; fuggoleges helyek: harom csoport, kis faziskessel
        lda sy+1
        sta t1
        ldx #2
-       txa
        asl
        asl
        asl
        asl
        asl
        sta t2
        lda ido
        asl
        asl
        adc t2
        tay
        lda szin,y
        clc
        adc #128
        ldy #0
        cmp #86
        bcc +
        iny
        cmp #170
        bcc +
        iny
+       tya
        clc
        adc t1
        pha
        dex
        bpl -
        pla
        sta N+c_sy+1
        sta N+c_sy+2
        pla
        sta N+c_sy+3
        sta N+c_sy+4
        sta N+c_sy+5
        pla
        sta N+c_sy+6
        sta N+c_sy+7
        ldy faz
        clc
        adc orr_dy,y
        sta N+c_sy
; kepek
        lda parf0,y
        sta N+c_sp+3
        lda parf1,y
        sta N+c_sp+4
        lda parf2,y
        sta N+c_sp+5
        lda para0,y
        sta N+c_sa+3
        lda para1,y
        sta N+c_sa+4
        lda para2,y
        sta N+c_sa+5
        lda rudf0,y
        sta N+c_sp+6
        lda rudf1,y
        sta N+c_sp+7
        lda ruda0,y
        sta N+c_sa+6
        lda ruda1,y
        sta N+c_sa+7
        lda #MIK0
        sta N+c_sp+1
        lda #MIK1
        sta N+c_sp+2
        lda #MIK2
        sta N+c_sa+1
        lda #MIK3
        sta N+c_sa+2
; az orr a zenere luktet
        lda beatc               ; UTEM..1 visszaszamol: az utes elejen eros
        lsr
        lsr                     ; 0-5
        eor #7
        sec
        sbc #2                  ; 5..0
        bpl *+4
        lda #0
        sta fp
        lsr
        eor #3
        tay
        lda orrp,y
        sta N+c_sp
        sta N+c_sa
        lda ido
        and #1
        tay
        lda fp
        cmp #3
        bcc *+4
        iny
        iny
        lda orrsz,y
        sta N+c_sc
        lda #$ff
        sta N+c_se
        lda orrx                ; fo_l = (x+12-24)/8 - 8
        sec
        sbc #12+4               ; a varos kozben atlagosan fel cellaval jobbra all
        sta t1
        lda orrx+1
        sbc #0
        bcc .nf
        lsr
        lda t1
        ror
        lsr
        lsr
        sec
        sbc #8
        sta fo_l
        lda N+c_sx
        ora orrx+1
        beq .nf
        lda #1
        bne *+4
.nf     lda #0
        sta fkell
        lda sy+1
; a sprite-savok sorai az y-bol (A)
.sorok  sta t1
        clc
        adc #8
        sta N+c_l2
        adc #12                 ; valtas ys+20 vagy +21, a nem rossz soron
        jsr nemrossz
        sta N+c_x1
        sec
        sbc #3
        sta N+c_l3
        lda t1
        clc
        adc #37
        jsr nemrossz
        sta N+c_x2
        sec
        sbc #3
        sta N+c_l4
        lda t1
        clc
        adc #45
        sta N+c_l4b
        rts
nemrossz
        tay
        and #7
        cmp #3
        bne *+3
        iny
        tya
        clc
        rts
eltol   !byte 124-0,0,24,52,76,100,124,148
orrsz   !byte 10,2,2,8

; ===================== ajandek =====================
        !zone ajandek
ajandek lda ga
        bne .fut
        ldx gi
        lda ido
        cmp gt_l,x
        lda ido+1
        sbc gt_h,x
        bcc .ures
        lda #1                  ; dobas
        sta ga
        lda sx
        clc
        adc #18
        sta gsx
        lda sy+1
        clc
        adc #45
        sta gsy
.ures   lda #0
        sta N+c_ax
        sta N+c_ay
        lda #URES
        sta N+c_ap
        rts
.fut    bmi .szikra
        tay                     ; esik: x egyenletesen, y gyorsulva
        lda ego,y
        tay
        lda #24+XH*8+11-6       ; a kemeny kozepe a talalatkor
        sec
        sbc gsx
        jsr szorz
        clc
        adc gsx
        sta N+c_ax
        ldx gi
        lda gt_y,x
        clc
        adc kv
        adc #131-10
        sec
        sbc gsy
        ldy ga
        pha
        lda es_q,y
        tay
        pla
        jsr szorz2
        clc
        adc gsy
        sta N+c_ay
        lda ga
        lsr
        lsr
        and #3
        tay
        lda ajp,y
        sta N+c_ap
        lda ido
        and #4
        beq *+4
        lda #5
        clc
        adc #2
        lda #10
        sta N+c_ac
        inc ga
        lda ga
        cmp #TES+1
        bcc .ki
        lda #$80                ; megerkezett: szikra, es kigyullad a haz
        sta ga
        ldx gi
        lda gt_s,x
        sta hs
        lda gt_w,x
        sta hw
        lda gt_y,x
        lsr
        lsr
        lsr
        sta hr
        lda #24+XH*8+11-12
        sta gsx
        inc gi
.ki     rts
.szikra ldx gi
        lda gt_y-1,x
        clc
        adc kv
        adc #131-19
        sta N+c_ay
        lda gsx
        sec
        sbc seb
        sta gsx
        sta N+c_ax
        lda ga
        and #$7f
        tay
        lda szif,y
        tay
        lda szip,y
        sta N+c_ap
        lda szisz,y
        sta N+c_ac
        inc ga
        lda ga
        cmp #$8c
        bcc .ki
        lda #0
        sta ga
        rts
szif    !byte 0,0,0,1,1,1,2,2,2,3,3,3
szisz   !byte 1,7,7,8
ego     !for i, 0, TES { !byte i*255/TES }
szorz2  sta m1                  ; elojel nelkul
        sty m2
        lda #0
        ldx #8
-       lsr m2
        bcc +
        clc
        adc m1
+       ror
        dex
        bne -
        rts
SZANBE  = 4*88-70
SZANKI  = 26*88

; --- a csillagok hunyorgasa: 6 kockankent egy masik villan feherre
        !zone hunyor
hunyor  lda cssz
        beq .ki
        dec .sz
        bne .ki
        lda #6
        sta .sz
        ldx .cs                 ; az elozo vissza
        ldy #0
        lda csal,x
        sta p1
        lda csah,x
        sta p1+1
        lda csc,x
        sta (p1),y
        txa
        clc
        adc #7
-       cmp cssz
        bcc +
        sbc cssz
        jmp -
+       sta .cs
        tax
        lda csal,x
        sta p1
        lda csah,x
        sta p1+1
        lda #1
        sta (p1),y
.ki     rts
.sz     !byte 1
.cs     !byte 0

; ===================== felirat az eg jobb also sarkaban: 4 kockankent egy betu gyullad ki vagy alszik el (tools/felirat.py)
        !zone felirat
FELC    = 5*40+27               ; 11x3 cella; jobbra egy oszlop az eg lengesenek
felirat lda ido
        and #3
        bne .ki
        lda .var
        beq .kov
        dec .var
.ki     rts
.kov    ldx .hol
        bne +
        lda ido                 ; a kezdetre var
        cmp #<FELKEZD
        lda ido+1
        sbc #>FELKEZD
        bcc .ki
+       ldy .elo                ; az elozo betu mar nem villan
        lda #15
        sta $d800+FELC,y
        ldy fel_f,x
        cpy #254
        beq .szun
        bcs .ki
        lda fel_f+1,x
        beq .torl
        pha
        lda KC+FELC,y           ; ami alatta van (csillag), az elalvaskor visszajon
        sta .ment,y
        sty .elo
        lda #1
        sta $d800+FELC,y
        pla
        cmp #1                  ; szokoz: a csillagot is eltakarja
        beq .ures
        pha
        asl
        asl
        asl
        tax
        lda #8
        sta t1
-       lda fel_b-$80,x         ; a 240-255. jel kepe
        sta EGCH+$700,x
        inx
        dec t1
        bne -
        pla
        bne .ir
.ures   lda #0
        beq .ir
.torl   lda .ment,y
.ir     sta KA+FELC,y
        sta KB+FELC,y
        sta KC+FELC,y
        jmp .lep
.szun   lda fel_f+1,x
        sta .var
.lep    inc .hol
        inc .hol
        rts
.var    !byte 0
.hol    !byte 0
.elo    !byte 0
.ment   !fill 91, 0
        !src "build/felirat.inc"

; ===================== zaras: a katedralis eltakar mindent =====================
        !zone zaras
KATFO   = 27*88
zaras   lda ksu
        cmp #60
        bcs .kat
        inc ksu
; a katedralis korvonala kepontsoronkent 2 keppontot harap az egbol
.kat    lda #<(KATP+7)
        sec
        sbc pos
        sta p3
        lda #>(KATP+7)
        sbc pos+1
        sta p3+1                ; az elso oszlop helye a kepen
        bmi .van                ; 0-231 kozott vagy alatta van dolga
        bne .tav
        lda p3
        cmp #232
        bcs .tav
        bcc .van
.tav    jmp takar
.van    lda ido
        cmp #<LASS1+4
        lda ido+1
        sbc #>LASS1+4
        bcs .tav
        lda ido                 ; soronkent minden masodik kockaban 4 keppont
        and #1
        ora #78
        tay
.sorok  tya                     ; nyolc keppontsor = egy karaktersor
        lsr
        lsr
        lsr
        tax
        lda s40l,x
        sta p1
        lda s40h,x
        ora #>KC
        sta p1+1
.y      lda kat_p,y
        clc
        adc p3
        tax
        lda p3+1
        adc #0
        beq .ok
        cmp #1
        bne .kov                ; bal oldalt mar kifutott
        cpx #<320
        bcs .kov
.ok     lsr
        txa
        ror
        lsr
        lsr
        sty t3
        tay
        lda (p1),y
        beq .ur
        stx t1
        tax
        lda EGL,x
        sta p2
        lda EGH,x
        sta p2+1
        lda t1
        and #4
        lsr
        lsr
        tax
        lda t3
        and #7
        tay
        lda (p2),y
        and katm,x
        sta (p2),y
.ur     ldy t3
.kov    dey                     ; kettesevel: igy lesz valoban minden masodik sor
        dey
        bmi .keszk
        tya
        and #7
        cmp #6
        bcc .y
        bcs .sorok
.keszk
        jmp takar
; lassulas
lass
        lda ido+1
        cmp #>LASS1
        bcc .ki
        bne .l2
        lda ido
        cmp #<LASS1
        bcc .ki
.l2     lda #1
        sta seb
        lda ido
        cmp #<LASS2
        lda ido+1
        sbc #>LASS2
        bcc .ki
        lda pos                 ; teljes karakteren all meg
        and #7
        beq *+4
        lda #1
        sta seb
        bne .ki
        jmp ablakok
.ki     rts
katm    !byte $0f, $f0
LASS1   = (KATP+130)/2
LASS2   = LASS1+44

; --- az ablakok egyenkent kialszanak, vegul a parkanyok hava is elsotetul
        !zone ablakok
ablakok lda ido
        cmp #<SOTET
        lda ido+1
        sbc #>SOTET
        bcc *+5
        jmp .sotet
        ldx .wk
        beq .uj
        dec .wk
        cpx #10
        beq .k9
        cpx #6
        beq .k0
        rts
.k9     lda #9
        bne .fest
.k0     lda #0
.fest   sta t1
        jmp .oszl
.uj     ldy #40                 ; a kovetkezo vilagito ablak bal szele
.k      lda .wc
        clc
        adc #11
        cmp #40
        bcc +
        sbc #40
+       sta .wc
        cmp #39
        beq .nem
        clc
        adc oszl
        tax
        lda RM+8*256,x
        cmp #$77
        bne .nem
        lda RM+8*256+1,x
        cmp #$77
        beq .van
.nem    dey
        bne .k
        rts
.van    lda #14
        sta .wk
        lda #8
        sta t1
.oszl   ldy .wc
        beq +
        dey
        jsr .o1
+       ldy .wc
        jsr .o1
        ldy .wc
        iny
        jsr .o1
        ldy .wc
        iny
        iny
        cpy #40
        bcc .o1
        rts
.o1     tya
        clc
        adc oszl
        tax
        !for r, 4, SOROK-1 { !zone {
        lda RM+r*256,x
        cmp #$77
        beq .a
        cmp #$79                ; az ablak fenyeben derengo ko
        bne .n
        lda t1
        cmp #8
        beq .n
        lda #0
        beq .i
.a      lda t1
.i      sta CR+r*40,y
.n
        } }
        lda .wk
        cmp #5
        bne +
        lda #0                  ; tobbe ne talalja meg
        sta RM+8*256,x
+       rts
.sotet  lda .sf                 ; szemcsenkent: kockankent minden 16. cella egy fokkal sotetebb, 4 kor alatt fekete
        clc
        adc #7
        and #15
        sta .sf
        sta t1
        ldx #0
-       clc
        lda s40l+SOR0,x
        sta p1
        lda s40h+SOR0,x
        ora #$d8
        sta p1+1
        stx t2
        ldy t1
.c      lda (p1),y
        and #15
        tax
        lda sotl,x
        sta (p1),y
        tya
        clc
        adc #16
        tay
        cpy #40
        bcc .c
        lda t1                  ; soronkent mas eltolas
        clc
        adc #5
        and #15
        sta t1
        ldx t2
        inx
        cpx #SOROK
        bcc -
        lda ido
        cmp #<(32*88+8)
        lda ido+1
        sbc #>(32*88+8)
        bcc .ki
        jmp zar_be
.ki     rts
.wk     !byte 0
.wc     !byte 0
.sf     !byte 0
sotl    !byte 0,15,9,0,0,0,0,8,9,0,9,0,11,0,0,12
SOTET   = 32*88-60
ksu     !byte 0
