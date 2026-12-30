; --- 80 pehely ------------------------------------------------------------------------------
; x = alaphely + a csatorna eltolasa, WRAP szerint korbeforditva. .b: melyik csatorna-fel
!macro flake .s, .b, .x0, .p0 {
        lda .x0,y
        clc
        adc offh+.b*8+.s
        bcs +
        cmp #WRAP
        bcc ++
+       sbc #WRAP
++      asl
        ora offb+.b*8+.s
        sta bx+.s*32,x
        ror msbt
        lda .p0,y
        clc
        adc blr+.s
        sta bp+.s*32,x
}
!macro near .b {
        +flake 0, .b, x00, p00
        +flake 1, .b, x01, p01
        +flake 2, .b, x02, p02
        +flake 3, .b, x03, p03
        lda msbt
        lsr
        lsr
        lsr
        lsr
        sta bmsb,x
        dey
        dex
        cpx lim
}
!macro far .b {
        +flake 4, .b, x04, p04
        +flake 5, .b, x05, p05
        +flake 6, .b, x06, p06
        +flake 7, .b, x07, p07
        lda msbt
        and #$f0
        ora bmsb,x
        sta bmsb,x
        dey
        dex
        cpx lim
}
flakes  lda rbuf
        eor #ROWS
        sta wbuf
        clc
        adc #ROWS-1
        sta ptop
        ldx wbuf
        dex
        stx lim
        lda ph+1
        sta ynew
        lda ph+3
        sta ynew+1
        ldx #0
        lda rate
        bne +
        inx
+       stx rate2
        lda ptop
        tax
        clc
        adc roff
        tay
        lsr
        bcc .n0
        jmp .n1
.n0     +near 0
        bne .n1
        jmp .f
.n1     +near 1
        beq .f
        jmp .n0
.f      lda ptop
        tax
        clc
        adc roff+1
        tay
        lsr
        bcc .f0
        jmp .f1
.f0     +far 0
        bne .f1
        jmp .bl
.f1     +far 1
        beq .bl
        jmp .f0
.bl     rts
ynew    !byte 0,0
rate2   !byte 0
astill  !byte 0
yirq    !byte 0,0
angfr   !byte 0,128,64,192,32,160,96,224

