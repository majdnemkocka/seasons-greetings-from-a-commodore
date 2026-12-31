; Havazo toltokeperny - az 1982-es "PLEASE WAIT A MINUTE" kep, amely behavazodik.  PAL C64.  ACME.
; $c000 szinek  $c400 program es tablak  $e000 bitmap.  A betolto lakoresze $0200-n van ($02-$0c nulla lap).
; Belepes: jmp keret,  A = 0: kek kep felirattal,  A = 1: fekete kep felirat nelkul (ujrakezdeskor)
        !cpu 6510
        !src "build/gep.asm"
        !src "build/lakoA.inc"
N       = 12
BM      = $e000
SCR     = $c000
p       = $10
lz_dst  = $02+3
mask    = $12
yy      = $13
seed    = $14           ; 2
gx      = $16
goal    = $17
mode    = $18           ; 0 havazik, 1 porladnak a betuk
vsy     = $19
cnt     = $1a
ci      = $1b           ; 2 a porlasztas sorszama
q       = $1d
plain   = $1f
fst     = $20
cnt2    = $21
tmp2    = $22
tmp3    = $23
p2_     = q
        * = $c400
keret   sta plain
        sei
        ldx #$ff
        txs
        lda #$35
        sta $01
        lda #$7f
        sta $dc0d
        sta $dd0d
        lda $dc0d
        lda $dd0d
        lda #0
        ldx #ci+1-gx            ; gx, goal, mode, vsy, cnt, ci
-       sta gx,x
        dex
        bpl -
        sta fst
        sta lz_dst+1
        lda #$5a
        sta seed
        sta seed+1
        ldy plain               ; elso inditaskor az inditoprogram mar elkeszitette a feliratot
        beq +
        jsr torol
+       jsr paint
        jsr r_be
        lda #<rt
        sta $fffa
        lda #>rt
        sta $fffb
-       bit $d011
        bpl -
        lda #$3b
        sta $d011
        lda #$08
        sta $d016
        sta $d018
        lda #0
        sta $dd00
        ldx #160
-       sta hx-1,x
        dex
        bne -
        ldx #N-1
-       jsr spawn
        jsr rnd                 ; eleinte szetszorva, a kep folott
        and #31
        eor #$ff
        sta fy,x
        dex
        bpl -
        lda #1
        sta $d01a
        sta $d019
        cli
        ; --- a nyitojelenet ket reszlete; kozben a megszakitas havazik
        lda #0
        jsr link_load_comp
        jsr link_load_next_comp
        lda #MAG                ; betelt a hotakaro
        sta goal
        ldx #50
        jsr wait
        jmp $4090               ; atkotes a nyitohoz: nyito/src/atkot.asm

wait    lda vsy
-       cmp vsy
        beq -
        dex
        bne wait
rt2     rts
rt      rti

torol   lda #<BM                ; bitmap torlese
        sta p
        lda #>BM
        sta p+1
        ldy #0
        tya
        ldx #31
-       sta (p),y
        iny
        bne -
        inc p+1
        dex
        bne -
-       sta $ff00,x
        inx
        cpx #$40                ; $ff40-tol a sprite-reteg programja van
        bne -
        rts
; keret, hatter+ho, betuk
paint   ldx plain
        lda pbord,x
        sta $d020
        lda psnow,x
        ldy #0
-       sta SCR,y
        sta SCR+$100,y
        sta SCR+$200,y
        sta SCR+$2e8,y
        iny
        bne -
        txa
        bne rt2
        lda #$e6
        ldy #39
-       sta SCR+40,y
        sta SCR+120,y
        dey
        bpl -
        rts
pbord   !byte 14,0
psnow   !byte $16,$f0

rnd     lda seed
        asl
        rol seed+1
        bcc +
        eor #$2d
+       sta seed
        eor seed+1
        rts

; --- egy kocka -------------------------------------------------------------------------
; (a megszakitas a sprite-reteg reszebol jon ide, engedelyezett megszakitasokkal)
kocka   inc fst
        ldx #N-1
.fl     lda fhi,x               ; torles: visszaforditjuk a pontot
        beq +
        sta p+1
        lda flo,x
        sta p
        ldy #0
        lda (p),y
        eor fm,x
        sta (p),y
        tya
        sta fhi,x
