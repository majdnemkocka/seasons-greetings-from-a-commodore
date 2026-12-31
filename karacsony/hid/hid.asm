; Atvezeto a hoesesbol a faluba.  PAL C64.  ACME.   $a400-$bfff
;
; Ugyanaz a homotor fut itt (../kozos), ugyanazokkal a nulla lapos valtozokkal es pufferekkel, ezert a ho
; egyetlen kockara sem all meg. Kozben:
;   1. fekete kep (ECM+BMM), a pelyhek a $c000-s bankbol; kibontjuk a falu rajzat
;   2. a pelyhek atkoltoznek a $4000-s bank vegebe
;   3. FLD-vel alulrol felemelkedik a falu; a $d011-et a CIA2 idozito NMI-je irja 5 soronkent;
;      kozben betoltjuk a falu programjat, es kitoltjuk a masik bankot
;   4. a pelyhek helyet atadjuk a falu sajat hojanak
        !cpu 6510
HID     = 1
BL      = 85
        !src "../kozos/zp.asm"
        !src "build/lakoB.inc"
        !src "build/falu.inc"
        !src "build/hidtab_const.asm"
SEB     = 165                   ; 64. kep -> 229. sprite-mutato ($7940)
NAGY    = 60                    ; ennyi kockat varunk a falu emelkedese elott
wi       = $88                   ; a fociklus munkahelye (a motor nem hasznalja)
wj       = $89
yy      = $8a
xx      = $8b
nn      = $8c
nm      = $8d
nf      = $8e
sp      = $8f                   ; 2
dp      = $91                   ; 2
        * = HIDBE
        jmp atvesz
        !if * != HIDBE+3 { !error "belepes" }
        lda $01                 ; a nyito megszakitasa ugrik ide, A X Y mar mentve
        pha
        lda #$35
        sta $01
        lsr $d019
        jmp irq_end2

atvesz  lda #$34                ; ures sprite a 85. helyre, az I/O alatt
        sei
        sta $01
        ldx #63
        lda #0
-       sta $c000+BL*64,x
        dex
        bpl -
        lda #$35
        sta $01
        cli
        lda tick4               ; a kocka munkaja utan: eddig nem valtoznak a tablak
-       cmp tick4
        beq -
        ldx #29
-       !for s, 0, 7 {
        lda NY_p00+s*(NY_p01-NY_p00),x
        cmp #127
        bne +
        lda #BL
+       sta p00+s*(p01-p00),x
        }
        dex
        bpl -
        ldx #1
-       lda NY_yirq,x
        sta yirq,x
        lda NY_ynew,x
        sta ynew,x
        lda NY_rate2,x          ; rate2, astill
        sta rate2,x
        dex
        bpl -
        lda NY_vlev
        sta vlev
        lda NY_vtodo
        sta vtodo
        lda NY_vsy
        sta vsy
        lda #<nmi
        sta $fffa
        lda #>nmi
        sta $fffb
        jsr fel_be
        inc hand
-       lda nagyi               ; megvarjuk, hogy a mi megszakitasunk vegye at
        beq -
        ; --- a nyito mar az $e000-s bankba toltotte a falu ket csomagjat
        lda #<CSOM1
        ldx #>CSOM1
        jsr bont                ; bitmap      $4000
        lda #<CSOM2
        ldx #>CSOM2
        jsr bont                ; terkepek    $8000
        lda #$34
        sta $01
        jsr ho_be               ; pelyhek a $7940-re, a falu ho-csempei ott, ahol nem zavar, uresen
        lda #>MAPS
        ldx #>SCR_A
        ldy #8                  ; SCR_A: egyik szinparositas, SCR_B: a masik
        jsr lapok
        lda #0
        sta $7fff
        lda #$35
        sta $01
-       lda fel                 ; eleget latszott mar a felirat?
        cmp #5
        bne -
        lda #0
        sta felt
        lda #BE0
        sta felc
        inc fel                 ; minden szemcsenkent eltunik
-       lda fel
        cmp #7
        bne -
        lda #1
        sta bankke
