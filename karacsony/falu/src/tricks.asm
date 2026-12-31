!zone tricks
; --- forgatokonyv: 4 bajtos esemenyek a zene kockaszamlalojahoz kotve ----------
; varakozas, feny, celszint, tempo (7. bit: elobb azonnal teljes fenyre ugrik)
score_init
        lda #<SCORE
        sta evp
        lda #>SCORE
        sta evp+1
        lda #0
        sta evtl
        sta evth
        sta evend
        rts
events  lda evend
        beq .more
        lda songhi              ; vege: megvarjuk, amig ujrakezdodik a dal
        beq score_init
        rts
.more   ldy #0
        lda (evp),y
        clc
        adc evtl
        tax
        lda evth
        adc #0
        cmp songhi
        bcc .do
        bne .eret
        cpx songlo
        beq .do
        bcs .eret
.do     sta evth                ; esedekes
        stx evtl
        iny
        lda (evp),y
        tax
        iny
        lda (evp),y
        sta tmp
        iny
        lda (evp),y
        tay
        lda evp
        clc
        adc #4
        sta evp
        bcc +
        inc evp+1
+       txa
        bmi .spec
        lda tmp
        sta l_lvl,x
        sta l_tgt,x
        lda #1
        sta l_cnt,x
        tya
        bpl +
        and #$7f                ; felvillanas: azonnal teljes feny, onnan halvanyul
        tay
        lda #LMAX
        sta l_t,x
        sta l_dirty,x
        stx lidx                ; a zenere villano feny kap eloszor szint
        dec lidx
+       tya
        sta l_per,x
        jmp .more
.eret   rts
.spec   cmp #129
        beq .kid
        bcc .walk
        cmp #131
        bcc .pull
        beq .tov
        cmp #132
        bne +
        lda tmp                 ; egy alak megjelenik (8) vagy eltunik (0)
        sta al_cel,y
.tov    jmp .more
+
        sta evend
        rts
.walk   lda tmp
        sta shdir
        beq +
        lda #35
+       sta shpos
        jmp .more
.kid    lda #1
        sta j_tm+J_KID
        jmp .more
.pull   lda tmp                 ; az animacio a zsinorhuzas kockajara ugrik
        sta kidact
        lda #KID_PULL-1
        sta j_cur+J_KID
        lda #1
        sta j_tm+J_KID
        sta kidgo
        jsr kid_pull
        jmp .more

; A gyerek meghuzta a zsinort: a sajat szobaja, vagy az egesz falu elsotetul.
kid_pull
        ldx #4                  ; a szobaja gyorsan
        jsr .snap
        lda kidact
        beq +
        ldx #NLIGHT-1
-       jsr .snap
        dex
        bpl -
+       rts
.snap   lda #0
        sta l_tgt,x
        sta l_lvl,x
        lda #1
        sta l_per,x
        rts

; --- fenyek --------------------------------------------------------------------
; Minden feny sajat tempoban lep a celszintje fele. A cellai eltolva kovetik: kozeprol
; kifele, vegul a fal es a ho. Kockankent legfeljebb BUDGET cella szine valtozik,
; ami nem fert bele, a kovetkezo kockan folytatodik.
BUDGET = 14
!macro cella .n {                ; bankonkent mindket szinterkepbe
        ldy c_lo,x
        lda colb
        sta SCR_A+.n*256,y
        sta SCR_B+.n*256,y
        lda q0
        sta SCR_A+$8000+.n*256,y
        sta SCR_B+$8000+.n*256,y
        jmp cellakesz
}
all     !byte 0                 ; 1: az epp szinezett feny elerte a celjat
lights  lda frame
        and #1
        tax
.st     dec l_cnt,x
        bne .sn
        lda l_per,x
        sta l_cnt,x
        lda l_t,x
        cmp l_tgt,x
        beq .hely
        bcc +
        dec l_t,x
        bcs ++
+       inc l_t,x
++      lda #1
        sta l_dirty,x
        bne .sn
.hely   lda l_lvl,x             ; a lobbanas alja: vissza a teljes fenyre
        sta l_tgt,x
.sn     inx
        inx
        cpx #NLIGHT
        bcc .st
        lda frame
        lsr
        bcs .draw
