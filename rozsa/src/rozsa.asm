; Karacsonyi demo, rozsaablak jelenet. PAL C64. Belepes: $0810 (I=1), fekete keppel. Kilepes: feher kep, jmp $0810.
; Elv: a kep allo bitterkep; 245 uvegtabla szine valos idoben szamolodik, a cellak szineit egy menet kozben generalt kod irja.
        !cpu 6510
        !src "build/kapcsolok.inc"
        !src "build/lakoB.inc"
KEP     = $4400                 ; kepernyo (cellaszinek), a sprite-mutatokkal
SPR     = $4800
BM      = $6000
; tablak adatai laponkent
X1      = $8000                 ; +$300: a kovetkezo program puffere
X2      = $8100
X3      = $8200
ER      = $8600                 ; pillanatnyi fenyero
ET      = $8700                 ; cel
CH      = $8800                 ; szin a felso / also felbajtban
CL      = $8900
HUE     = $8a00
SYM     = $8b00
HF      = $8c00                 ; 4 hullamforma x 2 lap
HK      = $9400                 ; szinkerek, 2 lap
KOD     = $9600                 ; generalt kod
KULCS   = $e000                 ; kifeheredes sorrendje, 4 lap
; nulla lap
p1      = $02
p2      = $04
p3      = $06
p4      = $08
t1      = $0a
t2      = $0b
t3      = $0c
t4      = $0d
jel     = $0e
kih     = $0f                   ; kihagyott kockak
ido     = $10                   ; 16 bit, a zene kezdetetol
faz     = $12
ph1     = $13                   ; 8.8 fazisok
ph2     = $15
ph3     = $17
ve1     = $19                   ; sebessegek
ve2     = $1b
ve3     = $1d
pr      = $1f                   ; kovetkezo program
ek      = $20                   ; elokeszites: kovetkezo tabla, 0 = kesz
puf     = $21                   ; aktiv puffer 0/3
kal     = $22
hsz     = $23                   ; uj dallamhang (a megszakitas allitja)
hk      = $24                   ; hany hang volt
gyi     = $25                   ; kovetkezo kigyulladas
gya     = $26
vill    = $27                   ; uteshez kotott fenylokes
fh      = $28                   ; kifeheredes lepese
fhk     = $29                   ; reszlepes
ri      = $2a
viz     = $2b                   ; vizhullam
zmegy   = $2c
n1      = $2d
m1      = $2e
nrad    = $2f
esz     = $5b
mk      = $5c
mz      = $5d
rvi     = $5e                   ; 10 ertek
lst     = $68
sr      = $69
os      = $6a
vegso   = $6b
s3      = $6c
utb     = $6d
!if NTSC {
IVEC    = $6e                   ; the raster handler of the moment; $fffe points to nt_irq
hatod   = $70
ZSEI    = 1
} else { IVEC = $fffe }
        !src "src/zene_nl.asm"

* = $0810
        !zone be
be      ldx #$ff
        txs
        inx
        stx $d020
        stx $d021
        ldx #$7f
        lda #0
-       sta $02,x               ; a nulla lap: ami a mienk
        dex
        bpl -
        jsr atvesz
        jsr zugas               ; orgonapont a harang utan, amig tolt
        !if NTSC {
        lda #6
        sta hatod
        }
        lda #<irq0
        sta $fffe
        lda #>irq0
        sta $ffff
        lda #251
        sta $d012
        lda #1
        sta $d01a
        sta $d019
        cli
        !if LASSU {
        ldx #250
--      lda ido
-       cmp ido
        beq -
        dex
        bne --
        }
        !if LEMEZ { jsr link_load_next_comp }
        jsr elo
        jsr vk
        sei
        lda #0
        sta zmegy
        sta ido
        sta ido+1
        jsr music_init
        lda #15
        sta hangero
        lda #1
        sta zmegy
        lda #RIP
        sta ri
        lda #<irq
        sta IVEC
        lda #>irq
        sta IVEC+1
        !if NTSC { jsr nt_ora }
        lda #2
        sta $dd00
        lda #$18                ; kepernyo $4400, bitterkep $6000
        sta $d018
        sta $d016
        sta esz                 ; az elso megszakitas ezt irja a $d016-ba (0 volt: egy kockara szetesett kep)
        lda #$3b
        sta $d011
        cli
        jmp fo
; a varos pelyhei esnek tovabb a sotetben: ugyanaz a hely es kep, csak az 1. bankban; lassulva a feny porszemeive valnak
atvesz  lda #0
        tax
