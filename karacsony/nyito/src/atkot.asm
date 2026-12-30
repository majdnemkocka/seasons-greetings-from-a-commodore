; --- atkotes: a toltokep hava eszrevetlenul atadja a helyet a nyito havanak ---------------------------------------
; A toltokep a betoltes utan ide ugrik ($4090). Felulrol mar a nyito pelyhei lepnek be, a sajat helyukkel es sebessegukkel,
; alattuk a toltokep sorai kiesnek a kepbol. Az atvetel pillanataban (AT_N. kocka) minden pehely ott van, ahol a nyito folytatja.
; Kozben a keret, majd az eg ket fuggonnyel sotetedik, felulrol lefele; az eg racsos szorassal.
        !src "build/atkot.inc"          ; AT_N, kezdofazisok, tablak; a toltokep cimei
at_p    = $24                           ; a toltokep nulla lapja $22-ig tart
at_q    = $26
at_f    = $28                           ; 2
at_i    = $2a
at_y    = $2b
        !zone atkot
atkot   sei                             ; a nyito sprite-kepei a masik bankba; a regi ho kepei $de00-tol maradnak
        ldx #0
        ldy #14
        lda #$34
        sta $01
        cli                             ; a toltokep megszakitasa maga allitja es allitja vissza $01-et
.ms     lda $5000,x
.mc     sta $d000,x
        inx
        bne .ms
        inc .ms+2
        inc .mc+2
        dey
        bne .ms
        lda #$35
        sta $01
-       lda $d012                       ; a toltokep utolso sprite-sora (246) utan, a 252. sor elott
        cmp #250
        bne -
        sei
        lda K_PH
        clc
        adc #30
        sta m2_top
        lda K_ID
        sta m2_id
        lda K_T
        sta m1_ring
        lda #<at_rti
        sta $fffa
        lda #>at_rti
        sta $fffb
        lda plain_
        beq +
        lda #0
        sta m1_fel
        sta m1_al
        sta m1_lv
+       lda #<at_alj
        sta $fffe
        lda #>at_alj
        sta $ffff
        lda #$3b
        sta $d011
        lda #254                        ; ennyi ido kellett idaig
        sta $d012
        lda #1
        sta $d019
        inc K_MODE                      ; a betuk elporladnak
        cli
        lda #<AT_T2
        ldx #>AT_T2
        jsr at_var
        lda #0                          ; a bitmapes pelyhek mar mind kiestek
        sta m1_kf
        lda plain_
        beq +
        jmp at_veg
        ; a kek eg eloter lesz, a hatter fekete: igy a kep pontonkent sotetithet
+       lda #$66
        jsr at_cel
        lda #<$e000
        sta at_p
        lda #>$e000
        sta at_p+1
        ldx #27
        ldy #0
        lda #$ff
-       sta (at_p),y
        iny
        bne -
        inc at_p+1
        dex
        bne -
        ldy #127
-       sta $fb00,y
        dey
        bpl -
        lda #$60
        jsr at_cel
        lda #0
        sta at_f
        sta at_f+1
        sta m1_fel
        lda #16
        sta m1_l
        lda #6
        sta m1_al
        lda #0
        sta m1_l+1
.fo     lda m1_t                        ; kockankent legfeljebb ket sor
-       cmp m1_t
        beq -
        jsr .lep
        jsr .lep
        lda at_f
        clc
        adc #23
        sta m1_l                        ; a keret fuggonye a szoras kozepen jar
        lda #0
        adc #0
        sta m1_l+1
        lda at_f
        cmp #232
        bcc .fo
        lda #2
        sta m1_lv
at_veg  lda #0
        jsr at_cel
        jmp $0810
.lep    lda at_f
        sta at_y
        inc at_f
        ldx #0
.l1     stx at_i
        lda at_y
        cmp #200
        bcs .l3                         ; 200 felett: meg vagy mar kepen kivul
        cmp #176
        bcc .l2
        and #7
        bne .l3
        cpx #4
        bne .l3
        ldx at_y                        ; a hotakaro sorai: 176, 184, 192
        lda at_hs-176,x
        tax
        ldy #39
        lda #$f0
-       sta SC+22*40,x
        inx
        dey
        bpl -
        bmi .l3
.l2     and #$f8                        ; cim = $e000 + (y>>3)*320 + (y&7)
        sta at_p
        lsr
        lsr
        sta at_q
        lsr
        adc #0
        lda at_y
        lsr
        lsr
        lsr
        tay
        lda at_y
        and #7
        ora at_rl,y
        sta at_p
        lda at_rh,y
        sta at_p+1
        lda at_p
        clc
        adc #160
        sta at_q
        lda at_p+1
        adc #0
        sta at_q+1
        lda at_y
        and #3
        sta .or+1
        lda at_i
        asl
        asl
.or     ora #0
        tax
        lda at_min,x
        sta .v+1
        ldy #152
.v      lda #0
        sta (at_p),y
        sta (at_q),y
        tya
        sec
        sbc #8
        tay
        bcs .v
.l3     lda at_y
        sec
        sbc #8
        sta at_y
        bcc .l4
        ldx at_i
        inx
        cpx #8
        beq .l4
        jmp .l1
.l4     rts
at_hs   !fill 8, 0
        !fill 8, 40
        !byte 80
at_rl   !for r, 0, 21 { !byte <($e000+r*320) }
at_rh   !for r, 0, 21 { !byte >($e000+r*320) }
        !zone at_cel
at_cel  ldx #0                          ; a hotakaro folotti 22 sor
-       sta SC,x
        sta SC+$100,x
        sta SC+$200,x
        sta SC+880-256,x
        inx
        bne -
        rts
        !zone at_var
at_var  sta .a+1                        ; var az AX. kockaig
        stx .b+1
-       lda m1_t+1
.b      cmp #0
        bcc -
        bne +
        lda m1_t
.a      cmp #0
        bcc -
+       rts
at_min  +at_minta
        !if * > $4400 { !error "atkot: ", * }