; lobogas: az ego gyertyak, lampak, kandallo sorban uj veletlen celszintet kapnak
        ldy fidx
        iny
        cpy #NFLAME
        bcc +
        ldy #0
+       sty fidx
        ldx flames,y
        lda l_lvl,x
        cmp #13
        bcc .draw               ; nem eg, vagy epp mas dolga van
        lda l_t,x
        cmp l_tgt,x
        bne .draw               ; meg uton van
        jsr rnd
        and #15
        tay
        lda l_lvl,x
        sec
        sbc candle,y
        sta l_tgt,x
        lda #1
        sta l_per,x
.draw   lda #BUDGET
        !if NTSC {
        ldx ready               ; late already: the colors wait
        bne .rk
        ldx hatod
        cpx #1
        beq +
        ldx rowk
        cpx #9
        bcs .kev
        bcc +
.rk     rts
        } else {
        ldx rowk
        cpx #5
        bcc .rk                 ; mar a kovetkezo kepnel tart a sugar
        cpx #8                  ; a ho keson lett kesz (sorok: 15 + 21n): behozzuk a lemaradast
        bcc +
        cpx #9
        bcc .kev
.rk     rts                     ; nagyon keson: a szinek ma varnak, az l_dirty megorzi oket
        }
+       ldx shpos               ; ha a setalo is mozog, kevesebb jut
        bmi ++
.kev    lda #BUDGET-8
++      sta budget
        lda #NLIGHT
        sta lleft
        ldx lidx
.dl     inx
        cpx #NLIGHT
        bcc +
        ldx #0
+       lda l_dirty,x
        beq .dn
        stx lidx
        lda #0
        sta l_dirty,x
        ldy #0
        lda l_t,x
        sta curt
        cmp l_lvl,x
        bne +
        iny
+       sty all
        lda l_first+1,x
        sta cend
        lda l_first,x
        tax
.cl     lda curt
        sec
        sbc c_dly,x
        bcs +
        lda #0
+       cmp #STEPS
        bcc +
        lda #STEPS-1
+       ldy all
        beq +
        tay                     ; a feny a helyen van: allando szin
        lda nyug,y
+       cmp c_st,x              ; csak ha tenyleg valtozik
        bne .put
.skip   inx
        cpx cend
        bcc .cl
        ldx lidx
        !if NTSC {
        lda ready
        bne .rk
        lda hatod               ; before the sixth frame, which has no new picture, there is time
        cmp #1
        beq .dn
        lda rowk
        cmp #10
        bcs .rk
        ldy hatod
        cpy #6
        bne .dn
        cmp #5
        bcs .rk
        } else {
        lda rowk                ; sok feny mozog egyszerre: a tobbi a kovetkezo kockan jon
        cmp #10
        bcs .rk
        cmp #5
        bcc .rk
        }
.dn     dec lleft
        bne .dl
        stx lidx
        rts
.put    ldy c_st,x
        sta c_st,x
        clc
        adc c_ofs,x
        sta q1
        tya
        clc
        adc c_ofs,x
        tay
        lda ramp_a,y            ; a regi szinek
        sta q2
        lda ramp_b,y
        ldy q1
        cmp ramp_b,y
        bne .wr
        lda ramp_a,y
        cmp q2                  ; a lepcsok fele nem hoz uj szint: azokat nem irjuk ki
        beq .skipj
.wr     lda ramp_b,y
        sta q0
        lda ramp_a,y
        sta colb
        lda c_hi,x
        beq .l0
        cmp #2
        bcc .l1
        beq .l2
        +cella 3
.l0     +cella 0
.l1     +cella 1
.l2     +cella 2
.skipj  jmp .skip
cellakesz
        dec budget
        beq +
        jmp .skip
+       ldx lidx                ; mara eleg: innen folytatjuk
        lda #1
        sta l_dirty,x
        dex
        bpl +
        ldx #NLIGHT-1
+       stx lidx
        rts
flames  !byte 17, 0, 18, 10, 19, 11, 17, 18, 10, 19
NFLAME = * - flames
candle  !byte 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 3, 3, 3

