; --- zenelejatszo: kepenkent egyszer, a sormegszakitasbol hivva -------------
; Esemeny: hangszer, hang, hossz kockaban; 255 = a dal vege. A hangszerek
; hullamtablaja kepenkent valt hullamformat es hangot: ebbol lesz a dob es az akkord.
vn      = $30                   ; hang
vi      = $33                   ; hangszer
vt      = $36                   ; hatralevo kocka
va      = $39                   ; eltelt kocka
vpl     = $3c                   ; impulzusszelesseg
vph     = $3f
vw      = $42                   ; hullamforma
sidx    = $45
vwt     = $50                   ; hely a hullamtablaban
flo     = $53
fhi     = $54
cutnow  = $55                   ; simitott szuro
duck    = $56                   ; labdobra lebukas
beatc   = $57                   ; kocka az utesen belul
beat    = $58
wowidx  = $59
wowcnt  = $5a

music_init
        ldx #$18
-       lda #0
        cpx #7                  ; a 2. szolamon meg az atvezeto szele szol
        bcc +
        cpx #14
        bcc ++
+       cpx #$18
        beq ++
        sta $d400,x
++      dex
        bpl -
        lda #0
        sta duck
        sta beat
        sta wowidx
        sta va
        sta va+1
        sta va+2
        lda #1
        sta beatc
        sta wowcnt
        lda #16
        sta cutnow
        ldx #2
-       lda #1
        sta vt,x
        jsr track_start
        dex
        bpl -
        rts

track_start
        txa
        asl
        tay
        lda trk_lo,x
        sta v_ptr,y
        lda trk_hi,x
        sta v_ptr+1,y
        rts

music_play
        inc songlo
        bne +
        inc songhi
+       lda songhi              ; a dal utolso utemeben halkitunk, az elejen erosodik
        bne ++
        lda songlo
        and #15
        bne ++
        lda hangero
        cmp #$1f
        beq ++
        inc hangero
++      lda songhi
        cmp #>HALKUL
        bne +
        lda songlo
        cmp #<HALKUL
        bcc +
        lsr
        bcs +
        lda hangero
        cmp #$10
        beq +
        dec hangero
+       dec wowcnt              ; szalaglebeges: lassu hangmagassag-hullam
        bne +
        lda #4
        sta wowcnt
        lda wowidx
        clc
        adc #1
        and #63
        sta wowidx
+       ldx #2
.voice  ldy sid_off,x
        sty sidx
        dec vt,x
        beq .fetch
        inc va,x
        lda vt,x
        cmp #3                  ; hard restart a kovetkezo hang elott
        bcs +
        lda #0
        sta $d405,y
        sta $d406,y
        lda vw,x
        and #$fe
        sta $d404,y
        jmp .next
+       jmp .sound
.fetch  txa
        asl
        tay
        lda v_ptr,y
        sta .rd+1
        lda v_ptr+1,y
        sta .rd+2
        ldy #0
        jsr .rd
        cmp #255
        bne .note
        jsr track_start
        cpx #0
        bne .fetch
        lda #0
        sta songlo
        sta songhi
        sta beat
        lda #1
        sta beatc
        bne .fetch
.note   sta vi,x
        jsr .rd
        sta vn,x
        jsr .rd
        sta vt,x
        txa
        asl
        tay
        lda v_ptr,y
        clc
        adc #3
        sta v_ptr,y
        bcc +
        lda v_ptr+1,y
        adc #0
        sta v_ptr+1,y
+       lda #0
        sta va,x
        ldy vi,x
        cpy #KICK
        bne +
        lda #40
        sta duck
+       lda i_wt,y
        sta vwt,x
        lda i_pwl,y
        sta vpl,x
        lda i_pwh,y
        sta vph,x
        lda i_ad,y
        pha
        lda i_sr,y
        ldy sidx
        sta $d406,y
        pla
        sta $d405,y
.sound  ldy vwt,x
        lda wt_wave,y
        cmp #255
        bne +
        lda wt_note,y
        tay
        lda wt_wave,y
+       sta vw,x
        lda wt_note,y
        iny
        sty vwt,x
        cmp #128
        bcc .rel
        and #127                ; dob: rogzitett hang, lebeges nelkul
        tay
        lda freq_lo,y
        sta flo
        lda freq_hi,y
        sta fhi
        jmp .setf
.rel    cmp #0
        bne +
        ldy vi,x                ; csak az alaphangon van vibrato
        lda va,x
        sec
        sbc i_vib,y
        bcc +
        and #15
        tay
        lda vib_tab,y
        jmp .bend
+       lda #0                  ; nincs vibrato
.bend   sta flo                 ; elojeles eltolas
        ldy vwt,x
        lda wt_note-1,y
        clc
        adc vn,x
        tay
        lda freq_hi,y
        sta fhi
        lda flo
        bpl +
        dec fhi
+       clc
        adc freq_lo,y
        sta flo
        bcc +
        inc fhi
+       ldy wowidx
        lda wow,y
        beq .setf
        tay
.wow    lda fhi                 ; lepesenkent kb. 7 cent
        lsr
        clc
        adc flo
        sta flo
        bcc +
        inc fhi
+       dey
        bne .wow
.setf   ldy sidx
        lda flo
        sta $d400,y
        lda fhi
        sta $d401,y
        lda vpl,x               ; lassan nyilo impulzus
        ldy vi,x
        clc
        adc i_pws,y
        sta vpl,x
        bcc +
        inc vph,x
+       ldy sidx
        sta $d402,y
        lda vph,x
        sta $d403,y
        lda vw,x
        sta $d404,y
.next   dex
        bmi .filter
        jmp .voice

.filter dec beatc
        bne +
        lda #36
        sta beatc
        ldy beat
        inc beat
        lda flt_cut,y
        sta .cut+1
        lda flt_res,y
        sta $d417
+
.cut    lda #30                 ; a szuro simitva koveti a celerteket
        cmp cutnow
        beq ++
        bcc +
        inc cutnow
        jmp ++
+       dec cutnow
++      lda duck                ; a labdob "pumpalja" a hangzast
        beq +
        sec
        sbc #4
        sta duck
+       lda cutnow
        sec
        sbc duck
        bcs +
        lda #4
+       sta $d416
        lda hangero
        sta $d418
        cmp #$1f                ; a vegen elhalkul
        bne +
        lda $d012               ; ritka, halk lemezserceges
        eor $dc04
        and #31
        bne +
        lda #$1c
        sta $d418
+       rts
.rd     lda $ffff,y
        iny
        rts

sid_off !byte 0,7,14
trk_lo  !byte <track0,<track1,<track2
trk_hi  !byte >track0,>track1,>track2
vib_tab !byte 0,18,34,44,48,44,34,18,0,238,222,212,208,212,222,238
