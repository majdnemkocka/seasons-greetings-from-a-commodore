; ---------- zaras: a kirakatban leoltjak a lampakat, a monitor kikapcsol, a fenypont hopehelykent lehull, es a demo elolrol indul
        !zone veg
zar     lda #0
        sta i5                  ; hatralevo korok
        sta p4
        sta p4+1
        ldx #0                  ; a szinmemoria jeloli, mi marad vilagos (a monitor)
        txa
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        lda #<($d800+82)
        sta p1
        lda #>($d800+82)
        sta p1+1
        ldx #16
.m      ldy #4
        lda #1
-       sta (p1),y
        iny
        cpy #32
        bne -
        lda p1
        clc
        adc #40
        sta p1
        bcc *+4
        inc p1+1
        dex
        bne .m
.kor    lda jel
-       cmp jel
        beq -
        lda jel
        sta elo
        jsr csusz+6             ; a jokivansag szinhullama
        jsr feny
        ldx #100
.c      lda p4                  ; 619-es lepesekkel az 1000 cella
        clc
        adc #<619
        sta p4
        lda p4+1
        adc #>619
        sta p4+1
        lda p4
        sec
        sbc #<1000
        tay
        lda p4+1
        sbc #>1000
        bcc +
        sta p4+1
        sty p4
+       lda p4
        sta p1
        lda p4+1
        ora #$d8
        sta p1+1
        ldy #0
        lda (p1),y
        and #15
        bne .cn
        lda p4+1
        ora #>KEP
        sta p1+1
        lda (p1),y
        sta t1
        and #15
        tay
        lda dk,y
        sta t2
        lda t1
        lsr
        lsr
        lsr
        lsr
        tay
        lda dk,y
        asl
        asl
        asl
        asl
        ora t2
        ldy #0
        sta (p1),y
.cn     dex
        bne .c
        inc i5
        lda i5
        cmp #120
        beq *+5
        jmp .kor
        lda #0                  ; az utolso pelyhek is elfogynak
        sta sprm
        sta $d015
        ldx #14                 ; a helyuk se maradjon: a toltokep elso kockajan meg latszana
-       sta $d001,x
        dex
        dex
        bpl -
; --- a kepcso osszeesik: feher sav -> vonal -> pont
        ldy #0
        lda #$11
        ldx #13
.f      lda kl+3,x
        clc
        adc #7
        sta p1
        lda kh+3,x
        sta p1+1
        dec p1                  ; a kava oldala is elsotetul
        lda #0
        ldy #0
        sta (p1),y
        ldy #27
        sta (p1),y
        inc p1
        lda #$11
        ldy #25
-       sta (p1),y
        dey
        bpl -
        dex
        bpl .f
        sei
        ldx #0
        stx zf
        ldx #$18
-       lda .sid,x
        sta $d400,x
        dex
        bpl -
        lda #<irqz
        sta IVEC
        lda #>irqz
        sta IVEC+1
        !if NTSC {
        lda #$7f                ; the music has ended
        sta $dc0d
        lda $dc0d
        }
        lda #20
        sta $d012
        lda #0
        sta zi
        lda #1
        sta $d019
        cli
        jsr .vk
        ldx #25                 ; innen csak a 10. sor 2-3. vonala latszik majd vonalkent
        lda #0
-       sta KO-40,x
        sta KO+14*40,x
        dex
        bpl -
.v1     jsr .vk
        lda zf
        cmp #ZN
        bcc .v1
        lda #0                  ; csak a vonal marad
        ldx #0
-       sta BO+7*320,x
        inx
        cpx #208
        bne -
        lda #$10
        ldx #25
-       sta KO+7*40,x
        dex
        bpl -
        ldx #0
.v2     stx i1
        lda .szl,x              ; fel szelesseg keppontban
        sta t1
        ldx #103                ; jobb fel: 104+x, bal fel: 103-x
        ldy #0
.v3     txa                     ; 4 keppontonkent, felbajtokkal
        and #7
        bne .v4
        txa
        cmp t1
        lda #0
        bcs *+4
        lda #$ff
        sta BO+7*320+104+2,x
        sta BO+7*320+104+3,x
        pha
        txa
        eor #$ff
        clc
        adc #97                 ; 96-x
        tay
        pla
        sta BO+7*320+2,y
        sta BO+7*320+3,y
