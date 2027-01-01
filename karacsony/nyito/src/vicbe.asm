vicbe   ldx #$2e
-       lda vicr,x
        cmp #$ee
        beq +
        sta $d000,x
+       dex
        bpl -
        rts
; a VIC regiszterei; $ee: nem nyulunk hozza
vicr    !fill 16, 0
        !if NTSC { !byte 0, $13, KEPVEG } else { !byte 0, $93, <296 }
        !byte $ee, $ee, $ff, $18, 0, $02, 1, 1, $f0, 0, 0, $ee, $ee
        !byte 0, 0, 11, 15, $ee, 0, 0, 1,1,1,15,15,12,15,12