; --- kis animaciok: fust harom kemenyen, elet az ablakokban ----------------
; Minden animacionak sajat ideje van; egy kockan legfeljebb JOBMAX-ot rajzolunk at, mindket
; bankba egyszerre. Ha a sugar mar messze jar, a rajzolas a kovetkezo kockara marad.
JOBMAX  = 3
JOBLATE = 12                    ; a kep aljan (250. rasztersor utan) mar nem kezdunk uj rajzolasba
anims   ldx #NJOB-1
-       lda j_tm,x
        beq +
        cmp #255                ; all: csak esemeny inditja
        beq +
        dec j_tm,x
+       lda frame               ; az alakok 4 kockankent egy pontmintaval lesznek teljesebbek, vagy fogynak
        and #3
        bne +
        lda al_cel,x
        cmp al_lvl,x
        beq +
        bcs ++
        dec al_lvl,x
        dec al_lvl,x
++      inc al_lvl,x
        lda #0                  ; azonnal ujra kell rajzolni
        sta j_tm,x
        sta j_showh,x
+       dex
        bpl -
        lda #JOBMAX
        sta jobdb
        lda #JOBLATE
        sta joblim
.uj     jsr egyjob
        lda #JOBLATE-2          ; a masodiknak, harmadiknak korabban kell indulnia
        sta joblim
        dec jobdb
        bne .uj
        rts
jobdb   !byte 0
joblim  !byte 0
egyjob  lda ready               ; mar a kovetkezo kocka megy: ma nem fer bele
        bne .aret
        lda rowk
        cmp joblim
        !if NTSC {
        bcc +
        lda hatod
        cmp #1
        bne .aret
+
        } else {
        bcs .aret
        }
        ldy #NJOB               ; korbe haladva az elso esedekes
.find   ldx jobi
        inx
        cpx #NJOB
        bcc +
        ldx #0
+       stx jobi
        lda j_tm,x
        beq .due
.nf     dey
        beq .aret
        jmp .find
.aret   lda #1                  ; nincs tobb dolog, vagy keso van
        sta jobdb
        rts
.due    !if NTSC {              ; a rising smoke or a half visible figure takes 130 lines: only next to the sixth frame, which has no new picture
        lda hatod
        cmp #1
        beq ++
        cmp #6
        bne +
        lda rowk
        cmp #9
        bcc ++
+       cpx #NSMK
        bcs +
        lda s_fr,x
        bne .nf
        beq ++
+       lda al_lvl,x
        cmp #8
        bcc .nf
++
        }
        lda j_per,x
        sta j_tm,x
        inc j_cur,x
        lda j_cur,x
        cpx #J_KID
        bne ++
        cmp #KID_PULL
        bne ++
        lda kidgo
        bne +++
        dec j_cur,x             ; keze a zsinoron: var a zenere
        lda j_cur,x
        jmp ++
+++     lda j_cur,x
++      cmp j_first+1,x
        bcc +
        lda j_first,x
        sta j_cur,x
        cpx #J_KID
        bne +
        lda #255                ; a gyerek elment
        sta j_tm,x
        lda #0
        sta kidgo
        lda j_cur,x
+       sty raw
        tay
        lda s_lo,y
        cmp j_shown,x           ; ugyanaz a kocka all tovabb: nincs dolgunk
        bne +
        lda s_hi,y
        cmp j_showh,x
        bne +
        ldy raw
        jmp .nf
+       lda s_lo,y
        sta p
        sta j_shown,x
        lda s_hi,y
        sta p+1
        sta j_showh,x
t_draw  cpx #NSMK
        bcs .alak
        jsr smoke
        cpx #NSMK-1
        bne .rajz
        jmp .spr
.alak   lda al_lvl,x
        bne +
        lda #255                ; eltunt: az ures ablak meg egyszer, utana all, amig vissza nem hivjak
        sta j_tm,x
        lda #0
+       cmp #8
        bcs .rajz
        asl
        asl
        sta colb
        lda al_ul,x
        sta q0
        lda al_uh,x
        sta q0+1
        stx raw
        ldy #47                 ; ures ablak + az alak pontjainak egy resze
