; zene2: korszerubb SID-lejatszo a karacsonyi demohoz. Ugyanazt a felületet adja, mint a regi zene.asm:
; music_init, music_play, beat, beatc, hangero. X = 0/7/14: egyszerre a valtozok es a SID-regiszterek eltolasa. Nulla lap: zene2_nl.asm
        !zone zene2
music_init
        ldx #$17
        lda #0
-       sta $d400,x
        dex
        bpl -
        sta duck
        sta beat
        sta ujhang
        sta fenv
        lda #3          ; az elso hang a 3. hivasra szol: elotte beolvasas es hard restart
        sta beatc
        lda flt_cut
        sta cutnow
        ldx #14
-       lda #3
        sta vt,x
        lda #0
        sta vw,x
        sta va,x
        sta vpw,x
        sta vwt,x
        sta vbi,x
        sta vn,x
        sta vleg,x
        sta vinst,x
        sta r_hi,x
        lda trk_lo,x
        sta p_lo,x
        lda trk_hi,x
        sta p_hi,x
        txa
        sec
        sbc #7
        tax
        bpl -
        jsr music_play          ; beolvasas elore: igy az elso hang a jelenet elso hivasara szol
music_play
        ldx #14
.v      dec vt,x
        bne +
        jmp .uj
+       lda vt,x
        cmp #2
        beq .elo
        bcs .h1
        lda vleg,x              ; utolso kocka: kotott hang szol tovabb, a tobbi mar elengedve
        bne .h1
        jmp .kov
.h1     jmp .hang

; ismetlodo szovegreszek mintakban
.elo    lda p_lo,x              ; ket kockaval elore olvas: a hangkezdet kockaja igy rovidebb
        sta .rd+1
        lda p_hi,x
        sta .rd+2

.k
.rd     lda $ffff
        inc .rd+1
        bne +
        inc .rd+2
+       cmp #0
        bmi .hossz
        cmp #80
        bcc .hangj
        sbc #80                 ; 80-127: hangszer
        sta vinst,x
        jmp .k
.hossz  cmp #$ff                ; 129-254: hossz, 255: vege
        beq .vege
        and #127
        beq .minta
        sta vdur,x
        jmp .k
.minta  lda .rd+1               ; 128, sorszam: ismetlodo minta hivasa
        sta .r2+1
        lda .rd+2
        sta .r2+2
        inc .rd+1
        bne +
        inc .rd+2
+       lda .rd+1
        sta r_lo,x
        lda .rd+2
        sta r_hi,x
.r2     ldy $ffff
        lda m_lo,y
        sta .rd+1
        lda m_hi,y
        sta .rd+2
        jmp .k
.vege   lda r_hi,x              ; minta vege: vissza a szolamhoz
        beq +
        sta .rd+2
        lda r_lo,x
        sta .rd+1
        lda #0
        sta r_hi,x
        jmp .k
+                               ; szolam vege: a mutato a zarojelen marad: csend
        sta vinst,x
        sta vnote,x
        beq .hr
.hangj  sta vnote,x
        ldy .rd+1
        tya
        sta p_lo,x
        lda .rd+2
        sta p_hi,x
        lda vnote,x
        cmp #TART
        beq .kot
        ldy vinst,x
        lda i_leg,y
        sta vleg,x
        beq .hr
        jmp .hang
.hr     sta vleg,x              ; hard restart
        sta $d405,x
        sta $d406,x
        lda vw,x
        and #$fe
        sta $d404,x
        jmp .kov
.kot    sta vleg,x
        jmp .hang

.uj     lda vdur,x
        sta vt,x
        lda vnote,x
        cmp #TART
        beq .hang
        sta vn,x
        ldy vinst,x
        beq +
        cpx #0
        bne +
        inc ujhang              ; a dallamszolam uj hangja: a jelenet szamolhatja
+       lda i_wt,y
        sta vwt,x
        lda i_bi,y
        sta vbi,x
        lda i_flt,y
        beq +
        sta fenv
+       lda vleg,x
        bne .hang
        sta va,x
        lda i_duck,y
        beq +
        sta duck
+       lda i_pw,y
        sta vpw,x
        lda i_pws,y
        sta vpws,x
        lda i_ad,y
        sta $d405,x
        lda i_sr,y
        sta $d406,x

.hang   inc va,x
        ldy vbi,x               ; hajlitas: vibrato, elhangolas, csuszas; lancolt lista, nincs vegvizsgalat
        lda b_nx,y
        sta vbi,x
        lda b_lo,y
        sta tlo
        lda b_hi,y
        sta thi
        ldy vwt,x
        lda wt_nx,y
        sta vwt,x
        lda wt_wave,y
        sta vw,x
        lda wt_note,y
        bmi .abs
        clc
        adc vn,x
        tay
        lda freq_lo,y
        clc
        adc tlo
        !ifdef ZSEI {           ; ZSEI: other interrupts may come during the music, but not between the two halves of the pitch
        php
        sei
        }
        sta $d400,x
        lda freq_hi,y
        adc thi
        sta $d401,x
        !ifdef ZSEI { plp }
        jmp .imp
.abs    and #127
        tay
        !ifdef ZSEI {
        php
        sei
        }
        lda freq_lo,y
        sta $d400,x
        lda freq_hi,y
        sta $d401,x
        !ifdef ZSEI { plp }
.imp    lda va,x
        and #32
        bne .le
        lda vpw,x
        clc
        adc vpws,x
        adc #0
        jmp +
.le     lda vpw,x
        sec
        sbc vpws,x
        sbc #0
+       sta vpw,x
        sta $d402,x
        sta $d403,x
        lda vw,x
        sta $d404,x
.kov    txa
        sec
        sbc #7
        tax
        bmi .szuro
        jmp .v

.szuro  dec beatc
        bne +
        lda #UTEM
        sta beatc
        ldy beat
        cpy #UTESEK
        beq +
        inc beat
        lda flt_cut,y
        sta .cut+1
        lda flt_res,y           ; rezonancia es szolamok; a 3. bit: savatereszto az aluatereszto helyett
        tax
        and #8
        asl
        adc #$10                ; C=0
        sta .mod+1
        txa
        and #$f7
        sta $d417
+       lda cutnow              ; alapszint: simitva
.cut    cmp #30
        beq ++
        bcc +
        dec cutnow
        bcs ++
+       inc cutnow
++      lda fenv                ; hangonkenti burkolo: exponencialis lecsenges
        lsr
        lsr
        lsr
        sta tlo
        lda fenv
        sec
        sbc tlo
        sta fenv
        adc cutnow              ; C=1
        bcc +
        lda #255
+       ldy duck                ; a labdob lebuktatja a szurot
        beq +
        sec
        sbc duck
        bcs ++
        lda #2
++      dey
        dey
        dey
        dey
        sty duck
+       sta $d416
        lda hangero
.mod    ora #$10
        sta $d418
        rts

; szolamonkent 7 bajtos keveres: vinst, vnote, vdur, vpws, p_lo, p_hi, vleg
z2_v      !fill 21, 0
z2_vm     !fill 16, 0
r_lo    = z2_vm
r_hi    = z2_vm+1
vinst   = z2_v
vnote   = z2_v+1
vdur    = z2_v+2
vpws    = z2_v+3
p_lo    = z2_v+4
p_hi    = z2_v+5
vleg    = z2_v+6
ujhang  !byte 0
trk_lo
        !byte <track0,0,0,0,0,0,0,<track1,0,0,0,0,0,0,<track2
trk_hi  !byte >track0,0,0,0,0,0,0,>track1,0,0,0,0,0,0,>track2
