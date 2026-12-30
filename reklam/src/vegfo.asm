; ---------- vege-focim es az oldalso mozgasok. Kulon lemezfajl (R5): a jelenet elejen a $d000-s RAM-ba kerul, a gepeles elott
; a mar nem kello helyekre masolodik: a zene vege ($d300) $a000-ra, ez a program ($d000) a hocsuszas helyere ($10e8-kl). A gordulo stablista (src/gorg.asm) $a400-ra, amikor a fenyo mar nem kell.
        !cpu 6510
        !src "build/re_cim.inc"
        !src "build/oldal.inc"
osz_    = $8f
lep     = $90                   ; a torles lepese
* = CSUSZ
        jmp oldal
        jmp lap1
        jmp $a406               ; szinhullam a zaras alatt
; --- a stablista kezdete: hat betoldott utem, a szamlalo 48-cal visszaall
lap1    lda beat
        sec
        sbc #48
        sta beat
        lda ut
        sbc #48
        sta ut
        lda #29                 ; tobb felirat nincs
        sta fi
        ldx #0
        stx lep
        dec $01
-       !for .i, 0, 4 {
        lda $db00+.i*256,x
        sta $a400+.i*256,x
        }
        inx
        bne -
        inc $01
        jmp $a400
; kockankent: a cedula felmegy, utana pelyhek; a monitor kepe a szelektol osszezarul, aztan gordul a szoveg
lap     lda sprm
        cmp #2
        bne .torl
        lda cey
        sec
        sbc #6
        sta cey
        cmp #30
        bcs .torl
        lda #0
        sta $d015
        sta $d017
        sta $d01d
        sta $d01c
        sta $d01b
        lda #3
        sta sprm
.torl   lda lep
        cmp #13
        bcc *+5
        jmp $a403
        inc lep
        tay
        jsr .oszl
        lda #26
        sec
        sbc lep
        tay
.oszl   sty osz_
        ldx #13
.o1     lda #0
        ldy osz_
        jsr hely
        ldy #7
        lda #0
-       sta (p1),y
        dey
        bpl -
        lda kl+3,x              ; a sotet cellak "szine" is szamit: ezzel vilagit a kava
        sta p1
        lda kh+3,x
        sta p1+1
        lda osz_
        clc
        adc #7
        tay
        lda #$60
        sta (p1),y
        dex
        bpl .o1
        rts
; --- a diotoro utemre nyitja a szajat es emeli a kalapjat, a kis fa ket fel egoje felvaltva vilagit
oldal   lda .mas                ; egyszer: a zene vege az I/O alol a felszabadult $a000-ra
        beq .kesz
        ldx #0
        stx .mas
        dec $01
-       !for .i, 0, 3 {
        lda $d300+.i*256,x
        sta $a000+.i*256,x
        }
        inx
        bne -
        inc $01
.kesz   lda fz
        cmp #LAPSZ
        bcc +
        jsr lap
+       lda ut
        and #1
        cmp .du
        beq .ego
        sta .du
        ldx #NDIO*8-1
        ldy #NDIO-1
.d      lda dio_l,y
        sta p1
        lda dio_h,y
        sta p1+1
        sty t1
        ldy #7
-       lda (p1),y
        eor dio_x,x
        sta (p1),y
        dex
        dey
        bpl -
        ldy t1
        dey
        bpl .d
.ego    lda ut
        lsr
        and #1
        cmp .eu
        beq .v
        sta .eu
        ldx #NEGO-1             ; a paros es paratlan fel egyszerre valt, ellentetesen
-       lda ego_l,x
        sta p1
        lda ego_h,x
        sta p1+1
        ldy #0
        lda (p1),y
        eor ego_x,x
        sta (p1),y
        dex
        bpl -
.v      rts
.mas    !byte 1
.du     !byte 0
.eu     !byte 0
        +oldal_adat
VEGFO
        !if VEGFO > CSUSZ+VFH { !error "vegfocim hosszu ", VEGFO-CSUSZ }
