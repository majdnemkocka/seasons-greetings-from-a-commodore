; --- a jelenet vege: a dal utolso kockain a kep fokozatosan feketere sotetul, majd ujraindul a demo -----------
HALKUL  = 3402                  ; a 3436. kockara teljesen elnemul
HANG0   = $15
SOTET   = 3436                  ; ekkorra mar minden lampa leoltott
vegs    !byte 0                 ; 1: sotetul
vegm    !byte 0                 ; 1: vege a dalnak, a kocka munkaja a megszakitasban fut, a fociklus tolt
vegz    !byte 0                 ; 1: a zarokep programja a helyen ($8000)
hangero !byte HANG0           ; az atvezeto szele idaig halkul, innen erosodik a zene
fokozat !byte 0
hanyad  !byte 0                 ; hol tartunk a 250 cellas negyedekben
savk    !byte 0                 ; az also szegely szinatmenete meddig er le: 0..5
savt    !byte SAVT
!if NTSC { SAVOK = 2 : SAVT = 15 } else { SAVOK = 5 : SAVT = 6 }      ; shades of the lower border
FOKOK   = 4                     ; ennyi lepes alatt minden szin fekete

; az also szegely savjai fentrol lefele szinezodnek ki, a vegen visszafele tunnek el
szegely lda vegs
        bne .fogy
        lda songhi
        cmp #>SOTET
        bne +
        lda songlo
        cmp #<SOTET
        bcc +
        lda #1                  ; a dalnak vege: a fociklus a zarokepet kezdi tolteni
        sta vegm
+       lda savk
        cmp #SAVOK
        beq .r
        dec savt
        bne .r
        inc savk
        bne .ki
.fogy   lda savk
        beq .r
        dec savt
        bne .r
        dec savk
.ki     lda #SAVT
        sta savt
        ldx #SAVOK                  ; 0. a kep alatti sav, utana a bar_col-ok
.s      lda #0
        cpx savk
        bcs .be
        inx
        cpx savk
        beq +
        lda #12
        !byte $2c
+       lda #11
        dex
.be     cpx #0
        beq .bg
        sta bar_col-1,x
        sta bar_col-1+NBAR,x
        dex
        bpl .s
.bg     sta bgcol+1
.r      rts

; kockankent 9 x 16 cella lep egy arnyalatot a fekete fele, szetszorva
elsotet lda fokozat
        cmp #FOKOK
        bne *+3
        rts
        lda #9
        sta tmp
.c      ldy hanyad
        ldx sorrend,y
        !for .fb, 0, 1 { !for .fs, 0, 1 { !for .fn, 0, 3 {
        ldy SCR_A+.fb*$8000+.fs*$400+.fn*250,x
        lda sotetebb,y
        sta SCR_A+.fb*$8000+.fs*$400+.fn*250,x
        } } }
        inc hanyad
        lda hanyad
        cmp #250
        beq .kor
        dec tmp
        beq +
        jmp .c
+
        rts
.kor    lda #0
        sta hanyad
        inc fokozat
        inc $01                 ; a pelyhek is halvanyulnak
        ldx fokozat
        lda pehelysz-1,x
        ldx #7
-       sta $d027,x
        dex
        bpl -
        dec $01
.kesz   rts
pehelysz !byte 15,12,11,0

; a fociklus a dal vege utan: betolti es elinditja a zarokepet
vegprg  inc $01                 ; sei nelkul: az elkestetne a kepszel megszakitasait, es egy kocka szeteshet
        jsr szelbe              ; a megszakitas csak vegh utan nyul a SID-hez
        inc vegh
        jsr link_load_next_raw
        jmp ZARO
ZARO    = $8000
; a kocka munkaja, amig a fociklus tolt (megszakitasbol, beagyazva)
beagy   lda vegh
        beq +
        jsr szel
+       lda bsy                 ; az elozo kocka munkajat szakitottuk felbe: ez most kimarad
        bne .ki2
        inc bsy
        lda $01
        pha
        lda #$34
        sta $01
        cli
        lda fokozat             ; a kep mar fekete: nem rajzolunk havat, a toltes kapja a gepidot
        cmp #FOKOK
        beq +
        jsr kocka
        jmp ++
+       jsr ZARO+3
++      sei
        pla
        sta $01
        dec bsy
.ki2    rts
bsy     !byte 0
vegh    !byte 0                 ; 1: a szel szol
        !src "../zoom/szel.asm"
        !align 255, 0
sotetebb !bin "build/sotetebb.bin"
sorrend !bin "build/sorrend.bin"
