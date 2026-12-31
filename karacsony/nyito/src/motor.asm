; a motor a nyito karakterkeszletenek meg ures reszein fut ($4948-$4ca7, $4e28-$4ff7); az atvetel utan toroljuk
SC      = $c000
oxr     = $4ff8-16                      ; a 2. resz vegen
m1_t    !word 0                         ; kockaszamlalo
m1_most !byte 0                         ; 1: a nyito atveheti a kepet
m1_kf   !byte 1                         ; meg jarnak a bitmapes pelyhek
m1_nest !byte 0
m1_fel  !byte 6
m1_al   !byte 14
m1_l    !word 16                        ; a fuggony sora
m1_lv   !byte 2
m1_ring !byte 0
m1_phl  !byte <AT_PH0, <AT_PH1
m1_phh  !byte >AT_PH0, >AT_PH1
m1_vl   !byte <AT_V0, <AT_V1
m1_vh   !byte >AT_V0, >AT_V1
m1_ro   !byte AT_RO0, AT_RO1
m1_n    !byte 0, 0                      ; ennyi uj sor van mar
ev      !byte 255, 255, 255
; a kep alja
at_alj  pha
        txa
        pha
        tya
        pha
        lda $01
        pha
        lda #$35
        sta $01
        lsr $d019
        !zone alj
at_aljb inc m1_t
        bne +
        inc m1_t+1
+       lda m1_t
        cmp #<AT_N
        bne +
        lda m1_t+1
        cmp #>AT_N
        bne +
        inc m1_most
        jmp at_ki
+       lda m1_l+1                      ; a fuggony az also keretben
        beq +
        lda m1_l
        cmp #8
        !if NTSC = 0 { bcs .k1 }
        bcc .k4                         ; 251-263: rogton, mert mire beallitanank, elmulna
+       lda m1_l
        cmp #251
        bcc .k2
.k4     lda m1_al
        sta $d020
        jmp .k2
.k1     lda m1_l
        sta $d012
        lda #$bb
        sta $d011
        lda #<at_ka
        ldx #>at_ka
        bne .k3
.k2     jsr at_k300
        lda #<at_kt
        ldx #>at_kt
