; Hoeses - nyitojelenet.  PAL C64, bovites nelkul.  ACME.
;
; Memoria:  $0801 program es tablak   $0400 talajmintak   $0200 sprite-pufferek
;   $4000/$c000 ket VIC-bank azonos felepitessel: +$0000,+$0400 kepernyo  +$1000 sprite-ok  +$2000.. 4 keszlet
;   $4800 a szembol lathato embléma sajat keszlete, ezt irja at kepponttonkent a morph
;   A $c000-s bank keszletei az $4000-sek tukorkepei (a kor masik fele).  $8000 43 kocka   $c800 palyatablak
        !cpu 6510
        !to "build/nyito.prg", cbm
HID     = 0
vegkep  = $9000                 ; a posztamens nelkuli kep a kor utan, elsokent toltodik ide
BL      = 127
        !src "../kozos/zp.asm"
        !src "../hid/build/lakoB.inc"

        * = $0801
        !word nextl, 2026
        !byte $9e
        !text "2064"
        !byte 0
nextl   !word 0
        * = $0810
        jmp setup

; --- fociklus: egy menet = egy kepkocka --------------------------------------------------
main    lda ready
        !if NTSC {
        cmp #VARO
        bcs main
        } else {
        bne main
        }
        jsr framew
        lda nest
        beq main
        ; --- a kor veget ert, a $c000-s bank keszletei mar nem kellenek: oda toltunk elore
        jsr raw_next            ; az embléma talapzat nelkul
        inc vegbe
        jsr raw_next            ; a falu rajza es szinei, csomagolva, $e000-tol
        jsr raw_next
-       lda evi                 ; az embléma eltunese utan johet a tobbi
        cmp #6
        bcc -
        jsr raw_next            ; a betolto nagyobb valtozata $3c00-ra
        jsr link_load_next_comp ; az atvezeto program
-       lda gst                 ; megvarjuk, amig a tavoli ho es a talaj eltunik
        cmp #16
        bcc -
        lda fmode
        bne -
        jmp HIDBE
framew  jsr timeline
        jsr flakes
        jsr logo
        lda cmode
        beq +
        jsr cells
+       lda evi
        cmp #6
        bcc +
        lda vegbe
        beq +
        jsr tunik
+       !if NTSC {
        inc ready
        } else {
        lda #1
        sta ready
        }
        rts
; a hotakaro es a posztamens racsos szorassal tunik el: 16 lepes, a behavazott embléma marad
tunik   lda #9
        sta mc
.l      ldx gst
        cpx #16
        bcs .r
        lda tix                 ; karakterenkent mas sorral kezdi, igy nem csikozodik
        asl
        adc tix
        adc arow,x
        and #7
        sta mrow
        lda amsk,x
        sta mmsk
        lda tix
        cmp #24
        bcc .h
        sbc #24                 ; posztamens: uj kep a veg-tablabol
        tay
        lda #0
        sta sptr+1
        tya
        asl
        rol sptr+1
        asl
        rol sptr+1
        asl
        rol sptr+1
        adc #<vegkep            ; C=0
        sta sptr
        lda sptr+1
        adc #>vegkep
        sta sptr+1
        tya
        adc #VEG0-24            ; C=0
        ldy #$ff
        !byte $2c
.h      ldy #0                  ; hotakaro: ures lesz
        sty mzero
        clc
        adc #24
        pha
        lsr
        lsr
        lsr
        lsr
        lsr
        ora #$48
        sta mdst+1
        pla
        asl
        asl
        asl
        sta mdst
        ldy mrow
        lda (sptr),y
        and mzero
        eor (mdst),y
        and mmsk
        eor (mdst),y
        sta (mdst),y
        inc tix
        lda tix
        cmp #24+NVEG
        bne +
        lda #0
        sta tix
        inc gst
+       dec mc
        bne .l
ev_van                          ; esemeny: innentol a tunik dolgozik
.r      rts
tix     !byte 0
vegbe   !byte 0
gst     !byte 0

