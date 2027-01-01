; --- megszakitasok ------------------------------------------------------------------------
; A 80 pehely ket, kulon sebesseggel eso csoport (0-3. es 4-7. sprite), soronkent 27 vonal.
; Egy sor adatait az elozo sor utolso (ures) soraiban irjuk be. Sorszam a kodban: vonal-30.
putg0   lda bmsb,x
        and #$0f
        sta c10
        ora c10+1
        sta $d010
putx0   !for s, 0, 3 {
        lda bx+s*32,x
        sta $d000+s*2
        }
pp0     !for s, 0, 3 {
        lda bp+s*32,x
        sta $43f8+s
        !if HID { sta $43f8+s }
        }
        rts
putg1   lda bmsb,x
        and #$f0
        sta c10+1
        ora c10
        sta $d010
putx1   !for s, 4, 7 {
        lda bx+s*32,x
        sta $d000+s*2
        }
pp1     !for s, 4, 7 {
        lda bp+s*32,x
        sta $43f8+s
        !if HID { sta $43f8+s }
        }
        rts

; $d011: az atvezetoben az also harom bit es a kepmod valtozo (ysc)
!macro d11 .v {
        !if HID {
        lda #.v & $f8
        ora ysc
        } else {
        lda #.v
        }
        sta $d011
}
!macro vec .v {
        lda #<.v
        sta $fffe
        lda #>.v
        sta $ffff
}
; .g csoport kovetkezo soranak beirasa, majd a masik csoport utemezese
!macro group .g, .put, .next {
        lda evy+.g
        !for s, .g*4, .g*4+3 { sta $d001+s*2 }
        clc
        adc #PITCH
        sta evy+.g
        lda evl+.g
        adc #PITCH
        sta evl+.g
        ldx evs+.g
        inc evs+.g
        jsr .put
        dec evn
        bne +
        jmp evend
+       jmp .next
}
!macro sched .g, .do, .irq {
.s      lda evl+.g
        cmp blim
        bcs .b
        !if NTSC {              ; past the last row; with YTOP = 24 this is 228..254, always below blim = 255
        cmp #YTOP+18-30+(ROWS-1)*PITCH
        bcc +
        jmp evend
+       }
        sec
        sbc $d012
        clc
        adc #30                 ; ennyi vonal van hatra
        bmi .d
        cmp #3
        bcs .set
        cmp #2
        bcs .s
.d      jmp .do
.set    lda evl+.g
        clc
        adc #30
        sta $d012
        bcc +
        +d11 $93
+       +vec .irq
        !if HID {               ; az NMI feltarthatott: elment mar a sor megszakitas nelkul?
        lda evl+.g
        sec
        sbc $d012
        clc
        adc #30
        bpl +
        lda $d019
        lsr
        bcs +
        jmp .do
+       }
        jmp out
.b      lda #.g                 ; elobb jon a 248. vonal: a keret kinyitasa
        sta evg
        lda #248
        sec
        sbc $d012
        bcc .now
        beq .now
        cmp #3
        bcc .b
        lda #248
        sta $d012
        +vec irq_b
        !if HID {
        lda #248
        cmp $d012
        bcs +
        lda $d019
        lsr
        bcc .now
+       }
        jmp out
.now    +d11 $13
        lda #255
        sta blim
        jmp .s
}
irq_0   +enter
do0     +group 0, putg0, sch1
irq_1   +enter
do1     +group 1, putg1, sch0
sch0    +sched 0, do0, irq_0
sch1    +sched 1, do1, irq_1
irq_b   +enter
        +d11 $13
        lda #255
        sta blim
        lda evg
        bne +
        jmp sch0
+       jmp sch1
evend   !if NTSC {
        lda #KEPVEG             ; line 12 of the next frame, below the visible picture
        sta $d012
        +d11 $13
        } else {
        lda #<296
        sta $d012
        +d11 $93
        }
        +vec irq_end
out     !if HID = 0 { lsr $d019 }
        lda work                ; toltes kozben a kocka munkajat a megszakitas vegzi el
        beq +
        lda #0
        sta work
        inc busy
        cli
        jsr framew
        sei
        dec busy
+       !if HID {
        pla
        sta $01
        }
        pla
        tay
        pla
        tax
        pla
!if HID = 0 {
nmi
}
        rti

!if HID = 0 {
        !src "src/irq_vege.asm"
}
; a 0. sor betoltese es az esemenylista eleje
evinit  ldx #1
-       lda yirq,x
        clc
        adc #YTOP
        sta evy,x
        adc #18-30              ; a kovetkezo sor irasa: Y+18
        sta evl,x
        lda rbuf
        clc
        adc #1
        sta evs,x
        dex
        bpl -
        lda evy
        !for s, 0, 3 { sta $d001+s*2 }
        clc
        adc #PITCH
        sta evy
        lda evy+1
        !for s, 4, 7 { sta $d001+s*2 }
        clc
        adc #PITCH
        sta evy+1
        ldx rbuf
        jsr putg0
        jsr putg1
        lda #(ROWS-1)*2+NTSC    ; NTSC: never reaches 0, the scheduler ends the frame
        sta evn
        ldy #0
        lda evl+1
        cmp evl
        bcs +
        iny
+       sty evg
        rts

!if NTSC {
; 50 snow frames a second on a 60 Hz picture. Five frames of six bring one credit; a finished snow frame needs one to be
; shown, so a late one can be caught up in the sixth. ntt: 1 in those five frames (sound, rise of the village).
; Returns Z=0 if a new snow frame can be shown now.
nt_lep  ldx #1
        dec ntsz
        bpl +
        lda #5
        sta ntsz
        dex
+       stx ntt
        txa
        clc
        adc ntkr
        cmp #4
        bcs +
        sta ntkr
+       lda ready
        beq +
        lda ntkr
        beq +
        dec ntkr
        lda ready
+       rts
}