-       lda bankke              ; a pelyhek mar az $4000-s bankbol
        cmp #3
        bne -
        lda #$35
        sta $01
        lda #<nmi_fld
        sta $fffa
        lda #>nmi_fld
        sta $fffb
        inc emel                ; indul a falu; kozben jon a programja es a masik bank
        jsr link_load_next_comp ; $0801
        lda #$34
        sta $01
        lda #$40                ; a masik bank kicsomagolasa
        ldx #$c0
        ldy #32
        jsr lapok
        lda #>(MAPS+$400)
        ldx #>(SCR_A+$8000)
        ldy #4
        jsr lapok
        lda #>(MAPS+$400)
        ldx #>(SCR_B+$8000)
        ldy #4
        jsr lapok
        ldx #0
        txa
-       !for .k, 0, 22 { sta SNOW+$8000+.k*256,x }
        inx
        bne -
        ldx #127                ; a fust sprite-ja, es egy ures
        lda #0
-       sta $5f40,x
        sta $df40,x
        dex
        bpl -
        lda #$35
        sta $01
-       lda emel                ; 2: a falu a helyen
        cmp #2
        bne -
        ; --- atadas
        jsr FALU_be0
        lda tick4
-       cmp tick4
        beq -
        lda #1                  ; ez a kocka meg elkeszult, de tobbet nem szamolunk
        sta veg
        jsr vetes
-       lda veg                 ; amig ki nem kerul a kepernyore; utana a falu felulirja a nulla lapot
        cmp #2
        bne -
        jsr FALU_be1
        jsr FALU_be2            ; az elso kocka hoja a nem lathato bankba
        inc vegj
-       lda veg
        cmp #3
        bne -
        sei
        jmp FALU_be3

bont    sta lz_src
        stx lz_src+1
        jmp link_decomp
; A lapjarol X lapjara Y lap
lapok   sta sp+1
        stx dp+1
        sty wi
        ldy #0
        sty sp
        sty dp
-       lda (sp),y
        sta (dp),y
        iny
        bne -
        inc sp+1
        inc dp+1
        dec wi
        bne -
        rts
ho_be   ldx #0
        txa
-       !for .k, 0, 16 { sta SNOW+.k*256,x }
        sta SNOW+$1140-$100,x
        inx
        bne -
-       !for .k, 0, 5 {
        lda $d000+.k*256,x
        sta $7940+.k*256,x
        }
        inx
        bne -
        lda #0                  ; $7940+21*64: az ures pehely es a fust helye
        tax
-       sta $7e80,x
        inx
        cpx #64
        bne -
        rts

; --- a kocka munkaja: a megszakitas vegen fut, beagyazva -------------------------------------
framew  lda veg
        bne .r
        dec tick4
        bpl +
        lda #3
        sta tick4
        inc tli
+       lda bankke
        cmp #1
        bne +
        lda #SEB
        sta pofs
        ldx #7
-       sta blr,x
        dex
        bpl -
        lda #2
        sta bankke
+       lda emel
        cmp #1
        bne +
        lda emi                 ; mire a falu a helyere er, a szel elhalkul
        cmp #150
        bcc +
        lda tick4
        bne +
        inc halk
        lda halk
        and #1
        bne +
        lda vol
        cmp #5
        beq +
        dec vol
+       jsr run
        jsr flakes
        jsr felirat
        !if NTSC {
        inc ready
        } else {
        lda #1
        sta ready
        }
.r
dust    rts

; --- kepvaltas a kep alatt -------------------------------------------------------------------
irq_end +enter
irq_end2 lda veg
        cmp #2
        bne +
        lda vegj
        beq .mar                ; a falu meg nem keszult el: ugyanez a kep marad
        inc veg                 ; a falu veszi at a kepernyot
        lda #0
        sta $d01a
        sta work
        lda ysc
        ora #$18
        sta $d011
        jmp out
+
.nem    lda nagyi
        bne +
        jsr elso
+
.mar    lda kepvan              ; ket szinparositas kepenkent valtakozva
        beq +
        lda $d018
        eor #$10
        sta $d018