; --- idovonal -----------------------------------------------------------------------------
timeline
        dec tick4
        bpl run
        lda #3
        sta tick4
        inc tli
        bne +
        inc tli+1
+       lda tli+1               ; toltes kozben a szel idovonala korbejar (350-478)
        beq +
        lda tli
        cmp #<478
        bne +
        lda #<350
        sta tli
+       ldx tli
        lda tl,x
        ldy tli+1
        beq +
        lda tl+256,x
+       tax
        and #15
        sta rate
        txa
        lsr
        lsr
        lsr
        lsr
        sta orb
        jsr edges
        ldx evi
        lda ev_l,x
        cmp tli
        bne run
        lda ev_h,x
        cmp tli+1
        bne run
        inc evi
        txa
        asl
        tax
        lda evj,x
        sta .j+1
        lda evj+1,x
        sta .j+2
.j      jsr $ffff

        !src "../kozos/hull.asm"
; a tavoli, karakteres ho hatara: oszloponkent egyenetlenul halad lefele
dust    lda fmode
        beq +
        lda cmode
        beq ++
+       rts
++       lda #3
        sta mc
.du     lda fcol
        clc
        adc #7
        cmp #40
        bcc +
        sbc #40
+       sta fcol
        tay
        ldx frow,y
        inx
        txa
        sta frow,y
        dex
        bmi .dn
        cpx #22
        bcs .dn
        lda dlo,x
        sta sptr
        lda curscr
        asl
        asl
        ora dhi,x
        sta sptr+1
        lda fmode
        cmp #2
        beq .hid
        lda (sptr),y
        cmp #255
        bne .dn                 ; ott mar az embléma van
        tya
        and #7
        sta tmp
        lda rowpat,x
        asl
        asl
        asl
        ora tmp
        bcc .dw
.hid    lda (sptr),y
        cmp #24
        bcs .dn
        lda #255
.dw     sta (sptr),y
.dn     lda fcnt
        bne +
        dec fcnt+1
+       dec fcnt
        lda fcnt
        ora fcnt+1
        beq +
        dec mc
        bne .du
        rts
+       sta fmode
        rts
dlo     !for r, 0, 21 { !byte <($4000+r*40) }
dhi     !for r, 0, 21 { !byte >($4000+r*40) }
; A = 1 indul, 2 fogy
dst2    sta fmode
        lda #<1200
        sta fcnt
        lda #>1200
        sta fcnt+1
        ldx #39
-       lda x00,x               ; 1-8 sornyi egyenetlenseg
        and #7
        eor #$ff
        sta frow,x
        dex
        bpl -
        rts

edges   lda tli+1               ; csak az eleje uszik be, a hang vegig szol
        bne .fu
        lda tli
        lsr
        cmp #16
        bcc +
.fu     lda #15
+       sta vol
        rts

ev_load inc nest
        rts
ev_stop lda #2                  ; csak a tavoli ho all el, a pelyhek nem
        jmp dst2
ev_cells
        lda #1
        sta cmode
        lda #<380
        sta ccnt
        lda #>380
        sta ccnt+1
        rts
ev_app  lda #<(clean-192)
        ldy #>(clean-192)
        ldx #0
        beq .ev
ev_bury lda #<(snowy-384)
        ldy #>(snowy-384)
        ldx #1
        bne .ev
.ev     sta msrc
        sty msrc+1
        lda mnt,x
        sta mn
        lda mkt,x
        sta mk
        lda mst,x
        sta msh
        inx
        stx mon
        lda #0
        sta ms
        sta mi
        sta mlc
        sta mgc
        sta mnn
        sta mvc
        rts
mnt     !byte NAPP, NBURY
mkt     !byte 16, 16
mst     !byte 7, 3           ; 2^n karakter indul lepesenkent

        !src "../kozos/pehely.asm"