+       dex
        bpl .fl
        jsr ground              ; a hotakaro akkor no, amikor egy pehely sincs kirajzolva
        ldx #N-1
.fm     lda fspd,x
        beq .slow
        cmp #255                ; szabad hely (porladaskor)
        beq .nx0
        lda fy,x
        clc
        adc fspd,x
        sta fy,x
        jmp .pl
.slow   inc fy,x
.pl     lda fst                 ; ringas
        clc
        adc fph,x
        and #31
        bne +
        lda fph,x
        asl
        bcs .lf
        lda fb,x
        cmp #7
        beq +
        inc fb,x
        bcc +
.lf     lda fb,x
        beq +
        dec fb,x
+       lda fy,x
        cmp #200
        bcc .on
        cmp #225                ; meg a kep folott
        bcs .nx0
        jsr spawn
.nx0    jmp .nx
.on     sta yy
        lsr
        lsr
        lsr
        tay
        lda fc,x
        cpy #1                  ; a betuk mogott lathatatlan
        beq .txt
        cpy #3
        bne .free
.txt    lda mode
        ora plain
        beq .nx0
        lda fc,x
.free   sta q
        asl
        asl
        asl
        jsr cimez2
        lda yy
        and #7
        tay
        lda fb,x
        stx q+1
        tax
        lda bits,x
        ldx q+1
        sta mask                ; minden pehely ket keppont szeles, mint a kesobbi jelenetekben
        lsr
        ora mask
        sta mask
        and (p),y
        beq .air
        jsr spawn               ; a hotakaroba ert
        jmp .nx
.air
.plot   tya                     ; kirajzolas
        ora p
        sta p
        sta flo,x
        lda p+1
        sta fhi,x
        ldy #0
        lda mask
        sta fm,x
        eor (p),y
        sta (p),y
.nx     dex
        bmi done
        jmp .fm
done    inc vsy
        jsr a_feny
        lda mode                ; vegul a betuk: igy a pelyhek csak a kep felett vannak letorolve
        beq +
        lda plain
        bne +
        jmp crumble
+       rts

; ho a betuk tetejen: a toltessel egyutt 1-3 keppontra vastagodik, a felso retegek kicsit tulnyulnak
betuho  lda plain
        ora mode
        bne .br
        lda goal
        lsr
        lsr
        sta tmp2
        lda bho                 ; kovetkezo oszlop (ket keppont); korbeerve a masik felirat
        clc
        adc #61
        cmp #160
        bcc +
        sbc #160
        inc bhs
+       sta bho
        tax                     ; nem mindenutt egyforma vastag
        and #4
        beq +
        dec tmp2
+       lda tmp2
        bmi .br
        lda bhs
        and #1
        asl
        tay
        jsr cimez
        jsr alatt               ; alatta a betu teteje
        txa
        and #3
        tay
        lda two,y
        sta mask
        ldy #7
        and (q),y
        beq .br
.bc     lda (p),y
        and mask
        beq .bu
        dey
        dec tmp2
        bpl .bc
        bmi .br
.bu     lda mask
        cpy #7
        beq +
        lsr
        ora mask
+       ora (p),y
        sta (p),y
.br     rts
bho     !byte 0
bhs     !byte 0

; Fel sor (negy sprite) mutatoi es Y-ja; a ket csoport fel sorral eltolva, igy nem latszanak savok. A = a kovetkezo sora
r_sor   lda r_n
        lsr
        php
        cmp r_van
        lda r_g
        bcs +
        adc #r_tab2-r_tab
+       tax
        plp
        bcs .b
        !for s, 0, 3 {
        lda r_tab+s,x
        sta SCR+$3f8+s*2
        }
        lda r_y
        !for s, 0, 3 { sta $d001+s*4 }
        bcc .k
.b      !for s, 0, 3 {
        lda r_tab+4-s,x
        sta SCR+$3f9+s*2
        }
        lda r_y
        !for s, 0, 3 { sta $d003+s*4 }
        ldx r_g                 ; uj sor kovetkezik
        inx
        inx
        cpx #5
        bcc +
        txa
        sbc #5
        tax
