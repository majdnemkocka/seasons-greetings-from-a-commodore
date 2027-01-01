; VEGZONA ($4000-$43ff kod, $4400-$7fff kep): a kameraba csapodott hogolyo: teljesen feher bitkep, rajta par lassan
; lecsuszo hocsomo, halk szel. Kozben toltodik a kovetkezo jelenet ($0810).
; Kilepes: feher bitkep (1. bank, $d018=$18, $d011=$3b), sprite-ok ki, SID kapui zarva, jmp $0810 (I=1).
        !cpu 6510
        !src "build/kapcsolok.inc"
        !src "build/lakoB.inc"
zvkt    = $80
zf      = $81
zn      = $82
zt      = $83
z_yl    = $84                   ; 8-8 bajt, a $80-as szamlaloval egyutt a reklam folytatja
z_y     = $8c
Z_KEP   = $4300                 ; a csomok kepe: a reklam is innen mutatja
ZKF     = $4000 + S_CSOMOZ * 64
        !zone zar
* = $4000
        sei
        ldx #$ff
        txs
        !if NTSC {
        lda #$7f                ; no more music
        sta $dc0d
        lda $dc0d
        }
        ldx #0
        txa
-       sta Z_KEP,x
        inx
        bne -
        ldx #7
-       sta z_yl,x
        lda z_y0,x
        sta z_y,x
        lda #15
        sta $d027,x
        lda #0
        dex
        bpl -
        sta $d015
        sta $d01b
        sta $d01c
        sta $d010
        sta zvkt
        sta zn
        lda #12                 ; a kirajzolas kovetkezo bajtja: az elso sorok uresek
        sta zf
        lda #$ff
        sta $d01d
        sta $d017
        ldx #$18
-       lda z_sid,x
        sta $d400,x
        dex
        bpl -
        ldx #7
-       txa
        and #3
        clc
        adc #(Z_KEP - $4000) / 64
        sta $47f8,x
        dex
        bpl -
        lda #<z_irq
        sta $fffe
        lda #>z_irq
        sta $ffff
        lda #251
        sta $d012
        lda #1
        sta $d01a
        sta $d019
        cli
        !if LASSU {
        ldx #250
--      lda zvkt
-       cmp zvkt
        beq -
        dex
        bne --
        }
        !if KOV {
        jsr link_load_next_comp ; ha a kovetkezo jelenet tobb fajl, itt bovitendo
-       lda zn                  ; legalabb 128 kocka
        bne +
        lda zvkt
        bpl -
+       lda zvkt                ; kepkocka hatarara: a csomok es a szel a reklamban megy tovabb
-       cmp zvkt
        beq -
        sei
        ldx #$ff
        txs
        jmp $0810
        } else {
        jmp *
        }
z_irq   pha
        txa
        pha
        tya
        pha
        lda $01
        pha
        lda #$35
        sta $01
        lda #1
        sta $d019
        !if NTSC {              ; every sixth frame stands still: 50 steps a second
        dec z_6
        bne +
        lda #6
        sta z_6
        jmp .kv
z_6     !byte 6
+       }
        inc zvkt
        bne *+4
        inc zn
        ldx #7
.p      lda zvkt                ; akadozva csuszik: tapad, majd megindul
        lsr
        clc
        adc z_f,x
        and #63
        tay
        lda z_cs,y
        clc
        adc z_yl,x
        sta z_yl,x
        lda z_y,x
        adc #0
        sta z_y,x
        sta zt
        txa
        asl
        tay
        lda zt
        sta $d001,y
        lda z_x,x
        sta $d000,y
        dex
        bpl .p
        lda #%10010000
        sta $d010
        lda #$ff
        sta $d015
        lda zf                  ; soronkent rajzolodnak ki, mintha lefele olvadnanak
        cmp #63
        bcs +
        ldx zf
        !for i, 0, 2 {
        !for k, 0, 3 {
        lda ZKF+k*64+i,x
        sta Z_KEP+k*64+i,x
        }
        }
        inx
        inx
        inx
        stx zf
+       lda zvkt                ; szel
        lsr
        and #63
        cmp #32
        bcc *+4
        eor #63
        lsr
        adc #8
        sta $d416
.kv     pla
        sta $01
        pla
        tay
        pla
        tax
        pla
        rti
z_sid   !byte 0,$20,0,0,$10,0,0, 0,0,0,0,0,0,0, NTSC*$1f,$18-NTSC,0,0,$81,$aa,$a8, 0,8,$84,$1a
z_y0    !byte 96,140,80,170,120,200,150,66
z_x     !byte 90,140,176,205,20,60,232,50
z_f     !byte 0,20,40,9,33,50,14,27
z_cs    !for i, 0, 63 { !byte int(20 + (i > 30) * (i < 58) * 130 * sin((i - 30) * 3.14159 / 28)) }
ZVEG
        !if * > Z_KEP { !error "vegzona hosszu" }