-       sta SPR,x
        inx
        bne -
        lda #48                 ; 0: pont, 1: kereszt, 2: apro
        sta SPR+4
        sta SPR+7
        lda #16
        sta SPR+64+4
        sta SPR+64+10
        sta SPR+128+4
        lda #56
        sta SPR+64+7
        ldx #7
-       lda .kp,x
        sta KEP+$3f8,x
        txa
        asl
        tay
        lda $d000,y             ; a lengest innen, nullarol kezdjuk
        sta px,x
        lda $d001,y
        sta pyh,x
        lsr
        lsr
        eor #$ff
        adc #0
        and #31
        sta pf,x
        dex
        bpl -
        lda #2
        sta $dd00
        lda #$10
        sta $d018
        rts
.kp     !byte SPM+1, SPM, SPM+1, SPM+2, SPM, SPM+1, SPM+2, SPM
SPM     = (SPR-$4000)/64
; az ablakkeretek a zene elott, sotetben, alulrol felfele rajzolodnak ki: 3 kockankent egy sor
kerajz  lda krs
        beq .v
        dec krs
        cmp #75
        bne +
        lda #$18                ; bitterkep: meg minden cella fekete
        sta $d018
        sta $d016
        lda #$3b
        sta $d011
.v      rts
+       dec .o
        bne .v
        lda #3
        sta .o
        ldx #39
.l
.a      lda cta+960,x
        cmp #KO_T
        bne +
.ka     lda KEP+960,x
        ora #$b0
.kb     sta KEP+960,x
+
.b      lda ctb+960,x
        cmp #KO_T
        bne +
.kc     lda KEP+960,x
        ora #$0b
.kd     sta KEP+960,x
+
.c      lda ctc+960,x
        cmp #KO_T
        bne +
        lda #11
.ke     sta $d800+960,x
+       dex
        bpl .l
        !for i, 0, 7 {
        !set .m = (i=0)*.a+(i=1)*.b+(i=2)*.c+(i=3)*.ka+(i=4)*.kb+(i=5)*.kc+(i=6)*.kd+(i=7)*.ke
        lda .m+1
        sec
        sbc #40
        sta .m+1
        bcs *+5
        dec .m+2
        }
        rts
krs     !byte 0
.o      !byte 1
vk      lda ido
-       cmp ido
        beq -
        rts
zugas   ldx #$18
-       lda .z,x
        sta $d400,x
        dex
        bpl -
        rts
        !if NTSC {
.z      !byte $af,$05,0,8,$21,$db,$6c, $b8,$05,0,4,$41,$db,$5c, 0,0,0,0,0,0,0, 0,$08,$43,$1f
        } else {
.z      !byte $e6,$05,0,8,$21,$db,$6c, $f0,$05,0,4,$41,$db,$5c, 0,0,0,0,0,0,0, 0,$08,$43,$1f
        }
irq0    pha                     ; betoltes alatt: a pelyhek es az ido
        !if NTSC {              ; every sixth frame stands still: 50 steps a second
        jsr nt_6
        bcs +
        }
        txa
        pha
        tya
        pha
        jsr porszem
        jsr kerajz
        pla
        tay
        pla
        tax
        inc ido
        lda ido
        lsr
        lsr
        cmp #$18
        bcs +
        sta $d416
+       lda #1
        sta $d019
        pla
        rti

; ---------- elokeszites a sotetben
        !zone elo
elo     ldx #0
        txa
-       sta CH,x
        sta CL,x
        sta ER,x
        !for i, 0, 3 {
        sta KEP+(i&1)*256+(i>>1)*488,x  ; a sprite-mutatok maradnak
        sta $d800+i*256,x
        }
        inx
        bne -
        lda #75                 ; a megszakitas elkezdheti kirajzolni az ablakkereteket
        sta krs
        ldx #0
-       cpx #NT
        bcs +
        lda hue0,x
        sta HUE,x
        lda etc,x
        sta ET,x