+       stx r_g
.k      inc r_n
        lda r_n                 ; a masik csoport 10, illetve 11 vonallal lejjebb
        cmp r_alj               ; idaig ert le a havazas eleje
        bcs .v
        and #1
        eor #1
        adc #10
        adc r_y
        bcs .v
        sta r_y
        adc #255-2              ; Y elott 3 vonallal, az elozo sprite ures soraiban
        sta $d012
        rts
.v      lda #255                ; kifutottunk a kepbol
        rts

; a 252. sor (250 keso volt: az utolso sprite-sor megszakitasa 246-nal indul, es a 250 mar elmult, mire beirta;
; 22 kockankent egy teljes kep kimaradt): a racs egy keppontot esik es ringatozik, utana jonnek a bitmapes pelyhek
r_kep   inc r_t
        inc r_ph
        lda r_ph
        cmp #21
        bne +
        lda #0
        sta r_ph
        ldx r_id                ; uj sor lep be felul: 2-vel vissza, 5 szerint
        dex
        dex
        bpl ++
        inx
        inx
        inx
        inx
        inx
++      stx r_id
        lda r_alj
        bmi +
        inc r_alj
        inc r_alj
+
        lda fut
        lsr
        beq +
        inc r_van
+       lda r_id
        sta r_g
        lda #0
        sta r_n
        lda r_ph
        clc
        adc #30
        sta r_y
        jsr r_sor
        jsr r_sor               ; az elso ket felsor
        lda r_t                 ; ringas: 0..15 keppont
        lsr
        lsr
        lsr
        and #31
        cmp #16
        bcc +
        eor #31
+       ldx #0
-       sta $d000,x
        clc
        adc #48
        inx
        inx
        cpx #16
        bne -
        ldx #$c0                ; a 6. es 7. mindig 255 folott; az 5. (240+ringas) sosem
        stx $d010
        !if NTSC {              ; flakes drawn by the CPU rest every sixth frame: PAL speed, and the loader gets its time back
        dec nt6
        bpl +
        lda #5
        sta nt6
        bne .kv
+       }
        lda fut
        cmp #1
        bne .kv
        lda fogl
        bne .kv
        inc fogl
        tya
        pha
        cli
        jsr kocka
        sei
        pla
        tay
        dec fogl
.kv     jmp r_ki
        !if NTSC {
nt6     !byte 5
        }
        !if * > $c800 { !error "toltokep 1: ", * }
        !fill $c800-*, 0