+       jsr fldind
        lda veg
        cmp #2
        beq .csak
        !if NTSC { jsr nt_lep } else { lda ready }
        beq .kes
        !if NTSC {
        +nt_atvesz
        } else {
        lda rbuf
        eor #ROWS
        sta rbuf
        lda ynew
        sta yirq
        lda ynew+1
        sta yirq+1
        lda #0
        sta ready
        }
        lda bankke
        cmp #2
        bne +
        inc bankke
        lda #$80
        sta $d018
        lda #2
        sta $dd00
        lda #$63
        jsr mutatok
        lda #$63                ; az embléma eltunt: fekete kepmod, minden pehely elol
        sta ysc
        lda #$7b
        sta $d011
        lda #0
        sta $d01b
        lda #$08
        sta $d016
        jmp +
.kes    inc lag
        bne +
        inc lag+1
+
        jsr evinit
        lda veg
        beq +
        !if NTSC {
        lda ready               ; the last frame is still waiting for its turn
        bne ++
        }
        inc veg                 ; 2: innentol nincs tobb kocka
        lda #0
        sta $d404
        sta $d412
        lda #$5c                ; hosszan cseng le a falu zeneje alatt
        sta $d40d
        lda #$80
        sta $d40b
        beq ++
.csak   lda rbuf                ; ez mar a falu valtozoja
        pha
        lda srb
        sta rbuf
        jsr evinit
        pla
        sta rbuf
        jmp ++
+       !if NTSC {
        lda ntt
        beq +
        jsr sound
+       lda ready
        cmp #VARO
        bcs .utem
        } else {
        jsr sound
        }
        lda busy
        bne .utem
        inc work
        bne .utem
++
-       bit $d011               ; az elso sorok utemezese csak a 0. sortol ervenyes
        bmi -
.utem
        lda #218
        sta blim
        lda evg
        bne +
        jmp sch0
+       jmp sch1

elso    inc nagyi
        lda #$80                ; a visszhang kapuja nyitva maradt: enelkul a szel nem indulna el a 2. szolamon
        sta $d40b
        lda #0
        sta $dd00
        lda #$02
        sta $d018
        lda #$c3
; A lapjara, es +4 lapra irjak a mutatokat
mutatok ldx #0
-       ldy mofs,x
        sta pp0+5,y
        sta pp1+5,y
        clc
        adc #4
        sta pp0+8,y
        sta pp1+8,y
        sec
        sbc #4
        inx
        cpx #4
        bne -
        rts
mofs    !byte 0,9,18,27

; --- FLD ---------------------------------------------------------------------------------------
; Amig a vart sorhoz nem er a sugar, a $d011 also harom bitje mindig az elozo soret mutatja.
fldind  lda emel
        cmp #1
        beq +
        lda ysc                 ; $d011 a kovetkezo kep elejere
        ora #$18
        sta $d011
        rts
+       ldx emi
        lda emtab,x
        sta fld
        !if NTSC {
        ldy ntt                 ; 50 steps a second
        beq .fk
        }
        cmp #51
        bne .emi
        dec takk                ; a helyen van: az also takaras 3 kockankent egy sorral lejjebb nyilik
        bne +
        lda #3
        sta takk
        inc tak
        lda tak
        cmp #248                ; itt mar nem varhat az NMI: elkesne a kovetkezo pehely-megszakitas, es egy kocka kimaradna
        beq .kesz
+       dec emi
.emi    inc emi
.fk     lda #1
        sta kepvan
        lda #$27                ; amig az elso NMI meg nem jon
        sta ysc
        ora #$18
        sta $d011
        !if NTSC { SOR45 = (45-KEPVEG-1)*65 : OTSOR = 5*65-1 } else { SOR45 = 3780 : OTSOR = 314 }
        lda #<SOR45              ; 297. sor + 60 -> 45. sor
        sta $dd04
        lda #>SOR45
        sta $dd05
        lda #$81
        sta $dd0d
        lda #$11
        sta $dd0e
        lda #<OTSOR
        sta $dd04
        lda #>OTSOR
        sta $dd05
        rts
.kesz   inc emel
        lda #$23
        sta ysc
        ora #$18
        sta $d011
        rts