+       lda ang,x               ; negyedenkent tukrozott szog
        asl
        asl
        bpl *+4
        eor #$ff
        asl
        sta SYM,x
        lda #24
        sta HF,x
        sta HF+256,x
        lda hu_lagy,x
        sta HF+512,x
        sta HF+768,x
        lda hu_szin,x
        sta HF+1024,x
        sta HF+1280,x
        lda hu_sug,x
        sta HF+1536,x
        sta HF+1792,x
        txa
        lsr
        lsr
        lsr
        lsr
        tay
        lda kgy,y
        sta HK,x
        sta HK+256,x
        inx
        beq *+5
        jmp -
        lda ET+KO_T             ; a ko mar latszik, amikor a zene indul
        sta ER+KO_T
        jsr pr_most             ; az elso program azonnal
        jsr kulcs
; --- a cellak rajzolo kodja: 6 lista
        lda #<KOD
        sta p1
        lda #>KOD
        sta p1+1
        lda #0
        sta lst
.lista  lda lst
        asl
        tax
        lda p1
        sta lcim,x
        lda p1+1
        sta lcim+1,x
        lda #0
        sta sr
        sta os
        lda #<cta
        sta p2
        sta p3
        sta p4
        lda #>cta
        sta p2+1
        lda #0                  ; p4: cellaszam
        sta p4
        sta p4+1
.cella  lda sr                  ; melyik listaba valo
        cmp #20
        bcs .negy
        lda os
        cmp #10
        bcc .negy
        cmp #30
        bcs .negy
        eor sr
        and #1
        bpl .hov
.negy   lda sr
        asl
        adc os
        and #3
        clc
        adc #2
.hov    cmp lst
        beq *+5
        jmp .kov
        ldx #0                  ; a harom tabla
        lda p4
        clc
        adc #<ctc
        sta p3
        lda p4+1
        adc #>ctc
        sta p3+1
        ldy #0
        lda (p3),y
        beq .nc
        jsr .olv
        lda #$8d                ; sta $d800+i
        jsr .ir
        lda p4
        jsr .ir
        lda p4+1
        clc
        adc #$d8
        jsr .ir
.nc     lda p4
        clc
        adc #<cta
        sta p3
        lda p4+1
        adc #>cta
        sta p3+1
        ldy #0
        lda (p3),y
        bne *+5
        jmp .kov
        sta t1
        lda p4
        clc
        adc #<ctb
        sta p3
        lda p4+1
        adc #>ctb
        sta p3+1
        lda (p3),y
        sta t2
        lda sr
        cmp #20
        bcs .pad
        lda #$ad                ; lda CH+a
        jsr .ir
        lda t1
        jsr .ir
        lda #>CH
        jsr .ir
        lda t2
        beq .tar
        lda #$0d                ; ora CL+b
        jsr .ir
        lda t2
        jsr .ir
        lda #>CL
        jsr .ir
        jmp .tar
.pad    lda #$ac                ; ldy CL+a / lda sdh,y
        jsr .ir
        lda t1
        jsr .ir
        lda #>CL
        jsr .ir
        lda #$b9
        jsr .ir
        lda #<sdh
        jsr .ir
        lda #>sdh
        jsr .ir
        lda t2
        beq .tar
        lda #$ac
        jsr .ir
        lda t2
        jsr .ir
        lda #>CL
        jsr .ir
        lda #$19                ; ora sdl,y
        jsr .ir
        lda #<sdl
        jsr .ir
        lda #>sdl
        jsr .ir
.tar    lda #$8d
        jsr .ir
        lda p4
        jsr .ir
        lda p4+1
        clc
        adc #>KEP
        jsr .ir
.kov    inc p4
        bne *+4
        inc p4+1
        inc os
        lda os
        cmp #40
        bne +
        lda #0
        sta os
        inc sr
        lda sr
        cmp #25
        beq .lveg
+       jmp .cella
.lveg   lda #$60
        jsr .ir
        inc lst
        lda lst
        cmp #6
        beq *+5
        jmp .lista
        rts
.olv    sta t1                  ; c betoltese
        lda sr
        cmp #20
        bcs +
        lda #$ad
        jsr .ir
        lda t1
        jsr .ir
        lda #>CL
        jmp .ir
+       lda #$ac
        jsr .ir
        lda t1
        jsr .ir
        lda #>CL
        jsr .ir
        lda #$b9
        jsr .ir
        lda #<sdl
        jsr .ir
        lda #>sdl
.ir     ldy #0
        sta (p1),y
        inc p1
        bne *+4
        inc p1+1
        rts
        !align 15, 0
lcim    !fill 12, 0
; a kifeheredes sorrendje: tavolsag a rozsa kozepetol + szoras
kulcs   lda #<KULCS
        sta p1
        lda #>KULCS
        sta p1+1
        lda #0
        sta sr
        lda #$5a
        sta t3