!pseudopc $ff40 {
        !src "keret/reteg.asm"
; p = az X. oszlop (ket keppont) cime az Y. cellasorban; cimez2: C:A = bajt a soron belul
cimez   txa
        and #$fc
        asl
cimez2  sta tmp3
        lda #0
        sta p
        adc #>BM                ; + C
        sta p+1
        tya                     ; 320 * Y = 256 * Y + 64 * Y
        lsr
        ror p
        lsr
        ror p
        sta p2_
        tya
        adc p2_                 ; C=0
        adc p+1
        sta p+1
        lda p
        clc
        adc tmp3
        sta p
        bcc +
        inc p+1
+       rts
alatt   lda p
        clc
        adc #<313
        sta q
        lda p+1
        adc #>313
        sta q+1
        rts
a_t     !byte 99
a_sz    !byte $76,$16,$16,$d6,$36,$e6
a_feny  lda plain               ; a kiemelt A: egyszer szeliden felragyog, es sarga marad
        bne .na
        lda a_t
        beq .na
        dec a_t
        lsr
        lsr
        tax
        cpx #6
        bcs .na
        lda a_sz,x
        sta SCR+66
.na     rts
        !if * > $fffa { !error "toltokep 3: ", * }
        !fill $fffa-*, 0
}
!pseudopc $05e0 {
; --- hotakaro: a magassaga azt mutatja, hol tart a toltes ------------------------------
ground  lda r_alj               ; amig a hoeses eleje le nem er, a talaj sem feheredhet
        cmp #17
        bcs +
        rts
+       lda goal
        cmp #MAG
        beq +
        lda lz_dst+1            ; $08..$c0
        sec
        sbc #8
        bcc +
        lsr
        lsr
        lsr
        lsr
        cmp goal
        bcc +
        cmp #MAG
        bcs +
        sta goal
+       jsr betuho
        jsr betuho
        lda #8
        sta cnt2
.g      lda gx
        clc
        adc #61
        cmp #160
        bcc +
        sbc #160
+       sta gx
        tax
        lsr
        and #31
        tay
        lda goal
        beq .gn
        clc
        adc dune,y
        sbc hx,x
        bcc .gn
        beq .gn
        inc hx,x
        lda #200
        sec
        sbc hx,x
        sta yy
        lsr
        lsr
        lsr
        tay
        jsr cimez
        txa
        and #3
        tax
        lda yy
        and #7
        tay
        lda two,x
        ora (p),y
        sta (p),y
.gn     dec cnt2
        bne .g
        rts

; --- a betuk (es a rajtuk ulo ho) szemcsenkent lehullanak ------------------------------
crumble lda #32
        sta cnt2
.c      lda ci                  ; 11 bites sorszam: bejarja mind a 2048 felbajtot (minden masodik pont)
        clc
        adc #<2909
        sta ci
        lda ci+1
        adc #>2909
        and #$07
        sta ci+1
        cmp #5                  ; ket cellasor = 1280 felbajt
        bcs .cn
        lda ci+1                ; cim = BM + (ci >> 1)
        sta q+1
        lda ci
        lsr q+1
        ror
        sta q
        lda #$55
        bcc +
        asl
+        sta mask
        jsr .part               ; ket sorpar: a felso es az also felirat
        inc q+1
        lda q
        clc
        adc #<(640-256)
        sta q
        lda q+1
        adc #>(640-256)
        sta q+1
        jsr .part
.cn     dec cnt2
        bne .c
        rts
.part   lda q+1
        ora #>BM
        sta p+1
        lda q
        sta p
        ldy #0
        lda (p),y
        and mask
        beq .r
        eor (p),y
        sta (p),y
        lda ci
        and #$18
        bne .r
        ldx #N-1                ; szabad hely keresese
-       lda fspd,x
        cmp #255
        beq +
        dex
        bpl -
.r      rts
+       lda q                   ; oszlop es sor visszaszamolasa
        and #7
        sta yy
        lda q
        sta p
        lda q+1
        and #$1f
        sta p+1
        ldy #0
-       lda p
        sec
        sbc #<320
        sta tmp2
        lda p+1
        sbc #>320
        bcc +
        sta p+1
        lda tmp2
        sta p
        iny
        bne -
+       lda p+1
        lsr
        lda p
        ror
        lsr
        lsr
        sta fc,x
        tya
        asl
        asl
        asl
        ora yy
        sta fy,x
        lda ci
        and #7
        sta fb,x
        lda ci
        lsr
        lsr
        lsr
        lsr
        lsr
        and #1
        adc #2
        sta fspd,x
        rts

; uj pehely X helyen
spawn   lda #0
        sta fhi,x
        lda goal                ; betelt a hotakaro: nem indul tobb
        cmp #MAG
        bne +
        lda #255
        sta fspd,x
        rts
+
-       jsr rnd
        and #63
        cmp #40
        bcs -
        sta fc,x
        jsr rnd
        and #7
        sta fb,x
        jsr rnd
        sta fph,x
        lda #0
        sta fy,x
        cpx #N/4                ; a pelyhek negyede gyorsabb, az nem ul meg
        bcs +
        lda #2
+       sta fspd,x
        rts

bits    !byte 128,64,32,16,8,4,2,1
two     !byte $c0,$30,$0c,$03
        !src "build/dune.asm"
r_be    ldx #7
-       lda r_szin,x
        sta $d027,x
        dex
        bpl -
        stx $d015
        stx $d01d
        inx
        stx $d017
        stx $d01b
        stx $d01c
        lda #1
        sta fut
        lda #<r_irq
        sta $fffe
        lda #>r_irq
        sta $ffff
        lda #252
        sta $d012
        rts
r_szin  !byte 1,15,1,15,1,1,15,1
        !if * > $0800 { !error "toltokep 2: ", * }
}
        ; valtozok ($0400-tol)
fy      = $0400
fc      = fy+N
fb      = fc+N
fspd    = fb+N
fph     = fspd+N
flo     = fph+N
fhi     = flo+N
fm      = fhi+N
hx      = $0540