-       tya
        and #3
        ora colb
        tax
        lda (p),y
        eor (q0),y
        and al_maszk,x
        eor (q0),y
        sta fbuf,y
        dey
        bpl -
        ldx raw
        lda #<fbuf
        sta p
        lda #>fbuf
        sta p+1
.rajz   lda j_dlo,x
        sta q0
        sta q1
        lda j_dhi,x
        ora #$40
        sta q0+1
        ora #$80
        sta q1+1
        lda j_rows,x
        tax
.row    ldy #15
.byte   !for .i, 0, 3 {
        lda (p),y
        sta (q0),y
        sta (q1),y
        dey
        }
        bpl .byte
        dex
        bne +
        rts
+        lda p
        clc
        adc #16
        sta p
        bcc +
        inc p+1
        clc
+       lda q0                  ; kovetkezo cellasor: +320
        adc #$40
        sta q0
        sta q1
        lda q0+1
        adc #1
        sta q0+1
        ora #$80
        sta q1+1
        jmp .row

; a bal szelso kemeny fustje: ugyanaz a rajz a 7. sprite-ban
.spr    ldx #39                 ; a 20. sor mar a hosapka
-       ldy sp_be,x
        lda (p),y
        ldy sp_ki,x
        sta $5f40,y
        sta $df40,y
        dex
        bpl -
        rts
sp_be   !for .i, 0, 19 { !byte (.i&$18)*2+(.i&7), (.i&$18)*2+(.i&7)+8 }
sp_ki   !for .i, 0, 19 { !byte .i*3, .i*3+1 }

; Begyujtas: a fust eleje a kemenytol indul es a gomolyokkal egyutt emelkedik; folotte nincs semmi, a hatarsav raszteres
NSMK    = 4
s_fr    !byte 22,28,25,31       ; a fust eleje (kepsor; 20: a kemeny teteje), kulonbozo idoben indulnak
s_ct    !byte 3,3,3,3
s_mask  !byte 0,$44,$aa,$ee, 0,$11,$55,$bb
smoke   lda s_fr,x
        beq .kesz
        dec s_ct,x
        bne +
        lda #3
        sta s_ct,x
        dec s_fr,x
+       lda s_fr,x
        sta tmp
        stx raw
        ldy #47
.sb     tya
        and #7
        sta colb
        tya
        lsr
        and #$18
        ora colb                ; kepsor
        cmp #20                 ; a hosapka mindig latszik
        bcs .teli
        sec
        sbc tmp
        bcs .teli
        cmp #$fd
        bcc .ures
        and #3
        sta cola
        lda colb
        and #1
        asl
        asl
        ora cola
        tax
        lda (p),y
        and s_mask,x
        jmp .ki
.ures   lda #0
        !byte $2c
.teli   lda (p),y
.ki     sta fbuf,y
        dey
        bpl .sb
        lda #<fbuf
        sta p
        lda #>fbuf
        sta p+1
        ldx raw
.kesz   rts
fbuf    !fill 48, 0

; --- arnyek a foldszinti ablakban: 24x24 pont ujrairasa mindket bankban ------
!macro winrow .to {             ; harom cellasor, soronkent 24 bajt
        !for .c, 0, 2 {
        ldy #.c*24+23
        ldx #23
-       lda (p),y
        sta .to+.c*320,x
        dey
        dex
        bpl -
        }
}
WINBM = $4000 + 15*320 + 19*8
shadow  lda shpos
        bmi .hret
        lda frame               ; egyik kockan az egyik, a kovetkezon a masik bank
        and #2
        bne .hret
        lda frame
        lsr
        ldx shpos
        lda sh_lo,x
        sta p
        lda sh_hi,x
        sta p+1
        bcs +
        +winrow WINBM
        rts
+       +winrow WINBM+$8000
        lda shdir
        bne +
        inc shpos
        lda shpos
        cmp #36
        bcc .hret
        lda #$80
        sta shpos
.hret   rts
+       dec shpos               ; 0 utan $ff: megall
        rts
sh_lo   !for .i, 0, 35 { !byte <(SHADOWS + .i*72) }
sh_hi   !for .i, 0, 35 { !byte >(SHADOWS + .i*72) }