.k1     lda sr
        sec
        sbc #10
        bcs *+6
        eor #$ff
        adc #1
        sta t1
        ldy #0
.k2     tya
        sec
        sbc #20
        bcs *+6
        eor #$ff
        adc #1
        cmp t1
        bcs +
        lsr
        adc t1
        bne ++
+       sta t2
        lda t1
        lsr
        adc t2
++      sta t2
        lda t3                  ; veletlen
        asl
        bcc *+4
        eor #$1d
        sta t3
        and #7
        clc
        adc t2
        adc #1
        sta (p1),y
        iny
        cpy #40
        bne .k2
        lda p1
        clc
        adc #40
        sta p1
        bcc *+4
        inc p1+1
        inc sr
        lda sr
        cmp #25
        bne .k1
        rts

; ===================== fociklus =====================
        !zone fo
fo      lda jel
        beq fo
        cmp #2
        bcc +
        inc kih
+
        !if NTSC { dec jel } else {
        lda #0
        sta jel
        }
        lda fh
        beq +
        jmp feherit
+       jsr fazisok
        jsr hang
        jsr gyujt
        jsr ero
        jsr elok
        inc faz
        lda faz
        lsr
        bcs .b
        ldx #G_A
        lda #0
        jsr uveg
        ldx #G_B
        lda #G_A
        jsr tabla
        jsr .l0
        jmp .q
.l0     jmp (lcim)
.l1     jmp (lcim+2)
.b      ldx #G_D
        lda #G_C
        jsr uveg
        ldx #G_C
        lda #G_B
        jsr tabla
        jsr .l1
.q      lda faz                 ; fal, oldalablak, padlo: negyedenkent
        and #3
        tay
        ldx negy+1,y
        lda negy,y
        jsr tabla
        lda faz
        and #3
        asl
        adc #<(lcim+4)
        sta .qj+1
        lda #>(lcim+4)
        adc #0
        sta .qj+2
        jsr .qj
        !if MERES {
        lda $d011
        asl
        lda $d012
        ror
        sec
        sbc #125
        bcs +
        adc #156
+       sta $0711
        }
        lda beat                ; a zaras: a cellak kifeherednek
        cmp #FEHERUT
        bcc +
        inc fh
+       jmp fo
.qj     jmp ($1234)

; --- tablak szine: A < x <= X. A muveletek operandusait a fazisok irja.
        !zone szin
tabla   sta .v+1
.c      ldy X1,x
        clc
.s1     lda HF,y
.x2     ldy X2,x
.s2     adc HF,y
        adc ER,x
.g      adc #0
        tay
        lda lev,y
        ora HUE,x
        tay
        lda palh,y
        sta CH,x
        lda pall,y
        sta CL,x
        dex
.v      cpx #0                  ; a cpx a carryt is allitja
        bne .c
        rts
ta_x1   = .c
ta_x2   = .x2
ta_s1   = .s1
ta_s2   = .s2
ta_g    = .g
        !zone kszin
uveg    ldy kal
        beq tabla
        sta .v+1
.c      ldy X1,x
        clc
.s1     lda HF,y
.x2     ldy X2,x
.s2     adc HF,y
        adc ER,x
.g      adc #0
        tay
        lda lev,y
.x3     ldy X3,x
.s3     ora HK,y
        tay
        lda palh,y
        sta CH,x
        lda pall,y
        sta CL,x
        dex
.v      cpx #0
        bne .c
        rts
uv_x1   = .c
uv_x2   = .x2
uv_x3   = .x3
uv_s1   = .s1
uv_s2   = .s2
uv_s3   = .s3
uv_g    = .g

; --- fazisok, programvaltas
        !zone faz
fazisok clc
        lda ph1
        adc ve1
        sta ph1
        lda ph1+1
        adc ve1+1
        sta ph1+1
        sta ta_s1+1
        sta uv_s1+1
        clc
        lda ph2
        adc ve2
        sta ph2
        lda ph2+1
        adc ve2+1
        sta ph2+1
        sta ta_s2+1
        sta uv_s2+1
        clc
        lda ph3
        adc ve3
        sta ph3
        lda ph3+1
        adc ve3+1
        sta ph3+1
        sta uv_s3+1
        lda duck                ; a labdobra az egesz ablak felfenylik
        lsr
        lsr
        cmp #9
        bcc *+4
        lda #9
        sta ta_g+1
        sta uv_g+1
