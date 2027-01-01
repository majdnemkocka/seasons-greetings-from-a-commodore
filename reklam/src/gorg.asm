; ---------- gordulo stablista a monitor 26x14 cellas kepen. A gepeles elott a $db00-s RAM-ba kerul (R5), a vege-focim elejen innen $a400-ra, a kiurult fa helyere.
; Ket kockankent egy keppont: soronkent sajat masolo (futaskor irja meg magat), es csak ott masol, ahol szoveg van.
; A tartalom 8 keppontos sorokban all: cs, ce = az elso es az utolso utani cella * 8, co = szin (0: ket hasab)
        !cpu 6510
        !src "build/re_cim.inc"
        !src "build/sprite.inc"
SIN     = $0400
KEP     = $4400
KO      = $4400 + 3 * 40 + 7
BO      = $6000 + 3 * 320 + 56
CH      = $0200
GEN     = $a900                 ; 14 masolo, egyenkent GH bajt
UJS     = $ad00                 ; a legalul belepo kepvonal
fc_     = $84
sub_    = $85
r_      = $86
kind    = $87                   ; 0 ures, 1-2 ketszeres betu felso/also fele, 3 sima
hr      = $88
ures    = $89
l_      = $8a
hl_     = $8b
txt     = $8c
tp      = $8e
* = $a400
        jmp init
        jmp lepes
        jmp hullam
        jmp pelyhek
hullam  lda jel                 ; megallt: szinhullam a jokivansagon
        and #3
        bne .v
        inc .ho
        ldy .ho
        ldx #25
-       tya
        and #15
        sty t1
        tay
        lda .hsz,y
        sta KO+WSOR*40,x
        sta KO+(WSOR+1)*40,x
        sta KO+(WSOR+3)*40,x
        sta KO+(WSOR+4)*40,x
        ldy t1
        iny
        dex
        bpl -
.v      rts
.ho     !byte 0
.hsz    !byte $70,$70,$70,$70,$70,$10,$10,$10,$30,$30,$30,$30,$30,$10,$10,$10
WSOR    = 4

; nyolc pehely, kockankent (megszakitasbol): negy nagy 1, negy kicsi fel keppontot esik; a kepen kivul lepnek be es ki
pelyhek ldx #7
.p      cpx #4
        bcc +
        lda ido                 ; a kicsik minden masodik kockaban
        lsr
        bcc .x
+       inc py_,x
        lda py_,x
        cmp #20
        bne +
        lda ujp
        beq .x
        lda bit_,x
        ora $d015
        bne .be
+       cmp #251
        bne .x
        lda bit_,x
        eor #$ff
        and $d015
.be     sta $d015
.x      txa
        asl
        tay
        lda py_,x
        sta $d001,y
        sty .y+1
        txa
        asl
        asl
        asl
        asl
        asl
        adc ido
        tay
        lda SIN,y
        lsr
        lsr
        clc
        adc px_,x
.y      ldy #0
        sta $d000,y
        txa
        asl
        asl
        adc ido
        lsr
        lsr
        lsr
        lsr
        and #3
        ora pk_,x
        sta KEP+$3f8,x
        lda pc_,x
        sta $d027,x
        dex
        bpl .p
        lda #%10001000
        sta $d010
        rts
ujp     !byte 1
py_     !byte 10,200,72,136, 0,70,130,200
px_     !byte 40,120,200,20, 80,160,225,40       ; a 3. es 7. pehely 256-tal odebb
pk_     !byte S_PEHELY+8,S_PEHELY+4,S_PEHELY+8,S_PEHELY+4, S_PEHELY,S_PEHELY,S_PEHELY,S_PEHELY
pc_     !byte 1,1,1,1,15,15,15,15
bit_    !byte 1,2,4,8,16,32,64,128

init    lda #<GEN               ; a masolok megirasa
        sta p1
        lda #>GEN
        sta p1+1
        ldx #0
.g      lda p1
        sta gl,x
        lda p1+1
        sta gh,x
        cpx #13                 ; az also sor az uj kepvonalbol tolt
        bne +
        lda #<UJS
        sta minta_u+1
        lda #>UJS
        sta minta_u+2
+       ldy #GH-1
-       lda minta,y
        sta (p1),y
        dey
        bpl -
        ldy #15*3               ; a kovetkezo sor 320 bajttal odebb van
-       lda minta+3,y
        clc
        adc #<320
        sta minta+3,y
        lda minta+4,y
        adc #>320
        sta minta+4,y
        dey
        dey
        dey
        bpl -
        lda p1
        clc
        adc #GH
        sta p1
        bcc +
        inc p1+1
+       inx
        cpx #14
        bne .g
        lda #0
        ldx #44
-       sta cs,x
        dex
        bpl -
        sta sub_
        sta hr
        sta ures
        lda #<szoveg
        sta txt
        lda #>szoveg
        sta txt+1
        lda #SOROK
        sta hl_
        lda jel
        sta l_
        rts
minta   ldx #0
.m      !for i, 0, 6 {
        lda BO+i+1,x
        sta BO+i,x
        }
minta_u lda BO+320,x
        sta BO+7,x
        txa
        clc
        adc #8
        tax
        cpx #0
        bne .m
        rts
GH      = * - minta

