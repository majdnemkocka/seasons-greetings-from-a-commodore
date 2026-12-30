; Egyszer fut: az elso fele a kepernyok, a masodik az embléma karakterkeszletenek a helyen, amelyek utana torlodnek.
; Kozben a toltokep latszik es havazik tovabb (megszakitasbol), ezert a $c000-$c7ff, $de00-$dfff es $f800-tol
; kezdodo teruletekhez csak az atvetel utan nyulhatunk (atvet.asm).
setup   cld
        lda #0
        ldx #2
-       sta 0,x
        inx
        bne -
        ldx #$1f
-       sta $d400,x
        dex
        bpl -
        lda #$34                ; csupa RAM
        sta 1
        ldx #0                  ; talajmintak $0400-ra, sprite-ok a masik bankba
-       lda $4400,x
        sta $0400,x
        lda $4500,x
        sta $0500,x
        lda $4600,x
        sta $0600,x
        lda $4700,x
        sta $0700,x
        inx
        bne -
-       lda $5e00,x             ; a sprite-kepek tobbi resze mar atkot.asm ota a masik bankban van
        sta $de00,x
        lda $5f00,x
        sta $df00,x
        inx
        bne -
        ; tukortabla: egy byte 4 keppontjanak sorrendje megfordul
-       stx tmp
        ldy #4
        lda #0
--      lsr tmp                 ; also ket bit -> felulre
        php
        lsr tmp
        rol
        plp
        rol
        dey
        bne --
        sta $0300,x
        inx
        bne -
        ; tukrozott karakterkeszletek
        ldy #0
.ma     ldx $6000,y
        lda $0300,x
.mb     sta $e000,y
        iny
        bne .ma
        inc .ma+2
        inc .mb+2
        lda .mb+2
        cmp #$f8
        bne .ma
        lda #$35
        sta 1
        jmp setup2