; programvaltas: 5 utessel elobb indul az elokeszites
        ldy pr
        lda beat
        clc
        adc #5
        cmp prut,y
        bcc .ki
        lda beat
        cmp prut,y
        bcs .valt
        lda ek
        bne .ki
        lda utb
        cmp pr
        beq .ki                 ; mar kesz
        lda pr
        sta utb
        lda #NT-1
        sta ek
.ki     rts
.valt   lda ek                  ; (sosem fordul elo, de ne valtson felkesz pufferre)
        bne .ki
pr_ki   lda puf
        eor #3
        sta puf
        ora #>X1
        sta ta_x1+2
        sta uv_x1+2
        clc
        adc #1
        sta ta_x2+2
        sta uv_x2+2
        adc #1
        sta uv_x3+2
        lda pr                  ; a sor 16 bajt
        asl
        asl
        asl
        asl
        tax
        lda prog+2,x
        sta ta_s1+2
        sta uv_s1+2
        lda prog+3,x
        sta ve1
        lda prog+4,x
        sta ve1+1
        lda prog+7,x
        sta ta_s2+2
        sta uv_s2+2
        lda prog+8,x
        sta ve2
        lda prog+9,x
        sta ve2+1
        lda prog+13,x
        sta ve3
        lda prog+14,x
        sta ve3+1
        lda prog+15,x
        sta kal
        beq *+4
        lda #>HK
        lda #>HK
        sta uv_s3+2
        inc pr
        rts
; az elso program: vegig, a sotetben
pr_most lda #NT-1
        sta ek
-       jsr elok
        lda ek
        bne -
        jmp pr_ki

; --- a kovetkezo program fazistablai, kockankent 3 tabla. X = szog*n + tavolsag*m (+ tukrozott szog*s); m 7. bitje: befele
        !zone elok
elok    lda ek
        bne +
        rts
+       lda #3
        sta t4
        lda puf
        eor #3
        ora #>X1
        sta .a1+2
        clc
        adc #1
        sta .a2+2
        adc #1
        sta .a3+2
        lda pr
        asl
        asl
        asl
        asl
        sta t3
.cik    ldx ek
        ldy t3
        lda prog,y
        sta n1
        lda prog+1,y
        sta m1
        lda #0
        sta s3
        jsr .sz
.a1     sta X1,x
        ldy t3
        lda prog+5,y
        sta n1
        lda prog+6,y
        sta m1
        jsr .sz
.a2     sta X2,x
        ldy t3
        lda prog+10,y
        sta n1
        lda prog+11,y
        sta m1
        lda prog+12,y
        sta s3
        jsr .sz
.a3     sta X3,x
        dec ek
        beq +
        dec t4
        bne .cik
+       rts
.sz     lda #0
        ldy n1
        beq +
        clc
-       adc ang,x
        clc
        dey
        bne -
+       ldy s3
        beq +
        clc
-       adc SYM,x
        clc
        dey
        bne -
+       sta t1
        lda rad,x
        sta nrad
        lda m1
        bpl +
        lda nrad
        eor #$ff
        sta nrad
        lda m1
        and #$7f
+       tay
        beq ++
        lda t1
        clc
-       adc nrad
        clc
        dey
        bne -
        rts
++      lda t1
        rts

; --- a dallam hangjaira korbefuto villanas a rozettakon
        !zone hang
hang    lda hsz
        beq .ki
        lda #0
        sta hsz
        lda beat
        cmp #41
        bcc .angy
        inc hk
        lda hk
        and #15
        tay
        jsr .egy
        tya
        eor #8
        tay
.egy    lda #150
        ldx ro_gy,y
        sta ER,x
        ldx ro_ma,y
        sta ER,x
        ldx ro_cs,y
        sta ER,x
        ldx ro_he,y
        sta ER,x
.ki     rts
.angy   cmp #38                 ; versszakban csak az angyal, ha mar eg
        bcc .ki
        ldy #N_SZL-1
-       ldx szl,y
        lda ER,x
        beq +
        lda #120
        sta ER,x
+       dey
        bpl -
        rts

; --- a tablak sorban kigyulladnak
        !zone gyujt
gyujt   lda beat
        cmp #2
        bcc .ki
        ldy gyi
        cpy #NT-1
        bcs .ki
        ldx #42                 ; oldalablakok: 0,17 tabla/kocka
        cpy #N_O1
        bcc +
        cmp #9
        bcc .ki
        ldx #90                 ; rozsa: 0,35
        cpy #N_O2
        bcc +
        cmp #36
        bcc .ki
        ldx #52                 ; angyal