lepes   lda hl_
        bne *+5
        jmp hullam
        lda jel
        sec
        sbc l_
        cmp #2
        bcs +
        rts
+       !if NTSC {
-       lda $d012               ; start just behind the beam: then the copy, slower than the beam, never meets it
        cmp #88
        bcc -
        cmp #125
        bcs -
        lda #$11                ; this wait is not work: the main loop's stopwatch starts again
        sta $dc0e
        lda l_                  ; C = 0. Always two steps on, so a late line is made up
        adc #2
        } else {
        lda jel
        }
        sta l_
        lda sub_
        beq *+5
        jmp .vonal
; --- uj tartalomsor: minden egy sorral feljebb
        ldx #0
-       lda cs+1,x
        sta cs,x
        lda ce+1,x
        sta ce,x
        lda co+1,x
        sta co,x
        inx
        cpx #14
        bne -
        jsr kov
        ldx #25*8
        lda #0
-       sta UJS,x
        txa
        sec
        sbc #8
        tax
        lda #0
        bcs -
; szinek es masolasi hatarok
        ldx #0
.s      stx r_
        lda kl+3,x
        clc
        adc #7
        sta p1
        lda kh+3,x
        sta p1+1
        lda ce,x
        bne .volt
        lda #$60                ; ures volt: kek alap (ez vilagit a kavara)
        ldy #25
-       sta (p1),y
        dey
        bpl -
        lda ce+1,x
        bne +
        sta hat,x
        beq .sk
+       lda cs+1,x
        jmp .hb
.volt   lda ce+1,x
        bne +
        lda cs,x
        pha
        lda ce,x
        jmp .hk
+       lda cs,x
        cmp cs+1,x
        bcc .hb
        lda cs+1,x
.hb     pha
        lda ce+1,x
        cmp ce,x
        bcs .hk
        lda ce,x
.hk     sta hat,x
        lda gl,x
        sta p2
        lda gh,x
        sta p2+1
        lda hat,x
        ldy #GH-4
        sta (p2),y
        pla
        ldy #1
        sta (p2),y
        lda ce+1,x
        beq .sk
        lsr
        lsr
        lsr
        tay
        lda cs+1,x
        lsr
        lsr
        lsr
        sta t1
        lda co+1,x
        beq .ket
-       dey
        sta (p1),y
        cpy t1
        bne -
        beq .sk
.ket    lda #$10
        cpy #HASAB+1
        bcs +
        lda #$e0
+       dey
        sta (p1),y
        cpy t1
        bne .ket
.sk     ldx r_
        inx
        cpx #14
        beq *+5
        jmp .s
; --- a belepo kepvonal
.vonal  ldy kind
        beq .masol
        lda sub_
        cpy #3
        beq +
        lsr
        cpy #2
        bne +
        ora #4
+       sta fc_
        ldx cs+14
        ldy #0
.b      sty t1
        lda (tp),y
        asl
        asl
        asl
        ora fc_
        tay
        bcs .b2
        lda CH,y
        bcc +
.b2     lda CH+256,y
+       sta UJS,x
        txa
        clc
        adc #8
        tax
        ldy t1
        iny
        cpx ce+14
        bne .b
.masol  ldx #0
.c      lda hat,x
        beq +
        stx r_
        lda gl,x
        sta .j+1
        lda gh,x
        sta .j+2
.j      jsr $ffff
        ldx r_
+       inx
        cpx #14
        bne .c
        lda sub_
        clc
        adc #1
        and #7
        sta sub_
        bne .r
        dec hl_
        lda hl_
        cmp #16                 ; innen nem jon uj pehely, a tobbi lehull
        bne .r
        lda #0
        sta ujp
.r      rts
; a kovetkezo tartalomsor a 14. helyre
kov     lda #0
        sta ce+14
        sta kind
        lda ures
        beq +
        dec ures
        rts
+       lda hr
        beq .uj
        lda #0                  ; a ketszeres sor also fele
        sta hr
        lda cs+13
        sta cs+14
        lda ce+13
        sta ce+14
        lda co+13
        sta co+14
        lda #2
        sta kind
        rts
.uj     ldy #0
        lda (txt),y             ; $80+n: n ures sor; kulonben 1 ketszeres, 0 sima; szin, elso cella*8, veg*8, betuk
        bpl +
        and #$7f
        sta ures
        dec ures
        lda #1
        jmp .lep
+       sta hr
        beq *+6
        lda #1
        bne *+4
        lda #3
        sta kind
        iny
        lda (txt),y
        sta co+14
        iny
        lda (txt),y
        sta cs+14
        iny
        lda (txt),y
        sta ce+14
        lda txt
        clc
        adc #4
        sta tp
        lda txt+1
        adc #0
        sta tp+1
        lda ce+14
        sec
        sbc cs+14
        lsr
        lsr
        lsr
        clc
        adc #4
.lep    clc
        adc txt
        sta txt
        bcc +
        inc txt+1
+       rts
        !src "build/gorg.inc"
GVEG
        !if GVEG > $a900 { !error "gorg hosszu ", GVEG }
cs      = $ae00                 ; 15-15-15
ce      = cs+15
co      = ce+15
hat     = co+15
gl      = hat+14
gh      = gl+14