.k3     sta $fffe
        stx $ffff
        cli
        lda m1_l                        ; tovabb lefele, a 44+256. sorig
        clc
        adc m1_lv
        tax
        lda m1_l+1
        adc #0
        cmp #1
        bcc +
        !if NTSC { cpx #5 } else { cpx #40 }     ; the last line is 262
        bcc +
        lda m1_fel                      ; leert: ettol fogva egyszinu
        sta m1_al
        ldx #16
        lda #0
        sta m1_lv
+       stx m1_l
        sta m1_l+1
        jsr m2_kocka
        lda m1_kf
        beq at_ki
        lda m1_nest
        bne at_ki
        inc m1_nest
        jsr K_KOCKA
        dec m1_nest
at_ki   pla
        sta $01
        pla
        tay
        pla
        tax
        pla
at_rti  rti
at_k300 !if NTSC {
        lda #13                 ; first blanked line; after the rows are computed (line 5), before the first event (the curtain rests at 16)
        sta $d012
        lda #$3b
        } else {
        lda #<300
        sta $d012
        lda #$bb
        }
        sta $d011
        rts
at_ka   pha                             ; fuggony az also keretben
        lda $01
        pha
        lda #$35
        sta $01
        lda m1_al
        sta $d020
        lsr $d019
        jsr at_k300
        lda #<at_kt
        sta $fffe
        lda #>at_kt
        sta $ffff
        pla
        sta $01
        pla
        rti
at_kt   pha                             ; a kep teteje elott: felso szin, elso esemeny
        txa
        pha
        tya
        pha
        lda $01
        pha
        lda #$35
        sta $01
        lda m1_fel
        sta $d020
        lsr $d019
        lda #<at_sor
        sta $fffe
        lda #>at_sor
        sta $ffff
        ldx #255                        ; a fuggony mint harmadik esemeny
        lda m1_l+1
        bne +
        lda m1_l
        cmp #251
        bcs +
        tax
+       stx ev+2
        jsr m2_min
        sta $d012
        lda #$3b
        sta $d011
        jmp at_ki
        !zone sor
at_sor  pha
        txa
        pha
        tya
        pha
        lda $01
        pha
        lda #$35
        sta $01
        lsr $d019
        ldx kx
.s1     cpx #2
        bcc .s2
        bne .s3
        lda m1_al
        sta $d020
        lda #255
        sta ev+2
        bne .s4
.s3     lda #<at_alj
        sta $fffe
        lda #>at_alj
        sta $ffff
        lda $d012
        cmp #250
        bcs +
        lda #251
        sta $d012
        jmp at_ki
+       jmp at_aljb
.s2     jsr m2_sor
.s4     jsr m2_min
        cpx #3
        beq .s3
        sta $d012
        cmp $d012                       ; ha mar odaertunk, megszakitas nelkul folytatjuk
        beq +
        bcs .ki
+       lsr $d019
        jmp .s1
.ki     jmp at_ki
; a legkozelebbi esemeny: A sor, X melyik (3: nincs)
m2_min  ldx #0
        lda ev
        cmp ev+1
        bcc +
        inx
        lda ev+1
+       cmp ev+2
        bcc +
        ldx #2
        lda ev+2
+       cmp #255
        bne +
        ldx #3
+       stx kx
        rts
kx      !byte 0
; egy kocka: minden lefele lep, aztan a legfelso sorok kiirasa
        !zone kocka
m2_kocka
        ldx #1
.a      lda m1_phl,x                    ; az uj ho ket csoportja
        clc
        adc m1_vl,x
        sta m1_phl,x
        lda m1_phh,x
        adc m1_vh,x
        cmp #27
        bcc .b
        sbc #27
        pha
        dec m1_ro,x
        bpl +
        lda #RING-1
        sta m1_ro,x
+       ldy m1_n,x
        bne +
        lda m2_top                      ; az elso uj sor csak a regi folott eleg hellyel lephet be
        clc
        adc g10,x
        bcs +
        cmp #YTOP+28
        bcc .c
+       cpy #ROWS
        bcs .c
        inc m1_n,x
.c      pla
.b      sta m1_phh,x
        clc
        adc #YTOP
        sta ny,x
        lda m1_ro,x
        sta ii,x
        lda m1_n,x
        sta nn,x
        dex
        bpl .a
        lda m2_ov                       ; a regi ho a nyitoeig gyorsul
        cmp #AT_V0-257
        bcs +
        adc #3
        sta m2_ov
+       clc
        adc m2_oyl
        sta m2_oyl
        lda m2_top
        adc #1
        bcs +
        sta m2_top
+       lda m2_top
        sta yo
        adc #10                         ; C=0, vagy a vegen mar mindegy
        bcc +
        lda #255
+       sta yo+1
        lda m2_id
        sta oi
        clc
        adc #5
        sta oi+1
        inc m1_ring
        lda m1_ring
        lsr
        lsr
        lsr
        and #31
        cmp #16
        bcc +
        eor #31
+       ldx #0
        clc
-       sta oxr,x
        adc #48
        clc
        inx
        inx
        cpx #16
        bne -
        ldx #1
-       lda #0
        sta fl,x
        lda nn,x
        bne +
        lda yo,x
        sta ny,x
+       dex
        bpl -
        ldx #1
        jsr m2_sor
        ldx #0
        jmp m2_sor
g10     !byte 0, 10
g240    !byte 0, 240
oig     !byte 5, 10
cor     !byte 1,15,1,15,1,1,15,1
cuj     !byte 1,15,1,12,1,15,15,12
omsb    !byte $40, $80
owid    !byte $55, $aa
        +at_tablak
m2_top  !byte 0                         ; a legfelso regi sor
m2_id   !byte 0
m2_oyl  !byte 0
m2_ov   !byte 0
m2_msb  !byte 0, 0
m2_wid  !byte 0, 0
ny      !byte 0, 0
fl      !byte 0, 0
nn      !byte 0, 0
ii      !byte 0, 0
yo      !byte 0, 0
oi      !byte 0, 0
        !if * > $4ca8 { !error "atkot motor 1: ", * }
        * = $4e28
; X = csoport: a kovetkezo sora. Eloszor az Y-ok (ket-harom vonal van ra), aztan a kepek, vegul a tobbi
m2_sor  lda ny,x
        cmp #250
        bcc +
        lda #255
        sta ev,x
        rts
+       cpx #0
        bne +
        sta $d001
        sta $d005
        sta $d009
        sta $d00d
        jmp .y
+       sta $d003
        sta $d007
        sta $d00b
        sta $d00f
.y      ldy nn,x                        ; a nyito pelyhei a 13. sorig, a regiek a 17-ig ernek
        clc
        beq +
        sbc #2                          ; -3
        clc
+       adc #16
        bcs +
        cmp #250
        bcc ++
+       lda #255
++      sta ev,x
        lda nn,x
        beq .regi
        jmp .uj
.regi   ldy oi,x
        !for s, 0, 3 {
        lda otab+s*10,y
        sta SC+$3f8+s*2,x
        }
        tya
        clc
        adc #2
        cmp oig,x
        bcc +
        sbc #5
+       sta oi,x
        lda ny,x
        clc
        adc #21
        bcc +
        lda #255
+       sta ny,x
        lda fl,x                        ; ebben a kockaban volt mar regi sor: a tobbi ugyanaz
        cmp #2
        bne +
        rts
+
        lda #2
        sta fl,x
        !for s, 0, 3 {
        lda cor+s*2,x
        sta $d027+s*2,x
        }
        lda omsb,x
        sta m2_msb,x
        lda owid,x
        sta m2_wid,x
        txa
        asl
        tax
        !for s, 0, 3 {
        lda oxr+s*4,x
        sta $d000+s*4,x
        }
.ki     lda m2_msb
        ora m2_msb+1
        sta $d010
        lda m2_wid
        ora m2_wid+1
        sta $d01d
.r      rts
.uj     lda ii,x
        clc
        adc g240,x
        tay
        txa
        asl
        tax
        !for s, 0, 3 {
        lda x00+s*60,y
        asl
        sta $d000+s*4,x
        }
        txa
        lsr
        tax
        !for s, 0, 3 {
        lda x00+30+s*60,y
        sta SC+$3f8+s*2,x
        }
        lda ii,x
        clc
        adc g10,x
        tay
        lda atmsb,y
        sta m2_msb,x
        lda ii,x
        clc
        adc #1
        cmp #10
        bcc +
        lda #0
+       sta ii,x
        lda ny,x
        clc
        adc #27
        bcc +
        lda #255
+       dec nn,x
        bne +
        lda yo,x
+       sta ny,x
        lda fl,x
        beq +
        jmp .ki
+       inc fl,x
        lda #0
        sta m2_wid,x
        !for s, 0, 3 {
        lda cuj+s*2,x
        sta $d027+s*2,x
        }
        jmp .ki
        !if NTSC { !src "src/vicbe.asm" }      ; used once, then this place is cleared
        !if * > $4ff8-16 { !error "atkot motor 2: ", * }
