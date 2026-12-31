; Inditoprogram: kiirja az eredeti feliratot, feltelepiti a betoltot, es elinditja a havazo toltokepet.
        !cpu 6510
        !src "build/gep.asm"
        !src "build/lakoA.inc"
        !src "build/keret.inc"
        * = $0810
start                           ; KERNAL-lal, mint 1982-ben
        lda #154
        jsr $ffd2
        lda #147
        jsr $ffd2
        ldx #39
-       lda tx1,x     ; ugyanaz a ket sor, mint a toltokepen
        sta $0428,x
        lda tx2,x
        sta $0478,x
        dex
        bpl -
        jsr bitfire_install_
        sei
        lda #$35
        sta $01
        jsr ido                 ; innen fekete a kep: a kepernyomemoria felulirhato
        dec $01                 ; $34: az I/O ala is irunk
        ldx #0
-       lda kep2,x
        sta $05e0,x
        lda kep2+$100,x
        sta $06e0,x
        lda kep2+$120,x
        sta $0700,x
        lda kep,x
        sta $c400,x
        lda kep+$100,x
        sta $c500,x
        lda kep+$200,x
        sta $c600,x
        lda kep+$300,x
        sta $c700,x
        lda ret,x               ; sprite-kepek
        sta $de00,x
        lda ret+$100,x
        sta $df00,x
        lda kep3-$46,x          ; $ff40-$fff9; az eleje a bitkepbe esik, azt a torles rendbe teszi
        sta $fefa,x
        inx
        bne -
        jsr text
        lda #0
        jmp $c400
        !if * > $09e0 { !error "boot" }
        * = $09e0
kep     !bin "build/keret.prg",$400,2           ; $c400-ra megy
kep2    !bin "build/keret.prg",$220,$4bc        ; $05e0-ra megy
        * = $1000
        !bin "build/installer",,2
kep3    !bin "build/keret.prg",$ba,$402
ret     !bin "build/reteg.bin"
BM      = $e000
p       = $10
q       = $1d
text    jsr torol
        lda #$31                ; karakter-ROM, folotte RAM
        sta $01
        ldx #39
.t      lda tx1,x
        ldy #1
        jsr glyph
        lda tx2,x
        ldy #3
        jsr glyph
        dex
        bpl .t
        lda #$35
        sta $01
        rts
glyph   pha
        txa
        asl
        asl
        asl
        jsr cimez2
        pla
        sta q
        lda #$d000>>11
        sta q+1
        !for i, 1, 3 {
        asl q
        rol q+1
        }
        ldy #7
-       lda (q),y
        sta (p),y
        dey
        bpl -
        rts

        !convtab scr
tx1     !text "   seasons greetings from a commodore   "
tx2     !text "          please wait a minute          "
; CIA1 A: 63 ciklusos, a raszterhez zart idozito; a falu hasznalja. Vegig jar.
ido     lda #0
        sta $d011
        !if NTSC { lda #64 } else { lda #62 }
        sta $dc04
        lda #0
        sta $dc05
        sta $dc0e
-       lda $d011
        bpl -
-       lda $d011
        bmi -
        lda #40
-       cmp $d012
        bne -
        ldy $d012
-       ldx #10                 ; 2 + 49 + 2+2 = 55
--      dex
        bne --
        nop
        nop
        !if NTSC { nop }        ; 66 cycles on lines of 65
        iny                     ; 2
        cpy $d012               ; 4
        beq -                   ; 3 -> osszesen 64
        lda #$11
        sta $dc0e
        rts