; --- embléma es hatter --------------------------------------------------------------------
; allapotok: 0 kijeloles, eg; 1 masolas; 2 szinek, talaj, kepvaltas (mas keszletnel eg); 3 talaj a masik keszletbe, kepvaltas
logo    lda flipreq
        bne .tiles
        lda state
        bne .prep
        lda #49                 ; all a kamera: a sajat keszletu kep
        ldx orb
        beq +
        lda th+1
        lsr
        tax
        lda orbfr,x
+       cmp cur
        beq .tiles
        sta want
        jsr prepare
        inc state
        jmp skyall
.prep   inc state
        cmp #1
        bne +
        jmp copy
+       cmp #3
        beq .pr2
        jsr colors
        lda nhi
        cmp tilehi
        bne .mas
        jsr kupac
        jmp .flip
.mas    sta tilehi
        lda want
        and #128
        sta tilemir
        jmp skyall
.pr2    jsr kupac
.flip   lda #0
        sta state
        lda want
        sta cur
        inc flipreq
        rts
.tiles  lda orb                 ; keringes kozben kockankent egy minta fer bele
        beq .still
        jsr kupac
        jmp skyall
.still  lda rate                ; felvaltva: az eg mozgasa, illetve az atalakulas
        beq .mo
        lda tone
        eor #1
        and #1
        sta tone
        beq .mo
        jmp skyall
.mo     lda mk
        sta mc
        jmp morph

; a hotakaro 16 karakteres, korbeero gyuruje a tilehi keszletbe (24-39. karakter), ket felben
kupac   ldx #0
        jsr gtile
        ldx #1
gtile   lda gpos+1
        lsr
        lsr
        eor #15
        clc
        adc #1
        cpx #0
        beq +
        eor #8
+       and #15
        asl
        asl
        asl
        sta tw
        lda gpos+1              ; fazis*128
        and #3
        lsr
        tay
        lda #0
        ror
        sta tmp
        !for j, 0, 7 {
        lda tw
        ora tmp
        sta .s0+j*6+1
        sta .m0+j*6+1
        lda tw
        clc
        adc #8
        and #127
        sta tw
        }
        tya
        ora #$04                ; $0400
        !for j, 0, 7 {
        sta .s0+j*6+2
        sta .m0+j*6+2
        }
        ldy gy,x                ; celcim: 24+8*fel. karakter
        txa
        clc
        adc tilehi
        jmp blit8
gy      !byte 192, 0
; A = hely (multicolor keppont) -> A fazis, tw = kezdo oszlop*8
phase   pha
        lsr
        lsr
        eor #7
        clc
        adc #1
        and #7
        asl
        asl
        asl
        sta tw
        pla
        and #3
        rts

; az eg 64x24-es csempeje mindket iranyban gordul
skyset  lda skx+1
        jsr phase
        asl
        asl
        asl
        sta tmp                 ; fazis*8
        lda tw
        lsr
        lsr
        lsr
        sta tw
        ldx #0
        stx skb
        lda #24
        sec
        sbc sky_y+1
        cmp #24
        bcc +
        lda #0
+       sta tmp2
        lda orb                 ; gyors keringeskor az elmosott valtozat
        cmp #6
        bcc +
        lda tmp2
        clc
        adc #<(skyb-sky)
        sta tmp2
        lda #>(skyb-sky)
        adc #0
        sta skb
+
        !for j, 0, 7 {
        lda tw
        and #7
        ora tmp
        tay
        lda sklo,y
        clc
        adc tmp2
        sta .s0+j*6+1
        sta .m0+j*6+1
        lda skhi,y
        adc skb
        sta .s0+j*6+2
        sta .m0+j*6+2
        inc tw
        }
        rts
skyall  jsr skyset
        ldx #0
        jsr skypart
        ldx #1
        jsr skypart
        ldx #2
skypart lda skyo,x              ; Y = cel, X = forras sora
        tay
        txa
        asl
        asl
        asl
        tax
        lda tilehi
        jmp blit
