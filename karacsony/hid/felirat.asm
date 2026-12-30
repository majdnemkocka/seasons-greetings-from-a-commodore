!zone felirat {
; --- a behavazott embléma es a felirat kint marad, amig a falu keszul ----------------------------------
; A nyito $4000-s bankjara a falunak van szuksege, ezert az embléma karakterei es kepernyoje atkoltoznek a $c000-s bankba:
; keszlet $c800 (a 0-15. karakter helyen a nyito szeltablaja all, 16-47: betuk), kepernyo $c000.
FEHER   = 1
SARGA   = 7
VAR1    = 20                    ; ennyi kocka utan jon a felso sor
VAR2    = 75                    ; a ket sor kozti szunet
TART    = 150                   ; legalabb ennyi ideig olvashato egyutt a ketto
fel_be  ldx #0
-       !for .k, 0, 6 {
        lda $4900+.k*256,x
        sta $c900+.k*256,x
        }
        inx
        bne -
        ldx #127                ; a betuk helye ures: majd a szemcses elotunes tolti ki
        lda #0
-       sta $c880,x
        sta $c900,x
        dex
        bpl -
        ldx #63
-       lda $4980,x
        sta $c980,x
        dex
        bpl -
        lda curscr
        asl
        asl
        ora #$40
        sta .s+2
        lda #$c0
        sta .d+2
        ldy #4
        ldx #0
.s      lda $4000,x
        cmp #48                 ; eg, hotakaro: mar ures
        bcs +
        lda #255
+
.d      sta $c000,x
        inx
        bne .s
        inc .s+2
        inc .d+2
        dey
        bne .s
        ldx #39
-       lda fsor1,x
        beq +
        sta $c000+80,x
        lda fsor2,x
        sta $c000+120,x
        lda #FEHER              ; 8 alatti szin: egyszinu, finom felbontasu karakter
        sta $d800+80,x
        sta $d800+120,x
+       lda asor,x
        beq +
        sta $c000+960,x
        lda #SARGA
        sta $d800+960,x
+       dex
        bpl -
        rts

; kockankent hivjuk. fel: 0 var, 1 felso sor, 2 szunet, 3 also sor, 4 all, 5 olvashato volt eleget, 6 minden eltunik, 7 ures
felirat ldx fel
        lda fel_l,x
        sta .j+1
        lda fel_h,x
        sta .j+2
.j      jmp $ffff
fel_l   !byte <f_var, <f_szor, <f_var, <f_szor, <f_var, <f_r, <f_szor, <f_r
fel_h   !byte >f_var, >f_szor, >f_var, >f_szor, >f_var, >f_r, >f_szor, >f_r
f_var   inc felt
        lda felt
        cmp felv,x
        bcc f_r
f_kov   inc fel
        ldx fel
        lda #0
        sta felt                ; itt: lepes, 0..15
        lda felk,x
        sta felc
f_r     rts
felv    !byte VAR1, 0, VAR2, 0, TART
felk    !byte 0, BE0, 0, BE1, 0, 0, BE0, 0      ; elso karakter
felz    !byte 0, BE1, 0, BE2, 0, 0, 255, 0      ; utolso + 1
feln    !byte 0, 7, 0, 5, 0, 0, 36, 0           ; ennyi karakter kockankent
f_szor  lda feln,x
        sta feli
.c      ldx felt                ; a felt. racslepes a felc. karakterben
        lda felc
        asl
        adc felc
        clc
        adc f_arow,x
        and #7
        sta .y+1
        lda f_amsk,x
        sta .m+1
        lda felc
        lsr
        lsr
        lsr
        lsr
        lsr
        ora #$c8
        sta .r+2
        sta .w+2
        lda felc
        asl
        asl
        asl
        sta .r+1
        sta .w+1
        sec                     ; forras: betuk + 8*(c-BE0)
        sbc #<(BE0*8-betuk)
        sta .f+1
        lda .r+2
        and #7
        sbc #>(BE0*8-betuk)
        sta .f+2
.y      ldy #0
        lda #0
        ldx fel
        cpx #6
        beq .r
.f      lda $ffff,y
.r      eor $ffff,y
.m      and #0
        ldx .r+1
        stx .r2+1
        ldx .r+2
        stx .r2+2
.r2     eor $ffff,y
.w      sta $ffff,y
        inc felc
        ldx fel
        lda felc
        cmp felz,x
        bcc +
        lda felk,x
        sta felc
        inc felt
        lda felt
        cmp #16
        bne +
        jmp f_kov
+       dec feli
        beq +
        jmp .c
+       rts
fel     !byte 0
felt    !byte 0
felc    !byte 0
feli    !byte 0
f_arow  !byte 0,4,2,6,0,4,2,6,1,5,3,7,1,5,3,7
f_amsk  !byte $cc,$cc,$33,$33,$33,$33,$cc,$cc,$cc,$cc,$33,$33,$33,$33,$cc,$cc
        !src "build/betu.asm"
}