+       txa
        clc
        adc gya
        sta gya
        bcc .ki
        inc gyi
        tya                     ; a ko mar eg
        beq .ki
        ldx gyujt_t,y
        lda hue0,x
        cmp #8                  ; a fal lassan melegszik, az uveg felvillan
        lda #1
        bcs *+4
        lda #150
        pha
        lda hue0,x
        cmp #9
        bcc +
        pla
        lda #150
        pha
+       pla
        sta ER,x
.ki     rts

; --- fenyero a celja fele, kockankent a tablak negyede
        !zone ero
ero     lda faz
        and #3
        tax
        lda .ho,x
        sta .v+1
        lda .in,x
        tax
.c      lda ER,x
        beq .k
        cmp ET,x
        beq .k
        bcc .f
        sbc #7
        cmp ET,x
        bcs .t
        lda ET,x
        bcc .t
.f      adc #3
.t      sta ER,x
.k      dex
.v      cpx #0
        bne .c
        lda beat                ; zaras: minden tabla feheren izzik
        cmp #112
        bcc +
        lda vegso
        bne +
        inc vegso
        ldx #NT-1
        lda #165
-       sta ET,x
        dex
        bne -
+       rts
.in     !byte 62,124,186,NT-1
.ho     !byte 0,62,124,186

; ===================== kifeheredes: kifele terjedo, szort front. Elobb az olom foszlik, aztan minden feher =====================
        !zone feher
!macro pontok .a, .b, .c, .d {  ; 8 sor kiteritve, hogy a front egy kockat se alljon
        ldy #7
        !for i, 1, 2 {
        +pont1 .d
        +pont1 .c
        +pont1 .b
        +pont1 .a
        }
}
!macro pont1 .m {
        lda (p2),y
        ora #.m
        sta (p2),y
        dey
}
feherit lda fhk                 ; 4 kocka = egy lepes, kockankent 250 cella
        and #3
        tax
        lda .lo,x
        sta p1
        clc
        lda .hi,x
        adc #>KULCS
        sta p1+1
        lda .lo,x               ; bitterkep = cella * 8
        sta p2
        lda .hi,x
        asl p2
        rol
        asl p2
        rol
        asl p2
        rol
        adc #>BM
        sta .cf+1
        lda p2
        sta .ca+1
        lda .lo,x
        sta p3
        sta p4
        lda .hi,x
        clc
        adc #>KEP
        sta p3+1
        lda .hi,x
        adc #$d8
        sta p4+1
        ldy #0
        beq .c
.k      iny
        cpy #250
        bne .c
        jmp .kesz
.kx     jmp .ketto
.c      lda (p1),y
        cmp fh
        beq .kx
        sec
        sbc fh
        cmp #7                  ; a cellak nagy resze itt kiesik: gyors ut
        bcs .k
        cmp #3
        beq .m2
        cmp #6
        bne .k
        jsr .cim
        lda #15                 ; 1. szakasz: ritka fenypontok az olmon es a kovon, 2. szakasz: surun
        sta (p4),y
        sty t1
        +pontok $c0,$0c,$30,$03
        ldy t1
        jmp .k
.m2     jsr .cim
        lda #1
        sta (p4),y
        sty t1
        +pontok $f3,$3f,$cf,$fc
        ldy t1
        jmp .k
.kesz                           ; a keretet kozben a megszakitas nyitja szet (irqt, irqk)
        inc fhk
        lda fhk
        and #3
        bne +
        inc fh
        lda fh
        cmp #37                ; a legnagyobb kulcs 35
        bcs veg
+
        !if MERES {
        lda #0
        sta $0711
        }
        jmp fo
.ketto  jsr .cim
        lda #$11
        sta (p3),y
        lda #1
        sta (p4),y
        sty t1
        ldy #7
        lda #$ff
        !for i, 1, 8 {
        sta (p2),y
        dey
        }
        ldy t1
        jmp .k
.cim    tya                     ; p2 = a darab kezdete + 8 * y, csak a valtozo cellakra szamolva
        lsr
        lsr
        lsr
        lsr
        lsr
        sta p2+1
        tya
        asl
        asl
        asl
        clc
.ca     adc #0
        sta p2
        lda p2+1
.cf     adc #0
        sta p2+1
        rts
