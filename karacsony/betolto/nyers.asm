; Kis nyers betolto (csomagolatlan fajlokhoz). A Bitfire resident.asm kivonata.
; (c) Copyright 2021 by Tobias Bindhammer. All rights reserved. BSD 3-Clause, lasd LICENSE.
; Csak a cim es a nulla lap mas, a meghajto oldali program ugyanaz.
; NTSC: the CPU is 3.8 % faster than on PAL, the drive is not. As in the installer of Bitfire, the four accesses to $dd00
; take one cycle more there (indexed, across a page). That installer only patches its own copy, not this one.
!macro nyers .zp {
load_addr = .zp
preamble = .zp+2
raw_next lda #$ef               ; kovetkezo fajl
        sta <preamble+3
        ldx #9
-       txa
        lsr
        ror
        lsr <preamble+3
        ror
        lsr
        lsr
        eor #$3f
        sta $dd02
        dex
        bpl -
-       jsr .pblock
        bpl -
.pblock lda $dd00
        and #$c0
        bne .rts
        ldy #5
        ldx #<preamble
        jsr .tgt
        ldx <preamble+1
        lda <preamble+2
        bit <preamble+4
        bmi +
        stx load_addr
        sta load_addr+1
+       ldy <preamble
.tgt    stx .store+1
        sta .store+2
        sec
        !if NTSC { ldx #$7d } else { ldx #$6d }
.set    stx .gend
        bcs .gentry
.gloop  lsr
        lsr
        ldx <$00
        !if NTSC { ora $dd00-$37,x } else { ora $dd00 }
        stx $dd02
        ror
        ror
        ldx #$3f
        sax .nib+1
        !if NTSC { and $dd00-$3f,x } else { and $dd00 }
        stx $dd02
.nib    ora #0
.store  sta $b00b,y
.gentry lax <$00
.gend   !if NTSC { adc $dd00-$37,x } else { adc $dd00 }
        stx $dd02
        lsr
        lsr
        dey
        cpy #1
        ldx #$3f
        !if NTSC { ora $dd00-$3f,x } else { ora $dd00 }
        stx $dd02
        !if >* != >.gloop { !error "a nyers betolto hurka laphataron fut at" }
        bcs .gloop
        ldx #$60
        bne .set
.rts    rts
}
