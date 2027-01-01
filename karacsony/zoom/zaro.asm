; A falu zarokepe. PAL C64. ACME.  $8000
; A dal utan sotet a falu, csak a ho esik. A macskas ablakban felgyullad a feny, a macska kiugrik, a falu
; feketebe merul, a kamera pedig az ablakon at a szobaba repul. Kozben a fociklus tolti a rakozelites kockait.
        !cpu 6510
        !src "../build/gep.asm"
        !src "../hid/build/lakoB.inc"
        !src "build/falu.inc"           ; a falu cimkei
        !src "build/meret.inc"          ; NZ: a rakozelites kockai
sp      = $02
dp      = $04                   ; cel - 1: a masolo ciklusok n..1 kozott futnak
mp      = $06
tn      = $08
puf     = $09
ABLAK   = 7                     ; a macskas ablak fenye
BE      = 8                     ; idopontok 2 kockas lepesekben: feny
UGRAS   = 62
MERUL   = 100
* = $8000
        jmp indul
        jmp kock

; --- kockankent, amig a falu latszik (megszakitasbol, $01=$34) -------------------------------------
kock    lda fokozat
        cmp #4
        beq +
        lda frame
        lsr
        bcc ++
+       rts
++
        inc tl
        lda tl
        cmp #BE
        bne +
        lda #19
        sta l_lvl+ABLAK
        sta l_tgt+ABLAK
        lda #2
        sta l_per+ABLAK
        lda #1
        sta l_cnt+ABLAK
        inc $01                 ; a kapcsolo kattanasa
        lda #$40
        sta $d401
        lda #$01
        sta $d405
        lda #0
        sta $d406
        lda #$81
        sta $d404
        dec $01
        rts
+       cmp #BE+2
        bne +
        inc $01
        lda #$80
        sta $d404
        dec $01
        rts
+       cmp #UGRAS
        bcc .r
        ldx #255                ; innen a macskat mi rajzoljuk
        stx j_tm+J_CAT
        cmp #MERUL
        bne +
        inc vegs                ; a falu es a ho feketebe merul
+       ldx mk
        cpx #8
        beq .r
        dec mt
        bne .r
        lda mido,x
        sta mt
        inc mk
        txa
        asl
        asl
        asl
        asl
        asl
        tax
        ldy #0
-       lda macska,x
        sta $4e60,y
        sta $ce60,y
        lda macska+16,x
        sta $4fa0,y
        sta $cfa0,y
        inx
        iny
        cpy #16
        bne -
.r      rts
mido    !byte 12,3,8,2,3,2,3,1  ; megfordul, lekuporodik, elrugaszkodik
mk      !byte 0
mt      !byte 1
tl      !byte 0

        !src "szel.asm"
akkord  lda #$77
        sta $d417
        ldx #6
-       lda szol,x
        sta $d400,x
        lda szol+7,x
        sta $d407,x
        dex
        bpl -
        lda #7                  ; halk: a fa innen erosodik tovabb
        sta hcel
        rts
szol    !if NTSC { !word 2864 } else { !word 2973 }
        !word $0700             ; F3
        !byte $41, $dc, $6a      ; lassu belepes: 3 es 5 mp
        !if NTSC { !word 4297 } else { !word 4460 }
        !word $0500             ; C4
        !byte $41, $ec, $5a

; --- fociklus ($01=$35) -----------------------------------------------------------------------------
indul   sei
        lda #$70                ; a vilagito ablak kimarad az elsotetulesbol
        sta sotetebb+$70
        lda #1
        sta vegz
        cli
        jsr link_load_next_raw  ; Z2
-       lda fokozat
        cmp #4
        bne -
        sei                     ; csak az ablak latszik: egyszeru megszakitas, a falu programja mar nem kell
        lda #0
        sta $d015
        sta $d020
        sta $d021
        lda #<irqz
        sta irqjmp+1
        lda #>irqz
        sta irqjmp+2
        lda #<nmiz
        sta $fffa
        lda #>nmiz
        sta $fffb
        lda #2
        sta $dd00
        lda #$80
        sta $d018
        lda #$3b
        sta $d011
        lda #251
        sta $d012
        lda #1
        sta $d019
        lda F_hero              ; a szel ott folytatodik, ahol a falu programja tart
        sta hero
        lda F_lfo
        sta lfo
        cli
        ldx #0                  ; pehelykepek: $4c00
        txa
-       sta $4c00,x
        inx
        cpx #192
        bne -
        lda #$c0
        sta $4c00
        lda #$f0
        sta $4c40
        sta $4c43
        lda #$7e
        sta $4c80
        sta $4c89
        lda #$ff
        sta $4c83
        sta $4c86
        ldx #7
-       lda #1
        sta $d027,x
        txa
        and #1
        ora #$30
        sta $4bf8,x
        sta $5bf8,x
        sta $6bf8,x
        sta $63f8,x
        dex
        bpl -
        lda #0
        sta $d017
        sta $d01b
        sta $d01c
        sta $d01d
        ldx #16
        lda #0
-       sta $d000,x
        dex
        bpl -
        lda #$ff
        sta $d015
        jsr link_load_next_raw  ; Z3
        !if VANZ4 { jsr link_load_next_raw } else { !fill 3, $ea }
        ldx #0                  ; szinek: 0 fekete, barna, narancs, sarga
        lda #15
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        lda #9
        sta $d022
        lda #8
        sta $d023
        jsr akkord
        lda #1
        sta repul