.lo     !byte <0,<250,<500,<750
.hi     !byte >0,>250,>500,>750

; --- a teljes kep feher: atadas a vegzonanak ($a000)
        !zone veg
veg     ldx #26                 ; a zene vegehez igazitva
-       jsr vk
        dex
        bne -
        ldx #0
-       !for i, 0, (ZVEG-1-$a000)/256 {
        lda ZFORR+i*256,x
        sta $a000+i*256,x
        }
        inx
        bne -
        jmp $a000

; ===================== megszakitas =====================
        !zone irq
RIP     = 10
!if NTSC {
; interrupts come from the raster and from CIA 1 timer B: the music, 5 calls in 6 frames, evenly spaced
nt_irq  pha
        txa
        pha
        tya
        pha
        lda $d019
        lsr
        bcc +
        lda #1
        sta $d019
        jmp (IVEC)
+       lda $01
        pha
        lda #$35
        sta $01
        lda $dc0d
        cli
        jsr music_play
        sei
        jmp irqki
nt_ora  lda #<nt_irq
        sta $fffe
        lda #>nt_irq
        sta $ffff
        lda #<20513
        sta $dc06
        lda #>20513
        sta $dc07
        lda #$82
        sta $dc0d
        lda #$11
        sta $dc0f
        rts
nt_6    dec hatod               ; C = 1: the sixth frame
        bne +
        lda #6
        sta hatod
        sec
        rts
+       clc
        rts
irq     lda $01
        pha
        lda #$35
        sta $01
        jsr nt_6
        bcs irqki
} else {
irq     pha
        txa
        pha
        lda #1
        sta $d019
        tya
        pha
        lda $01
        pha
        lda #$35
        sta $01
}
        inc jel
        inc ido
        bne *+4
        inc ido+1
        lda #251
        sta $d012
        lda fh                  ; a kep szele feheredik: a keretben kozeprol kifele nyilo feher sav
        cmp #KNYFH
        bcc munka
        lda kny
        bne munka
        lda #8
        sta kny
        jsr irqt_be
munka   !if NTSC { cli }
        jsr porszem
        !if NTSC = 0 { jsr music_play }
        lda ujhang              ; uj dallamhang?
.uje    cmp #0
        beq +
        sta .uje+1
        inc hsz
+
irqki   pla
        sta $01
        pla
        tay
        pla
        tax
        pla
        rti
; a keret: feher sav a 150. sortol +-kny sorig, haromlepcsos szelekkel. irqt: a sav teteje, irqk: az alja, utana a kocka munkaja
KNYFH   = 24
kny     !byte 0
irqt_be lda #<irqt
        sta IVEC
        lda #>irqt
        sta IVEC+1
        lda #150
        sec
        sbc kny
        sta $d012
        lda #$3b
        sta $d011
        rts
savszel sta .so+1               ; X = 3: negy szin, haromsoronkent
        ldy $d012
.sl
.so     lda .fel,x
        sta $d020
        dex
        bmi .sv
        iny
        iny
        iny
-       tya                     ; pelyhek es kepsorolvasas mellett egy sor kimaradhat: nem egyenloseget varunk
        sec
        sbc $d012
        beq .sl
        bpl -
        bmi .sl
.sv     rts
.fel    !byte 1,15,12,11
.le     !byte 0,11,12,15
irqt    !if NTSC = 0 {
        pha
        txa
        pha
        tya
        pha
        }
        ldx #3
        lda #<.fel
        jsr savszel
        lda #<irqk
        sta IVEC
        lda #>irqk
        sta IVEC+1
        lda #150
        clc
        adc kny
        sta $d012
        lda #$3b
        bcc *+4
        lda #$bb
        sta $d011
        lda #1
        sta $d019
        pla
        tay
        pla
        tax
        pla
        rti
irqk    !if NTSC = 0 {
        pha
        txa
        pha
        tya
        pha
        }
        ldx #3
        lda #<.le
        jsr savszel
        lda $01
        pha
        lda #$35
        sta $01
        !if NTSC {
        jsr nt_6
        bcc +
        jsr irqt_be
        lda #1
        sta $d019
        jmp irqki
+       }
        lda kny
        clc
        adc #3
        sta kny
        cmp #138-NTSC*34        ; NTSC: the last line is 262
        bcs +
        jsr irqt_be
        lda #1
        sta $d019
        bne ++