nmi_fld pha
        lda $01                 ; a masik bank irasa kozben az I/O ki van kapcsolva
        pha
        lda #$35
        sta $01
        lda $dd0d
        lda $d012
        clc
        adc #7                  ; sor+7 >= F?
        bcs .ut
        cmp fld
        bcs .ut
        adc #8-16               ; C=0: sor-1
        and #7
        ora #$38
        sta $d011
        pla
        sta $01
        pla
        rti
.ut     lda fld
        and #7
        ora #$20
        sta ysc
        ora #$18
        sta $d011
        lda #0
        sta $dd0e
; Az FLD miatt a kep also szele 8 soronkent ugralna (az utolso karaktersor teljes magassagaban latszik).
; Ezert a tak. sor vegetol az ervenytelen ECM+BMM mod fekete savja takar: a falu keppontsoronkent bukkan elo, a pelyhek elotte esnek.
        txa
        pha
        lda #242
        sec
        sbc $d012
        bcc .tak                ; mar ott vagyunk
        beq .tak
        tax                     ; X sor mulva NMI: 64X - X ciklus
        stx .n+1
        lsr
        lsr
        sta .h+1
        txa
        lsr
        ror
        ror
        and #$c0
        !if NTSC {              ; 64X + X
        clc
.n      adc #0
        sta $dd04
.h      lda #0
        adc #0
        } else {
        sec
.n      sbc #0
        sta $dd04
.h      lda #0
        sbc #0
        }
        sta $dd05
        lda #<nmi_tak
        sta $fffa
        lda #>nmi_tak
        sta $fffb
        lda #$19
        sta $dd0e
        bne .ntv
nmi_tak pha
        lda $01
        pha
        lda #$35
        sta $01
        lda $dd0d
        txa
        pha
        lda #<nmi_fld
        sta $fffa
        lda #>nmi_fld
        sta $fffb
.tak    lda ysc
        ora #$40
        sta ysc
        ldx tak
        cpx #248                ; a 248. sortol a keret mar nyitva
        bcs +
        ora #$08
+       ora #$10
        tax
        lda tak                 ; a kovetkezo sor legelejen irunk
-       cmp $d012
        bcs -
.ir     stx $d011
.ntv    pla
        tax
        pla
        sta $01
        pla
nmi     rti

; --- a falu pelyhei onnan indulnak, ahol a mieink epp jarnak ------------------------------------
; meret szerint: nagy -> kozeli, kicsi -> tavoli (ha a hazteto folott van), a tobbi kozepso
vetes   !if NTSC { lda wbuf } else {
        lda rbuf                ; a mar kesz, de meg nem lathato puffer
        eor #ROWS
        }
        sta srbuf
        sta srb
        lda #0
        sta nn
        sta nm
        sta nf
        lda #<(YTOP-15)
        ldx #0
        jsr .csop
        ldx #1
.csop   stx wj                   ; 0 kozeli, 1 tavoli csoport
        lda ynew,x
        clc
        adc #YTOP-15
        sta yy
        lda srbuf
        sta wi                   ; a sor a pufferben
        lda #ROWS-1
        sta sorh
.sor    ldx wj
        lda wi
        ldy #0
        cpx #0
        beq +
        ora #$80
+       tax                     ; bx+sor, illetve bx+$80+sor
.pe     lda bp,x
        cmp #64+21+SEB
        bne *+5
        jmp .no
        lda bx,x                ; X/2 a 9. bittel
        sta xx
        txa
        tay
        pha
        and #31
        tax
        lda bmsb,x
        ldx sorp
        and pbit,x
        cmp #1
        lda xx
        ror
        sec
        sbc #6                  ; (x + 12 - 24) / 2
        bcc .nop
        cmp #150
        bcs .nop
        sta xx
        lda bp,y                ; Y: ugyanaz, mint X volt
        sec
        sbc #64+SEB
        ldy #0
-       cmp #7
        bcc +
        sbc #7
        iny
        bne -
+       asl                     ; a pont a kepen belul 2*A sorral van lejjebb; Y: meret
        adc yy
        sta py
        lda #0
        rol
        sta pyh
        jsr ultet
.nop    pla
        tax