skb     !byte 0
skyo    !byte 0,64,128
; nyolc oszlop, nyolc sor; A = cel felso byte-ja, a forrascimek mar beirva
blit8   ldx #0
blit    !for j, 0, 7 { sta .s0+j*6+5 }
        !for j, 0, 7 { sta .m0+j*6+5 }
        bit tilemir
        bmi .mm
        lda #8
        sta tmp
.s0     !for j, 0, 7 {
        lda $ff00,x
        sta $ff00+j*8,y
        }
        iny
        inx
        dec tmp
        bne .s0
        rts
.mm     lda #8
        sta tmp
.m0     !for j, 0, 7 {
        lda $ff00,x
        sta $ff00+(7-j)*8,y
        }
        iny
        inx
        dec tmp
        bne .m0
        rts

; --- atalakulas: a szembol lathato kep karaktereit keppontparonkent irjuk at ---------------
; Az i. karakter az i/2^msh. lepesben indul es 16 lepesig tart: egyszerre az egesz kep mozgasban van.
morph   lda mon
        bne .u
        rts
.u      lda mgc
        bne .go
        ; uj csoport: ugyanaz a keppontpar mind a 2^msh karakterben
        ldx mnn
        lda mon
        cmp #2
        beq .b
        lda arow,x              ; megjelenes, eltunes: racsos szoras
        ldy amsk,x
        bne +
.b      lda brow,x              ; ho: alulrol felfele no
        ldy bmsk,x
+       sta mrow
        sty mmsk
        ldx msh
        lda #1
-       asl
        dex
        bne -
        sta mgc
        lda mon
        cmp #2
        bne .go
        lda mnn
        bne .go
        lda mi
        clc
        adc mgc
        sta tmp
.late   ldy mlc                 ; ahol eddig csak eg volt, most kerul be a karakter
        lda l_trig,y
        cmp tmp
        bcs .go
        tax
        lda l_lo,y
        sta sptr
        lda curscr
        asl
        asl
        adc l_hi,y
        adc #$40
        sta sptr+1
        lda m_bury,x
        ldy #0
        sta (sptr),y
        inc mlc
        bne .late
.go     lda mon
        cmp #2
        bne +
        ldy mi
        lda m_bury,y
        tax
        bne .gc
+       lda mvc                 ; megjelenes, eltunes: szort sorrend, 24+(89*mi mod mn)
        clc
        adc #24
        tax
        lda mvc
        adc #89
        bcs +
        cmp mn
        bcc ++
+       sbc mn
++      sta mvc
        txa
.gc
        lsr
        lsr
        lsr
        lsr
        lsr
        sta tmp
        clc
        adc #$48
        sta mdst+1
        txa
        asl
        asl
        asl
        sta mdst
        clc
        adc msrc
        sta sptr
        lda tmp
        adc msrc+1
        sta sptr+1
        ldy mrow
        lda (sptr),y
        eor (mdst),y
        and mmsk
        eor (mdst),y
        sta (mdst),y
        inc mi
        lda mi
        cmp mn
        bcs .ns
        dec mgc
        bne .c
        dec mnn
        bpl .c
.ns     inc ms                  ; kovetkezo lepes: az elso meg nem kesz csoporttol
        lda ms
        ldy #15
        sec
        sbc #15
        bcs +
        lda #0
        ldy ms
+       sty mnn
        ldx msh
-       asl
        bcs .end
        dex
        bne -
        sta mi
        stx mgc
        lsr
        lsr
        lsr
        lsr
        tax
        lda vst1,x
        sta mvc
        lda mi
        cmp mn
        bcc .c
.end    lda #0
        sta mon
        rts
.c      dec mc
        bne .u2
        rts
