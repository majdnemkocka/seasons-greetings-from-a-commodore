; megallt idoben a ket csoport egy vonalban van: egyetlen, rovidebb lanc eleg
irq_a   +enter
        lda evy
        !for s, 0, 7 { sta $d001+s*2 }
        clc
        adc #PITCH
        sta evy
        ldx evs
        inc evs
        lda bmsb,x
        sta $d010
        jsr putx0
        jsr putx1
        dec evn
        beq evend
        lda evn
        cmp #1
        beq +
        lda evy                 ; kovetkezo: az elozo sor Y-ja + 18
        sec
        sbc #PITCH-18
        sta $d012
        jmp out
+       lda #249
        sta $d012
        +vec irq_ab
        jmp out
irq_ab  +enter
        lda #$93-$80*NTSC       ; the last row: line 263 on PAL, 253 on NTSC
        sta $d011
        lda evy
        sec
        sbc #PITCH-18
        sta $d012
        +vec irq_a
        jmp out

irq_end +enter
        lda hand                ; innentol az atvezeto program viszi tovabb a havat
        beq +
        jmp HIDBE+3
+
        lda #$1b
        sta $d011
        !if NTSC { jsr nt_lep } else { lda ready }
        bne +
        jmp .late2
+       !if NTSC {
        +nt_atvesz
        } else {
        lda rbuf
        eor #ROWS
        sta rbuf
        lda ynew
        sta yirq
        lda ynew+1
        sta yirq+1
        lda rate2
        sta astill
        lda #0
        sta ready
        }
        lda flipreq
        beq +++
        lda #0
        sta flipreq
        lda newscr
        sta curscr
        lsr
        ror
        lsr
        lsr
        lsr
        ora nset
        sta $d018
        lda nhi
        asl
        lda #2
        bcc +
        lda #0
+       sta $dd00
        lda nhi
        and #$80
        ora #$43
        ldx curscr
        beq +
        ora #$04
+       !for s, 0, 3 {
        sta pp0+s*6+5
        sta pp1+s*6+5
        }
        jsr evinit
        jsr blast
        jmp .snd
.late2  !if NTSC = 0 {
        inc lag
        bne +++
        inc lag+1
        }
+++     jsr evinit
.snd    !if NTSC {
        lda ntt
        beq +
        }
        jsr sound
+       lda nest
        beq +
        !if NTSC {
        lda ready
        cmp #VARO
        bcs +
        }
        lda busy
        bne +
        inc work
+
        lda #218
        sta blim
        lda astill              ; NTSC: the rate itself
        !if NTSC { bne + } else { beq + }
        lda #ROWS-1
        sta evn
        lda evl
        clc
        adc #30
        sta $d012
        +vec irq_a
        jmp out
+       lda evg
        bne +
        jmp sch0
+       jmp sch1

blast   ldx #19
-       !for r, 0, 5 {
        lda colbuf+r*20,x
        sta $d800+40*(11+r)+10,x
        }
        dex
        bpl -
        rts