.no     inc sorp
        txa
        clc
        adc #32
        tax
        lda sorp
        and #3
        beq *+5
        jmp .pe
        ldx wj
        lda pkezd,x
        sta sorp
        inc wi
        lda yy
        clc
        adc #PITCH
        bcs +
        sta yy
        dec sorh
        bmi +
        jmp .sor
+       lda #4
        sta sorp
        rts
sorp    !byte 0                 ; sprite sorszama
sorh    !byte 0
srbuf   !byte 0
srb     !byte 0
pkezd   !byte 0,4
pbit    !byte 1,2,4,8,16,32,64,128

ultet   cpy #2
        beq .koz
        lda pyh
        bne .r2
        tya
        bne .kp
        ldy py                  ; kicsi: ha a hazteto folott van
        lda xx
        sec
        sbc sway_far,y
        bcc .kp
        tax
        lda skyline+1,x
        cmp py
        bcc .kp
        beq .kp
        sta tmpl
        ldy nf
        cpy #NFAR
        bcs .kp
        inc nf
        txa
        ldx fhely,y
        sta f_x,x
        lda tmpl
        sta f_lim,x
        lda py
        sta f_y,x
        tya                     ; a negyed vege
        and #3
        tay
        txa
        clc
        adc #3
        sta fg_end,y
.r2     rts
.koz    !if NTSC {
        lda pyh
        bne .r2
        }
        ldx nn
        cpx #NNEAR
        bcs .r2
        inc nn
        lda hatos,x
        tax
        stx n_tol
        ldy py
        dec xx                  ; ez a kep egy (kettos) kepponttal balrabb kezdodik
        lda xx
        sec
        sbc sway_near,y
        bcs +
        lda #0
+       sta n_x,x
        tya
        sta n_y,x
        lda pyh
        sta n_yh,x
        lda xx                  ; 1 vagy 2 keppont/kocka: itt 1,45 volt
        and #1
        clc
        adc #1
        sta n_spd,x
        rts
.kp     ldy py
        cpy #222
        bcs .r2
        ldx nm
        cpx #NMID
        bcs .r2
        inc nm
        lda hatos,x
        tax
        stx m_tol
        lda xx
        sec
        sbc sway_mid,y
        bcs +
        lda #0
+       sta m_x,x
        tya
        sta m_y,x
        lda xx                  ; valahol az utcan er foldet
        and #31
        clc
        adc #196
        cpy #196
        bcc +
        lda #227
+       sta m_lim,x
        rts
py      !byte 0
pyh     !byte 0
tmpl    !byte 0
hatos   !for k, 0, 10 { !byte k*6 }
fhely   !for k, 0, FGRP-1 { !for g, 0, 3 { !byte g*(FGRP*3+1)+k*3 } }   ; a negyedek felvaltva

vegj    !byte 0                 ; 1: a falu elso kockaja kesz
veg     !byte 0                 ; 1 az utolso kocka kesz, 2 mar az latszik, 3 kepvege: jon a falu
nagyi   !byte 0                 ; 1: atvettuk a megszakitasokat
bankke  !byte 0                 ; 1 kerjuk a bankvaltast, 2 kesz a puffer, 3 megtortent
emel    !byte 0                 ; 1 emelkedik, 2 a helyen
emi     !byte 0
fld     !byte 0
kepvan  !byte 0
halk    !byte 0
tak     !byte 246                ; az utolso latszo sor az emelkedes alatt
takk    !byte 3
ysc     !byte $03               ; $d011: 0-2. bit es a kepmod
pofs    !byte 0
dens    !byte 2,4               ; pehely soronkent
ritk    !byte 1,1,1,1,0,1,1,1,0,1, 3,2,3,2,2,3,2,3,1,3   ; ugyanez az emelkedes alatt, soronkent mas
        !src "felirat.asm"
        !src "../kozos/hull.asm"
        !src "../kozos/pehely.asm"
        !src "../kozos/irq.asm"
        !src "../kozos/hang.asm"
        !if NTSC { +nt_kovetkezo }
        !src "build/hidtab.asm"
        !if * > $c000 { !error "atvezeto: ", * }
