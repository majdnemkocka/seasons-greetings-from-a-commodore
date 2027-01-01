; --- a toltokeptol egyetlen kepkocka alatt vesszuk at a kepernyot, a ho kozben vegig esik --------------------
atvet2
-       lda m1_most             ; az AT_N. kocka alja: a toltokep sorai mar kiestek, a pelyhek a nyito kezdohelyen allnak
        beq -
        sei
        jsr vicbe
        !if NTSC { lda #4 } else { lda #<283 }               ; az elso kocka elokeszitese hosszabb: korabban kezdjuk (kulonben egy kep pelyhek nelkul marad)
        sta $d012
        lda #2
        sta $dd00
        jsr at_ures
        lda #<nmi
        sta $fffa
        lda #>nmi
        sta $fffb
        lda #<irq_end
        sta $fffe
        lda #>irq_end
        sta $ffff
        lsr $d019
        inc nest                ; a kockakat a megszakitas szamolja, kozben elkeszul a masik bank
        cli
        ldx #0
        txa
-       sta $4948,x             ; a motor helye a sajat keszletben
        sta $4a48,x
        sta $4b48,x
        sta $4ba8,x
        sta $4e28,x
        sta $4ef8,x
        inx
        bne -
-       lda $4400,x             ; a tukrozott kepernyok: forditott karaktersorrend
        eor #7
        sta $c000,x
        sta $c400,x
        lda $4500,x
        eor #7
        sta $c100,x
        sta $c500,x
        lda $4600,x
        eor #7
        sta $c200,x
        sta $c600,x
        lda $46f8,x
        eor #7
        sta $c2f8,x
        sta $c6f8,x
        inx
        bne -
        ldy #8                  ; a tukrozott keszletek utolso negyede; $fff8 felett mar a vektorok vannak
.ta     lda $7800,x
        sta vfor
        lda #0
        sta vcel
        lda #4
        sta vsz
-       lda vfor
        and #3
        asl vcel
        asl vcel
        ora vcel
        sta vcel
        lsr vfor
        lsr vfor
        dec vsz
        bne -
        lda vcel
.tb     sta $f800,x
        inx
        cpy #1
        bne +
        cpx #$f8
        beq .tkesz
+       cpx #0
        bne .ta
        inc .ta+2
        inc .tb+2
        dey
        bne .ta
.tkesz   dec nest
        jmp main
vfor      !byte 0
vcel      !byte 0
vsz      !byte 0
havt    !bin "build/havt.bin"          ; melyik hotakaro-karakterrel indul