.kov    lda kesz                ; harom kepernyo: egy latszik, ketto elore elkeszulhet
        cmp #2
        beq .kov
        ldx zi
        cpx #1                  ; a masodik kocka az ablakos kep szinterkepenek helyere kerul
        bne +
        cmp #0
        bne .kov
+       lda ztl,x
        sta sp
        lda zth,x
        sta sp+1
        jsr bont
        inc kesz
        lda nyit
        clc
        adc #1
        sta nyit
        inc zi
        lda zi
        cmp #NZ*5/9             ; atertunk az uvegen: tobb pehely nem indul, a szel elnemul
        bne +
        lda #2
        sta repul
        lda #$80
        sta $d412
+       cmp #NZ
        bne .kov
-       lda kesz
        bne -
csatl   lda #0                  ; a megszakitas a pelyhek mutatoit irna a betoltott reszbe
        sta $d015
        jsr link_load_next_comp ; a szoba all, a karacsonyfa: F1 ($0810-), F1b ($4000-$4fff), F2 ($6000-$7fff), F3 ($9e00-$bfff) kozben betolt
        jsr link_load_next_comp
        jsr link_load_next_comp
        jsr link_load_next_comp
        lda #$40
        sta $d404
        sta $d40b
        sei
        lda #0
        sta $d01a
        ldx #$ff
        txs
        jmp $0810
var     lda kt
-       cmp kt
        beq -
        dex
        bne var
        rts
zi      !byte 0
kt      !byte 0
kesz    !byte 0                 ; ennyi elkeszult kocka var
latsz   !byte 0                 ; a kovetkezo mutatando puffer
irando  !byte 0                 ; ebbe bontunk
d18     !byte $64,$a8,$20       ; $5000, $6000, $4000
pufh    !byte $50,$60,$40
regi    !byte 0                 ; ennyi kockaja latszik a mostani kep
repul   !byte 0

nmiz    rti
irqz    pha
        txa
        pha
        tya
        pha
        lda #1
        sta $d019
        !if NTSC {              ; 50 steps in 60 frames
        dec hatod
        bne +
        lda #6
        sta hatod
        jmp .k
+
        }
        inc kt
        inc regi
        lda kesz
        beq +
        lda regi
        cmp #2
        bcc +
        dec kesz
        ldx latsz
        lda d18,x
        sta $d018
        inx
        cpx #3
        bcc *+4
        ldx #0
        stx latsz
        lda #$1b
        sta $d011
        lda #$18
        sta $d016
        lda #0
        sta regi
+       jsr szel
        lda $d015
        bne +
        jmp .k
+
        lda #0
        sta mszb
        ldx #7                  ; pelyhek: a kep kozepebol gyorsulva repulnek el mellettunk
.p      lda mod,x
        beq .esik
        cmp #2
        beq .el                 ; mar nem indul uj
        lda fazis,x
        clc
        adc #1
        cmp #PL
        bne ++
        lda repul
        cmp #1
        beq +
        inc mod,x
.el     lda #PL-1
        !byte $2c
+       lda #0
++      sta fazis,x
        ldy #$30
        cmp #12
        bcc +
        iny
        cmp #22
        bcc +
        iny
+       pha
        tya
        sta $4bf8,x
        sta $5bf8,x
        sta $6bf8,x
        pla
        clc
        adc pkez,x
        tay
        lda px,y
        pha
        lda py,y
        pha
        lda ph,y
        ora mszb
        sta mszb
        txa
        asl
        tay
        pla
        sta $d001,y
        pla
        sta $d000,y
        jmp .kovp
; amig a rakozelites kockai toltodnek, az ablak elott lassan esnek; aztan kihullanak a kepbol, es repulni kezdenek
.esik   lda varj,x
        beq +
        dec varj,x
        lda #0
        beq .yki
+       txa
        and #1
        ldy repul               ; a kamera elindul: gyorsabban suhannak el
        beq +
        adc #4
+       sec
        adc yy,x
        sta yy,x
        cmp #248
        bcc .yki
        lda #0
        sta yy,x
        lda repul
        beq .yki
        inc mod,x
        lda #0
        sta fazis,x
.yki    pha
        txa
        asl
        tay
        pla
        sta $d001,y
        txa
        asl
        asl
        asl
        asl
        asl
        adc kt
        bpl +
        eor #$ff
+       lsr
        lsr
        lsr
        clc
        adc xx,x
        sta $d000,y
        lda xh,x
        ora mszb
        sta mszb
.kovp   dex
        bmi +
        jmp .p
+       lda mszb
        sta $d010
.k      pla
        tay
        pla
        tax
        pla
        rti
mszb    !byte 0
!if NTSC { hatod !byte 6 }
fazis   !fill 8, 0
mod     !fill 8, 0              ; 0 esik, 1 repul, 2 nincs tobbe
varj    !byte 1,40,14,66,27,54,6,80
yy      !fill 8, 44
xx      !byte 60,200,120,30,235,160,90,10
xh      !byte 0,0,0,0,0,0,0,128
        !src "bont.asm"
        !src "build/tablak.asm"
macska  !bin "../falu/build/ugras.bin"
        !src "build/zcim.asm"
VEGE:
        !if ELSO > 0 { !if VEGE != ELSO { !error "elcsuszott: ", VEGE } }