.v4     dex
        bpl .v3
        jsr .vk
        ldx i1
        inx
        cpx #.szv-.szl
        bne .v2
        lda #177                ; pont
        sta $d000
        lda #126
        sta $d001
        lda #0
        sta $d010
        sta $d017
        sta $d01d
        sta $d01c
        lda #1
        sta $d027
        lda #S_PONT
        sta KEP+$3f8
        jsr .vk
        lda #1
        sta $d015
        lda #0
        sta BO+7*320+98
        sta BO+7*320+99
        sta BO+7*320+106
        sta BO+7*320+107
        ldy #0                  ; utofeny, egy lelegzetnyi csend
.p      jsr .vk
        tya
        lsr
        lsr
        lsr
        tax
        lda .pf,x
        sta $d027
        iny
        cpy #64
        bne .p
        ldx #0                  ; a pont harom lepesben hatagu pehellye nyilik
.ny     lda .nk,x
        sta KEP+$3f8
        ldy #9
-       jsr .vk
        dey
        bne -
        inx
        cpx #3
        bne .ny
; --- hull: kozben toltodik a toltokep
        ldx #6
-       lda .har,x
        sta $d400,x
        dex
        bpl -
        lda #1
        sta zh
        ldx #0                  ; a toltokep sprite-hava az I/O ala (a megszakitas visszakapcsolja az I/O-t)
        dec $01
-       lda hokep,x
        sta $de00,x
        lda hokep+256,x
        sta $df00,x
        inx
        bne -
        inc $01
        !if LEMEZ {
        jsr link_load_next_comp
        jsr link_load_next_comp
        jsr link_load_next_comp
        jsr link_load_next_comp
        }
-       lda $d001
        cmp #251
        bcc -
        sei
        lda #0
        sta $d01a
        sta $d011
        sta $d015
        sta $d418
        lda #1
        sta $d019
        ldx #$ff
        txs
        !if LEMEZ {
        lda #1                  ; fekete valtozat, felirat nelkul
        jmp $c400
        } else {
        jmp *
        }
.vk     lda ido
-       cmp ido
        beq -
        rts
.pf     !byte 1,1,15,12,12,15,1,1
.szl    !byte 104,96,88,72,56,40,24,16,8,8,8
.szv
.har    !byte NTSC*$a8,$40-NTSC*3,0,8,$11,$0a,$0a
.sid    !byte NTSC*$cd,60-NTSC*3,0,8,$21,$0a,$29, NTSC*$e7,30-NTSC*2,0,0,$81,$08,$06, 0,0,0,0,0,0,0, 0,60,$31,$1f
dk      !byte 0,15,9,14,6,11,0,10,9,0,2,0,11,5,6,12
; harom megszakitas kockankent: fekete (ervenytelen mod), ablak, fekete
irqz    !if NTSC = 0 {
        pha
        txa
        pha
        lda $01
        pha
        lda #$35
        sta $01
        }
        ldx zi
        beq .z0
        dex
        beq .z1
        lda #$7b                ; ablak vege
        ldx #5
-       dex
        bne -
        sta $d011
        lda #0
        sta zi
        lda #20
        sta $d012
        jmp .zk
.z1     lda #$3b
        ldx #5
-       dex
        bne -
        sta $d011
        inc zi
        ldx zf
        lda .zm,x
        clc
        adc #134
        sta $d012
        jmp .zk
.z0     lda #$7b
        sta $d011
        inc zi
        !if NTSC {
        jsr nt_lep
        beq +
        }
        inc ido
        ldx zf
        cpx #ZN
        bcs +
        inc zf
+       ldx zf
        lda #132
        sec
        sbc .zm,x
        sta $d012
        lda ido                 ; a kepcso hangja lefele fut
        and #0
        lda .zm,x
        sta $d401
        cpx #8
        bcc +
        lda #$20
        sta $d404
        lda #$80
        sta $d40b
+       !if NTSC {
        lda hatod
        beq .zk
        }
        lda zh
        beq .zk
        inc zh                  ; hullo pehely: fel keppont/kocka, szelesen ringva, lassan forogva
        bne +
        lda #128
        sta zh
+       lda $d001
        cmp #251
        bcs .zk
        lda zh
        lsr
        bcc +
        inc $d001
+       and #63
        tax
        lda .ring,x
        sta $d000
        txa
        lsr
        lsr
        lsr
        and #3
        clc
        adc #S_PEHELY+8
        sta KEP+$3f8
        lda #$10
        sta $d404
.zk     lda #1
        sta $d019
        !if NTSC { jmp irqki } else {
        pla
        sta $01
        pla
        tax
        pla
        rti
        }
        !src "build/zaro.inc"
.nk     !byte S_PEHELY+0, S_PEHELY+4, S_PEHELY+8
.ring   !for i, 0, 63 { !byte 177 + int(22.5 + 22 * sin(i * 3.14159265 / 32)) - 22 }
zh      !byte 0
zi      !byte 0