.u2     jmp .u
vst1    !for g, 0, 15 { !byte (g*16*89)%NAPP }
arow    !byte 0,4,2,6,0,4,2,6,1,5,3,7,1,5,3,7
amsk    !byte $cc,$cc,$33,$33,$33,$33,$cc,$cc,$cc,$cc,$33,$33,$33,$33,$cc,$cc
brow    !byte 7,6,5,4,7,3,2,6,5,1,0,4,3,2,1,0
bmsk    !byte $33,$cc,$33,$cc,$cc,$33,$cc,$33,$cc,$33,$cc,$33,$cc,$33,$cc,$33

; az ablak cellai szorva, hatosaval valtanak eg es embléma kozott
cells   lda cmode
        bne +
        rts
+       lda #6
        sta mc
.cl     lda crow
        clc
        adc #8
        cmp #19
        bcc +
        sbc #19
+       sta crow
        tax
        lda ccol
        clc
        adc #7
        cmp #20
        bcc +
        sbc #20
+       sta ccol
        tay
        lda frl,x
        sta cptr
        lda frh,x
        sta cptr+1
        lda scl,x
        sta sptr
        lda curscr
        asl
        asl
        ora sch,x
        sta sptr+1
        lda (cptr),y
        cmp #48
        bcc .no
        cmp #LATE
        bcs .no
.put    sta (sptr),y
.no     lda ccnt
        bne +
        dec ccnt+1
+       dec ccnt
        lda ccnt
        ora ccnt+1
        beq +
        dec mc
        bne .cl
        rts
+       sta cmode
        rts
frl     !for r, 0, 18 { !byte <(front+r*20) }
frh     !for r, 0, 18 { !byte >(front+r*20) }
scl     !for r, 0, 18 { !byte <($4000+WIN+r*40) }
sch     !for r, 0, 18 { !byte >($4000+WIN+r*40) }

; a kivant kocka a nem lathato kepernyore, tukrozve is
prepare lda want
        and #127
        tax
        lda fgrp,x
        tay
        lda sethi,y
        bit want
        bpl +
        ora #$80
+       sta nhi
        lda setd018,y
        sta nset
        lda curscr
        eor #1
        sta newscr
        lda frlo,x
        sta rp
        lda frhi,x
        sta rp+1
        ldy #0
-       lda rp,y
        clc
        adc #20
        sta rp+2,y
        lda rp+1,y
        adc #0
        sta rp+3,y
        iny
        iny
        cpy #36
        bne -
        rts
; a ket kepernyo ($x0xx, $x4xx) kozott a celcimek felso byte-janak 2. bitje dont
copy    lda newscr
        lsr
        lda #0
        bcc +
        lda #4
+       sta tmp
        ldx #<(18*5)
        bit want
        bmi .mir
-       lda .rn+4,x
        and #$fb
        ora tmp
        sta .rn+4,x
        txa
        sec
        sbc #5
        tax
        bcs -
        ldy #19
.rn     +rows $4000+WIN, 1
        dey
        bmi +
        jmp .rn
.mir
-       lda .rm+4,x
        and #$fb
        ora tmp
        sta .rm+4,x
        txa
        sec
        sbc #5
        tax
        bcs -
        ldx #0
        ldy #19
.rm     +rows $c000+WIN, 0
        inx
        dey
        bmi +
        jmp .rm
+       rts
colors  ; szinek: kek, a sorok piros szakasza kulon
        lda want
        and #127
        ldx #0
        stx p2+1
        sta p2                  ; red + kocka*12
        asl
        adc p2                  ; *3, legfeljebb 147
        asl
        rol p2+1
        asl
        rol p2+1
        clc
        adc #<red
        sta p2
        lda p2+1
        adc #>red
        sta p2+1
        lda #14
        ldx #19
-       !for r, 0, 5 { sta colbuf+r*20,x }
        dex
        bpl -
        ldy #0
        ldx #0                  ; sor eleje
.cr     lda (p2),y
        sta tmp
        iny
        lda (p2),y
        iny
        sty row
        sec
        sbc tmp
        beq .cn
        sta lim                 ; hossz
        bit want
        bpl +
        lda #20                 ; tukrozve: 20-veg
        sec
        sbc tmp
        sbc lim
        sta tmp
