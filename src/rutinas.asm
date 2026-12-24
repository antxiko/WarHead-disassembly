; ==========================================================================
; War Head (Pony Inc., 1985) para MSX, en disquete: rutinas
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0e990


; ======================================================================
; CODIGO 0xe990..0xe999  (9 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== BIBLIOTECA DE SONIDO: 0xE990-0xECFF =====
; ----------------------------------------------------------------------
suena:		; Pone el sonido A, de 1 a 8
	jp suena_cuerpo		;e990   ; A = 1 a 8
engancha_sonido:
	jp engancha_cuerpo		;e993   ; una vez, al arrancar
pon_tira:		; Pone la tira HL en el canal A. El juego solo la usa por dentro
	jp pon_tira_cuerpo		;e996   ; A = 1 a 3

; ----------------------------------------------------------------------
; DATOS v_sonido: Parado (1, pararlo; FF, parado), ritmo (0: a cada
;   interrupcion) y su cuenta
;   0xe999..0xe99c  (3 bytes)
DATA_v_sonido:
	defb 000h,000h,000h	; e999

; ----------------------------------------------------------------------
; DATOS v_canales: Tres fichas de siete bytes, canales C, B y A: cuanto dura
;   la nota, cuanto lleva, por donde va, donde empieza y volumen
;   0xe99c..0xe9b1  (21 bytes)
DATA_v_canales:
	defb 000h,060h,028h,000h,000h,000h,00fh	; e99c
	defb 000h,060h,028h,000h,000h,000h,00fh	; e9a3
	defb 000h,060h,028h,000h,000h,000h,00fh	; e9aa

; ======================================================================
; CODIGO 0xe9b1..0xeae2  (305 bytes)
; ======================================================================


suena_cuerpo:
	push hl			;e9b1
	push de			;e9b2
	ld hl,0eb01h		;e9b3   ; la tabla empieza en EB04: el sonido 1 es el primero
	ld e,a			;e9b6
	ld d,000h		;e9b7   ; DE = el sonido
	add hl,de			;e9b9   ; tres bytes por sonido
	add hl,de			;e9ba
	add hl,de			;e9bb
	ld a,(hl)			;e9bc   ; en que canal
	inc hl			;e9bd
	ld e,(hl)			;e9be   ; donde empieza la tira
	inc hl			;e9bf
	ld d,(hl)			;e9c0
	ex de,hl			;e9c1   ; HL, la tira
	call pon_tira_cuerpo		;e9c2   ; la pone
	pop de			;e9c5
	pop hl			;e9c6
	ret			;e9c7
engancha_cuerpo:
	ld e,038h		;e9c8   ; R#7 = 38: tres tonos, sin ruido
	ld a,007h		;e9ca
	call 00093h		;e9cc   ; BIOS WRTPSG - Writes data to PSG-register | el mezclador del PSG
	ld hl,0eae2h		;e9cf   ; los tres bytes de "jp E9F3"
	ld de,0fd9fh		;e9d2   ; H.TIMI: lo que llama la BIOS en cada interrupcion
	ld bc,00003h		;e9d5
	ldir		;e9d8   ; a partir de aqui suena solo
	ld a,(0e99ah)		;e9da   ; la cuenta, al tope
	ld (0e99bh),a		;e9dd
	ld hl,0ec38h		;e9e0   ; la tira muda
	ld a,001h		;e9e3   ; en los tres canales
	call pon_tira_cuerpo		;e9e5   ; canal C
	ld a,002h		;e9e8
	call pon_tira_cuerpo		;e9ea   ; canal B
	ld a,003h		;e9ed
	call pon_tira_cuerpo		;e9ef   ; canal A
	ret			;e9f2
cada_interrupcion:		; El motor: una vez por interrupcion
	ld a,007h		;e9f3   ; fila 7: F4, F5, ESC, TAB, STOP, BS, SELECT y RETURN
	call 00141h		;e9f5   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	or a			;e9f8   ; las ocho a la vez?
	jr nz,mira_parado		;e9f9
	ld a,001h		;e9fb   ; TRUCO: callarlo todo
	ld (0e999h),a		;e9fd   ; 1: hay que pararlo
mira_parado:
	ld a,(0e999h)		;ea00   ; 1 o FF?
	or a			;ea03
	jr z,mira_ritmo		;ea04   ; no: suena
	cp 0ffh		;ea06   ; ya esta parado
	ret z			;ea08
	ld a,0ffh		;ea09
	ld (0e999h),a		;ea0b   ; parado
	ld e,a			;ea0e
	ld a,007h		;ea0f   ; R#7 = FF: los tres canales cerrados
	call 00093h		;ea11   ; BIOS WRTPSG - Writes data to PSG-register | el mezclador del PSG
	ld a,0c9h		;ea14   ; un "ret" en el gancho: ya no vuelve a sonar nada hasta cargar otra vez el juego
	ld (0fd9fh),a		;ea16   ; H.TIMI
	ret			;ea19
mira_ritmo:
	ld a,(0e99ah)		;ea1a   ; el ritmo...
	ld hl,0e99bh		;ea1d   ; ...y lo que lleva
	cp (hl)			;ea20   ; 0 y 0: siempre toca
	jr z,motor		;ea21
	inc (hl)			;ea23   ; todavia no
	ret			;ea24
motor:
	xor a			;ea25
	ld (hl),a			;ea26   ; la cuenta, a cero
	ld ix,0e99ch		;ea27   ; la primera ficha
	ld b,003h		;ea2b   ; B: 3, canal C; 2, B; 1, A
motor_canal:
	ld a,(ix+000h)		;ea2d   ; dura lo que tenia que durar?
	cp (ix+001h)		;ea30   ; y lo que lleva
	jp nz,motor_otro		;ea33   ; no
	xor a			;ea36   ; nota nueva
	ld (ix+001h),a		;ea37   ; la cuenta de la nota
	ld l,(ix+002h)		;ea3a   ; por donde va
	ld h,(ix+003h)		;ea3d   ; HL, el puntero
	ld a,(hl)			;ea40   ; la nota
	cp 0ffh		;ea41   ; FF: vuelta a empezar. Ninguna tira lo usa
	jr nz,motor_silencio		;ea43
	ld l,(ix+004h)		;ea45   ; donde empezaba
	ld h,(ix+005h)		;ea48
	ld (ix+002h),l		;ea4b
	ld (ix+003h),h		;ea4e   ; lo guarda como puntero
	ld a,(hl)			;ea51   ; y lee la primera
motor_silencio:
	or a			;ea52
	jr nz,motor_fin		;ea53   ; 0: silencio
	ld a,b			;ea55   ; 7 + B: 8, 9 o 10
	add a,007h		;ea56   ; R#8, 9 o 10: el volumen
	ld e,000h		;ea58   ; a cero
	call 00093h		;ea5a   ; BIOS WRTPSG - Writes data to PSG-register
	jr motor_duracion		;ea5d
motor_fin:
	cp 0feh		;ea5f   ; FE: se acabo
	jr nz,motor_ruido		;ea61
	ld a,(ix+000h)		;ea63   ; la duracion...
	dec a			;ea66   ; se queda para siempre a punto de acabar la nota
	ld (ix+001h),a		;ea67
	jr motor_otro		;ea6a
motor_ruido:
	cp 0fdh		;ea6c   ; FD: ruido
	jr nz,motor_tono		;ea6e
	inc hl			;ea70
	ld (ix+002h),l		;ea71   ; el puntero, en el tono del ruido
	ld (ix+003h),h		;ea74
	ld e,(hl)			;ea77   ; el byte siguiente, el tono del ruido
	ld a,006h		;ea78   ; R#6
	call 00093h		;ea7a   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,007h		;ea7d   ; R#7 = 1C: tono en A y B, y ruido solo en el C
	ld e,01ch		;ea7f   ; bits 0 y 1 a 0, tonos A y B; bit 5 a 0, ruido C
	call 00093h		;ea81   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,(ix+006h)		;ea84   ; el volumen
	ld a,b			;ea87
	add a,007h		;ea88   ; el registro de volumen del canal
	call 00093h		;ea8a   ; BIOS WRTPSG - Writes data to PSG-register
	jr motor_duracion		;ea8d
motor_tono:
	cp 0fch		;ea8f   ; FC: otra vez tonos. Ninguna tira lo usa
	jr nz,motor_nota		;ea91
	ld a,007h		;ea93   ; R#7 = 38
	ld e,038h		;ea95   ; tonos A, B y C
	call 00093h		;ea97   ; BIOS WRTPSG - Writes data to PSG-register
	jr motor_duracion		;ea9a
motor_nota:
	dec a			;ea9c   ; la 1 es la primera de la tabla
	call periodo_nota		;ea9d   ; HL, su periodo
	ld a,b			;eaa0   ; R#0, 2 o 4: el bajo
	dec a			;eaa1   ; el canal, desde 0...
	add a,a			;eaa2   ; ...por dos: el registro del periodo
	ld e,(hl)			;eaa3
	push af			;eaa4
	call 00093h		;eaa5   ; BIOS WRTPSG - Writes data to PSG-register
	pop af			;eaa8
	inc hl			;eaa9
	inc a			;eaaa   ; y el alto
	ld e,(hl)			;eaab   ; sigue en la tabla
	call 00093h		;eaac   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,(ix+006h)		;eaaf   ; volumen 15
	ld a,b			;eab2
	add a,007h		;eab3   ; el registro de volumen del canal
	call 00093h		;eab5   ; BIOS WRTPSG - Writes data to PSG-register
motor_duracion:
	ld l,(ix+002h)		;eab8   ; HL, donde estaba
	ld h,(ix+003h)		;eabb
	inc hl			;eabe   ; el byte que sigue: cuantas interrupciones
	ld a,(hl)			;eabf
	ld (ix+000h),a		;eac0   ; la guarda
	inc hl			;eac3   ; y la nota siguiente
	ld (ix+002h),l		;eac4   ; el puntero, en la nota que sigue
	ld (ix+003h),h		;eac7
motor_otro:
	inc (ix+001h)		;eaca   ; una mas
	ld de,00007h		;eacd   ; la ficha siguiente
	add ix,de		;ead0   ; siete bytes por ficha
	dec b			;ead2   ; el otro canal
	jp nz,motor_canal		;ead3
	ret			;ead6
periodo_nota:		; HL = 0xEC40 + 2 x A
	push de			;ead7
	ld l,a			;ead8
	ld h,000h		;ead9
	add hl,hl			;eadb   ; dos bytes por nota
	ld de,0ec40h		;eadc   ; la tabla de periodos
	add hl,de			;eadf
	pop de			;eae0
	ret			;eae1

; ----------------------------------------------------------------------
; DATOS salto_del_gancho: Los tres bytes que se copian en H.TIMI: jp E9F3
;   0xeae2..0xeae5  (3 bytes)
DATA_salto_del_gancho:
	defb 0c3h,0f3h,0e9h	; eae2

; ======================================================================
; CODIGO 0xeae5..0xeb04  (31 bytes)
; ======================================================================


pon_tira_cuerpo:
	push hl			;eae5
	exx			;eae6   ; con los registros de cambio
	ld b,a			;eae7   ; 1, canal C; 2, B; 3, A
	ld e,007h		;eae8   ; siete bytes por ficha
	ld d,000h		;eaea
	ld hl,0e995h		;eaec   ; las fichas, menos siete
pon_tira_busca:
	add hl,de			;eaef   ; una mas por canal
	djnz pon_tira_busca		;eaf0
	xor a			;eaf2   ; ya no esta parado
	ld (0e999h),a		;eaf3   ; vuelve a haber sonido, si el gancho sigue puesto
	ld (hl),a			;eaf6   ; duracion 0
	inc hl			;eaf7
	ld (hl),a			;eaf8
	pop de			;eaf9
	inc hl			;eafa   ; y cuenta 0: empieza en la interrupcion que viene
	ld (hl),e			;eafb   ; por donde va
	inc hl			;eafc   ; el puntero
	ld (hl),d			;eafd
	inc hl			;eafe
	ld (hl),e			;eaff   ; y donde empieza
	inc hl			;eb00
	ld (hl),d			;eb01
	exx			;eb02   ; los de siempre
	ret			;eb03

; ----------------------------------------------------------------------
; DATOS tabla_sonidos: Ocho sonidos: canal (1, C; 2, B; 3, A) y tira
;   0xeb04..0xeb1c  (24 bytes)
DATA_tabla_sonidos:
	defb 001h	; eb04
	defw 0eb1ch	; eb05  -> DATA_tira_1_fase
	defb 001h	; eb07
	defw 0eb5dh	; eb08  -> DATA_tira_2_nave_de_regalo
	defb 001h	; eb0a
	defw 0eba0h	; eb0b  -> DATA_tira_3_disparo
	defb 002h	; eb0d
	defw 0ebd1h	; eb0e  -> DATA_tira_4_rueda
	defb 003h	; eb10
	defw 0ec00h	; eb11  -> DATA_tira_5_tipo_2
	defb 003h	; eb13
	defw 0ec13h	; eb14  -> DATA_tira_6_aro_segundo_tiro
	defb 003h	; eb16
	defw 0ec26h	; eb17  -> DATA_tira_7_aro_primer_tiro
	defb 001h	; eb19
	defw 0ec35h	; eb1a  -> DATA_tira_8_jugador

; ----------------------------------------------------------------------
; DATOS tira_1_fase: Parejas de nota y duracion; 0, silencio; FE, fin
;   0xeb1c..0xeb5d  (65 bytes)
DATA_tira_1_fase:
	defb 036h,001h,037h,001h,036h,001h,037h,001h,036h,001h,037h,001h,036h,001h,037h,001h	; eb1c  6.7.6.7.6.7.6.7.
	defb 036h,001h,037h,001h,036h,001h,037h,001h,036h,001h,037h,001h,037h,001h,036h,001h	; eb2c  6.7.6.7.6.7.7.6.
	defb 037h,001h,036h,001h,037h,001h,036h,001h,037h,001h,036h,001h,037h,001h,036h,001h	; eb3c  7.6.7.6.7.6.7.6.
	defb 037h,001h,036h,001h,037h,001h,036h,001h,037h,001h,036h,001h,037h,001h,000h,000h	; eb4c  7.6.7.6.7.6.7...
	defb 0feh	; eb5c

; ----------------------------------------------------------------------
; DATOS tira_2_nave_de_regalo
;   0xeb5d..0xeba0  (67 bytes)
DATA_tira_2_nave_de_regalo:
	defb 049h,002h,04bh,002h,04dh,002h,04eh,002h,050h,002h,04eh,002h,04dh,002h,04bh,002h	; eb5d  I.K.M.N.P.N.M.K.
	defb 049h,002h,04bh,002h,04dh,002h,04eh,002h,050h,002h,04eh,002h,04dh,002h,04bh,002h	; eb6d  I.K.M.N.P.N.M.K.
	defb 049h,002h,04bh,002h,04dh,002h,04eh,002h,050h,002h,04eh,002h,04dh,002h,04bh,002h	; eb7d  I.K.M.N.P.N.M.K.
	defb 049h,002h,04bh,002h,04dh,002h,04eh,002h,050h,002h,04eh,002h,04dh,002h,04bh,002h	; eb8d  I.K.M.N.P.N.M.K.
	defb 000h,000h,0feh	; eb9d

; ----------------------------------------------------------------------
; DATOS tira_3_disparo
;   0xeba0..0xebd1  (49 bytes)
DATA_tira_3_disparo:
	defb 03ch,001h,03bh,001h,03ah,001h,039h,001h,038h,001h,037h,001h,036h,001h,035h,001h	; eba0  <.;.:.9.8.7.6.5.
	defb 034h,001h,033h,001h,032h,001h,031h,001h,030h,001h,02fh,001h,02eh,001h,02dh,001h	; ebb0  4.3.2.1.0./...-.
	defb 02ch,001h,02bh,001h,02ah,001h,029h,001h,028h,001h,027h,001h,026h,001h,000h,000h	; ebc0  ,.+.*.).(.'.&...
	defb 0feh	; ebd0

; ----------------------------------------------------------------------
; DATOS tira_4_rueda
;   0xebd1..0xec00  (47 bytes)
DATA_tira_4_rueda:
	defb 000h,001h,019h,001h,01ah,001h,01ch,001h,020h,001h,028h,001h,038h,001h,025h,005h	; ebd1  ........ .(.8.%.
	defb 026h,003h,022h,003h,025h,003h,021h,003h,024h,003h,020h,003h,028h,001h,02ah,001h	; ebe1  &.".%.!.$. .(.*.
	defb 02ch,001h,02eh,001h,030h,001h,032h,001h,034h,001h,036h,001h,000h,000h,0feh	; ebf1  ,...0.2.4.6....

; ----------------------------------------------------------------------
; DATOS tira_5_tipo_2
;   0xec00..0xec13  (19 bytes)
DATA_tira_5_tipo_2:
	defb 000h,001h,025h,002h,026h,002h,028h,002h,02bh,002h,02fh,002h,037h,002h,047h,002h	; ec00  ..%.&.(.+./.7.G.
	defb 000h,000h,0feh	; ec10

; ----------------------------------------------------------------------
; DATOS tira_6_aro_segundo_tiro
;   0xec13..0xec26  (19 bytes)
DATA_tira_6_aro_segundo_tiro:
	defb 031h,001h,035h,001h,038h,001h,035h,001h,031h,001h,030h,001h,02fh,001h,02eh,001h	; ec13  1.5.8.5.1.0./...
	defb 000h,000h,0feh	; ec23

; ----------------------------------------------------------------------
; DATOS tira_7_aro_primer_tiro
;   0xec26..0xec35  (15 bytes)
DATA_tira_7_aro_primer_tiro:
	defb 019h,001h,01bh,001h,01dh,001h,01eh,001h,020h,001h,019h,001h,000h,000h,0feh	; ec26  ........ ......

; ----------------------------------------------------------------------
; DATOS tira_8_jugador: FD 14: ruido, durante 32 interrupciones; sigue en la
;   muda
;   0xec35..0xec38  (3 bytes)
DATA_tira_8_jugador:
	defb 0fdh,014h,020h	; ec35

; ----------------------------------------------------------------------
; DATOS tira_muda: Silencio y fin
;   0xec38..0xec3b  (3 bytes)
DATA_tira_muda:
	defb 000h,000h,0feh	; ec38

; ----------------------------------------------------------------------
; DATOS resto_de_tira: Sin uso: 31 01 30 01 2F, tres notas que bajan sin
;   final: el trozo de otra tira que no pisa la tabla
;   0xec3b..0xec40  (5 bytes)
DATA_resto_de_tira:
	defb 031h,001h,030h,001h,02fh	; ec3b

; ----------------------------------------------------------------------
; DATOS periodos: 96 notas: ocho octavas de doce
;   0xec40..0xed00  (192 bytes)
DATA_periodos:
	defw 00d5ch,00c9ch,00be7h,00b3ch,00a9ah,00a02h,00972h,008eah,0086ah,007f1h,0077fh,00713h	; ec40
	defw 006aeh,0064eh,005f3h,0059eh,0054dh,00501h,004b9h,00475h,00435h,003f8h,003bfh,00389h	; ec58
	defw 00357h,00327h,002f9h,002cfh,002a6h,00280h,0025ch,0023ah,0021ah,001fch,001dfh,001c4h	; ec70
	defw 001abh,00193h,0017ch,00167h,00153h,00140h,0012eh,0011dh,0010dh,000feh,000efh,000e2h	; ec88
	defw 000d5h,000c9h,000beh,000b3h,000a9h,000a0h,00097h,0008eh,00086h,0007fh,00077h,00071h	; eca0
	defw 0006ah,00064h,0005fh,00059h,00054h,00050h,0004bh,00047h,00043h,0003fh,0003bh,00038h	; ecb8
	defw 00035h,00032h,0002fh,0002ch,0002ah,00028h,00025h,00023h,00021h,0001fh,0001dh,0001ch	; ecd0
	defw 0001ah,00019h,00017h,00016h,00015h,00014h,00012h,00011h,00010h,0000fh,0000eh,0000eh	; ece8

; ======================================================================
; CODIGO 0xed00..0xed18  (24 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== BIBLIOTECA DE SPRITES, AZAR, CIFRAS Y LETRAS: 0xED00-0xEF34 =====
; ----------------------------------------------------------------------
anima:		; Pasa el dibujo si le toca y lo pinta
	jp anima_cuerpo		;ed00
azar:		; Un numero de la tabla, en A
	jp azar_cuerpo		;ed03   ; siempre en el mismo orden
suma_cifras:		; Seis cifras de DE sobre las de HL
	jp suma_cuerpo		;ed06   ; en la memoria, una cifra por byte
resta_cifras:		; Seis cifras de DE menos de las de HL
	jp resta_cuerpo		;ed09   ; en la memoria, una cifra por byte
pinta_texto:		; Las letras de HL hasta un 0
	jp texto		;ed0c   ; desde la casilla EF99
pinta_texto_var:		; Lo mismo, con la cadena que el BASIC pasa en DE a una USR (largo y direccion). El juego no lo usa
	jp texto_var		;ed0f
pinta_cifras:		; Siete cifras: la de delante y seis, sin los ceros de la izquierda
	jp cifras_cuerpo		;ed12   ; desde la casilla EF99
sprites_a_vram:
	jp sprites_a_vram_cuerpo		;ed15   ; al montar la pantalla

; ----------------------------------------------------------------------
; DATOS v_ficha: La ficha en curso: Y, X, ritmo, cuenta, animacion (dos), paso
;   y numero de sprite
;   0xed18..0xed20  (8 bytes)
DATA_v_ficha:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ed18  ........

; ----------------------------------------------------------------------
; DATOS v_modo: Como se pinta (0, por nombres; 1, sprite; 2, a los patrones),
;   la ficha de fondo (dos, para los modos 0 y 2) y por donde va el azar
;   0xed20..0xed24  (4 bytes)
DATA_v_modo:
	defb 000h	; ed20
	defb 000h,000h	; ed21
	defb 014h	; ed23

; ======================================================================
; CODIGO 0xed24..0xee01  (221 bytes)
; ======================================================================


anima_cuerpo:
	push bc			;ed24
	push de			;ed25
	ld hl,(0ed1ch)		;ed26   ; la tira de dibujos
	push hl			;ed29   ; se recoge en 0xED38 o al salir
	ld a,(0ed1ah)		;ed2a   ; el ritmo
	ld e,a			;ed2d   ; el ritmo...
	ld hl,0ed1bh		;ed2e   ; ...y la cuenta
	ld a,(hl)			;ed31
	cp e			;ed32   ; toca cambiar?
	jr z,anima_pinta		;ed33   ; si
	inc (hl)			;ed35   ; aun no. Tampoco se pinta: un sprite solo se mueve en la pantalla cuando cambia de dibujo
	jr anima_sal		;ed36
anima_pinta:
	pop hl			;ed38
	push hl			;ed39
	ld a,(0ed20h)		;ed3a   ; el modo
	or a			;ed3d
	jr z,anima_nombres		;ed3e   ; 0: por nombres
	cp 001h		;ed40   ; 1: sprite
	jr z,anima_sprite		;ed42
	cp 002h		;ed44   ; 2: a los patrones
	jr z,anima_patrones		;ed46
anima_paso:
	xor a			;ed48   ; la cuenta, a cero
	ld (0ed1bh),a		;ed49   ; la cuenta
	ld a,(0ed1eh)		;ed4c   ; el paso
	inc a			;ed4f   ; el dibujo siguiente
	and 007h		;ed50   ; ocho por tira
	ld (0ed1eh),a		;ed52   ; del 0 al 7
	ld e,a			;ed55
	ld d,000h		;ed56
	pop hl			;ed58
	push hl			;ed59   ; mira si ahi se acaba la tira
	add hl,de			;ed5a
	ld a,(hl)			;ed5b
	cp 0ffh		;ed5c   ; FF: vuelta a empezar
	jr nz,anima_sal		;ed5e
	inc a			;ed60   ; (A = 0)
	ld (0ed1eh),a		;ed61   ; el paso, a 0
anima_sal:
	pop hl			;ed64
	pop de			;ed65
	pop bc			;ed66
	ret			;ed67
anima_nombres:		; Modo 0: borra donde estaba y pone la ficha por nombres. El juego no lo usa
	push hl			;ed68   ; borra
	call borra_anterior		;ed69
	pop hl			;ed6c
	call dibujo_del_paso		;ed6d   ; que ficha le toca
	ld (0ef9dh),hl		;ed70   ; ficha en curso
	ld hl,(0ed18h)		;ed73
	ld (0ef99h),hl		;ed76   ; fila y columna
	call pon_ficha		;ed79   ; la pone
	jr anima_paso		;ed7c
anima_sprite:
	call dibujo_del_paso		;ed7e   ; que dibujo le toca
	ld a,l			;ed81   ; el numero de dibujo
	and 03fh		;ed82   ; 64 dibujos
	ld l,a			;ed84
	ld h,000h		;ed85
	ld (0ef9fh),hl		;ed87   ; dibujo en curso
	ld a,(0ed1fh)		;ed8a   ; el numero de sprite
	ld l,a			;ed8d
	ld h,000h		;ed8e
	ld (0ef9dh),hl		;ed90   ; sprite en curso
	ld hl,(0ed18h)		;ed93   ; Y y X
	ld (0ef99h),hl		;ed96   ; donde va
	call pon_sprite		;ed99   ; sus cuatro atributos a la VRAM
	jr anima_paso		;ed9c
anima_patrones:		; Modo 2: borra donde estaba y pinta letras. El juego no lo usa
	push hl			;ed9e   ; borra
	call borra_anterior		;ed9f
	pop hl			;eda2
	call dibujo_del_paso		;eda3   ; que letra le toca
	ld (0ef9fh),hl		;eda6   ; dibujo en curso
	ld hl,(0ed18h)		;eda9
	ld (0ef99h),hl		;edac
	call pon_letra		;edaf   ; la pinta
	jr anima_paso		;edb2
dibujo_del_paso:		; HL = el dibujo que toca de la tira
	ld a,(0ed1eh)		;edb4   ; el paso
	ld e,a			;edb7
	ld d,000h		;edb8
	add hl,de			;edba   ; la tira mas el paso
	ld l,(hl)			;edbb
	ld h,d			;edbc
	ret			;edbd
borra_anterior:		; Repone una ficha en la casilla guardada en ED21. Solo para los modos 0 y 2
	ld hl,(0ed21h)		;edbe
	ld (0ef99h),hl		;edc1   ; la casilla
	ld a,(0ed1fh)		;edc4   ; el byte del sprite hace aqui de ficha
	ld l,a			;edc7
	ld h,000h		;edc8
	dec hl			;edca   ; menos una
	ld (0ef9dh),hl		;edcb
	jp pon_ficha		;edce   ; la pone y vuelve
sprites_a_vram_cuerpo:
	ld hl,00000h		;edd1
	ld b,040h		;edd4   ; 64
sprite_a_vram:
	push hl			;edd6   ; la biblioteca gasta los dos
	push bc			;edd7
	ld (0ef9dh),hl		;edd8   ; de este dibujo
	ld (0ef9fh),hl		;eddb   ; a este sitio
	xor a			;edde
	ld (0efa1h),a		;eddf   ; 0: con su color
	call dibujo_a_sprite		;ede2   ; 32 bytes a la tabla de sprites
	pop bc			;ede5
	pop hl			;ede6
	inc hl			;ede7
	djnz sprite_a_vram		;ede8   ; los 64
	ret			;edea
azar_cuerpo:
	push hl			;edeb
	push de			;edec
	ld a,(0ed23h)		;eded   ; por donde va
	ld e,a			;edf0
	ld d,000h		;edf1
	ld hl,0ee01h		;edf3   ; la tabla
	add hl,de			;edf6
	inc a			;edf7   ; 64 numeros y vuelta a empezar
	and 03fh		;edf8
	ld (0ed23h),a		;edfa   ; el siguiente
	ld a,(hl)			;edfd   ; el numero. No hay mas azar que este
	pop de			;edfe
	pop hl			;edff
	ret			;ee00

; ----------------------------------------------------------------------
; DATOS tabla_azar: 64 numeros
;   0xee01..0xee41  (64 bytes)
DATA_tabla_azar:
	defb 051h,0b5h,0f7h,076h,06ah,037h,0c9h,023h,09fh,094h,0ddh,008h,0c9h,04ch,049h,06dh	; ee01  Q..vj7.#.....LIm
	defb 0d3h,052h,047h,099h,001h,0cdh,02fh,0d6h,017h,030h,0c6h,0c9h,0fdh,0f7h,000h,0c4h	; ee11  .RG.../..0......
	defb 006h,065h,08ah,026h,0f2h,072h,027h,035h,0deh,0cch,0bfh,0f0h,0e7h,085h,016h,0f5h	; ee21  .e.&.r'5........
	defb 07fh,030h,02ah,03eh,0d9h,0e3h,085h,071h,02bh,094h,03ch,05eh,0b7h,0eeh,0f1h,0dch	; ee31  .0*>...q+.<^....

; ======================================================================
; CODIGO 0xee41..0xeed5  (148 bytes)
; ======================================================================


suma_cuerpo:
	push bc			;ee41
	push hl			;ee42
	push de			;ee43   ; para devolverlos como estaban
	ld bc,00005h		;ee44   ; por la ultima cifra
	add hl,bc			;ee47
	ex de,hl			;ee48
	add hl,bc			;ee49
	ld b,006h		;ee4a   ; seis cifras
	ex de,hl			;ee4c
suma_cifra:
	ld c,(hl)			;ee4d
	ld a,(de)			;ee4e   ; la de lo que se suma
	add a,c			;ee4f   ; una y otra
	cp 00ah		;ee50   ; pasa de 9?
	jr c,suma_guarda		;ee52   ; no
	dec hl			;ee54
	inc (hl)			;ee55   ; me llevo una
	inc hl			;ee56
	sub 00ah		;ee57   ; y diez menos
suma_guarda:
	ld (hl),a			;ee59   ; la cifra
	dec hl			;ee5a   ; la de la izquierda
	dec de			;ee5b
	djnz suma_cifra		;ee5c   ; las seis
	pop de			;ee5e
	pop hl			;ee5f
	pop bc			;ee60
	ret			;ee61
resta_cuerpo:
	push bc			;ee62
	push hl			;ee63
	push de			;ee64   ; para devolverlos como estaban
	ld bc,00005h		;ee65   ; por la ultima cifra
	add hl,bc			;ee68
	ex de,hl			;ee69
	add hl,bc			;ee6a
	ex de,hl			;ee6b
	ld b,006h		;ee6c   ; seis
resta_cifra:
	ld a,(de)			;ee6e
	ld c,a			;ee6f   ; la de lo que se resta
	ld a,(hl)			;ee70
	sub c			;ee71   ; una menos otra
	cp 00ah		;ee72   ; menos de 0?
	jr c,resta_guarda		;ee74   ; no
	dec hl			;ee76
	dec (hl)			;ee77   ; pido una
	inc hl			;ee78
	add a,00ah		;ee79   ; y diez mas
resta_guarda:
	ld (hl),a			;ee7b   ; la cifra
	dec hl			;ee7c   ; la de la izquierda
	dec de			;ee7d
	djnz resta_cifra		;ee7e   ; las seis
	pop de			;ee80
	pop hl			;ee81
	pop bc			;ee82
	ret			;ee83
cifras_cuerpo:
	push bc			;ee84
	push de			;ee85
	ld a,(0ef98h)		;ee86   ; guarda el modo
	push af			;ee89
	dec hl			;ee8a   ; la cifra de delante: la septima
	push hl			;ee8b
	xor a			;ee8c
	ld (0ef98h),a		;ee8d   ; modo 0: de 8 en 8
	ld a,007h		;ee90   ; siete
	ld (0eed5h),a		;ee92   ; cuantas quedan
	ld hl,00000h		;ee95
	ld (0ef9fh),hl		;ee98   ; la letra 0, un hueco
	pop hl			;ee9b
cifras_ceros:
	ld a,(hl)			;ee9c
	push hl			;ee9d
	or a			;ee9e   ; otro cero?
	jr nz,cifras_pinta		;ee9f   ; ya no: empieza el numero
	call letra_a_vram		;eea1   ; un hueco
	ld hl,0ef9ah		;eea4   ; la columna
	inc (hl)			;eea7   ; columna siguiente
	ld hl,0eed5h		;eea8   ; una menos
	dec (hl)			;eeab
	ld a,(hl)			;eeac
	pop hl			;eead
	inc hl			;eeae
	cp 001h		;eeaf   ; la ultima se pinta aunque sea 0
	jr nz,cifras_ceros		;eeb1   ; sigue buscando
	push hl			;eeb3
cifras_pinta:
	pop hl			;eeb4
	ld a,(hl)			;eeb5
	inc hl			;eeb6
	push hl			;eeb7
	add a,004h		;eeb8   ; el 0 es la letra 4
	ld (0ef9fh),a		;eeba   ; dibujo en curso
	call letra_a_vram		;eebd   ; la pinta
	ld hl,0ef9ah		;eec0   ; la columna
	inc (hl)			;eec3   ; columna siguiente
	ld hl,0eed5h		;eec4   ; una menos
	dec (hl)			;eec7
	ld a,(hl)			;eec8
	or a			;eec9
	jr nz,cifras_pinta		;eeca   ; hasta la septima
	pop hl			;eecc
	inc hl			;eecd
	pop af			;eece   ; el modo de antes
	ld (0ef98h),a		;eecf
	pop de			;eed2
	pop bc			;eed3
	ret			;eed4

; ----------------------------------------------------------------------
; DATOS v_cifras: Cuantas quedan
;   0xeed5..0xeed6  (1 bytes)
DATA_v_cifras:
	defb 000h	; eed5

; ======================================================================
; CODIGO 0xeed6..0xef35  (95 bytes)
; ======================================================================


texto_var:
	ex de,hl			;eed6   ; el BASIC deja la direccion de la cadena detras de su largo
	inc hl			;eed7   ; el byte del largo no hace falta
	ld e,(hl)			;eed8
	inc hl			;eed9
	ld d,(hl)			;eeda
	ex de,hl			;eedb
texto:
	push bc			;eedc
	push de			;eedd
	ld a,(0ef98h)		;eede   ; guarda el modo
	push af			;eee1
	push hl			;eee2
	xor a			;eee3
	ld (0ef98h),a		;eee4   ; modo 0
texto_letra:
	pop hl			;eee7   ; la letra
	ld a,(hl)			;eee8
	inc hl			;eee9
	push hl			;eeea
	or a			;eeeb   ; 0: se acabo
	jr z,texto_fin		;eeec   ; se acabo
	cp 060h		;eeee   ; minusculas?
	jr c,texto_hueco		;eef0
	sub 020h		;eef2   ; a mayusculas
texto_hueco:
	cp 020h		;eef4   ; un espacio es la letra 0
	jr nz,texto_cifra		;eef6   ; letra 0
	xor a			;eef8
	jr texto_pinta		;eef9
texto_cifra:
	cp 03ah		;eefb
	jr nc,texto_mayuscula		;eefd   ; es un signo o una cifra
	sub 02ch		;eeff   ; los 0 a 9, letras 4 a 13; . y / caen en 2 y 3: huecos
	jr texto_pinta		;ef01
texto_mayuscula:
	sub 033h		;ef03   ; A a Z, letras 14 a 39; [ . \ ! ] ? y ^ (C)
texto_pinta:
	ld (0ef9fh),a		;ef05   ; dibujo en curso
	call letra_a_vram		;ef08   ; la pinta
	ld hl,0ef9ah		;ef0b   ; la columna
	inc (hl)			;ef0e   ; columna siguiente
	ld a,(hl)			;ef0f
	cp 020h		;ef10   ; 32: se acabo la fila
	jr c,texto_letra		;ef12   ; cabe
	xor a			;ef14   ; a la columna 0...
	ld (hl),a			;ef15
	dec hl			;ef16
	ld a,(hl)			;ef17
	cp 017h		;ef18   ; la fila
	jr nc,texto_letra		;ef1a   ; en la 23 o mas ya no baja
	inc (hl)			;ef1c   ; ...de la siguiente
	jr texto_letra		;ef1d
texto_fin:
	pop hl			;ef1f
	pop af			;ef20   ; el modo de antes
	ld (0ef98h),a		;ef21
	pop de			;ef24
	pop bc			;ef25
	ret			;ef26
letra_a_vram:		; Pinta una letra con el juego de letras y vuelve al de dibujos
	ld a,0adh		;ef27   ; 0xADF8, las letras
	ld (0efa4h),a		;ef29   ; cambia solo el byte bajo del puntero
	call pon_letra		;ef2c   ; a los patrones
	ld a,0afh		;ef2f   ; 0xAFF8, los dibujos
	ld (0efa4h),a		;ef31   ; el byte bajo otra vez
	ret			;ef34

; ----------------------------------------------------------------------
; DATOS resto_del_fuente: RESTO: un trozo del fuente de la biblioteca de
;   graficos, como texto: 11L: EX DE,HL / JP 0059H / ; / SUB12: LD A,(PATTNO)
;   ... Es el final de la rutina de 0xF25E y el principio de la de 0xF26C
;   0xef35..0xef80  (75 bytes)
DATA_resto_del_fuente:
	defb 031h,031h,04ch,03ah,020h,045h,058h,020h,044h,045h,02ch,048h,04ch,00dh	; ef35  11L: EX DE,HL.
	defb 04ah,050h,020h,030h,030h,035h,039h,048h,00dh	; ef43  JP 0059H.
	defb 03bh,00dh	; ef4c
	defb 053h,055h,042h,031h,032h,03ah,020h,04ch,044h,020h,041h,02ch,028h,050h,041h,054h,054h,04eh,04fh,029h,00dh	; ef4e  SUB12: LD A,(PATTNO).
	defb 050h,055h,053h,048h,020h,044h,045h,00dh	; ef63  PUSH DE.
	defb 04ch,044h,020h,04ch,02ch,041h,00dh	; ef6b
	defb 04ch,044h,020h,048h,02ch,030h,00dh	; ef72
	defb 041h,044h,044h,020h,048h,04ch,02ch	; ef79

; ======================================================================
; CODIGO 0xef80..0xef98  (24 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== BIBLIOTECA DE GRAFICOS: 0xEF80-0xF27A. Trabaja con las variables de 0xEF98 =====
; ----------------------------------------------------------------------
ficha_a_patrones:		; Copia la ficha EF9D al sitio EF9F de los patrones y colores
	jp ficha_a_patrones_cuerpo		;ef80   ; las ocho puertas trabajan con el modo de 0xEF98
dibujo_a_sprite:		; Copia el dibujo EF9F al sprite EF9D
	jp dibujo_a_sprite_cuerpo		;ef83
pon_ficha:		; Pone la ficha EF9D en la casilla EF99
	jp pon_ficha_cuerpo		;ef86
pon_plano:		; Pone un plano entero de fichas. El juego no lo usa: el suyo lo pinta 0x9105
	jp pon_plano_cuerpo		;ef89
pon_sprite:		; Atributos del sprite EF9D: donde (EF99) y que dibujo (EF9F)
	jp pon_sprite_cuerpo		;ef8c
pon_letra:		; Pinta el dibujo de sprite o letra EF9F en la casilla EF99
	jp pon_letra_cuerpo		;ef8f
lee_casilla:		; Que ficha hay en la casilla EF99. El juego no lo usa
	jp lee_casilla_cuerpo		;ef92
lee_patrones:		; Lee una ficha de la VRAM a la memoria. El juego no lo usa
	jp lee_patrones_cuerpo		;ef95

; ----------------------------------------------------------------------
; DATOS v_graficos: Modo (bit 0, 16 x 16; bit 1, por nombres; bit 2, dibujo de
;   16 x 16; bit 3, plano en DE), fila y columna, alto y ancho, ficha, dibujo,
;   color (0, el suyo), sentido y juego de dibujos
;   0xef98..0xefa5  (13 bytes)
DATA_v_graficos:
	defb 005h	; ef98
	defb 000h,000h	; ef99
	defb 000h,000h	; ef9b
	defw 00000h,00000h	; ef9d
	defb 000h	; efa1
	defb 000h	; efa2
	defw 0aff8h	; efa3

; ======================================================================
; CODIGO 0xefa5..0xf27b  (726 bytes)
; ======================================================================


ficha_a_patrones_cuerpo:
	call es_por_nombres		;efa5   ; solo si va por nombres
	ret z			;efa8
	call donde_ficha		;efa9   ; donde esta la ficha
	push hl			;efac   ; el origen
	call donde_sitio		;efad   ; a donde va
	ex de,hl			;efb0
	pop hl			;efb1
	push hl			;efb2
	push de			;efb3   ; el destino
	call copia_8_o_32		;efb4   ; los patrones
	pop de			;efb7
	ld hl,02000h		;efb8   ; y 0x2000 mas alla...
	add hl,de			;efbb
	pop de			;efbc
	push hl			;efbd
	ld hl,00020h		;efbe   ; ...sus colores, 32 bytes despues
	add hl,de			;efc1
	pop de			;efc2
	call copia_8_o_32		;efc3   ; los colores
	ret			;efc6
copia_8_o_32:
	ld bc,00008h		;efc7   ; de 8 en 8 son 8 bytes
	call es_de_16		;efca
	jr z,copia_a_vram		;efcd   ; de 8 en 8
	ld bc,00020h		;efcf   ; de 16 en 16, 32
copia_a_vram:
	call 0005ch		;efd2   ; BIOS LDIRVM - Block transfers to VRAM from memory | de la memoria a la VRAM
	ret			;efd5
pon_ficha_cuerpo:
	call es_por_nombres		;efd6   ; directo a los patrones?
	jp z,ficha_directa		;efd9   ; si
	call donde_casilla		;efdc   ; la casilla, en la tabla de nombres
	call es_de_16		;efdf   ; de 16 en 16?
	ld a,(0ef9dh)		;efe2
	jr z,pon_ficha_nombre		;efe5
	add a,a			;efe7   ; cuatro nombres por ficha
	add a,a			;efe8
pon_ficha_nombre:
	ld c,a			;efe9
	call es_de_16		;efea
	jr nz,pon_ficha_16		;efed
	ld a,c			;efef   ; de 8 en 8, uno y basta
	call 0004dh		;eff0   ; BIOS WRTVRM - Writes data in VRAM | nombre a la pantalla
	ret			;eff3
pon_ficha_16:
	ld de,0001fh		;eff4   ; a la fila de abajo
	ld a,c			;eff7
	call 0004dh		;eff8   ; BIOS WRTVRM - Writes data in VRAM | arriba a la izquierda
	inc hl			;effb
	inc c			;effc   ; el nombre + 2, arriba a la derecha: van en columnas, como los sprites
	inc c			;effd
	ld a,c			;effe
	call 0004dh		;efff   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;f002   ; una fila mas abajo
	dec c			;f003
	ld a,c			;f004
	call 0004dh		;f005   ; BIOS WRTVRM - Writes data in VRAM | el + 1, abajo a la izquierda
	inc hl			;f008
	inc c			;f009
	inc c			;f00a
	ld a,c			;f00b
	call 0004dh		;f00c   ; BIOS WRTVRM - Writes data in VRAM | y el + 3, abajo a la derecha
	ret			;f00f
lee_casilla_cuerpo:
	call es_por_nombres		;f010   ; solo por nombres
	ret z			;f013   ; si no, nada
	call donde_casilla		;f014   ; la casilla
	call 0004ah		;f017   ; BIOS RDVRM - Reads the content of VRAM | lee el nombre
	ld b,a			;f01a
	call es_de_16		;f01b   ; de 16 en 16?
	ld a,b			;f01e
	jr z,lee_casilla_deja		;f01f
	sra a		;f021   ; entre cuatro
	sra a		;f023
lee_casilla_deja:
	ld (0ef9dh),a		;f025   ; la deja en la variable de la ficha
	ret			;f028
ficha_directa:		; Sentido 0: a la VRAM con los colores de la ficha
	xor a			;f029
	ld (0efa2h),a		;f02a   ; sentido 0
	jr a_los_patrones		;f02d
lee_patrones_cuerpo:		; Sentido 1: de la VRAM a la memoria
	ld a,001h		;f02f
	ld (0efa2h),a		;f031   ; sentido 1
	jr a_los_patrones		;f034
pon_letra_cuerpo:		; Sentido 2: a la VRAM con un color para todo
	ld a,002h		;f036
	ld (0efa2h),a		;f038   ; sentido 2
a_los_patrones:
	call es_por_nombres		;f03b   ; solo si no va por nombres
	ret nz			;f03e   ; si va, nada
	call donde_casilla		;f03f   ; la casilla, en los patrones
	push hl			;f042   ; el destino
	ld a,(0efa2h)		;f043
	cp 002h		;f046   ; letra o ficha?
	jr z,pon_letra_busca		;f048   ; letra
	call donde_ficha		;f04a   ; donde esta la ficha
	jp a_los_patrones_2		;f04d
pon_letra_busca:
	call donde_dibujo		;f050   ; donde esta el dibujo, y su color
	ld b,a			;f053   ; B, su color
	ld a,(0efa1h)		;f054   ; un color pedido?
	or a			;f057   ; si
	jr nz,a_los_patrones_2		;f058
	ld a,b			;f05a   ; si no, el suyo
	add a,a			;f05b   ; a los cuatro bits de arriba: el del dibujo; el fondo, 0
	add a,a			;f05c
	add a,a			;f05d
	add a,a			;f05e
	ld (0efa1h),a		;f05f   ; color en curso
a_los_patrones_2:
	pop de			;f062
	ld a,(0efa2h)		;f063   ; el sentido
	cp 002h		;f066
	jr nz,a_los_patrones_ficha		;f068   ; es una ficha
	ld a,(0ef98h)		;f06a
	and 004h		;f06d   ; bit 2: de 16 en 16
	jr z,a_los_patrones_8		;f06f   ; de 8 en 8
	jr a_los_patrones_16		;f071
a_los_patrones_ficha:
	call es_de_16		;f073
	jr z,a_los_patrones_8		;f076   ; de 8 en 8
a_los_patrones_16:
	ld b,002h		;f078   ; dos columnas
a_los_patrones_columna:
	push bc			;f07a
	push hl			;f07b
	push de			;f07c
	call a_los_patrones_8		;f07d   ; la mitad de arriba
	pop de			;f080
	ld hl,00008h		;f081   ; ocho bytes mas
	add hl,de			;f084
	pop de			;f085
	push hl			;f086
	ld hl,00010h		;f087   ; casilla de abajo, menos lo ya andado
	add hl,de			;f08a
	pop de			;f08b
	push hl			;f08c
	push de			;f08d
	call a_los_patrones_8		;f08e   ; la mitad de abajo
	pop de			;f091
	ld hl,000f8h		;f092   ; y a la columna de al lado, una fila mas arriba
	add hl,de			;f095
	ex de,hl			;f096
	pop hl			;f097
	push de			;f098
	ld de,00008h		;f099
	or a			;f09c
	sbc hl,de		;f09d
	pop de			;f09f
	pop bc			;f0a0
	djnz a_los_patrones_columna		;f0a1   ; la otra columna
	ret			;f0a3
a_los_patrones_8:		; Ocho bytes de patrones y ocho de colores
	push hl			;f0a4
	push de			;f0a5
	or a			;f0a6
	ld hl,01800h		;f0a7   ; pasa de 0x1800?
	ex de,hl			;f0aa
	sbc hl,de		;f0ab   ; destino menos 0x1800
	pop de			;f0ad
	pop hl			;f0ae
	ret nc			;f0af   ; se sale de los patrones: nada
	push hl			;f0b0
	push de			;f0b1
	ld bc,00008h		;f0b2   ; ocho bytes
	call copia_segun_sentido		;f0b5   ; los patrones
	pop de			;f0b8   ; el destino
	ld hl,02000h		;f0b9   ; los colores, 0x2000 mas alla
	add hl,de			;f0bc
	pop de			;f0bd
	push hl			;f0be
	ld hl,00020h		;f0bf   ; en la ficha, 32 bytes despues
	add hl,de			;f0c2
	pop de			;f0c3
	push hl			;f0c4
	push de			;f0c5
	ld bc,00008h		;f0c6
	ld a,(0efa2h)		;f0c9   ; el sentido
	cp 002h		;f0cc   ; una letra?
	jr z,a_los_patrones_color		;f0ce
	call copia_segun_sentido		;f0d0   ; los colores de la ficha
	jr a_los_patrones_fin		;f0d3
a_los_patrones_color:
	ld a,(0efa1h)		;f0d5   ; un solo color
	ex de,hl			;f0d8
	call 00056h		;f0d9   ; BIOS FILVRM - Fills VRAM with value | los ocho bytes iguales
a_los_patrones_fin:
	pop de			;f0dc
	pop hl			;f0dd
	ret			;f0de
dibujo_a_sprite_cuerpo:
	call donde_sprite		;f0df   ; a donde va
	push hl			;f0e2   ; el destino
	call donde_dibujo		;f0e3   ; de donde sale, y su color
	pop de			;f0e6
	ld b,a			;f0e7   ; B, el color
	ld a,(0efa1h)		;f0e8   ; un color pedido?
	or a			;f0eb
	jr z,dibujo_a_sprite_color		;f0ec   ; no
	ld b,a			;f0ee
dibujo_a_sprite_color:
	ld a,b			;f0ef   ; solo los cuatro bits de abajo
	and 00fh		;f0f0
	push af			;f0f2
	call 0008ah		;f0f3   ; BIOS GSPSIZ - Returns current sprite size | A = 32: sprites de 16 x 16
	ld c,a			;f0f6
	ld b,000h		;f0f7
	call 0005ch		;f0f9   ; BIOS LDIRVM - Block transfers to VRAM from memory | a la VRAM
	ld a,(0ef9dh)		;f0fc
	ld l,a			;f0ff
	ld h,000h		;f100
	ld de,0f27bh		;f102   ; el color se apunta en una tabla...
	add hl,de			;f105
	pop af			;f106   ; el color
	ld (hl),a			;f107   ; ...por numero de sprite
	ret			;f108
pon_sprite_cuerpo:
	ld hl,(0ef99h)		;f109   ; Y y X
	push hl			;f10c
	call atributos_sprite		;f10d   ; su sitio en la tabla de atributos
	pop de			;f110   ; DE = la posicion
	ld a,e			;f111
	call 0004dh		;f112   ; BIOS WRTVRM - Writes data in VRAM | Y
	inc hl			;f115
	ld a,d			;f116   ; los atributos van seguidos
	call 0004dh		;f117   ; BIOS WRTVRM - Writes data in VRAM | X
	ld a,(0ef9fh)		;f11a   ; que dibujo
	ld b,a			;f11d
	call 0008ah		;f11e   ; BIOS GSPSIZ - Returns current sprite size | de 16 x 16?
	jr nc,pon_sprite_nombre		;f121   ; no
	ld a,b			;f123   ; el nombre va de cuatro en cuatro
	add a,a			;f124
	add a,a			;f125
	ld b,a			;f126
pon_sprite_nombre:
	ld a,b			;f127
	inc hl			;f128
	call 0004dh		;f129   ; BIOS WRTVRM - Writes data in VRAM | el nombre
	push hl			;f12c   ; para el cuarto atributo
	ld a,(0ef9fh)		;f12d
	ld l,a			;f130
	ld h,000h		;f131
	ld de,0f27bh		;f133   ; la tabla de colores
	add hl,de			;f136
	ld a,(hl)			;f137   ; el color de ese dibujo
	pop hl			;f138
	inc hl			;f139
	call 0004dh		;f13a   ; BIOS WRTVRM - Writes data in VRAM | el color
	ret			;f13d
pon_plano_cuerpo:
	ld a,(0ef98h)		;f13e   ; bit 3: DE ya es el plano; si no, la cadena que el BASIC pasa a una USR
	and 008h		;f141
	jr nz,pon_plano_empieza		;f143   ; si
	inc de			;f145
	ex de,hl			;f146
	ld e,(hl)			;f147
	inc hl			;f148
	ld d,(hl)			;f149
pon_plano_empieza:
	ld hl,(0ef99h)		;f14a
	ld a,(0ef9bh)		;f14d   ; cuantas filas
	ld b,a			;f150   ; B, las filas
pon_plano_fila:
	push bc			;f151
	push hl			;f152
	ld a,(0ef9ch)		;f153   ; cuantas columnas
	ld b,a			;f156   ; B, las columnas
pon_plano_ficha:
	push bc			;f157
	push de			;f158
	push hl			;f159
	ld a,(de)			;f15a   ; que ficha
	ld (0ef9dh),a		;f15b   ; ficha en curso
	ld (0ef99h),hl		;f15e   ; casilla en curso
	call pon_ficha_cuerpo		;f161   ; la pone
	pop hl			;f164
	ld a,(0ef98h)		;f165   ; de 8 o de 16?
	and 001h		;f168
	inc a			;f16a   ; una o dos columnas mas
	ld e,000h		;f16b
	ld d,a			;f16d
	add hl,de			;f16e   ; la columna va en el byte alto
	pop de			;f16f
	inc de			;f170
	pop bc			;f171   ; las columnas
	djnz pon_plano_ficha		;f172
	pop hl			;f174
	ld a,(0ef98h)		;f175   ; de 8 o de 16?
	and 001h		;f178
	inc a			;f17a
	push de			;f17b
	ld e,a			;f17c
	ld d,000h		;f17d   ; la fila va en el byte bajo
	add hl,de			;f17f
	pop de			;f180
	pop bc			;f181
	djnz pon_plano_fila		;f182   ; las filas
	ret			;f184
es_de_16:		; NZ si la ficha es de 16 x 16
	ld a,(0ef98h)		;f185
	and 001h		;f188   ; bit 0 del modo
	ret			;f18a
es_por_nombres:		; NZ si se trabaja con la tabla de nombres
	ld a,(0ef98h)		;f18b
	sra a		;f18e
	and 001h		;f190   ; bit 1 del modo
	ret			;f192
donde_ficha:		; HL = donde esta la ficha EF9D en la memoria
	push de			;f193
	push bc			;f194
	call es_de_16		;f195
	jr z,donde_ficha_8		;f198   ; de 8 en 8
	ld hl,(0ef9dh)		;f19a   ; 64 bytes por ficha
	ld b,006h		;f19d
donde_ficha_x64:
	add hl,hl			;f19f   ; por dos, seis veces
	djnz donde_ficha_x64		;f1a0
	jr donde_ficha_suma		;f1a2
donde_ficha_8:
	ld a,(0ef9dh)		;f1a4   ; el cuarto que toca: 64 bytes por cada ficha entera de antes y 8 por cada cuarto
	and 0fch		;f1a7
	ld l,a			;f1a9
	ld a,(0ef9eh)		;f1aa
	ld h,a			;f1ad
	add hl,hl			;f1ae
	add hl,hl			;f1af
	add hl,hl			;f1b0   ; el numero sin el cuarto, por ocho
	push hl			;f1b1
	ld hl,(0ef9dh)		;f1b2
	add hl,hl			;f1b5
	add hl,hl			;f1b6
	add hl,hl			;f1b7   ; el numero entero, por ocho
	pop de			;f1b8
	add hl,de			;f1b9
donde_ficha_suma:
	push hl			;f1ba
	ld hl,(0efa3h)		;f1bb   ; el juego de dibujos en uso
	inc hl			;f1be
	inc hl			;f1bf
	ld e,(hl)			;f1c0   ; su direccion de las fichas
	inc hl			;f1c1
	ld d,(hl)			;f1c2
	pop hl			;f1c3
	add hl,de			;f1c4   ; mas el desplazamiento
	pop bc			;f1c5
	pop de			;f1c6
	ret			;f1c7
donde_dibujo:		; HL = donde esta el dibujo EF9F; A = su color
	push bc			;f1c8
	push de			;f1c9
	ld hl,(0ef9fh)		;f1ca   ; ocho bytes por dibujo...
	add hl,hl			;f1cd
	add hl,hl			;f1ce
	add hl,hl			;f1cf   ; por ocho
	ld a,(0ef98h)		;f1d0
	and 004h		;f1d3   ; bit 2 del modo
	jr z,donde_dibujo_suma		;f1d5
	add hl,hl			;f1d7   ; ...o 32
	add hl,hl			;f1d8   ; por cuatro mas
donde_dibujo_suma:
	push hl			;f1d9
	ld hl,(0efa3h)		;f1da
	inc hl			;f1dd
	inc hl			;f1de
	inc hl			;f1df
	inc hl			;f1e0
	ld e,(hl)			;f1e1   ; donde empiezan los dibujos
	inc hl			;f1e2
	ld d,(hl)			;f1e3
	pop hl			;f1e4
	add hl,de			;f1e5   ; el dibujo
	push hl			;f1e6
	ld hl,(0efa3h)		;f1e7   ; otra vez el juego de dibujos
	ld de,00006h		;f1ea   ; y los colores
	add hl,de			;f1ed
	ld e,(hl)			;f1ee
	inc hl			;f1ef
	ld d,(hl)			;f1f0
	ld hl,(0ef9fh)		;f1f1   ; el numero de dibujo
	ld a,(0ef98h)		;f1f4
	and 004h		;f1f7   ; de 16 en 16, un color cada uno
	jr nz,donde_dibujo_color		;f1f9
	rr h		;f1fb   ; de 8 en 8, uno cada cuatro
	rr l		;f1fd
	or a			;f1ff
	rr h		;f200
	rr l		;f202
donde_dibujo_color:
	add hl,de			;f204   ; mas el desplazamiento
	ld a,(hl)			;f205   ; el color
	pop hl			;f206
	pop de			;f207
	pop bc			;f208
	ret			;f209
donde_casilla:		; HL = la direccion en la VRAM de la casilla EF99
	push bc			;f20a
	push de			;f20b
	call es_por_nombres		;f20c   ; por nombres o por patrones?
	jr z,donde_casilla_patrones		;f20f   ; por patrones
	ld hl,(0ef99h)		;f211
	push hl			;f214   ; para la columna
	ld h,000h		;f215   ; fila x 32
	ld b,005h		;f217
donde_casilla_x32:
	add hl,hl			;f219   ; por dos, cinco veces
	djnz donde_casilla_x32		;f21a
	pop de			;f21c
	ld e,d			;f21d
	ld d,000h		;f21e
	add hl,de			;f220   ; mas la columna
	ld de,01800h		;f221   ; desde 0x1800
	add hl,de			;f224
	jr donde_casilla_sal		;f225
donde_casilla_patrones:
	ld hl,(0ef99h)		;f227   ; L, fila; H, columna
	ld a,h			;f22a
	ld h,l			;f22b   ; fila x 256
	add a,a			;f22c   ; columna x 8
	add a,a			;f22d
	add a,a			;f22e
	ld l,a			;f22f
donde_casilla_sal:
	pop de			;f230
	pop bc			;f231
	ret			;f232
donde_sprite:		; HL = la direccion en la VRAM del dibujo del sprite EF9D
	push bc			;f233
	push de			;f234
	ld a,(0ef9dh)		;f235   ; que sprite
	ld l,a			;f238
	ld h,000h		;f239
	add hl,hl			;f23b   ; ocho bytes
	add hl,hl			;f23c
	add hl,hl			;f23d
	call 0008ah		;f23e   ; BIOS GSPSIZ - Returns current sprite size
	jr nc,donde_sprite_suma		;f241   ; de 8 x 8
	add hl,hl			;f243   ; o 32, si son de 16 x 16
	add hl,hl			;f244
donde_sprite_suma:
	ld de,03800h		;f245   ; desde 0x3800
	add hl,de			;f248   ; mas el desplazamiento
	pop de			;f249
	pop bc			;f24a
	ret			;f24b
donde_sitio:		; HL = el sitio EF9F en los patrones
	push bc			;f24c
	push de			;f24d
	ld hl,(0ef9fh)		;f24e   ; que sitio
	add hl,hl			;f251
	add hl,hl			;f252
	add hl,hl			;f253
	call es_de_16		;f254   ; de 8 en 8, ocho bytes
	jr z,donde_sitio_sal		;f257   ; de 8 en 8
	add hl,hl			;f259   ; o 32
	add hl,hl			;f25a
donde_sitio_sal:
	pop de			;f25b
	pop bc			;f25c
	ret			;f25d
copia_segun_sentido:
	ld a,(0efa2h)		;f25e   ; el sentido
	cp 001h		;f261   ; 1: de la VRAM a la memoria
	jr z,copia_a_memoria		;f263
	jp 0005ch		;f265   ; BIOS LDIRVM - Block transfers to VRAM from memory | a la VRAM
copia_a_memoria:		; Aqui empieza el resto del fuente: 11L: EX DE,HL / JP 0059H
	ex de,hl			;f268   ; al reves
	jp 00059h		;f269   ; BIOS LDIRMV - Block transfers to memory from VRAM
atributos_sprite:		; HL = 0x1B00 + 4 x sprite. En el fuente, SUB12; y EF9D, PATTNO
	ld a,(0ef9dh)		;f26c   ; que sprite
	push de			;f26f
	ld l,a			;f270   ; HL = el sprite
	ld h,000h		;f271   ; cuatro bytes cada uno
	add hl,hl			;f273
	add hl,hl			;f274
	ld de,01b00h		;f275   ; la tabla de atributos
	add hl,de			;f278   ; mas el desplazamiento
	pop de			;f279
	ret			;f27a

; ----------------------------------------------------------------------
; DATOS v_colores_sprite: El color de cada sprite: 64 bytes, hasta F2BA. En el
;   fichero caben 21, con lo que habia en la memoria
;   0xf27b..0xf290  (21 bytes)
DATA_v_colores_sprite:
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0beh,0bfh,0beh,0bfh,0beh,0bfh,0bfh,0bfh,040h,040h,041h	; f27b  .............@@A
	defb 040h,040h,040h,041h,040h	; f28b