+       lda #1                  ; kesz: a keret vegig feher, vissza a rendes megszakitashoz
        sta $d020
        sta $d019
        lda #<irq
        sta IVEC
        lda #>irq
        sta IVEC+1
        lda #$3b
        sta $d011
        lda #251
        sta $d012
++      inc jel
        inc ido
        bne *+4
        inc ido+1
        cli
        jmp munka
        !if >.fel != >(.le+3) { !error "a sav szinei laphataron" }
.hul    !for i, 0, 31 { !byte $18 + int(1.99 + 1.95 * sin(i * 3.14159 / 16)) }

; --- lebego porszemek a fenyben
        !zone por
porszem ldx #7
.p      lda pseb,x              ; a hopehely sebesseget (1 fole) kb. 2 mp alatt vesziti el
        cmp pv,x
        lda psebh,x
        sbc #0
        bcc +
        lda pseb,x
        sbc #3
        sta pseb,x
        bcs +
        dec psebh,x
+       lda py,x
        clc
        adc pseb,x
        sta py,x
        lda pyh,x
        adc psebh,x
        sta pyh,x
        lsr                     ; oldalra leng
        lsr
        clc
        adc pf,x
        and #31
        cmp #16
        bcc *+4
        eor #31
        adc px,x
        pha
        txa
        asl
        tay
        pla
        sta $d000,y
        lda pyh,x
        sta $d001,y
        ldy beat                ; csillan, ha mar egnek az ablakok
        cpy #6
        bcc +
        adc pf,x
        lsr
        lsr
        lsr
        and #7
        tay
        txa                     ; a feherben egyenkent szurkulnek el
        adc #26
        cmp fh
        lda .sf,x
        bcc *+5
        lda .c,y
        sta $d027,x
+       dex
        bpl .p
        lda #%10100100
        sta $d010
        rts
.c      !byte 9,8,7,15,8,9,11,12
.sf     !byte 12,15,12,15,12,15,12,15
py      !fill 8,0
pyh     !fill 8,0
pseb    !byte 40,120,20,90,160,60,140,10
psebh   !fill 8,1
pv      !byte 40,110,60,90,130,50,120,70
px      !fill 8,0
pf      !fill 8,0

; ---------- programok: n1,m1,forma1,seb1(2), n2,m2,forma2,seb2(2), n3,m3,s3,seb3(2), kaleidoszkop
F0      = >HF
FL      = (>HF)+2                 ; lagy
FS      = (>HF)+4                 ; szinusz
FB      = (>HF)+6                 ; sugar
!macro pr .n1,.m1,.f1,.v1,.n2,.m2,.f2,.v2,.n3,.m3,.s3,.v3,.k {
        !byte .n1,.m1,.f1,<.v1,>.v1, .n2,.m2,.f2,<.v2,>.v2, .n3,.m3,.s3,<.v3,>.v3, .k
}
prog
        +pr 1,0,FL,160,      0,2,FL,-300,     0,0,0,0,0          ; versszak: lelegzo gyertyafeny
        +pr 2,0,FB,-380,     0,2,FL,-500,     0,0,0,0,0          ; ket forgo fenysugar
        +pr 4,0,FB,-330,     4,0,FB,330,      0,0,0,0,0          ; egymassal szemben forgo sugarak
        +pr 3,1,FS,-640,     3,$81,FS,700,    0,1,1,-200,1       ; ket ellentetes csiga, kaleidoszkop
        +pr 0,2,FS,-900,     2,0,FB,-400,     0,1,1,-300,1
        +pr 4,0,FB,-500,     4,1,FS,600,      1,2,0,-400,1       ; forgo szinkerek
        +pr 0,2,FB,-1311,    0,0,F0,0,        0,1,1,-300,1       ; hangnemvaltas: a kozepbol 2 utesenkent fenygyuru indul kifele
        +pr 0,2,FB,-1311,    4,0,FB,420,      0,2,1,-500,1       ; a gyuruk mellett forgo sugarak
        +pr 0,0,F0,0,        0,0,F0,0,        0,3,1,-500,1       ; minden izzik
prut    !byte 0,40,52,64,76,88,96,104,112,255
FEHERUT = 114
        !src "src/zene.asm"
        !src "build/zene_adat.asm"
gyujt_t = gyujt_a
        !src "build/adat.asm"
ZFORR
        !bin "build/zona.bin"
F1VEG
        !if F1VEG > $3c00 { !error "R1 hosszu ", F1VEG }
* = BM
        !bin "build/kep.bin"