+       txa
        clc
        adc tmp
        tay
        lda #10
-       sta colbuf,y
        iny
        dec lim
        bne -
.cn     txa
        clc
        adc #20
        tax
        ldy row
        cpy #12
        bne .cr
        rts
sethi   !byte $60,$68,$70,$78,$48
setd018 !byte $08,$0a,$0c,$0e,$02

        !src "../betolto/nyers.asm"
        !src "../kozos/irq.asm"
        !if NTSC = 0 { +nyers $c0 }
; --- a kezdeti beallitas vege; a kepernyot meg a toltokep tartja, a sajat keszlet uresen indul ---------------
setup3
        ldx #192                ; a hotakaro
-       lda clean-1,x
        sta $48bf,x
        dex
        bne -
        jsr skyall
        ldx #NHAV-1             ; az ablakban kulon karakterek mutatjak a hotakarot
-       lda havt,x
        ldy #0
        sty rp+1
        asl
        rol rp+1
        asl
        rol rp+1
        asl
        rol rp+1
        sta rp
        lda rp+1
        adc #$48                ; C=0
        sta rp+1
        txa
        clc
        adc #HAV0
        sta tmp
        lsr
        lsr
        lsr
        lsr
        lsr
        ora #$48
        sta p2+1
        lda tmp
        asl
        asl
        asl
        sta p2
        ldy #7
--      lda (rp),y
        sta (p2),y
        dey
        bpl --
        dex
        bpl -
        jsr framew              ; az elso kocka pelyhei
        !if NTSC { inc ntkr }   ; so that it is shown at once
        jmp atvet2
; atvetelkor: a 10. sor az also keretben van, amely a toltokepnel zarva volt: ott meg ne jelenjen meg semmi
at_ures ldx #180
-       lda #BL
        sta x00+30+ROWS-1,x
        sta x00+30+ROWS-1+240,x
        txa
        sbx #60                 ; X = X-60
        bcs -
        ldx #224
-       lda #BL
        sta bp+ROWS+ROWS-1,x
        txa
        sbx #32
        bcs -
        rts
!if NTSC = 0 {
        !src "src/vicbe.asm"
}
        !src "../kozos/hang.asm"
        !if NTSC { +nyers $c0 }         ; its loop has to stay within one page
        !src "build/tables.asm"
        !src "build/morph.asm"
red     !bin "build/red.bin"
frames2 !bin "build/frames.bin", 380*6, 380*43
sky     !bin "build/sky.bin"
clean   !bin "build/clean.bin"
snowy   !bin "build/snowy.bin"
lowend
        !if lowend > $4000 { !error "alacsony memoria tele: ", lowend }

        * = $4000
        !src "src/setup.asm"
        !if * > $4090 { !error "setup" }
        * = $4090
        !src "src/atkot.asm"
        * = $4400
        !bin "build/ground.bin"
!pseudopc $0600 {
        !src "src/atvet.asm"
        !if * > $0700 { !error "atvet: ", * }
        !fill $0700-*, 0
}
!pseudopc $0700 {
m_bury  !bin "build/m_bury.bin"
frow    !fill 40, 0
        !if NTSC { +nt_kovetkezo }
        !if * > $0800 { !error "bury: ", * }
}
        !if * > $4800 { !error "talaj" }
        * = $4900
        !src "src/setup2.asm"
        !src "src/motor.asm"
        * = $5000
        !bin "build/sprites.bin"
        * = $6000
        !bin "build/sets.bin", 8192
        * = $8000
frames  !bin "build/frames.bin", 380*43
        * = $c800
svl     !bin "build/sway.bin"         ; az elso 24 karakter helyen: az atvezeto a $c8c0 feletti reszt felulirja
svh     = svl+64
front   !bin "build/front.bin"
skyb    !bin "build/skyb.bin"
        !if * > $d000 { !error "c800" }
