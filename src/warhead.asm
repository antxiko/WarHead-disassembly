; ==========================================================================
; War Head (Pony Inc., 1985) para MSX, en disquete: warhead
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09000


; ======================================================================
; CODIGO 0x9000..0x989a  (2202 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL JUEGO: 0x9000-0xC667. Las cuatro puertas =====
; ----------------------------------------------------------------------
una_vuelta:		; Una vuelta de la partida: mover, crear, chocar y desplazar el fondo
	jp vuelta		;9000   ; el cuerpo esta en 0x900C
prepara_partida:		; Pone la pantalla de la partida: dibujos, nombres, panel y sprites
	jp monta_pantalla		;9003   ; salta a la rutina, que asi puede cambiar de sitio
pinta_fondo:		; Los nombres de las 12 x 11 fichas del fondo
	jp fondo		;9006   ; el fondo entero, de una vez
pinta_rotulos:		; Pinta la lista de rotulos de HL
	jp rotulos		;9009   ; los usa tambien la presentacion

; ----------------------------------------------------------------------
; ===== UNA VUELTA DE LA PARTIDA. No espera a la interrupcion: va tan deprisa como el Z80 =====
; ----------------------------------------------------------------------
vuelta:
	ld hl,0a077h		;900c   ; los aros (tipo 1)
	ld a,(0a02dh)		;900f   ; interruptores de los que se mueven
	and 001h		;9012   ; bit 0
	call nz,mueve_tipo		;9014   ; los mueve
	ld hl,0a07fh		;9017   ; los del tipo 2
	ld a,(0a02dh)		;901a
	and 002h		;901d   ; bit 1
	call nz,mueve_tipo		;901f   ; HL sigue apuntando al descriptor
	ld hl,0a087h		;9022   ; el tipo 3, la rueda verde
	ld a,(0a02dh)		;9025
	and 004h		;9028   ; bit 2
	call nz,mueve_tipo		;902a   ; la mueve y la pinta
	ld hl,0a08fh		;902d   ; los disparos del jugador
	ld a,(0a02dh)		;9030
	and 010h		;9033   ; bit 4
	call nz,mueve_tipo		;9035   ; suben
	ld hl,0a097h		;9038   ; los disparos de la rueda
	ld a,(0a02dh)		;903b
	and 020h		;903e   ; bit 5
	call nz,mueve_tipo		;9040   ; bajan
	ld a,(0a02dh)		;9043
	and 008h		;9046   ; bit 3: el jugador
	call nz,mueve_jugador		;9048   ; lee el mando y lo pinta
	ld a,(0a02dh)		;904b
	and 040h		;904e   ; bit 6: el fondo
	call nz,mueve_fondo		;9050   ; una fila cada tres vueltas
	ld a,(0a02eh)		;9053   ; interruptores de los que salen
	and 010h		;9056   ; bit 4: disparar
	call nz,dispara		;9058   ; si puede
	ld a,(0a02eh)		;905b
	and 020h		;905e   ; bit 5: que dispare la rueda
	call nz,dispara_rueda		;9060   ; si la hay
	ld a,(0a02eh)		;9063
	and 004h		;9066   ; bit 2: que salga la rueda
	call nz,sale_rueda		;9068   ; si le toca
	ld a,(0a02eh)		;906b
	and 001h		;906e   ; bit 0: que salgan aros
	call nz,sale_aro		;9070   ; si hay sitio
	ld a,(0a02eh)		;9073
	and 002h		;9076   ; bit 1: que salgan los del tipo 2
	call nz,sale_fijo		;9078   ; si hay sitio
	call choca_aros		;907b   ; disparos contra los aros
	call choca_disparos		;907e   ; disparos contra el tipo 2 y la rueda
	ld a,006h		;9081   ; fila 6 del teclado: SHIFT es el bit 0 y GRAPH el 2; a 0, apretada
	call 00141h		;9083   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	and 005h		;9086   ; TRUCO: con SHIFT y GRAPH apretadas a la vez da 0...
	call nz,choca_jugador		;9088   ; ...y no se mira si algo toca al jugador: es invencible
	ld hl,(0a02fh)		;908b   ; el numero de vuelta, de 16 bits
	inc hl			;908e   ; una mas
	ld (0a02fh),hl		;908f   ; de el salen los ritmos de quien sale
	ret			;9092

; ----------------------------------------------------------------------
; ===== LA PANTALLA DE LA PARTIDA =====
; ----------------------------------------------------------------------
monta_pantalla:
	call nombres_del_panel		;9093   ; nombres del panel de la derecha
	call rotulo_del_panel		;9096   ; el rotulo WAR HEAD, arriba del panel
	ld a,002h		;9099   ; modo 2: por la tabla de nombres, de 8 en 8
	ld (0ef98h),a		;909b   ; para la biblioteca de graficos
	ld hl,00010h		;909e   ; nombre 0x10: una casilla negra
	ld (0ef9dh),hl		;90a1   ; ficha en curso
	ld l,000h		;90a4   ; la casilla (0, 0)
	ld (0ef99h),hl		;90a6   ; fila y columna en curso
	ld b,018h		;90a9   ; 24 filas
	ld hl,0ef99h		;90ab   ; HL apunta a la fila; la columna va detras
borde_fila:
	inc hl			;90ae   ; la columna, de 23 a 0
	ld (hl),000h		;90af   ; la columna 0
	push hl			;90b1   ; la biblioteca gasta HL
	call 0ef86h		;90b2   ; pon_ficha | en negro
	pop hl			;90b5
	ld (hl),017h		;90b6   ; y la columna 23
	push hl			;90b8
	call 0ef86h		;90b9   ; pon_ficha | en negro: son los dos bordes del campo
	pop hl			;90bc
	dec hl			;90bd   ; vuelta a la fila
	inc (hl)			;90be   ; fila siguiente
	djnz borde_fila		;90bf   ; hasta la 23
	ld a,003h		;90c1   ; modo 3: por nombres, en fichas de 16 x 16
	ld (0ef98h),a		;90c3
	ld hl,00000h		;90c6   ; el primer sitio donde se deja una ficha en los patrones, menos 16
	ld (0ef9fh),hl		;90c9   ; (cada tercio le suma 16)
	ld b,003h		;90cc   ; una vez por tercio de la pantalla
tercio:
	push bc			;90ce   ; las 48 fichas gastan B
	ld hl,00000h		;90cf   ; desde la ficha 0
	ld (0ef9dh),hl		;90d2   ; ficha 0
	ld hl,(0ef9fh)		;90d5   ; el sitio donde se quedo
	ld de,00010h		;90d8   ; cada tercio tiene 64 sitios, y los 16 primeros son del panel
	add hl,de			;90db
	ld (0ef9fh),hl		;90dc   ; el primero libre de este tercio
	ld b,030h		;90df   ; 48 fichas
copia_ficha:
	push bc			;90e1
	call 0ef80h		;90e2   ; ficha_a_patrones | los 32 bytes de patrones y los 32 de colores de una ficha a la VRAM
	ld hl,0ef9dh		;90e5
	inc (hl)			;90e8   ; ficha siguiente
	ld hl,0ef9fh		;90e9
	inc (hl)			;90ec   ; sitio siguiente
	pop bc			;90ed   ; otra ficha
	djnz copia_ficha		;90ee
	pop bc			;90f0   ; la cuenta de tercios
	djnz tercio		;90f1   ; el tercio siguiente
	ld hl,0989ah		;90f3   ; HIGH SCORE, SCORE, STAGE, LEFT, BEAM y los dos ceros de la derecha
	call rotulos		;90f6   ; los pinta
	ld a,005h		;90f9   ; modo 5: sprites y dibujos de 16 x 16
	ld (0ef98h),a		;90fb
	call 0ed15h		;90fe   ; sprites_a_vram | los 64 dibujos de sprite, a la VRAM
	call escudo_de_pony		;9101   ; el escudo de Pony, abajo del panel
	ret			;9104
fondo:
	ld a,003h		;9105   ; modo 3
	ld (0ef98h),a		;9107   ; fichas de 16 x 16 por la tabla de nombres
	xor a			;910a   ; desde la fila 0
	ld (0ef99h),a		;910b   ; fila
	ld (0ef9eh),a		;910e   ; la parte alta del numero de ficha
	ld hl,0a139h		;9111   ; el plano: 12 filas de 11 fichas
	ld b,00ch		;9114   ; 12 filas
fondo_fila:
	push bc			;9116
	ld a,001h		;9117   ; columna 1
	ld (0ef9ah),a		;9119   ; de vuelta al borde izquierdo
	ld b,00bh		;911c   ; 11 fichas
fondo_ficha:
	ld a,(hl)			;911e   ; que ficha
	push hl			;911f
	add a,010h		;9120   ; las 16 primeras son del panel
	ld (0ef9dh),a		;9122   ; ficha en curso
	call 0ef86h		;9125   ; pon_ficha | pone sus cuatro nombres
	ld hl,0ef9ah		;9128   ; la columna
	inc (hl)			;912b   ; dos columnas mas alla
	inc (hl)			;912c
	pop hl			;912d   ; la siguiente del plano
	inc hl			;912e
	djnz fondo_ficha		;912f   ; las once
	push hl			;9131
	ld hl,0ef99h		;9132   ; la fila
	inc (hl)			;9135   ; dos filas mas abajo
	inc (hl)			;9136
	pop hl			;9137
	pop bc			;9138
	djnz fondo_fila		;9139   ; las doce
	ret			;913b

; ----------------------------------------------------------------------
; ===== EL FONDO SE DESPLAZA UNA FILA, Y LA QUE SALE POR ABAJO ENTRA POR ARRIBA =====
; ----------------------------------------------------------------------
mueve_fondo:
	ld a,(0a0a1h)		;913c   ; cada cuantas vueltas, menos una: 2
	ld hl,0a0a2h		;913f
	cp (hl)			;9142   ; toca ya?
	jr nz,mueve_fondo_cuenta		;9143   ; no
	ld a,0ffh		;9145   ; FF, que con el inc de abajo es 0
	ld (hl),a			;9147   ; apuntado
	ld hl,01801h		;9148   ; fila 0, columna 1 de la tabla de nombres
	ld de,0a2e9h		;914b   ; el almacen de 24 x 22 nombres
	ld a,001h		;914e   ; 1: de la VRAM a la memoria
	ld (0a035h),a		;9150   ; el sentido
	ld b,018h		;9153   ; 24 filas
lee_fila:
	push bc			;9155   ; la copia gasta los tres
	push de			;9156
	push hl			;9157
	call copia_22		;9158   ; 22 nombres
	pop hl			;915b
	pop de			;915c
	ld bc,00020h		;915d   ; una fila de la pantalla
	add hl,bc			;9160   ; HL, la pantalla
	ex de,hl			;9161
	ld bc,00016h		;9162   ; una fila del almacen
	add hl,bc			;9165
	ex de,hl			;9166   ; DE, el almacen
	pop bc			;9167
	djnz lee_fila		;9168   ; las 24
	ld a,002h		;916a   ; 2: de la memoria a la VRAM
	ld (0a035h),a		;916c   ; el sentido
	ld de,01821h		;916f   ; fila 1: todo una fila mas abajo
	ld hl,0a2e9h		;9172   ; desde el principio del almacen
	ld b,017h		;9175   ; 23 filas
escribe_fila:
	push bc			;9177
	push de			;9178
	push hl			;9179
	call copia_22		;917a   ; 22 nombres
	pop hl			;917d
	pop de			;917e
	ld bc,00020h		;917f
	ex de,hl			;9182
	add hl,bc			;9183   ; DE, la pantalla
	ex de,hl			;9184
	ld bc,00016h		;9185
	add hl,bc			;9188   ; HL, el almacen
	pop bc			;9189
	djnz escribe_fila		;918a   ; las 23
	ld de,01801h		;918c   ; la fila 0...
	ld hl,0a4e3h		;918f   ; ...con la que era la ultima
	call copia_22		;9192   ; la ultima del almacen
mueve_fondo_cuenta:
	ld hl,0a0a2h		;9195
	inc (hl)			;9198   ; una vuelta mas
	ret			;9199
copia_22:		; 22 bytes, en el sentido que diga 0xA035
	ld bc,00016h		;919a   ; las columnas del campo
	ld a,(0a035h)		;919d   ; 1, leer; 2, escribir
	cp 001h		;91a0
	jp z,00059h		;91a2   ; BIOS LDIRMV - Block transfers to memory from VRAM | lee
	jp 0005ch		;91a5   ; BIOS LDIRVM - Block transfers to VRAM from memory | escribe

; ----------------------------------------------------------------------
; ===== MOVER A TODOS LOS DE UN TIPO. HL, su descriptor de ocho bytes =====
; ----------------------------------------------------------------------
mueve_tipo:
	ld de,0a031h		;91a8   ; lo copia aqui para trabajar
	ld bc,00008h		;91ab
	push hl			;91ae   ; para devolverlo al acabar
	ldir		;91af   ; tabla, tipo, cuantos, cada cuanto en X y en Y, y sus dos cuentas
	ld a,001h		;91b1   ; 1: la biblioteca pinta sprites
	ld (0ed20h),a		;91b3
	xor a			;91b6   ; todavia no toca mover nada
	ld (0a03ch),a		;91b7   ; lo que toca mover
	ld a,(0a035h)		;91ba   ; cada cuanto se mueve de lado
	ld hl,0a037h		;91bd   ; su cuenta
	cp (hl)			;91c0   ; toca?
	jr nz,mira_y		;91c1
	ld a,001h		;91c3   ; bit 0: de lado
	ld (0a03ch),a		;91c5   ; apuntado
	ld a,0ffh		;91c8   ; FF: con el inc de abajo, 0
	ld (0a037h),a		;91ca   ; la cuenta
mira_y:
	ld a,(0a036h)		;91cd   ; cada cuanto se mueve hacia abajo
	ld hl,0a038h		;91d0   ; su cuenta
	cp (hl)			;91d3   ; toca?
	jr nz,mueve_todos		;91d4
	ld a,(0a03ch)		;91d6   ; lo de antes...
	or 002h		;91d9   ; bit 1: hacia abajo
	ld (0a03ch),a		;91db   ; ...mas esto
	ld a,0ffh		;91de
	ld (0a038h),a		;91e0   ; la cuenta
mueve_todos:
	ld a,(0a034h)		;91e3   ; cuantos hay
	ld b,a			;91e6   ; B lleva la cuenta de los que quedan
	ld hl,(0a031h)		;91e7   ; el primero
mueve_uno:
	push bc			;91ea
	push hl			;91eb   ; para devolver la ficha
	ld e,(hl)			;91ec   ; estado...
	inc hl			;91ed
	ld d,(hl)			;91ee   ; ...y rumbo
	ex de,hl			;91ef
	ld (0a03dh),hl		;91f0   ; los dos juntos
	ex de,hl			;91f3
	inc hl			;91f4   ; el tercer byte: Y
	ld de,0ed18h		;91f5   ; y los ocho bytes que quedan, a la ficha de la biblioteca de sprites
	ld bc,00008h		;91f8
	ldir		;91fb   ; diez bytes en total
	ld a,(0a03dh)		;91fd   ; el estado
	and 003h		;9200   ; 0, libre; 4, estallando: no se mueven
	jr z,pinta_uno		;9202   ; solo los estados 1 y 2
	ld a,(0a033h)		;9204   ; el tipo de todos los de esta tabla
	cp 001h		;9207   ; 1: aros
	call z,mueve_aro		;9209
	ld a,(0a033h)		;920c
	cp 002h		;920f   ; 2: los de rumbo fijo
	call z,mueve_fijo		;9211
	ld a,(0a033h)		;9214
	cp 003h		;9217   ; 3: la rueda
	call z,mueve_aro		;9219
	ld a,(0a033h)		;921c
	cp 005h		;921f   ; 5: disparos del jugador
	call z,mueve_disparo		;9221
	ld a,(0a033h)		;9224
	cp 006h		;9227   ; 6: disparos de la rueda
	call z,mueve_disparo_enemigo		;9229
pinta_uno:
	call 0ed00h		;922c   ; anima | pasa el dibujo si le toca y lo pinta
	ld a,(0a03dh)		;922f
	cp 004h		;9232   ; estalla?
	jr nz,guarda_uno		;9234
	ld a,(0ed1eh)		;9236   ; el paso del estallido...
	ld l,a			;9239
	ld a,(0ed1bh)		;923a   ; ...y su cuenta
	or l			;923d   ; los dos a 0: ha dado la vuelta entera
	jr nz,guarda_uno		;923e
	ld a,001h		;9240   ; estado 1, pero...
	ld (0a03dh),a		;9242   ; ya no estalla
	ld a,0c8h		;9245   ; ...en Y = 200, fuera de la pantalla: lo quitara el siguiente paso hacia abajo
	ld (0ed18h),a		;9247   ; la Y de la ficha en curso
guarda_uno:
	ld hl,(0a03dh)		;924a
	ex de,hl			;924d
	pop hl			;924e   ; donde estaba
	ld (hl),e			;924f   ; el estado
	inc hl			;9250
	ld (hl),d			;9251   ; y el rumbo
	inc hl			;9252
	ex de,hl			;9253
	ld hl,0ed18h		;9254
	ld bc,00008h		;9257   ; los otros ocho
	ldir		;925a   ; lo devuelve a su sitio de la tabla
	ex de,hl			;925c   ; HL, la ficha que sigue
	pop bc			;925d
	djnz mueve_uno		;925e   ; el siguiente
	ld hl,0a037h		;9260   ; las dos cuentas
	inc (hl)			;9263   ; la de lado
	ld hl,0a038h		;9264
	inc (hl)			;9267   ; y la de bajar
	pop de			;9268   ; donde estaba el descriptor
	ld hl,0a031h		;9269
	ld bc,00008h		;926c
	ldir		;926f   ; el descriptor, con las cuentas al dia
	ret			;9271

; ----------------------------------------------------------------------
; ===== EL MOVIMIENTO DE CADA TIPO =====
; ----------------------------------------------------------------------
mueve_aro:		; Tipos 1 y 3: de lado y hacia abajo por separado
	ld a,(0a03ch)		;9272
	and 001h		;9275
	call nz,aro_x		;9277   ; le toca de lado
	ld a,(0a03ch)		;927a   ; lo mismo, el bit 1
	and 002h		;927d
	call nz,aro_y		;927f   ; le toca bajar
	ret			;9282
mueve_fijo:		; Tipo 2
	ld a,(0a03ch)		;9283
	and 001h		;9286
	call nz,fijo_x		;9288   ; le toca de lado
	ld a,(0a03ch)		;928b   ; el bit 1
	and 002h		;928e
	call nz,fijo_y		;9290   ; le toca bajar
	ret			;9293
aro_x:
	ld a,(0a033h)		;9294
	cp 003h		;9297   ; la rueda
	jp z,rueda_x		;9299   ; decide antes si da la vuelta
rebota_x:		; Cuatro puntos hacia su rumbo; en el borde, rebota
	ld hl,(0ed18h)		;929c   ; H, X; L, Y
	ld a,(0a03eh)		;929f   ; el rumbo, como GTSTCK: 3, derecha; 7, izquierda; 0, recto hacia abajo
	cp 003h		;92a2
	jr nz,rebota_x_izquierda		;92a4
	ld a,004h		;92a6   ; cuatro puntos a la derecha
	add a,h			;92a8
	jr x_nueva		;92a9
rebota_x_izquierda:
	cp 007h		;92ab   ; a la izquierda?
	jr nz,x_igual		;92ad
	ld a,h			;92af
	sub 004h		;92b0   ; cuatro a la izquierda
	jr x_nueva		;92b2
x_igual:
	ld a,h			;92b4
x_nueva:
	ld (0ed19h),a		;92b5   ; la X de la ficha en curso
	cp 0a9h		;92b8   ; de 169 en adelante, borde
	jr nc,borde		;92ba
	cp 008h		;92bc   ; menos de 8, borde
	jr c,borde		;92be
	ret			;92c0   ; sigue dentro
borde:
	ld a,(0a03eh)		;92c1   ; a la derecha?
	cp 003h		;92c4   ; 3, a la derecha
	jr nz,borde_izquierdo		;92c6
	ld a,(0a03dh)		;92c8   ; es una bola? (un aro al que ya se le ha dado)
	cp 002h		;92cb   ; 2, tocado
	jr nz,borde_derecho		;92cd
	ld hl,0a0afh		;92cf   ; la animacion del rumbo contrario
	ld (0ed1ch),hl		;92d2   ; cambia de tira sin volver al primer dibujo
borde_derecho:
	ld a,0a8h		;92d5   ; X = 168
	ld (0ed19h),a		;92d7
	ld a,007h		;92da   ; y a la izquierda
	jr deja_rumbo		;92dc
borde_izquierdo:
	cp 007h		;92de
	jr nz,borde_recto		;92e0
	ld a,(0a03dh)		;92e2   ; una bola?
	cp 002h		;92e5
	jr nz,a_la_derecha		;92e7
	ld hl,0a0b7h		;92e9   ; la animacion del rumbo contrario
	ld (0ed1ch),hl		;92ec
a_la_derecha:
	ld a,008h		;92ef   ; X = 8
	ld (0ed19h),a		;92f1   ; en el borde justo
	ld a,003h		;92f4   ; y a la derecha
deja_rumbo:
	ld (0a03eh),a		;92f6   ; el rumbo nuevo
	ret			;92f9
borde_recto:		; No se llega: el que baja recto no cambia de X y nace siempre dentro
	ld a,(0a03dh)		;92fa
	cp 002h		;92fd   ; solo la bola
	ret nz			;92ff
	ld hl,0a0bfh		;9300   ; la animacion de bajar recto
	ld (0ed1ch),hl		;9303
	ret			;9306
aro_y:		; Dos puntos hacia abajo
	ld a,(0ed18h)		;9307   ; la Y
	inc a			;930a   ; dos puntos
	inc a			;930b
	ld (0ed18h),a		;930c
	cp 0c2h		;930f   ; ha salido por abajo?
	ret c			;9311   ; no
	cp 0f0h		;9312   ; 240 o mas es por arriba: aun no ha entrado
	ret nc			;9314
	xor a			;9315   ; fuera: se queda libre
	ld (0a03dh),a		;9316   ; el estado
	ret			;9319
fijo_x:		; Dos puntos hacia su rumbo; si toca el borde, desaparece
	ld hl,0ed19h		;931a
	ld a,(0a03eh)		;931d   ; el rumbo
	cp 003h		;9320
	jr nz,fijo_izquierda		;9322   ; a la derecha, dos
	inc (hl)			;9324
	inc (hl)			;9325
fijo_izquierda:
	cp 007h		;9326   ; 7, a la izquierda
	jr nz,fijo_borde		;9328   ; a la izquierda, dos
	dec (hl)			;932a
	dec (hl)			;932b
fijo_borde:
	ld a,(hl)			;932c   ; la X nueva
	cp 008h		;932d   ; menos de 8
	jr c,fijo_fuera		;932f
	cp 0a9h		;9331   ; o de 169 en adelante
	ret c			;9333
fijo_fuera:
	ld a,0c0h		;9334   ; Y = 192: fuera de la pantalla
	dec hl			;9336   ; la Y va delante de la X
	ld (hl),a			;9337
	ret			;9338
fijo_y:		; Cuatro puntos hacia abajo
	ld a,(0ed18h)		;9339
	add a,004h		;933c   ; cuatro puntos
	ld (0ed18h),a		;933e
	cp 0c5h		;9341   ; ha salido?
	ret c			;9343
	cp 0f0h		;9344   ; o viene de arriba?
	ret nc			;9346
	xor a			;9347   ; fuera
	ld (0a03dh),a		;9348   ; el estado
	ret			;934b
rueda_x:		; Una de cada ocho veces da la vuelta sin llegar al borde
	call 0ed03h		;934c   ; azar | un numero de la tabla del azar
	and 007h		;934f   ; uno de cada ocho
	jp nz,rebota_x		;9351   ; las otras siete, como los aros
	ld a,(0a03eh)		;9354
	cp 003h		;9357   ; iba a la derecha?
	jr nz,rueda_a_la_derecha		;9359
	ld a,007h		;935b   ; pues a la izquierda
	ld (0a03eh),a		;935d   ; cambia el rumbo y se mueve
	jp rebota_x		;9360
rueda_a_la_derecha:
	ld a,003h		;9363   ; pues a la derecha
	ld (0a03eh),a		;9365   ; cambia el rumbo y se mueve
	jp rebota_x		;9368

; ----------------------------------------------------------------------
; ===== EL JUGADOR =====
; ----------------------------------------------------------------------
mueve_jugador:
	xor a			;936b   ; todavia no toca
	ld (0a03ch),a		;936c
	ld hl,0a0a0h		;936f   ; la cuenta
	ld a,(0a09fh)		;9372   ; cada cuantas vueltas se mueve, menos una: 1
	cp (hl)			;9375
	jr nz,jugador_ficha		;9376
	ld a,001h		;9378   ; le toca
	ld (0a03ch),a		;937a   ; como en los enemigos, bit 0
	ld a,0ffh		;937d   ; FF, que con el inc de abajo es 0
	ld (hl),a			;937f
jugador_ficha:
	ld hl,(0a28fh)		;9380   ; estado
	ld (0a03dh),hl		;9383   ; estado y rumbo
	ld hl,0a291h		;9386   ; y los ocho bytes de la ficha
	ld de,0ed18h		;9389
	ld bc,00008h		;938c
	ldir		;938f
	ld a,(0a03ch)		;9391   ; le toca?
	or a			;9394   ; 0: no se mira el mando
	call nz,lee_mando		;9395   ; lee el mando
	call 0ed00h		;9398   ; anima | pinta
	ld a,(0a03dh)		;939b
	cp 004h		;939e   ; estalla?
	jr nz,jugador_guarda		;93a0
	ld a,(0ed1eh)		;93a2   ; el paso
	ld l,a			;93a5
	ld a,(0ed1bh)		;93a6   ; y la cuenta
	or l			;93a9   ; aun no ha acabado
	jr nz,jugador_guarda		;93aa
	ld a,0c8h		;93ac   ; fuera de la pantalla
	ld (0ed18h),a		;93ae
	xor a			;93b1   ; estado 0: una nave menos
	ld (0a03dh),a		;93b2   ; el jugador ya no esta
jugador_guarda:
	ld hl,(0a03dh)		;93b5   ; la ficha, a su sitio
	ld (0a28fh),hl		;93b8   ; estado y rumbo
	ld hl,0ed18h		;93bb
	ld de,0a291h		;93be   ; la Y, la X y lo demas
	ld bc,00008h		;93c1
	ldir		;93c4
	ld hl,0a0a0h		;93c6
	inc (hl)			;93c9   ; una vuelta mas
	ret			;93ca
lee_mando:
	ld a,(0a03dh)		;93cb
	and 001h		;93ce   ; solo si vuela: estado 1
	ret z			;93d0
	ld a,001h		;93d1   ; el mando 1
	call 000d5h		;93d3   ; BIOS GTSTCK - Returns the joystick status
	or a			;93d6   ; 0: el mando esta quieto
	call z,000d5h		;93d7   ; BIOS GTSTCK - Returns the joystick status | si no, los cursores
	ld hl,0a03ah		;93da   ; lo de la ultima vez
	cp 003h		;93dd   ; solo hacen caso la derecha...
	jr nz,mando_izquierda		;93df
	cp (hl)			;93e1   ; ya iba a la derecha
	jr z,jugador_derecha		;93e2
	ld (hl),a			;93e4   ; apuntado
	ld hl,0a0e7h		;93e5   ; la nave inclinada a la derecha
	ld (0ed1ch),hl		;93e8   ; la tira
	xor a			;93eb   ; desde el primer dibujo
	ld (0ed1eh),a		;93ec   ; el paso
jugador_derecha:
	ld a,(0ed19h)		;93ef   ; la X
	add a,004h		;93f2   ; cuatro puntos
	jr topes		;93f4
mando_izquierda:
	cp 007h		;93f6   ; ...y la izquierda
	jr nz,jugador_quieto		;93f8
	cp (hl)			;93fa   ; ya iba a la izquierda
	jr z,jugador_izquierda		;93fb
	ld (hl),a			;93fd   ; apuntado
	ld hl,0a0efh		;93fe   ; inclinada a la izquierda
	ld (0ed1ch),hl		;9401   ; la tira
	xor a			;9404   ; desde el primer dibujo
	ld (0ed1eh),a		;9405
jugador_izquierda:
	ld a,(0ed19h)		;9408   ; la X
	sub 004h		;940b   ; cuatro puntos
	jr topes		;940d
jugador_quieto:
	cp (hl)			;940f   ; cualquier otra cosa es quieto
	jr z,jugador_misma_x		;9410   ; ya estaba quieto
	ld (hl),a			;9412
	ld hl,0a0dfh		;9413   ; la nave derecha
	ld (0ed1ch),hl		;9416   ; la tira
	xor a			;9419   ; desde el primer dibujo
	ld (0ed1eh),a		;941a
jugador_misma_x:
	ld a,(0ed19h)		;941d   ; no cambia
topes:
	cp 0a9h		;9420   ; a la derecha, 168
	jr c,tope_izquierdo		;9422
	ld a,0a8h		;9424
tope_izquierdo:
	cp 008h		;9426   ; a la izquierda, 8
	jr nc,deja_x		;9428
	ld a,008h		;942a
deja_x:
	ld (0ed19h),a		;942c   ; la X de la ficha en curso
	ret			;942f
mueve_disparo:		; Cuatro puntos hacia arriba
	ld a,(0a03ch)		;9430
	and 002h		;9433   ; le toca?
	ret z			;9435
	ld a,(0ed18h)		;9436   ; la Y
	cp 0c0h		;9439   ; entre 192 y 239: ha salido por arriba
	jr c,disparo_sube		;943b   ; aun no ha salido
	cp 0f0h		;943d
	jr nc,disparo_sube		;943f
	xor a			;9441   ; libre
	ld (0a03dh),a		;9442
	ret			;9445
disparo_sube:
	sub 004h		;9446   ; cuatro puntos
	ld (0ed18h),a		;9448   ; la Y nueva
	ret			;944b

; ----------------------------------------------------------------------
; ===== DISPARAR =====
; ----------------------------------------------------------------------
dispara:
	ld a,(0a28fh)		;944c
	and 003h		;944f   ; vuela?
	ret z			;9451
	ld a,001h		;9452   ; el boton del mando 1
	call 000d8h		;9454   ; BIOS GTTRIG - Returns current trigger status
	or a			;9457
	call z,000d8h		;9458   ; BIOS GTTRIG - Returns current trigger status | o la barra
	or a			;945b
	jr nz,dispara_apretado		;945c   ; apretado
	xor a			;945e   ; suelto: el siguiente ya vale
	ld (0a039h),a		;945f   ; boton suelto
	ret			;9462
dispara_apretado:
	ld a,(0a039h)		;9463   ; seguia apretado del anterior?
	or a			;9466
	ret nz			;9467   ; pues no: hay que soltar para volver a disparar
	dec a			;9468   ; (A = FF) apuntado
	ld (0a039h),a		;9469
	ld a,(0a092h)		;946c   ; dos disparos a la vez como mucho
	ld b,a			;946f
	ld hl,0a299h		;9470   ; sus fichas
dispara_hueco:
	ld a,(hl)			;9473   ; libre?
	or a			;9474
	jr nz,dispara_otro		;9475
	inc a			;9477   ; (A = 1) en marcha
	ld (hl),a			;9478   ; estado 1
	inc hl			;9479
	inc hl			;947a
	ex de,hl			;947b
	ld hl,(0a291h)		;947c   ; donde esta el jugador
	ld a,l			;947f
	sub 008h		;9480   ; ocho puntos por encima
	ld l,a			;9482
	ex de,hl			;9483
	ld (hl),e			;9484   ; Y
	inc hl			;9485
	ld (hl),d			;9486   ; X
	inc hl			;9487   ; a la ficha del disparo
	ex de,hl			;9488
	ld hl,(0a117h)		;9489   ; cada cuanto cambia el dibujo: 0, a cada vuelta
	ex de,hl			;948c
	ld (hl),e			;948d
	inc hl			;948e
	ld (hl),d			;948f
	inc hl			;9490
	ld de,0a0f7h		;9491   ; la animacion del disparo
	ld (hl),e			;9494
	inc hl			;9495
	ld (hl),d			;9496
	inc hl			;9497
	ld (hl),000h		;9498   ; desde el primer dibujo
	ld a,003h		;949a   ; sonido 3
	call 0e990h		;949c   ; suena | a sonar
	ret			;949f
dispara_otro:
	ld de,0000ah		;94a0   ; la ficha siguiente
	add hl,de			;94a3
	djnz dispara_hueco		;94a4   ; hasta dos
	ret			;94a6
mueve_disparo_enemigo:		; Cuatro puntos hacia abajo
	ld a,(0a03ch)		;94a7
	and 002h		;94aa   ; le toca?
	ret z			;94ac
	ld a,(0ed18h)		;94ad
	cp 0c0h		;94b0   ; entre 192 y 239: ha salido por abajo
	jr c,disparo_baja		;94b2
	cp 0f0h		;94b4
	jr nc,disparo_baja		;94b6
	xor a			;94b8   ; libre
	ld (0a03dh),a		;94b9
	ret			;94bc
disparo_baja:
	add a,004h		;94bd   ; cuatro puntos
	ld (0ed18h),a		;94bf   ; la Y nueva
	ret			;94c2
dispara_rueda:
	ld a,(0a02fh)		;94c3
	and 003h		;94c6   ; una de cada cuatro vueltas
	ret nz			;94c8
	ld a,(0a235h)		;94c9   ; hay rueda? Tambien vale si esta estallando
	or a			;94cc
	ret z			;94cd   ; no hay
	call 0ed03h		;94ce   ; azar | azar
	ld c,a			;94d1
	ld a,(0a0a6h)		;94d2   ; 3
	and c			;94d5   ; una vez de cada cuatro
	ret nz			;94d6
	ld a,(0a09ah)		;94d7   ; ocho disparos como mucho
	ld b,a			;94da
	ld hl,0a23fh		;94db   ; sus fichas
dispara_rueda_hueco:
	ld a,(hl)			;94de   ; libre?
	or a			;94df
	jr nz,dispara_rueda_otro		;94e0
	inc a			;94e2   ; (A = 1) en marcha
	ld (hl),a			;94e3   ; estado 1
	inc hl			;94e4
	inc hl			;94e5
	ex de,hl			;94e6
	ld hl,(0a237h)		;94e7   ; donde esta la rueda
	ld a,l			;94ea   ; la Y de la rueda
	add a,008h		;94eb   ; ocho puntos por debajo
	ld l,a			;94ed
	ex de,hl			;94ee
	ld (hl),e			;94ef   ; Y
	inc hl			;94f0
	ld (hl),d			;94f1   ; X
	inc hl			;94f2
	ex de,hl			;94f3
	ld hl,(0a119h)		;94f4   ; cada cuanto cambia el dibujo: 1
	ex de,hl			;94f7
	ld (hl),e			;94f8
	inc hl			;94f9
	ld (hl),d			;94fa
	inc hl			;94fb
	ld de,0a0ffh		;94fc   ; la animacion
	ld (hl),e			;94ff
	inc hl			;9500
	ld (hl),d			;9501
	inc hl			;9502
	ld (hl),000h		;9503   ; desde el primer dibujo
	ret			;9505
dispara_rueda_otro:
	ld de,0000ah		;9506   ; diez bytes por ficha
	add hl,de			;9509
	djnz dispara_rueda_hueco		;950a   ; hasta ocho
	ret			;950c

; ----------------------------------------------------------------------
; ===== QUIEN SALE Y CUANDO =====
; ----------------------------------------------------------------------
sale_rueda:
	ld a,(0a030h)		;950d   ; la parte alta del numero de vuelta
	ld b,a			;9510
	ld a,(0a0a5h)		;9511   ; 1
	and b			;9514   ; una de cada dos...
	ret nz			;9515   ; por ahora no
	ld a,(0a02fh)		;9516   ; ...y cuando la baja pasa por 0: cada 512 vueltas
	or a			;9519
	ret nz			;951a   ; por ahora no
	ld hl,0a235h		;951b   ; la rueda, solo hay una
	ld a,(hl)			;951e
	or a			;951f   ; todavia anda por ahi
	ret nz			;9520   ; una rueda cada vez
	inc (hl)			;9521   ; estado 1
	inc hl			;9522
	call 0ed03h		;9523   ; azar | azar
	and 001h		;9526   ; par o impar
	ld a,003h		;9528   ; a la derecha...
	jr nz,sale_rueda_pon		;952a
	add a,004h		;952c   ; ...o a la izquierda
sale_rueda_pon:
	ld (hl),a			;952e
	inc hl			;952f
	ld a,0f0h		;9530   ; Y = 240: 16 puntos por encima de la pantalla
	ld (hl),a			;9532   ; la Y
	call 0ed03h		;9533   ; azar | azar
	and 07fh		;9536
	add a,020h		;9538   ; X, de 32 a 159
	inc hl			;953a
	ld (hl),a			;953b   ; la X
	inc hl			;953c
	ex de,hl			;953d
	ld hl,(0a115h)		;953e   ; cada cuanto cambia el dibujo: 2
	ex de,hl			;9541
	ld (hl),e			;9542
	inc hl			;9543
	ld (hl),d			;9544
	ex de,hl			;9545
	ld hl,0a0d7h		;9546   ; su animacion
	ex de,hl			;9549
	inc hl			;954a
	ld (hl),e			;954b
	inc hl			;954c
	ld (hl),d			;954d   ; la tira
	inc hl			;954e
	ld (hl),000h		;954f   ; desde el primero
	ret			;9551
sale_aro:
	ld a,(0a02fh)		;9552   ; cada 16 vueltas
	and 00fh		;9555
	ret nz			;9557   ; no toca
	call 0ed03h		;9558   ; azar | azar
	ld b,a			;955b
	ld a,(0a0a3h)		;955c   ; 1
	and b			;955f   ; y una vez de cada dos
	ret nz			;9560   ; esta vez no
	ld a,(0a07ah)		;9561   ; cinco como mucho
	ld b,a			;9564   ; B, cuantas fichas se miran
	ld hl,0a1bdh		;9565   ; sus fichas
sale_aro_hueco:
	ld a,(hl)			;9568
	or a			;9569   ; libre?
	jr nz,sale_aro_otro		;956a   ; ocupada
	inc (hl)			;956c   ; estado 1
	inc hl			;956d
	call 0ed03h		;956e   ; azar | azar
	and 003h		;9571   ; uno de cada cuatro...
	jr nz,sale_aro_lado		;9573
	xor a			;9575   ; ...baja recto
	jr sale_aro_pon		;9576
sale_aro_lado:
	call 0ed03h		;9578   ; azar | los demas
	and 001h		;957b
	ld a,003h		;957d   ; a la derecha
	jr nz,sale_aro_pon		;957f
	add a,004h		;9581   ; o a la izquierda
sale_aro_pon:
	ld (hl),a			;9583   ; el rumbo
	inc hl			;9584
	ld a,0f0h		;9585   ; por encima de la pantalla
	ld (hl),a			;9587   ; la Y
	call 0ed03h		;9588   ; azar | azar
	and 07fh		;958b
	add a,020h		;958d   ; X, de 32 a 159
	inc hl			;958f
	ld (hl),a			;9590   ; la X
	inc hl			;9591
	ex de,hl			;9592
	ld hl,(0a10fh)		;9593   ; cada cuanto cambia el dibujo: 4
	ex de,hl			;9596
	ld (hl),e			;9597
	inc hl			;9598
	ld (hl),d			;9599
	inc hl			;959a
	ld de,0a0a7h		;959b   ; la animacion del aro
	ld (hl),e			;959e
	inc hl			;959f
	ld (hl),d			;95a0   ; la tira
	inc hl			;95a1
	ld (hl),000h		;95a2   ; desde el primero
	ret			;95a4
sale_aro_otro:
	ld de,0000ah		;95a5
	add hl,de			;95a8   ; diez bytes por ficha
	djnz sale_aro_hueco		;95a9   ; hasta cinco
	ret			;95ab
sale_fijo:
	ld a,(0a02fh)		;95ac
	and 003h		;95af   ; una de cada cuatro vueltas
	ret nz			;95b1   ; no toca
	ld a,(0a0a4h)		;95b2   ; 1
	ld b,a			;95b5
	call 0ed03h		;95b6   ; azar | azar
	and b			;95b9   ; y una vez de cada dos
	ret nz			;95ba   ; esta vez no
	ld a,(0a082h)		;95bb   ; dos como mucho
	ld b,a			;95be   ; B, cuantas fichas se miran
	ld hl,0a20dh		;95bf   ; sus fichas
sale_fijo_hueco:
	ld a,(hl)			;95c2
	or a			;95c3   ; libre?
	jr nz,sale_fijo_otro		;95c4   ; ocupada
	inc (hl)			;95c6   ; estado 1
	inc hl			;95c7
	call 0ed03h		;95c8   ; azar | azar
	and 001h		;95cb
	ld a,003h		;95cd   ; a la derecha
	jr nz,sale_fijo_pon		;95cf
	add a,004h		;95d1   ; o a la izquierda
sale_fijo_pon:
	ld (hl),a			;95d3   ; el rumbo
	inc hl			;95d4
	ld a,0f0h		;95d5   ; por encima de la pantalla
	ld (hl),a			;95d7   ; la Y
	call 0ed03h		;95d8   ; azar | azar
	and 07fh		;95db
	add a,020h		;95dd   ; X, de 32 a 159
	inc hl			;95df
	ld (hl),a			;95e0   ; la X
	inc hl			;95e1
	ex de,hl			;95e2
	ld hl,(0a113h)		;95e3   ; cada cuanto cambia el dibujo: 0
	ex de,hl			;95e6
	ld (hl),e			;95e7
	inc hl			;95e8
	ld (hl),d			;95e9
	ld de,00004h		;95ea   ; vuelve atras...
	or a			;95ed
	sbc hl,de		;95ee
	ld a,(hl)			;95f0   ; ...a mirar el rumbo
	inc de			;95f1
	add hl,de			;95f2   ; y de vuelta
	cp 003h		;95f3   ; a la derecha
	jr nz,sale_fijo_izquierda		;95f5
	ld de,0a0c7h		;95f7   ; el que va a la derecha
	jr sale_fijo_animacion		;95fa
sale_fijo_izquierda:
	ld de,0a0cfh		;95fc   ; el que va a la izquierda
sale_fijo_animacion:
	ld (hl),e			;95ff   ; guarda la animacion
	inc hl			;9600
	ld (hl),d			;9601   ; la tira
	inc hl			;9602   ; desde el primero
	xor a			;9603
	ld (hl),a			;9604
	ret			;9605
sale_fijo_otro:
	ld de,0000ah		;9606
	add hl,de			;9609   ; diez bytes por ficha
	djnz sale_fijo_hueco		;960a   ; hasta dos
	ret			;960c

; ----------------------------------------------------------------------
; ===== LOS DISPAROS DEL JUGADOR CONTRA LOS QUE CAEN DE UN SOLO TIRO =====
; ----------------------------------------------------------------------
choca_disparos:
	ld a,(0a082h)		;960d   ; los dos del tipo 2
	ld b,a			;9610
	ld ix,0a20dh		;9611   ; las fichas del tipo 2
	ld hl,0a12bh		;9615   ; 150 puntos
	ld a,005h		;9618   ; y el sonido 5
	ld (0a03ch),a		;961a
	call choca_grupo		;961d   ; los choques
	ld b,001h		;9620   ; la rueda
	ld ix,0a235h		;9622   ; la ficha de la rueda
	ld hl,0a132h		;9626   ; 1.000 puntos
	ld a,004h		;9629   ; y el sonido 4
	ld (0a03ch),a		;962b
	call choca_grupo		;962e   ; los choques
	ret			;9631
choca_grupo:		; B enemigos desde IX; HL, los puntos; 0xA03C, el sonido
	push bc			;9632   ; los disparos gastan B
	ld a,(ix+000h)		;9633   ; el estado
	and 003h		;9636   ; libre o estallando: fuera
	jr z,choca_otro		;9638
	ld a,(0a092h)		;963a   ; los dos disparos
	ld b,a			;963d
	ld iy,0a299h		;963e   ; las fichas de los disparos
choca_disparo:
	push bc			;9642
	ld a,(iy+000h)		;9643   ; el estado del disparo
	or a			;9646   ; no hay tal disparo
	jr z,choca_otro_disparo		;9647
	ld c,(iy+002h)		;9649   ; Y del disparo
	ld a,(ix+002h)		;964c   ; Y del enemigo
	add a,00bh		;964f
	sub c			;9651
	cp 017h		;9652   ; a 11 puntos o menos, arriba o abajo
	jr nc,choca_otro_disparo		;9654   ; lejos
	ld c,(iy+003h)		;9656   ; y lo mismo en X
	ld a,(ix+003h)		;9659
	add a,00bh		;965c
	sub c			;965e
	cp 017h		;965f   ; a 11 puntos o menos
	jr nc,choca_otro_disparo		;9661   ; lejos
	ld de,0a107h		;9663   ; los siete dibujos del estallido
	ld (ix+006h),e		;9666   ; la tira
	ld (ix+007h),d		;9669
	ld a,(0a11bh)		;966c   ; cada cuanto cambia: 2
	ld (ix+004h),a		;966f   ; el ritmo
	ld (ix+005h),a		;9672   ; y la cuenta, a punto de cambiar
	ld a,004h		;9675   ; estado 4: estalla
	ld (ix+000h),a		;9677
	xor a			;967a   ; desde el primer dibujo
	ld (ix+008h),a		;967b
	ld a,0f0h		;967e   ; Y = 240: el siguiente paso quita el disparo
	ld (iy+002h),a		;9680   ; la Y del disparo
	ld (iy+003h),a		;9683   ; y la X, por si acaso
	call suma_puntos		;9686   ; los puntos
	ld a,(0a03ch)		;9689   ; el sonido de este grupo
	call 0e990h		;968c   ; suena | y el sonido
choca_otro_disparo:
	ld de,0000ah		;968f
	add iy,de		;9692   ; el otro disparo
	pop bc			;9694   ; los que quedan
	djnz choca_disparo		;9695
choca_otro:
	ld de,0000ah		;9697
	add ix,de		;969a   ; el enemigo siguiente
	pop bc			;969c
	djnz choca_grupo		;969d   ; otro enemigo
	ret			;969f

; ----------------------------------------------------------------------
; ===== LOS DISPAROS CONTRA LOS AROS, QUE AGUANTAN DOS TIROS. Solo ellos cuentan para pasar de fase =====
; ----------------------------------------------------------------------
choca_aros:
	ld a,(0a07ah)		;96a0   ; cinco
	ld b,a			;96a3
	ld ix,0a1bdh		;96a4   ; sus fichas
choca_aro:
	push bc			;96a8
	ld a,(ix+000h)		;96a9   ; el estado
	and 003h		;96ac   ; libre o estallando
	jp z,choca_aro_otro		;96ae
	ld a,(0a092h)		;96b1   ; dos disparos: se mira contra los dos aunque el primero ya le haya dado
	ld b,a			;96b4
	ld iy,0a299h		;96b5   ; las fichas de los disparos
choca_aro_disparo:
	push bc			;96b9
	ld a,(iy+000h)		;96ba   ; el estado del disparo
	or a			;96bd   ; no hay tal disparo
	jp z,choca_aro_otro_disparo		;96be
	ld c,(iy+002h)		;96c1   ; Y del disparo
	ld a,(ix+002h)		;96c4   ; Y del aro
	add a,00bh		;96c7
	sub c			;96c9
	cp 017h		;96ca   ; a 11 puntos o menos
	jp nc,choca_aro_otro_disparo		;96cc   ; lejos
	ld c,(iy+003h)		;96cf   ; y lo mismo en X
	ld a,(ix+003h)		;96d2
	add a,00bh		;96d5
	sub c			;96d7
	cp 017h		;96d8   ; a 11 puntos o menos
	jp nc,choca_aro_otro_disparo		;96da   ; lejos
	ld a,(ix+000h)		;96dd   ; el estado
	cp 002h		;96e0   ; 2: ya se le habia dado (los ld de abajo no tocan Z)
	ld a,0f0h		;96e2
	ld (iy+002h),a		;96e4   ; fuera el disparo
	ld (iy+003h),a		;96e7   ; y la X, por si acaso
	ld a,(0a111h)		;96ea   ; el ritmo de la bola: 2
	ld c,a			;96ed
	ld hl,0a11dh		;96ee   ; 30 puntos
	ld a,007h		;96f1   ; sonido 7
	ld (0a03ch),a		;96f3   ; apuntado para luego
	ld a,002h		;96f6   ; estado 2
	jr nz,aro_tocado		;96f8   ; es el primer tiro. FALLO: tambien se llega aqui con el estado 4 si el otro disparo le da en la misma vuelta
	ld de,0a107h		;96fa   ; SEGUNDO TIRO: estalla
	ld (ix+006h),e		;96fd   ; la tira
	ld (ix+007h),d		;9700
	push hl			;9703   ; los puntos
	ld hl,(0a024h)		;9704   ; los que faltan para pasar de fase
	dec hl			;9707   ; uno menos. FALLO: de 0 pasa a FFFF, y 0x9B4F solo mira si es 0
	ld (0a024h),hl		;9708   ; de 16 bits
	ld hl,0a027h		;970b   ; las seis cifras de LEFT
	push de			;970e
	push bc			;970f
	ld de,0a071h		;9710   ; un 1
	push hl			;9713
	call 0ed09h		;9714   ; resta_cifras | lo resta
	ld hl,01809h		;9717   ; fila 9, columna 24 de los patrones: el panel, bajo LEFT
	ld (0ef99h),hl		;971a   ; fila y columna
	pop hl			;971d
	call 0ed12h		;971e   ; pinta_cifras | lo pinta
	pop bc			;9721
	pop de			;9722
	pop hl			;9723
	ld a,(0a11bh)		;9724   ; el ritmo del estallido: 2
	ld c,a			;9727
	ld a,006h		;9728   ; sonido 6
	ld (0a03ch),a		;972a   ; apuntado para luego
	ld a,004h		;972d   ; estado 4: estalla
	ld hl,0a124h		;972f   ; 50 puntos
aro_tocado:
	ld (ix+004h),c		;9732   ; cada cuanto cambia el dibujo
	ld (ix+005h),c		;9735   ; la cuenta, a punto de cambiar
	ld (ix+000h),a		;9738   ; el estado nuevo
	push af			;973b
	call suma_puntos		;973c   ; los puntos
	ld a,(0a03ch)		;973f   ; el que toco
	call 0e990h		;9742   ; suena | y el sonido
	pop af			;9745
	cp 004h		;9746   ; si estalla, su animacion ya esta puesta
	jr z,aro_empieza		;9748
	ld a,(ix+001h)		;974a   ; la bola: segun el rumbo
	cp 003h		;974d
	jr nz,bola_izquierda		;974f
	ld de,0a0b7h		;9751   ; a la derecha
	jr bola_animacion		;9754
bola_izquierda:
	cp 007h		;9756   ; 7, izquierda
	jr nz,bola_recta		;9758   ; a la izquierda
	ld de,0a0afh		;975a
	jr bola_animacion		;975d
bola_recta:
	ld de,0a0bfh		;975f   ; las tres animaciones son iguales
bola_animacion:
	ld (ix+006h),e		;9762   ; la tira
	ld (ix+007h),d		;9765
aro_empieza:
	xor a			;9768
	ld (ix+008h),a		;9769   ; desde el primer dibujo
choca_aro_otro_disparo:
	ld de,0000ah		;976c
	add iy,de		;976f   ; el otro disparo
	pop bc			;9771
	dec b			;9772
	jp nz,choca_aro_disparo		;9773   ; hasta dos (no llega con djnz)
choca_aro_otro:
	ld de,0000ah		;9776
	add ix,de		;9779   ; el aro siguiente
	pop bc			;977b
	dec b			;977c
	jp nz,choca_aro		;977d   ; hasta cinco
	ret			;9780

; ----------------------------------------------------------------------
; ===== LO QUE TOCA AL JUGADOR =====
; ----------------------------------------------------------------------
choca_jugador:
	ld a,(0a28fh)		;9781   ; el estado del jugador
	and 001h		;9784   ; solo si vuela
	ret z			;9786
	ld ix,0a1bdh		;9787   ; las 21 fichas seguidas: aros, tipo 2, rueda y sus disparos
	ld b,015h		;978b   ; 21
choca_jugador_uno:
	ld a,(ix+000h)		;978d
	and 003h		;9790   ; libre o estallando: no hace nada
	jr z,choca_jugador_otro		;9792   ; no hay nadie
	ld c,(ix+002h)		;9794   ; Y
	ld a,(0a291h)		;9797   ; la del jugador
	add a,00bh		;979a
	sub c			;979c
	cp 017h		;979d   ; a 11 puntos o menos
	jr nc,choca_jugador_otro		;979f   ; lejos
	ld c,(ix+003h)		;97a1   ; X
	ld a,(0a292h)		;97a4
	add a,00bh		;97a7
	sub c			;97a9   ; X del enemigo
	cp 017h		;97aa   ; a 11 puntos o menos
	jr nc,choca_jugador_otro		;97ac
	ld a,004h		;97ae   ; estado 4: estalla
	ld (0a28fh),a		;97b0   ; el del jugador
	ld hl,0a107h		;97b3   ; el estallido
	ld (0a295h),hl		;97b6   ; la tira
	ld a,(0a11bh)		;97b9   ; su ritmo
	ld l,a			;97bc
	ld h,a			;97bd
	ld (0a293h),hl		;97be   ; ritmo y cuenta
	xor a			;97c1   ; desde el primer dibujo
	ld (0a297h),a		;97c2   ; el paso
	ld a,008h		;97c5   ; sonido 8
	call 0e990h		;97c7   ; suena
	ret			;97ca   ; el que le ha dado sigue su camino
choca_jugador_otro:
	ld de,0000ah		;97cb   ; diez bytes por ficha
	add ix,de		;97ce
	djnz choca_jugador_uno		;97d0   ; las 21
	ret			;97d2

; ----------------------------------------------------------------------
; ===== PANEL Y ROTULOS =====
; ----------------------------------------------------------------------
nombres_del_panel:		; Las 8 columnas de la derecha: los nombres 0 a 63 en cada tercio
	ld a,(0ef98h)		;97d3   ; guarda el modo
	push af			;97d6
	ld a,002h		;97d7   ; modo 2: por nombres, de 8 en 8
	ld (0ef98h),a		;97d9
	ld l,000h		;97dc   ; fila 0
	ld e,l			;97de   ; nombre 0
	ld b,018h		;97df   ; 24 filas
panel_fila:
	push bc			;97e1
	ld h,018h		;97e2   ; de la columna 24
	ld b,008h		;97e4   ; a la 31
panel_casilla:
	ld a,e			;97e6
	and 03fh		;97e7   ; 64 nombres por tercio
	ld (0ef99h),hl		;97e9   ; fila y columna en curso
	push hl			;97ec
	ld l,a			;97ed
	ld h,000h		;97ee
	ld (0ef9dh),hl		;97f0   ; nombre en curso
	push bc			;97f3
	push de			;97f4
	call 0ef86h		;97f5   ; pon_ficha | lo escribe
	pop de			;97f8
	pop bc			;97f9
	pop hl			;97fa
	inc h			;97fb
	inc e			;97fc   ; nombre siguiente
	djnz panel_casilla		;97fd   ; las ocho
	inc l			;97ff   ; fila siguiente
	pop bc			;9800
	djnz panel_fila		;9801   ; las 24
	pop af			;9803   ; el modo de antes
	ld (0ef98h),a		;9804
	ret			;9807
rotulos:		; Lista: cuantos; y de cada uno un 0, fila, columna, color y letras
	ld b,(hl)			;9808   ; cuantos
rotulo:
	push bc			;9809   ; cpir gasta BC
	xor a			;980a
	ld b,a			;980b
	ld c,a			;980c
	cpir		;980d   ; busca el 0 que acaba el anterior
	ld e,(hl)			;980f   ; fila
	inc hl			;9810
	ld d,(hl)			;9811   ; columna
	inc hl			;9812
	ld a,(hl)			;9813
	ld (0efa1h),a		;9814   ; color
	inc hl			;9817
	ex de,hl			;9818
	ld (0ef99h),hl		;9819
	ex de,hl			;981c   ; guarda por donde va
	push hl			;981d
	call 0ed0ch		;981e   ; pinta_texto | pinta hasta el 0 siguiente
	pop hl			;9821   ; HL sigue en la lista
	pop bc			;9822
	djnz rotulo		;9823
	ret			;9825
escudo_de_pony:		; Las ocho piezas del escudo, en dos filas de cuatro
	ld a,(0ef98h)		;9826
	push af			;9829   ; guarda el modo
	ld a,0adh		;982a   ; 0xADF8: el juego de letras
	ld (0efa4h),a		;982c   ; byte bajo del puntero al juego de dibujos
	xor a			;982f   ; el color de cada pieza, el suyo
	ld (0efa1h),a		;9830
	ld (0ef98h),a		;9833   ; modo 0
	ld hl,01211h		;9836   ; fila 17, columna 18 de los patrones: el panel
	ld (0ef99h),hl		;9839   ; fila y columna
	ld de,09904h		;983c   ; 44, 46, 48 y 50
	call pinta_cuatro		;983f   ; las cuatro de arriba
	ld a,01ah		;9842   ; la fila de abajo
	ld (0ef9ah),a		;9844   ; columna 26: una fila mas abajo del panel
	ld de,09908h		;9847   ; 45, 47, 49 y 51
	call pinta_cuatro		;984a   ; las cuatro de abajo
	pop af			;984d
	ld (0ef98h),a		;984e
	ld a,0afh		;9851   ; 0xAFF8: otra vez los dibujos del juego
	ld (0efa4h),a		;9853
	ret			;9856
pinta_cuatro:		; Cuatro letras seguidas desde DE
	ld b,004h		;9857
	xor a			;9859
	ld (0efa0h),a		;985a   ; la parte alta, a 0
pinta_cuatro_una:
	push bc			;985d
	ld a,(de)			;985e   ; que pieza
	ld (0ef9fh),a		;985f
	push de			;9862
	call 0ef8fh		;9863   ; pon_letra | la pinta
	pop de			;9866
	ld hl,0ef9ah		;9867
	inc de			;986a
	inc (hl)			;986b   ; columna siguiente
	pop bc			;986c
	djnz pinta_cuatro_una		;986d   ; las cuatro
	ret			;986f
rotulo_del_panel:		; WAR HEAD: las fichas 1 a 4
	ld a,003h		;9870   ; modo 3
	ld (0ef98h),a		;9872
	ld hl,01800h		;9875   ; fila 0, columna 24
	ld (0ef99h),hl		;9878   ; fila 0
	ld hl,00011h		;987b   ; sitio 17: los 16 primeros son del panel, asi que es la ficha 1
	ld (0ef9dh),hl		;987e   ; ficha en curso
	ld b,004h		;9881   ; cuatro
rotulo_del_panel_una:
	push bc			;9883
	call 0ef86h		;9884   ; pon_ficha | la pone
	ld hl,(0ef9dh)		;9887
	inc hl			;988a
	ld (0ef9dh),hl		;988b   ; la siguiente
	ld a,(0ef9ah)		;988e
	inc a			;9891   ; dos columnas mas alla
	inc a			;9892
	ld (0ef9ah),a		;9893   ; la columna
	pop bc			;9896
	djnz rotulo_del_panel_una		;9897   ; las cuatro
	ret			;9899

; ----------------------------------------------------------------------
; DATOS lista_del_panel: Siete rotulos: HIGH y SCORE (un solo texto que salta
;   de linea), SCORE, STAGE, LEFT, BEAM y dos ceros
;   0x989a..0x98d9  (63 bytes)
DATA_lista_del_panel:
	defb 007h	; 989a
	defb 000h	; 989b
	defb 000h,019h,060h	; 989c
	defb 048h,049h,047h,048h,020h,020h,020h,020h,053h,043h,04fh,052h,045h	; 989f  HIGH    SCORE
	defb 000h	; 98ac
	defb 001h,019h,060h	; 98ad
	defb 053h,043h,04fh,052h,045h	; 98b0
	defb 000h	; 98b5
	defb 008h,019h,070h	; 98b6
	defb 053h,054h,041h,047h,045h	; 98b9
	defb 000h	; 98be
	defb 009h,011h,070h	; 98bf
	defb 04ch,045h,046h,054h	; 98c2
	defb 000h	; 98c6
	defb 010h,011h,050h	; 98c7
	defb 042h,045h,041h,04dh	; 98ca
	defb 000h	; 98ce
	defb 001h,00fh,0f0h	; 98cf
	defb 030h	; 98d2
	defb 000h	; 98d3
	defb 008h,007h,0f0h	; 98d4
	defb 030h	; 98d7
	defb 000h	; 98d8

; ======================================================================
; CODIGO 0x98d9..0x9904  (43 bytes)
; ======================================================================


suma_puntos:		; HL: un byte con los puntos entre 10 y seis cifras. Se llevan dos cuentas: una en binario y otra en cifras
	push de			;98d9
	push bc			;98da
	push hl			;98db
	ld e,(hl)			;98dc   ; los puntos, en binario
	ld d,000h		;98dd   ; el primer byte
	push hl			;98df
	ld hl,(0a009h)		;98e0   ; con esta cuenta se miran el record y la nave de regalo
	add hl,de			;98e3
	ld (0a009h),hl		;98e4   ; FALLO: a los 655.360 puntos da la vuelta a 0
	pop hl			;98e7
	inc hl			;98e8   ; y detras, las cifras
	ex de,hl			;98e9   ; las seis cifras
	ld hl,0a00ch		;98ea   ; las de la pantalla
	push hl			;98ed
	call 0ed06h		;98ee   ; suma_cifras | las suma
	ld hl,00008h		;98f1   ; fila 8, columna 0 de los patrones: el panel, bajo SCORE
	ld (0ef99h),hl		;98f4
	pop hl			;98f7
	ld a,0f0h		;98f8   ; blanco
	ld (0efa1h),a		;98fa
	call 0ed12h		;98fd   ; pinta_cifras | las pinta; el cero del final es fijo
	pop hl			;9900
	pop bc			;9901
	pop de			;9902
	ret			;9903

; ----------------------------------------------------------------------
; DATOS piezas_del_escudo: Que letra es cada una de las ocho piezas del escudo
;   0x9904..0x990c  (8 bytes)
DATA_piezas_del_escudo:
	defb 02ch,02eh,030h,032h	; 9904
	defb 02dh,02fh,031h,033h	; 9908

; ----------------------------------------------------------------------
; DATOS hueco_1: Sin uso: FF 00 repetido, lo que habia en la memoria al
;   guardar el programa
;   0x990c..0x9a00  (244 bytes)
DATA_hueco_1:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 990c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 991c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 992c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 993c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 994c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 995c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 996c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 997c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 998c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 999c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 99ac  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 99bc  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 99cc  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 99dc  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 99ec  ................
	defb 0ffh,000h,0ffh,000h	; 99fc

; ======================================================================
; CODIGO 0x9a00..0x9c1b  (539 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE: el BASIC entra aqui con A=USR(0) y ya no vuelve =====
; ----------------------------------------------------------------------
arranque:
	ld a,00fh		;9a00   ; FORCLR = 15
	ld (0f3e9h),a		;9a02
	ld hl,00000h		;9a05   ; BAKCLR y BDRCLR = 0: fondo y borde negros
	ld (0f3eah),hl		;9a08
	call 0e993h		;9a0b   ; engancha_sonido | engancha el sonido
	ld hl,0a000h		;9a0e   ; a cero las 45 primeras variables: records, puntos, cifras
	ld b,02dh		;9a11
	xor a			;9a13
arranque_borra:
	ld (hl),a			;9a14
	inc hl			;9a15   ; 45
	djnz arranque_borra		;9a16

; ----------------------------------------------------------------------
; ===== PRESENTACION =====
; ----------------------------------------------------------------------
presentacion:
	xor a			;9a18
	ld (0a03bh),a		;9a19   ; la nave de regalo, por dar
	call 00072h		;9a1c   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels) | SCREEN 2
	call 00041h		;9a1f   ; BIOS DISSCR - Inhibits the screen display | a oscuras mientras pinta
	ld hl,0a041h		;9a22   ; HIROFUMI INO: un rotulo suelto entre las variables
	call pinta_rotulos		;9a25   ; pinta los dos grupos de textos
	ld hl,09c1bh		;9a28   ; COPYRIGHT, ALL WRITTEN BY HAPPY END, GAME DESIGN, BY y PRESS SPACE KEY
	call pinta_rotulos		;9a2b
	ld a,001h		;9a2e   ; modo 1: directo a los patrones, en fichas de 16 x 16
	ld (0ef98h),a		;9a30
	ld hl,00c03h		;9a33   ; fila 3, columna 12
	ld (0ef99h),hl		;9a36   ; fila y columna
	ld hl,00001h		;9a39   ; las fichas 1 a 4: WAR HEAD
	ld (0ef9dh),hl		;9a3c   ; ficha en curso
	ld b,004h		;9a3f   ; cuatro
presentacion_ficha:
	push bc			;9a41
	call 0ef86h		;9a42   ; pon_ficha | la pinta
	ld hl,0ef9dh		;9a45
	inc (hl)			;9a48   ; ficha siguiente
	ld hl,0ef9ah		;9a49
	inc (hl)			;9a4c   ; dos columnas mas alla
	inc (hl)			;9a4d
	pop bc			;9a4e
	djnz presentacion_ficha		;9a4f   ; las cuatro
	call 00044h		;9a51   ; BIOS ENASCR - Displays the screen | enciende la pantalla
espera_barra:
	ld a,001h		;9a54   ; el boton del mando 1
	call 000d8h		;9a56   ; BIOS GTTRIG - Returns current trigger status | GTTRIG da FF si esta apretado
	or a			;9a59
	call z,000d8h		;9a5a   ; BIOS GTTRIG - Returns current trigger status | o la barra
	jr z,espera_barra		;9a5d   ; ni uno ni otro
	call 00072h		;9a5f   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels) | SCREEN 2 otra vez
	call 00041h		;9a62   ; BIOS DISSCR - Inhibits the screen display | a oscuras
	call prepara_partida		;9a65   ; la pantalla de la partida
	call pinta_fondo		;9a68   ; el fondo
	call pinta_record		;9a6b   ; el record
	call 00044h		;9a6e   ; BIOS ENASCR - Displays the screen
	ld hl,0a009h		;9a71   ; a cero puntos y cifras (0xA009-0xA01A)
	xor a			;9a74
	ld b,012h		;9a75
partida_borra:
	ld (hl),a			;9a77
	inc hl			;9a78   ; 18
	djnz partida_borra		;9a79
	ld a,(0a06ah)		;9a7b   ; tres naves
	ld (0a01bh),a		;9a7e   ; las que quedan
	ld hl,0a06bh		;9a81   ; y sus cifras
	ld de,0a01eh		;9a84
	ld bc,00006h		;9a87
	ldir		;9a8a
	call pinta_naves		;9a8c   ; las pinta
	ld hl,058a0h		;9a8f   ; Y = 160, X = 88
	ld (0a291h),hl		;9a92   ; la ficha del jugador

; ----------------------------------------------------------------------
; ===== UNA FASE =====
; ----------------------------------------------------------------------
fase:
	ld hl,0a015h		;9a95   ; las cifras de STAGE
	ld de,0a071h		;9a98   ; mas 1
	call 0ed06h		;9a9b   ; suma_cifras
	ld hl,(0a012h)		;9a9e   ; y en binario, que no lo lee nadie: ninguna fase es distinta de otra
	inc hl			;9aa1   ; una mas
	ld (0a012h),hl		;9aa2
	ld hl,00009h		;9aa5   ; fila 9, columna 0: el panel, bajo STAGE
	ld (0ef99h),hl		;9aa8
	ld a,0f0h		;9aab   ; blanco
	ld (0efa1h),a		;9aad
	ld hl,0a015h		;9ab0
	call 0ed12h		;9ab3   ; pinta_cifras | las pinta
	ld a,(0a063h)		;9ab6   ; 20: los aros que hay que romper
	ld l,a			;9ab9
	ld h,000h		;9aba
	ld (0a024h),hl		;9abc   ; siempre 20
	ld hl,0a064h		;9abf   ; y sus cifras
	ld de,0a027h		;9ac2
	ld bc,00006h		;9ac5
	push de			;9ac8
	ldir		;9ac9
	ld hl,01809h		;9acb   ; fila 9, columna 24: el panel, bajo LEFT
	ld (0ef99h),hl		;9ace
	pop hl			;9ad1
	call 0ed12h		;9ad2   ; pinta_cifras | las pinta
otra_nave:		; Tambien se vuelve aqui al perder una nave, sin tocar STAGE ni LEFT
	ld hl,0a1bfh		;9ad5   ; la Y de las 21 fichas de enemigos
	ld a,0c0h		;9ad8   ; 192: fuera de la pantalla
	ld de,0000ah		;9ada   ; de ficha en ficha
	ld b,015h		;9add   ; 21
quita_enemigos:
	ld (hl),a			;9adf
	add hl,de			;9ae0
	djnz quita_enemigos		;9ae1
	ld hl,0a29bh		;9ae3   ; los 8 disparos del jugador
	dec de			;9ae6
	ld a,0efh		;9ae7   ; Y = 239
	ld b,008h		;9ae9
quita_disparos:
	ld (hl),a			;9aeb
	inc hl			;9aec
	ld (hl),0c8h		;9aed   ; X = 200
	add hl,de			;9aef   ; la ficha siguiente
	djnz quita_disparos		;9af0
	ld a,001h		;9af2   ; el jugador, en marcha
	ld (0a28fh),a		;9af4
	ld hl,0a0dfh		;9af7   ; nave derecha
	ld (0a295h),hl		;9afa   ; la tira
	ld a,07fh		;9afd   ; todo se mueve
	ld (0a02dh),a		;9aff   ; los siete interruptores
	ld a,010h		;9b02   ; pero no sale nadie: solo se puede disparar
	ld (0a02eh),a		;9b04
	call cien_vueltas		;9b07   ; cien vueltas asi
	ld a,007h		;9b0a   ; R#7 del PSG = 38: tres tonos y ningun ruido
	ld e,038h		;9b0c
	call 00093h		;9b0e   ; BIOS WRTPSG - Writes data to PSG-register | el mezclador del PSG
	ld e,000h		;9b11   ; el canal C, mudo
	ld a,00ah		;9b13
	call 00093h		;9b15   ; BIOS WRTPSG - Writes data to PSG-register | R#10
	ld a,07fh		;9b18   ; y ahora si: salen todos
	ld (0a02eh),a		;9b1a   ; los que salen

; ----------------------------------------------------------------------
; ===== EL BUCLE DE LA PARTIDA =====
; ----------------------------------------------------------------------
bucle:
	call una_vuelta		;9b1d   ; una vuelta
	ld a,(0a03bh)		;9b20   ; la nave de regalo
	or a			;9b23   ; ya esta dada
	jr nz,bucle_fase		;9b24
	ld hl,(0a03fh)		;9b26   ; 1.000: son 10.000 puntos
	ex de,hl			;9b29
	ld hl,(0a009h)		;9b2a   ; los puntos
	or a			;9b2d
	sbc hl,de		;9b2e   ; llega?
	jr c,bucle_fase		;9b30   ; no
	ld a,002h		;9b32   ; sonido 2
	call 0e990h		;9b34   ; suena
	ld a,(0a01bh)		;9b37   ; una nave mas
	inc a			;9b3a
	ld (0a01bh),a		;9b3b   ; las que quedan
	ld hl,0a01eh		;9b3e   ; y en sus cifras
	ld de,0a071h		;9b41
	call 0ed06h		;9b44   ; suma_cifras | mas uno
	call pinta_naves		;9b47   ; las pinta
	ld a,001h		;9b4a   ; dada: solo hay una por partida
	ld (0a03bh),a		;9b4c
bucle_fase:
	ld a,(0a024h)		;9b4f   ; el byte bajo de los que faltan
	or a			;9b52
	jr nz,bucle_jugador		;9b53   ; quedan
	ld a,001h		;9b55   ; FASE HECHA: sonido 1
	call 0e990h		;9b57   ; suena
	xor a			;9b5a
	ld (0a02eh),a		;9b5b   ; no sale nadie
	ld (0a02dh),a		;9b5e   ; y nada se mueve
	ld hl,(0a009h)		;9b61   ; los puntos
	ex de,hl			;9b64
	ld hl,(0a05bh)		;9b65   ; 100: mil puntos de premio
	add hl,de			;9b68
	ld (0a009h),hl		;9b69
	ld hl,0a00ch		;9b6c   ; sus cifras
	ld de,0a05dh		;9b6f
	call 0ed06h		;9b72   ; suma_cifras
	ld hl,00008h		;9b75
	ld (0ef99h),hl		;9b78   ; fila y columna
	ld a,0f0h		;9b7b
	ld (0efa1h),a		;9b7d
	ld hl,0a00ch		;9b80   ; las de los puntos
	call 0ed12h		;9b83   ; pinta_cifras | las pinta
	call espera		;9b86   ; espera
	jp fase		;9b89   ; a la siguiente
bucle_jugador:
	ld a,(0a28fh)		;9b8c   ; vuela o estalla?
	or a			;9b8f
	jr nz,mira_stop		;9b90
	ld (0a02eh),a		;9b92   ; NAVE PERDIDA: no sale nadie (A = 0)
	ld a,007h		;9b95   ; los tres canales a tono
	ld e,038h		;9b97
	call 00093h		;9b99   ; BIOS WRTPSG - Writes data to PSG-register | el mezclador del PSG
	ld e,000h		;9b9c   ; el canal C, mudo
	ld a,00ah		;9b9e
	call 00093h		;9ba0   ; BIOS WRTPSG - Writes data to PSG-register | R#10
	call cien_vueltas		;9ba3   ; cien vueltas mas: lo que hay sigue moviendose
	ld hl,058a0h		;9ba6   ; en su sitio de salida
	ld (0a291h),hl		;9ba9   ; la ficha del jugador
	xor a			;9bac
	ld (0a02dh),a		;9bad   ; todo quieto
	ld hl,0a01eh		;9bb0   ; las cifras de BEAM
	ld de,0a071h		;9bb3
	call 0ed09h		;9bb6   ; resta_cifras | menos 1
	call pinta_naves		;9bb9   ; las pinta
	ld a,(0a01bh)		;9bbc   ; y la cuenta
	dec a			;9bbf
	ld (0a01bh),a		;9bc0   ; las que quedan
	or a			;9bc3
	jp nz,otra_nave		;9bc4   ; quedan naves: se sigue la fase donde estaba
	ld hl,(0a000h)		;9bc7   ; FINAL DE PARTIDA: el record
	ex de,hl			;9bca
	ld hl,(0a009h)		;9bcb   ; los puntos
	or a			;9bce
	sbc hl,de		;9bcf   ; los supera?
	jr c,fin_de_partida		;9bd1   ; no: el record se queda
	ld hl,0a009h		;9bd3
	ld de,0a000h		;9bd6
	ld bc,00009h		;9bd9   ; los dos del binario y las siete cifras
	ldir		;9bdc
fin_de_partida:
	call 00072h		;9bde   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels) | SCREEN 2
	call 00041h		;9be1   ; BIOS DISSCR - Inhibits the screen display
	ld hl,09c82h		;9be4   ; GAME OVER
	call pinta_rotulos		;9be7   ; lo pinta
	call 00044h		;9bea   ; BIOS ENASCR - Displays the screen | lo ensena
	call espera		;9bed   ; espera
	jp presentacion		;9bf0   ; a la presentacion
mira_stop:
	ld a,007h		;9bf3   ; fila 7 del teclado
	call 00141h		;9bf5   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	and 010h		;9bf8   ; bit 4: STOP
	jp nz,bucle		;9bfa   ; suelta: otra vuelta

; ----------------------------------------------------------------------
; ----- PAUSA con STOP -----
; ----------------------------------------------------------------------
pausa_suelta:		; Espera a que la suelten
	ld a,007h		;9bfd
	call 00141h		;9bff   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	and 010h		;9c02   ; bit 4, STOP
	jr z,pausa_suelta		;9c04   ; sigue apretada
pausa:		; Hasta que la vuelvan a apretar
	ld a,007h		;9c06
	call 00141h		;9c08   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	and 010h		;9c0b
	jr nz,pausa		;9c0d   ; sigue suelta
pausa_suelta_2:		; y a soltar
	ld a,007h		;9c0f
	call 00141h		;9c11   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	and 010h		;9c14
	jr z,pausa_suelta_2		;9c16   ; sigue apretada
	jp bucle		;9c18   ; y se sigue donde estaba

; ----------------------------------------------------------------------
; DATOS textos_presentacion: Cinco rotulos; el ^ es el simbolo (C), y el [ es
;   un punto
;   0x9c1b..0x9c82  (103 bytes)
DATA_textos_presentacion:
	defb 005h	; 9c1b
	defb 000h	; 9c1c
	defb 015h,001h,0f0h	; 9c1d
	defb 043h,04fh,050h,059h,052h,049h,047h,048h,054h,020h,05eh,020h,031h,039h,038h,035h,020h,042h,059h,020h,050h,04fh,04eh,059h,020h,049h,04eh,043h	; 9c20  COPYRIGHT ^ 1985 BY PONY INC
	defb 05bh	; 9c3c
	defb 000h,00fh,004h	; 9c3d
	defb 040h,041h,04ch,04ch,020h,057h,052h,049h,054h,054h,045h,04eh,020h,042h,059h,020h,048h,041h,050h,050h,059h,020h,045h,04eh	; 9c40  @ALL WRITTEN BY HAPPY EN
	defb 044h	; 9c58
	defb 000h,008h,00ah	; 9c59
	defb 0b0h,047h,041h,04dh,045h,020h,044h,045h,053h,049h,047h	; 9c5c  .GAME DESIG
	defb 04eh	; 9c67
	defb 000h,00ah,00fh	; 9c68
	defb 0b0h,042h	; 9c6b
	defb 059h	; 9c6d
	defb 000h,012h,008h	; 9c6e
	defb 070h,050h,052h,045h,053h,053h,020h,053h,050h,041h,043h,045h,020h,04bh,045h	; 9c71  pPRESS SPACE KE
	defb 059h	; 9c80
	defb 000h	; 9c81

; ----------------------------------------------------------------------
; DATOS texto_game_over: GAME OVER
;   0x9c82..0x9c91  (15 bytes)
DATA_texto_game_over:
	defb 001h	; 9c82
	defb 000h	; 9c83
	defb 00bh,00bh,0f0h	; 9c84
	defb 047h,041h,04dh,045h,020h,04fh,056h,045h,052h	; 9c87  GAME OVER
	defb 000h	; 9c90

; ======================================================================
; CODIGO 0x9c91..0x9cce  (61 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PIEZAS SUELTAS DEL PANEL =====
; ----------------------------------------------------------------------
pinta_record:
	ld hl,00801h		;9c91   ; fila 1, columna 8: el panel, bajo HIGH SCORE
	ld (0ef99h),hl		;9c94   ; fila y columna
	ld a,0f0h		;9c97   ; blanco
	ld (0efa1h),a		;9c99
	ld hl,0a003h		;9c9c   ; las cifras del record
	jp 0ed12h		;9c9f   ; pinta_cifras | pinta y vuelve
espera:		; Diez veces 65.536 vueltas en balde
	ld b,00ah		;9ca2   ; diez
espera_otra:
	ld de,00000h		;9ca4
espera_vuelta:
	dec de			;9ca7
	ld a,d			;9ca8
	or e			;9ca9   ; hasta que DE vuelve a 0
	jr nz,espera_vuelta		;9caa
	djnz espera_otra		;9cac   ; las diez
	ret			;9cae
pinta_naves:
	ld hl,01810h		;9caf   ; fila 16, columna 24: el panel, bajo BEAM
	ld (0ef99h),hl		;9cb2   ; fila y columna
	ld a,0f0h		;9cb5   ; blanco
	ld (0efa1h),a		;9cb7
	ld hl,0a01eh		;9cba   ; las cifras de las naves
	jp 0ed12h		;9cbd   ; pinta_cifras | pinta y vuelve
cien_vueltas:
	ld hl,00064h		;9cc0   ; 100
cien_vueltas_una:
	push hl			;9cc3   ; la vuelta gasta HL
	call una_vuelta		;9cc4   ; una vuelta de la partida
	pop hl			;9cc7
	dec hl			;9cc8
	ld a,l			;9cc9
	or h			;9cca
	jr nz,cien_vueltas_una		;9ccb   ; hasta 0
	ret			;9ccd

; ----------------------------------------------------------------------
; DATOS hueco_2: Sin uso: lo que habia en la memoria al guardar el programa
;   0x9cce..0xa000  (818 bytes)
DATA_hueco_2:
	defb 040h,041h,0feh,0bfh,0ffh,0bfh,0ffh,0bfh,0feh,0bfh,0ffh,0bfh,0feh,0bfh,0ffh,0bfh	; 9cce  @A..............
	defb 0ffh,0bfh,041h,040h,040h,040h,040h,040h,041h,040h,041h,040h,041h,040h,040h,040h	; 9cde  ..A@@@@@A@A@A@@@
	defb 041h,000h,0bfh,0beh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,0bfh,0feh,0bfh,0ffh,0bfh,0ffh	; 9cee  A...............
	defb 0bfh,0ffh,000h,050h,001h,040h,001h,040h,001h,040h,001h,040h,001h,040h,001h,040h	; 9cfe  ...P.@.@.@.@.@.@
	defb 001h,040h,0bfh,0feh,0bfh,0feh,0bfh,0ffh,0bfh,0ffh,0bfh,0feh,0bfh,0ffh,0bfh,0feh	; 9d0e  .@..............
	defb 0bfh,0ffh,040h,010h,040h,000h,040h,010h,040h,000h,040h,010h,040h,000h,040h,010h	; 9d1e  ..@.@.@.@.@.@.@.
	defb 040h,001h,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh	; 9d2e  @...............
	defb 0ffh,0ffh,040h,040h,040h,040h,040h,040h,040h,040h,040h,000h,040h,040h,040h,040h	; 9d3e  ..@@@@@@@@@.@@@@
	defb 040h,001h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; 9d4e  @...............
	defb 0bfh,0bfh,000h,040h,040h,040h,040h,040h,040h,040h,000h,040h,040h,040h,040h,040h	; 9d5e  ...@@@@@@@.@@@@@
	defb 040h,040h,0ffh,0bfh,0bfh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; 9d6e  @@..............
	defb 0bfh,0ffh,001h,041h,001h,040h,000h,040h,000h,040h,001h,040h,000h,040h,000h,040h	; 9d7e  ...A.@.@.@.@.@.@
	defb 000h,040h,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh	; 9d8e  .@..............
	defb 0bfh,0ffh,040h,000h,040h,000h,040h,000h,040h,000h,040h,000h,040h,000h,040h,000h	; 9d9e  ..@.@.@.@.@.@.@.
	defb 040h,000h,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0efh,0bfh,0ffh,0bfh,0ffh,0bfh	; 9dae  @...............
	defb 0ffh,0ffh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; 9dbe  ..@@@@@@@@@@@@@@
	defb 040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,0bfh,0bfh,0bfh,0ffh,0bfh,0ffh,0bfh	; 9dce  @...............
	defb 0ffh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; 9dde  ..@@@@@@@@@@@@@@
	defb 040h,000h,0bfh,0bfh,0bfh,0feh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,0bfh,0ffh,0bfh,0bfh	; 9dee  @...............
	defb 0bfh,0ffh,040h,040h,000h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; 9dfe  ..@@.@@@@@@@@@@@
	defb 040h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; 9e0e  @@..............
	defb 0bfh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h,000h,040h,040h,040h,040h	; 9e1e  ..@@@@@@@@@.@@@@
	defb 040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; 9e2e  @...............
	defb 0bfh,0ffh,040h,041h,040h,050h,040h,000h,040h,011h,040h,001h,040h,001h,040h,041h	; 9e3e  ..@A@P@.@.@.@.@A
	defb 040h,000h,0beh,0bfh,0beh,0bfh,0bfh,0bfh,0beh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh	; 9e4e  @...............
	defb 0beh,0bfh,000h,040h,041h,040h,010h,040h,040h,040h,001h,040h,001h,040h,041h,040h	; 9e5e  ...@A@.@@@.@.@A@
	defb 001h,040h,0ffh,0aeh,0bfh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,0beh,0bfh,0beh,0bfh,0beh	; 9e6e  .@..............
	defb 0bfh,0ffh,040h,050h,040h,040h,000h,040h,040h,040h,000h,040h,040h,040h,040h,040h	; 9e7e  ..@P@@.@@@.@@@@@
	defb 040h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0bfh,0bfh,0bfh	; 9e8e  @@..............
	defb 0bfh,0bfh,040h,040h,040h,040h,040h,000h,040h,040h,040h,040h,040h,040h,040h,040h	; 9e9e  ..@@@@@.@@@@@@@@
	defb 040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh	; 9eae  @...............
	defb 0bfh,0ffh,040h,040h,040h,040h,040h,041h,040h,041h,040h,040h,040h,041h,040h,040h	; 9ebe  ..@@@@@A@A@@@A@@
	defb 040h,001h,0ffh,0bfh,0ffh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,0bfh,0ffh,0bfh	; 9ece  @...............
	defb 0ffh,0bfh,041h,040h,040h,040h,040h,040h,041h,040h,040h,040h,041h,040h,040h,040h	; 9ede  ..A@@@@@A@@@A@@@
	defb 041h,000h,0bfh,0ffh,0bfh,0feh,0bfh,0feh,0bfh,0bfh,0bfh,0feh,0bfh,0ffh,0bfh,0bfh	; 9eee  A...............
	defb 0bfh,0ffh,040h,051h,000h,040h,001h,040h,001h,040h,001h,040h,001h,040h,001h,040h	; 9efe  ..@Q.@.@.@.@.@.@
	defb 001h,040h,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh	; 9f0e  .@..............
	defb 0bfh,0ffh,040h,010h,040h,000h,040h,000h,040h,000h,040h,010h,040h,000h,040h,000h	; 9f1e  ..@.@.@.@.@.@.@.
	defb 040h,001h,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh	; 9f2e  @...............
	defb 0ffh,0ffh,040h,041h,040h,040h,040h,000h,040h,040h,040h,040h,040h,040h,040h,040h	; 9f3e  ..@A@@@.@@@@@@@@
	defb 040h,000h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; 9f4e  @...............
	defb 0bfh,0bfh,040h,040h,040h,040h,040h,040h,041h,040h,040h,040h,000h,040h,040h,040h	; 9f5e  ..@@@@@@A@@@.@@@
	defb 040h,040h,0ffh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; 9f6e  @@..............
	defb 0bfh,0ffh,000h,040h,000h,040h,000h,040h,001h,040h,000h,040h,001h,040h,000h,040h	; 9f7e  ...@.@.@.@.@.@.@
	defb 000h,000h,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,0bfh,0feh,0bfh,0feh	; 9f8e  ................
	defb 0bfh,0ffh,040h,000h,040h,000h,040h,000h,040h,000h,000h,000h,040h,000h,040h,000h	; 9f9e  ..@.@.@.@...@.@.
	defb 040h,000h,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0efh,0bfh,0ffh,0bfh	; 9fae  @...............
	defb 0ffh,0ffh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; 9fbe  ..@@@@@@@@@@@@@@
	defb 040h,000h,0ffh,0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0beh,0bfh,0ffh,0bfh,0bfh,0bfh	; 9fce  @...............
	defb 0ffh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; 9fde  ..@@@@@@@@@@@@@@
	defb 040h,000h,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; 9fee  @...............
	defb 0bfh,0ffh	; 9ffe

; ----------------------------------------------------------------------
; DATOS v_record: El record: dos bytes en binario y siete cifras. En el
;   fichero, lo que habia en la memoria: 0x9A0E lo pone a 0
;   0xa000..0xa009  (9 bytes)

; ----------------------------------------------------------------------
; ===== VARIABLES Y AJUSTES =====
; ----------------------------------------------------------------------
DATA_v_record:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a000  .........

; ----------------------------------------------------------------------
; DATOS v_puntos: Los puntos entre 10: dos bytes en binario y siete cifras
;   0xa009..0xa012  (9 bytes)
DATA_v_puntos:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a009  .........

; ----------------------------------------------------------------------
; DATOS v_fase: La fase: dos bytes en binario, que no lee nadie, y siete
;   cifras
;   0xa012..0xa01b  (9 bytes)
DATA_v_fase:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a012  .........

; ----------------------------------------------------------------------
; DATOS v_naves: Las naves: un byte, dos mas y seis cifras (0xA01E)
;   0xa01b..0xa024  (9 bytes)
DATA_v_naves:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a01b  .........

; ----------------------------------------------------------------------
; DATOS v_faltan: Los aros que faltan: dos bytes, uno mas y seis cifras
;   (0xA027)
;   0xa024..0xa02d  (9 bytes)
DATA_v_faltan:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a024  .........

; ----------------------------------------------------------------------
; DATOS v_trabajo: Interruptores (A02D, A02E), numero de vuelta (A02F),
;   descriptor en uso (A031-A038), boton apretado (A039), ultimo rumbo del
;   mando (A03A), nave de regalo dada (A03B), lo que toca mover (A03C), estado
;   y rumbo (A03D, A03E) y 1.000: los puntos entre 10 de la nave de regalo
;   (A03F)
;   0xa02d..0xa041  (20 bytes)
DATA_v_trabajo:
	defb 0ffh	; a02d
	defb 0ffh	; a02e
	defb 000h,0ffh	; a02f
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a031  ........
	defb 000h	; a039
	defb 0ffh	; a03a
	defb 000h	; a03b
	defb 0ffh	; a03c
	defb 000h	; a03d
	defb 0ffh	; a03e
	defw 003e8h	; a03f

; ----------------------------------------------------------------------
; DATOS texto_hirofumi_ino: Una lista de un rotulo: fila 12, columna 10, color
;   B, HIROFUMI INO
;   0xa041..0xa054  (19 bytes)
DATA_texto_hirofumi_ino:
	defb 001h	; a041
	defb 000h	; a042
	defb 00ch,00ah,0b0h	; a043
	defb 048h,049h,052h,04fh,046h,055h,04dh,049h,020h,049h,04eh,04fh	; a046  HIROFUMI INO
	defb 000h	; a052
	defb 000h	; a053

; ----------------------------------------------------------------------
; DATOS v_sin_uso: Nadie los lee
;   0xa054..0xa05b  (7 bytes)
DATA_v_sin_uso:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a054

; ----------------------------------------------------------------------
; DATOS a_premio_fase: 100: mil puntos por fase, en binario y en cifras
;   0xa05b..0xa063  (8 bytes)
DATA_a_premio_fase:
	defw 00064h	; a05b
	defb 000h,000h,000h,001h,000h,000h	; a05d

; ----------------------------------------------------------------------
; DATOS a_aros_fase: 20 aros por fase, y sus cifras
;   0xa063..0xa06a  (7 bytes)
DATA_a_aros_fase:
	defb 014h	; a063
	defb 000h,000h,000h,000h,002h,000h	; a064

; ----------------------------------------------------------------------
; DATOS a_naves: Tres naves, y sus cifras
;   0xa06a..0xa071  (7 bytes)
DATA_a_naves:
	defb 003h	; a06a
	defb 000h,000h,000h,000h,000h,003h	; a06b

; ----------------------------------------------------------------------
; DATOS a_uno: Un 1 en seis cifras
;   0xa071..0xa077  (6 bytes)
DATA_a_uno:
	defb 000h,000h,000h,000h,000h,001h	; a071

; ----------------------------------------------------------------------
; DATOS a_tipos: Un descriptor por tipo (1, 2, 3, 5 y 6): tabla, tipo, cuantos
;   a la vez, cada cuanto se mueve de lado y hacia abajo (menos 1) y sus dos
;   cuentas
;   0xa077..0xa09f  (40 bytes)
DATA_a_tipos:
	defw 0a1bdh	; a077  -> DATA_v_enemigos
	defb 001h,005h,002h,002h,000h,000h	; a079
	defw 0a20dh	; a07f
	defb 002h,002h,000h,000h,000h,000h	; a081
	defw 0a235h	; a087
	defb 003h,001h,008h,010h,000h,000h	; a089
	defw 0a299h	; a08f  -> DATA_v_disparos
	defb 005h,002h,000h,000h,000h,000h	; a091
	defw 0a23fh	; a097
	defb 006h,008h,000h,001h,000h,000h	; a099

; ----------------------------------------------------------------------
; DATOS a_ritmos: Cada cuanto se mueven el jugador (1) y el fondo (2), con sus
;   cuentas; y las mascaras del azar: aros, tipo 2, rueda y disparos de la
;   rueda
;   0xa09f..0xa0a7  (8 bytes)
DATA_a_ritmos:
	defb 001h,000h	; a09f
	defb 002h,000h	; a0a1
	defb 001h,001h,001h,003h	; a0a3

; ----------------------------------------------------------------------
; DATOS a_animaciones: Trece tiras de ocho sprites; FF, vuelta a empezar: aro;
;   bola a la derecha, a la izquierda y recta; tipo 2 a la derecha y a la
;   izquierda; rueda; nave recta, a la derecha y a la izquierda; disparo;
;   disparo de la rueda y estallido
;   0xa0a7..0xa10f  (104 bytes)
DATA_a_animaciones:
	defb 00ch,00dh,00eh,00dh,0ffh,000h,000h,000h	; a0a7  ........
	defb 00fh,010h,011h,012h,013h,014h,015h,016h	; a0af  ........
	defb 00fh,010h,011h,012h,013h,014h,015h,016h	; a0b7  ........
	defb 00fh,010h,011h,012h,013h,014h,015h,016h	; a0bf  ........
	defb 01ah,01bh,01ch,0ffh,000h,000h,000h,000h	; a0c7  ........
	defb 017h,018h,019h,0ffh,000h,000h,000h,000h	; a0cf  ........
	defb 01dh,01eh,01fh,020h,0ffh,000h,000h,000h	; a0d7  ... ....
	defb 000h,001h,002h,003h,0ffh,000h,000h,000h	; a0df  ........
	defb 008h,009h,00ah,00bh,0ffh,000h,000h,000h	; a0e7  ........
	defb 004h,005h,006h,007h,0ffh,000h,000h,000h	; a0ef  ........
	defb 021h,022h,0ffh,000h,000h,000h,000h,000h	; a0f7  !"......
	defb 023h,024h,0ffh,000h,000h,000h,000h,000h	; a0ff  #$......
	defb 025h,026h,027h,028h,029h,02ah,02bh,0ffh	; a107  %&'()*+.

; ----------------------------------------------------------------------
; DATOS a_ritmos_dibujo: Cada cuantas vueltas cambia el dibujo (menos 1): aro,
;   bola, tipo 2, rueda, disparo, disparo de la rueda y estallido
;   0xa10f..0xa11d  (14 bytes)
DATA_a_ritmos_dibujo:
	defw 00004h	; a10f
	defw 00002h	; a111
	defw 00000h	; a113
	defw 00002h	; a115
	defw 00000h	; a117
	defw 00001h	; a119
	defw 00002h	; a11b

; ----------------------------------------------------------------------
; DATOS a_puntos: Los puntos entre 10 en binario y en seis cifras: primer tiro
;   a un aro (30), segundo (50), tipo 2 (150) y rueda (1.000)
;   0xa11d..0xa139  (28 bytes)
DATA_a_puntos:
	defb 003h,000h,000h,000h,000h,000h,003h	; a11d
	defb 005h,000h,000h,000h,000h,000h,005h	; a124
	defb 00fh,000h,000h,000h,000h,001h,005h	; a12b
	defb 064h,000h,000h,000h,001h,000h,000h	; a132

; ----------------------------------------------------------------------
; DATOS plano_del_fondo: 12 filas de 11 fichas de 16 x 16
;   0xa139..0xa1bd  (132 bytes)
DATA_plano_del_fondo:
	defb 007h,005h,007h,007h,007h,005h,007h,007h,007h,005h,007h	; a139  ...........
	defb 007h,006h,007h,007h,007h,006h,007h,007h,007h,006h,007h	; a144  ...........
	defb 006h,008h,006h,005h,006h,008h,006h,005h,006h,008h,006h	; a14f  ...........
	defb 007h,006h,007h,007h,007h,006h,007h,007h,007h,006h,007h	; a15a  ...........
	defb 007h,005h,007h,007h,007h,005h,007h,007h,007h,005h,007h	; a165  ...........
	defb 007h,006h,007h,007h,007h,006h,007h,007h,007h,006h,007h	; a170  ...........
	defb 006h,008h,006h,005h,006h,008h,006h,005h,006h,008h,006h	; a17b  ...........
	defb 007h,006h,007h,007h,007h,006h,007h,007h,007h,006h,007h	; a186  ...........
	defb 007h,005h,007h,007h,007h,005h,007h,007h,007h,005h,007h	; a191  ...........
	defb 007h,006h,007h,007h,007h,006h,007h,007h,007h,006h,007h	; a19c  ...........
	defb 006h,008h,006h,005h,006h,008h,006h,005h,006h,008h,006h	; a1a7  ...........
	defb 007h,006h,007h,007h,007h,006h,007h,007h,007h,006h,007h	; a1b2  ...........

; ----------------------------------------------------------------------
; DATOS v_enemigos: Las 21 fichas de enemigos, de diez bytes: estado, rumbo,
;   Y, X, ritmo, cuenta, animacion (dos), paso y numero de sprite. 8 de aros
;   (se usan 5), 4 del tipo 2 (se usan 2), 1 de la rueda y 8 de sus disparos
;   0xa1bd..0xa28f  (210 bytes)
DATA_v_enemigos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1bd  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; a1c7  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,002h	; a1d1  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,003h	; a1db  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,004h	; a1e5  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,005h	; a1ef  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,006h	; a1f9  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,007h	; a203  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,008h	; a20d  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,009h	; a217  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00ah	; a221  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00bh	; a22b  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch	; a235  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,016h	; a23f  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,017h	; a249  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,018h	; a253  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; a25d  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,01ah	; a267  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,01bh	; a271  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,01ch	; a27b  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,01dh	; a285  ..........

; ----------------------------------------------------------------------
; DATOS v_jugador: La ficha del jugador
;   0xa28f..0xa299  (10 bytes)
DATA_v_jugador:
	defb 000h,000h,000h,000h,001h,000h,000h,000h,000h,00dh	; a28f  ..........

; ----------------------------------------------------------------------
; DATOS v_disparos: Las de sus disparos: 8 (se usan 2)
;   0xa299..0xa2e9  (80 bytes)
DATA_v_disparos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00eh	; a299  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00fh	; a2a3  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,010h	; a2ad  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,011h	; a2b7  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,012h	; a2c1  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,013h	; a2cb  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,014h	; a2d5  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,015h	; a2df  ..........

; ----------------------------------------------------------------------
; DATOS v_nombres: Almacen de 24 x 22 nombres para desplazar el fondo. Guarda
;   lo de una partida jugada antes de grabar el programa
;   0xa2e9..0xa4f9  (528 bytes)
DATA_v_nombres:
	defb 05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh	; a2e9  \^XZ\^\^\^XZ\^\^\^XZ\^
	defb 05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh	; a2ff  ]_Y[]_]_]_Y[]_]_]_Y[]_
	defb 05ch,05eh,054h,056h,05ch,05eh,05ch,05eh,05ch,05eh,054h,056h,05ch,05eh,05ch,05eh,05ch,05eh,054h,056h,05ch,05eh	; a315  \^TV\^\^\^TV\^\^\^TV\^
	defb 05dh,05fh,055h,057h,05dh,05fh,05dh,05fh,05dh,05fh,055h,057h,05dh,05fh,05dh,05fh,05dh,05fh,055h,057h,05dh,05fh	; a32b  ]_UW]_]_]_UW]_]_]_UW]_
	defb 05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh	; a341  \^XZ\^\^\^XZ\^\^\^XZ\^
	defb 05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh	; a357  ]_Y[]_]_]_Y[]_]_]_Y[]_
	defb 058h,05ah,060h,062h,058h,05ah,054h,056h,058h,05ah,060h,062h,058h,05ah,054h,056h,058h,05ah,060h,062h,058h,05ah	; a36d  XZ`bXZTVXZ`bXZTVXZ`bXZ
	defb 059h,05bh,061h,063h,059h,05bh,055h,057h,059h,05bh,061h,063h,059h,05bh,055h,057h,059h,05bh,061h,063h,059h,05bh	; a383  Y[acY[UWY[acY[UWY[acY[
	defb 05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh	; a399  \^XZ\^\^\^XZ\^\^\^XZ\^
	defb 05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh	; a3af  ]_Y[]_]_]_Y[]_]_]_Y[]_
	defb 05ch,05eh,054h,056h,05ch,05eh,05ch,05eh,05ch,05eh,054h,056h,05ch,05eh,05ch,05eh,05ch,05eh,054h,056h,05ch,05eh	; a3c5  \^TV\^\^\^TV\^\^\^TV\^
	defb 05dh,05fh,055h,057h,05dh,05fh,05dh,05fh,05dh,05fh,055h,057h,05dh,05fh,05dh,05fh,05dh,05fh,055h,057h,05dh,05fh	; a3db  ]_UW]_]_]_UW]_]_]_UW]_
	defb 05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh	; a3f1  \^XZ\^\^\^XZ\^\^\^XZ\^
	defb 05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh	; a407  ]_Y[]_]_]_Y[]_]_]_Y[]_
	defb 058h,05ah,060h,062h,058h,05ah,054h,056h,058h,05ah,060h,062h,058h,05ah,054h,056h,058h,05ah,060h,062h,058h,05ah	; a41d  XZ`bXZTVXZ`bXZTVXZ`bXZ
	defb 059h,05bh,061h,063h,059h,05bh,055h,057h,059h,05bh,061h,063h,059h,05bh,055h,057h,059h,05bh,061h,063h,059h,05bh	; a433  Y[acY[UWY[acY[UWY[acY[
	defb 05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh	; a449  \^XZ\^\^\^XZ\^\^\^XZ\^
	defb 05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh	; a45f  ]_Y[]_]_]_Y[]_]_]_Y[]_
	defb 05ch,05eh,054h,056h,05ch,05eh,05ch,05eh,05ch,05eh,054h,056h,05ch,05eh,05ch,05eh,05ch,05eh,054h,056h,05ch,05eh	; a475  \^TV\^\^\^TV\^\^\^TV\^
	defb 05dh,05fh,055h,057h,05dh,05fh,05dh,05fh,05dh,05fh,055h,057h,05dh,05fh,05dh,05fh,05dh,05fh,055h,057h,05dh,05fh	; a48b  ]_UW]_]_]_UW]_]_]_UW]_
	defb 05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh,05ch,05eh,05ch,05eh,058h,05ah,05ch,05eh	; a4a1  \^XZ\^\^\^XZ\^\^\^XZ\^
	defb 05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh,05dh,05fh,05dh,05fh,059h,05bh,05dh,05fh	; a4b7  ]_Y[]_]_]_Y[]_]_]_Y[]_
	defb 058h,05ah,060h,062h,058h,05ah,054h,056h,058h,05ah,060h,062h,058h,05ah,054h,056h,058h,05ah,060h,062h,058h,05ah	; a4cd  XZ`bXZTVXZ`bXZTVXZ`bXZ
	defb 059h,05bh,061h,063h,059h,05bh,055h,057h,059h,05bh,061h,063h,059h,05bh,055h,057h,059h,05bh,061h,063h,059h,05bh	; a4e3  Y[acY[UWY[acY[UWY[acY[

; ----------------------------------------------------------------------
; DATOS hueco_3: Sin uso: lo que habia en la memoria al guardar el programa
;   0xa4f9..0xadf8  (2303 bytes)
DATA_hueco_3:
	defb 0feh,0bfh,0ffh,0bfh,0feh,0bfh,0ffh,040h,051h,001h,040h,001h,040h,001h,040h,001h	; a4f9  .......@Q.@.@.@.
	defb 040h,001h,040h,001h,040h,001h,040h,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh	; a509  @.@.@.@.........
	defb 0ffh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,040h,010h,040h,050h,040h,010h,040h,000h,040h	; a519  .......@.@P@.@.@
	defb 010h,040h,010h,040h,050h,040h,001h,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh	; a529  .@.@P@..........
	defb 0bfh,0efh,0bfh,0ffh,0bfh,0ffh,0ffh,040h,040h,040h,040h,040h,040h,040h,041h,040h	; a539  .......@@@@@@@A@
	defb 001h,040h,040h,040h,040h,040h,000h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a549  .@@@@@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a559  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a569  @@@@@@@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,000h,040h,000h,040h,000h,040h,000h,040h,001h	; a579  ........@.@.@.@.
	defb 040h,000h,040h,000h,040h,001h,000h,0bfh,0ffh,0bfh,0feh,0bfh,0ffh,0bfh,0feh,0bfh	; a589  @.@.@...........
	defb 0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,040h,000h,040h,000h,040h,000h,040h,000h,040h	; a599  .......@.@.@.@.@
	defb 000h,040h,000h,040h,000h,040h,000h,0ffh,0bfh,0ffh,0bfh,0efh,0bfh,0ffh,0bfh,0ffh	; a5a9  .@.@.@..........
	defb 0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0ffh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a5b9  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,000h,0bfh,0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh	; a5c9  @@@@@@..........
	defb 0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a5d9  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,050h,000h,0bfh,0bfh,0bfh,0ffh,0bfh,0bfh,0bfh,0beh,0bfh	; a5e9  @@@@@P..........
	defb 0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,050h,000h,040h,040h,040h,040h,040h,040h	; a5f9  .......@P.@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a609  @@@@@@@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a619  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a629  @@@@@@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,051h,040h,001h,040h,001h,040h,001h,040h	; a639  .......@Q@.@.@.@
	defb 001h,040h,050h,040h,001h,040h,001h,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh,0beh	; a649  .@P@.@..........
	defb 0bfh,0bfh,0bfh,0beh,0bfh,0afh,0bfh,000h,040h,000h,040h,001h,040h,041h,040h,001h	; a659  ........@.@.@A@.
	defb 040h,001h,040h,041h,040h,010h,040h,0bfh,0beh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh	; a669  @.@A@.@.........
	defb 0bfh,0bfh,0bfh,0bfh,0beh,0bfh,0ffh,040h,050h,040h,040h,040h,040h,040h,040h,000h	; a679  .......@P@@@@@@.
	defb 040h,000h,040h,000h,040h,040h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a689  @.@.@@@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,040h,000h,040h,000h,040h	; a699  .......@@@@@.@.@
	defb 000h,040h,040h,040h,040h,040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a6a9  .@@@@@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,040h,040h,041h,040h,040h,040h,040h,040h	; a6b9  .......@@@A@@@@@
	defb 001h,040h,041h,040h,041h,040h,011h,0ffh,0bfh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh	; a6c9  .@A@A@..........
	defb 0bfh,0beh,0bfh,0beh,0bfh,0beh,0bfh,040h,040h,041h,040h,001h,040h,041h,040h,041h	; a6d9  .......@@A@.@A@A
	defb 040h,041h,040h,040h,040h,051h,000h,0bfh,0bfh,0bfh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh	; a6e9  @A@@@Q..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,051h,001h,040h,001h,040h,001h,040h,001h	; a6f9  .......@Q.@.@.@.
	defb 040h,001h,040h,041h,040h,001h,040h,0bfh,0feh,0bfh,0feh,0bfh,0ffh,0bfh,0feh,0bfh	; a709  @.@A@.@.........
	defb 0feh,0bfh,0ffh,0bfh,0feh,0bfh,0ffh,040h,050h,040h,050h,040h,010h,040h,010h,040h	; a719  .......@P@P@.@.@
	defb 000h,040h,010h,040h,010h,040h,000h,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh	; a729  .@.@.@..........
	defb 0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0ffh,040h,040h,040h,040h,040h,040h,040h,041h,040h	; a739  .......@@@@@@@A@
	defb 000h,040h,040h,040h,000h,040h,001h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a749  .@@@.@..........
	defb 0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,040h,040h,041h,040h,040h	; a759  .......@@@@@@A@@
	defb 040h,040h,040h,040h,040h,040h,040h,0ffh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh	; a769  @@@@@@@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,000h,040h,001h,040h,001h,040h,000h,040h,000h	; a779  ........@.@.@.@.
	defb 040h,001h,040h,000h,040h,000h,040h,0ffh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh	; a789  @.@.@.@.........
	defb 0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,040h,000h,040h,000h,040h,000h,040h,000h,040h	; a799  .......@.@.@.@.@
	defb 010h,040h,000h,040h,000h,040h,000h,0ffh,0bfh,0ffh,0bfh,0efh,0bfh,0efh,0bfh,0ffh	; a7a9  .@.@.@..........
	defb 0bfh,0ffh,0bfh,0ffh,0bfh,0efh,0ffh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a7b9  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,000h,0bfh,0bfh,0ffh,0bfh,0ffh,0bfh,0bfh,0bfh,0ffh	; a7c9  @@@@@@..........
	defb 0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a7d9  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,0bfh,0ffh,0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh	; a7e9  @@@@@@@.........
	defb 0ffh,0bfh,0ffh,0bfh,0bfh,0bfh,0ffh,040h,050h,000h,040h,040h,040h,040h,040h,040h	; a7f9  .......@P.@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a809  @@@@@@@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a819  .......@@@@@@@@@
	defb 000h,040h,040h,040h,040h,040h,000h,0ffh,0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a829  .@@@@@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,011h,040h,000h,040h,001h,040h,001h,040h	; a839  .......@.@.@.@.@
	defb 001h,040h,041h,040h,011h,040h,001h,0beh,0bfh,0bfh,0bfh,0beh,0bfh,0beh,0bfh,0beh	; a849  .@A@.@..........
	defb 0bfh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,000h,040h,041h,040h,010h,040h,001h,040h,000h	; a859  ........@A@.@.@.
	defb 040h,001h,040h,040h,040h,000h,040h,0ffh,0bfh,0bfh,0beh,0bfh,0beh,0bfh,0beh,0bfh	; a869  @.@@@.@.........
	defb 0beh,0bfh,0bfh,0bfh,0afh,0bfh,0ffh,040h,051h,040h,040h,040h,040h,040h,040h,000h	; a879  .......@Q@@@@@@.
	defb 040h,040h,040h,040h,040h,040h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a889  @@@@@@@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,040h,040h,040h,040h,040h,040h,000h,040h	; a899  .......@@@@@@@.@
	defb 040h,040h,040h,040h,040h,040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a8a9  @@@@@@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,040h,040h,041h,040h,041h,040h,040h,040h	; a8b9  .......@@@A@A@@@
	defb 040h,040h,041h,040h,040h,040h,051h,0ffh,0bfh,0beh,0bfh,0bfh,0bfh,0beh,0bfh,0feh	; a8c9  @@A@@@Q.........
	defb 0bfh,0feh,0bfh,0bfh,0bfh,0eeh,0bfh,040h,040h,041h,040h,040h,040h,041h,040h,041h	; a8d9  .......@@A@@@A@A
	defb 040h,040h,040h,041h,040h,041h,000h,0bfh,0ffh,0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh	; a8e9  @@@A@A..........
	defb 0feh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,000h,041h,001h,040h,001h,040h,001h,040h,001h	; a8f9  ........A.@.@.@.
	defb 040h,001h,040h,001h,040h,001h,040h,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh	; a909  @.@.@.@.........
	defb 0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,040h,010h,040h,000h,040h,010h,040h,000h,040h	; a919  .......@.@.@.@.@
	defb 000h,040h,010h,040h,010h,040h,001h,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh	; a929  .@.@.@..........
	defb 0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0ffh,040h,040h,040h,040h,040h,040h,040h,001h,040h	; a939  .......@@@@@@@.@
	defb 001h,040h,040h,040h,000h,040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a949  .@@@.@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,000h,040h,000h,040h,041h,040h,040h	; a959  .......@@.@.@A@@
	defb 040h,040h,040h,040h,040h,000h,040h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; a969  @@@@@.@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,001h,040h,001h,040h,001h,040h,000h,040h,000h	; a979  ........@.@.@.@.
	defb 040h,000h,040h,000h,040h,000h,000h,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh	; a989  @.@.@...........
	defb 0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,040h,000h,040h,000h,040h,000h,040h,000h,040h	; a999  .......@.@.@.@.@
	defb 000h,040h,000h,040h,000h,040h,000h,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0efh,0bfh,0efh	; a9a9  .@.@.@..........
	defb 0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0ffh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a9b9  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,0bfh,0ffh	; a9c9  @@@@@@..........
	defb 0bfh,0ffh,0bfh,0bfh,0bfh,0ffh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a9d9  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,000h,0bfh,0bfh,0bfh,0ffh,0bfh,0ffh,0bfh,0bfh,0bfh	; a9e9  @@@@@@..........
	defb 0bfh,0bfh,0ffh,0bfh,0bfh,0bfh,0ffh,040h,040h,000h,040h,040h,040h,040h,040h,040h	; a9f9  .......@@.@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; aa09  @@@@@@@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; aa19  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; aa29  @@@@@@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,051h,040h,041h,040h,000h,040h,041h,040h	; aa39  .......@Q@A@.@A@
	defb 040h,040h,041h,040h,041h,040h,000h,0eeh,0bfh,0beh,0bfh,0beh,0bfh,0beh,0bfh,0beh	; aa49  @@A@A@..........
	defb 0bfh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,000h,040h,041h,040h,040h,040h,041h,040h,041h	; aa59  ........@A@@@A@A
	defb 040h,051h,040h,050h,040h,040h,040h,0ffh,0beh,0bfh,0beh,0bfh,0beh,0bfh,0bfh,0bfh	; aa69  @Q@P@@@.........
	defb 0beh,0bfh,0beh,0bfh,0bfh,0bfh,0ffh,040h,050h,000h,040h,040h,040h,040h,040h,000h	; aa79  .......@P.@@@@@.
	defb 040h,000h,040h,000h,040h,040h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; aa89  @.@.@@@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,040h,040h,040h,040h,040h,040h,000h,040h	; aa99  .......@@@@@@@.@
	defb 000h,040h,040h,040h,040h,040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; aaa9  .@@@@@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,040h,040h,041h,040h,040h,040h,041h,040h	; aab9  .......@@@A@@@A@
	defb 040h,040h,041h,040h,041h,040h,010h,0feh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0beh	; aac9  @@A@A@..........
	defb 0bfh,0beh,0bfh,0beh,0bfh,0ffh,0bfh,040h,040h,041h,040h,040h,040h,041h,040h,041h	; aad9  .......@@A@@@A@A
	defb 040h,040h,040h,050h,040h,041h,000h,0bfh,0beh,0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh	; aae9  @@@P@A..........
	defb 0feh,0bfh,0beh,0bfh,0bfh,0bfh,0ffh,000h,050h,001h,040h,001h,040h,001h,040h,001h	; aaf9  ........P.@.@.@.
	defb 040h,001h,040h,001h,040h,001h,040h,0bfh,0feh,0bfh,0feh,0bfh,0ffh,0bfh,0feh,0bfh	; ab09  @.@.@.@.........
	defb 0feh,0bfh,0feh,0bfh,0ffh,0bfh,0ffh,040h,010h,040h,010h,040h,000h,040h,000h,040h	; ab19  .......@.@.@.@.@
	defb 010h,040h,010h,040h,010h,040h,001h,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh	; ab29  .@.@.@..........
	defb 0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0ffh,040h,040h,040h,040h,040h,000h,040h,041h,040h	; ab39  .......@@@@@.@A@
	defb 000h,040h,040h,040h,000h,040h,000h,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; ab49  .@@@.@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,000h,040h,040h,040h,040h,040h,000h	; ab59  .......@@.@@@@@.
	defb 040h,040h,040h,041h,040h,040h,040h,0ffh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh	; ab69  @@@A@@@.........
	defb 0beh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,001h,040h,001h,040h,001h,040h,001h,040h,001h	; ab79  ........@.@.@.@.
	defb 040h,000h,040h,000h,040h,000h,000h,0bfh,0ffh,0bfh,0feh,0bfh,0ffh,0bfh,0ffh,0bfh	; ab89  @.@.@...........
	defb 0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,040h,000h,040h,000h,040h,000h,040h,000h,040h	; ab99  .......@.@.@.@.@
	defb 000h,040h,000h,040h,000h,040h,000h,0ffh,0bfh,0efh,0bfh,0efh,0bfh,0ffh,0bfh,0efh	; aba9  .@.@.@..........
	defb 0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0ffh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; abb9  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,0ffh,0bfh,0ffh,0bfh,0bfh,0bfh,0ffh,0bfh,0ffh	; abc9  @@@@@@@.........
	defb 0bfh,0ffh,0bfh,0feh,0bfh,0bfh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; abd9  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,000h,0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0beh,0bfh	; abe9  @@@@@@..........
	defb 0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,050h,000h,040h,040h,040h,040h,040h,000h	; abf9  .......@P.@@@@@.
	defb 040h,040h,040h,040h,040h,040h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; ac09  @@@@@@@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; ac19  .......@@@@@@@@@
	defb 000h,040h,040h,040h,040h,040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; ac29  .@@@@@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,011h,040h,001h,040h,000h,040h,041h,040h	; ac39  .......@.@.@.@A@
	defb 011h,040h,041h,040h,011h,040h,001h,0ffh,0bfh,0beh,0bfh,0bfh,0bfh,0beh,0bfh,0beh	; ac49  .@A@.@..........
	defb 0bfh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,000h,040h,001h,040h,011h,040h,001h,040h,001h	; ac59  ........@.@.@.@.
	defb 040h,001h,040h,040h,040h,041h,040h,0ffh,0beh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh	; ac69  @.@@@A@.........
	defb 0beh,0bfh,0bfh,0bfh,0beh,0bfh,0ffh,000h,041h,040h,040h,000h,040h,040h,040h,000h	; ac79  ........A@@.@@@.
	defb 040h,000h,040h,040h,040h,000h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; ac89  @.@@@.@.........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,040h,000h,040h,040h,040h	; ac99  .......@@@@@.@@@
	defb 000h,040h,040h,040h,040h,040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; aca9  .@@@@@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; acb9  .......@@@@@@@@@
	defb 041h,040h,040h,040h,041h,040h,010h,0feh,0bfh,0beh,0bfh,0beh,0bfh,0beh,0bfh,0feh	; acc9  A@@@A@..........
	defb 0bfh,0ffh,0bfh,0bfh,0bfh,0beh,0bfh,040h,040h,041h,040h,040h,040h,040h,040h,041h	; acd9  .......@@A@@@@@A
	defb 040h,040h,040h,041h,040h,041h,000h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; ace9  @@@A@A..........
	defb 0beh,0bfh,0beh,0bfh,0bfh,0bfh,0ffh,000h,051h,001h,040h,000h,040h,001h,040h,001h	; acf9  ........Q.@.@.@.
	defb 040h,001h,040h,001h,040h,001h,040h,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh	; ad09  @.@.@.@.........
	defb 0ffh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,040h,010h,040h,050h,040h,000h,040h,000h,040h	; ad19  .......@.@P@.@.@
	defb 000h,040h,010h,040h,010h,040h,001h,0ffh,0bfh,0efh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh	; ad29  .@.@.@..........
	defb 0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0ffh,040h,040h,040h,040h,040h,040h,040h,041h,040h	; ad39  .......@@@@@@@A@
	defb 000h,040h,040h,040h,040h,040h,000h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; ad49  .@@@@@..........
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,000h,040h,040h,040h,000h	; ad59  .......@@@@.@@@.
	defb 040h,041h,040h,040h,040h,000h,040h,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; ad69  @A@@@.@.........
	defb 0bfh,0bfh,0ffh,0bfh,0bfh,0bfh,0ffh,001h,051h,001h,040h,001h,040h,001h,040h,000h	; ad79  ........Q.@.@.@.
	defb 040h,000h,040h,000h,040h,001h,040h,0bfh,0ffh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh	; ad89  @.@.@.@.........
	defb 0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,040h,000h,040h,000h,040h,000h,040h,000h,040h	; ad99  .......@.@.@.@.@
	defb 000h,040h,000h,040h,010h,040h,000h,0ffh,0bfh,0efh,0bfh,0efh,0bfh,0efh,0bfh,0efh	; ada9  .@.@.@..........
	defb 0bfh,0efh,0bfh,0ffh,0bfh,0efh,0ffh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; adb9  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,000h,0beh,0bfh,0ffh,0bfh,0bfh,0bfh,0ffh,0bfh,0bfh	; adc9  @@@@@@..........
	defb 0bfh,0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,040h,040h,040h,040h,000h,040h,040h,040h,040h	; add9  .......@@@@.@@@@
	defb 040h,040h,040h,040h,040h,040h,000h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0beh	; ade9  @@@@@@.........

; ----------------------------------------------------------------------
; DATOS cabecera_letras: 1 ficha de 16 x 16 y 13 grupos de cuatro letras;
;   donde empiezan las fichas (AE00), las letras (AE40) y los colores (AFE0)
;   0xadf8..0xae00  (8 bytes)

; ----------------------------------------------------------------------
; ===== LETRAS =====
; ----------------------------------------------------------------------
DATA_cabecera_letras:
	defb 001h,00dh	; adf8
	defw 0ae00h,0ae40h,0afe0h	; adfa  -> DATA_letras_ficha_vacia DATA_letras DATA_letras_colores

; ----------------------------------------------------------------------
; DATOS letras_ficha_vacia: La unica ficha: patrones y colores a 11
;   0xae00..0xae40  (64 bytes)
DATA_letras_ficha_vacia:
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; ae00  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; ae20  ................................

; ----------------------------------------------------------------------
; DATOS letras: 52 dibujos de 8 x 8: cuatro huecos, cifras, letras, . ! ? (C)
;   y las ocho piezas del escudo de Pony
;   0xae40..0xafe0  (416 bytes)
DATA_letras:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ae40  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ae48  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ae50  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ae58  ........
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; ae60  |.....|.
	defb 018h,038h,018h,018h,018h,018h,07eh,000h	; ae68  .8....~.
	defb 07ch,0c6h,006h,07ch,0c0h,0c6h,0feh,000h	; ae70  |..|....
	defb 07eh,00ch,018h,03ch,006h,0c6h,07ch,000h	; ae78  ~..<..|.
	defb 03ch,06ch,0cch,0cch,0feh,00ch,00ch,000h	; ae80  <l......
	defb 0feh,0c0h,0c0h,0fch,006h,0c6h,07ch,000h	; ae88  ......|.
	defb 03ch,060h,0c0h,0fch,0c6h,0c6h,07ch,000h	; ae90  <`....|.
	defb 0feh,0c6h,00ch,018h,030h,030h,030h,000h	; ae98  ....000.
	defb 07ch,0c6h,0c6h,07ch,0c6h,0c6h,07ch,000h	; aea0  |..|..|.
	defb 07ch,0c6h,0c6h,07eh,006h,00ch,078h,000h	; aea8  |..~..x.
	defb 038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h,000h	; aeb0  8l......
	defb 0fch,0c6h,0c6h,0fch,0c6h,0c6h,0fch,000h	; aeb8  ........
	defb 03ch,066h,0c0h,0c0h,0c0h,066h,03ch,000h	; aec0  <f...f<.
	defb 0f8h,0cch,0c6h,0c6h,0c6h,0cch,0f8h,000h	; aec8  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,000h	; aed0  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0c0h,000h	; aed8  ........
	defb 03ch,066h,0c0h,0c0h,0c6h,066h,03eh,000h	; aee0  <f...f>.
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,000h	; aee8  ........
	defb 03ch,018h,018h,018h,018h,018h,07eh,000h	; aef0  <.....~.
	defb 01eh,00ch,00ch,00ch,0cch,0cch,078h,000h	; aef8  ......x.
	defb 0ceh,0dch,0f8h,0f0h,0f8h,0dch,0ceh,000h	; af00  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0feh,000h	; af08  ........
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,000h	; af10  ........
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h	; af18  ........
	defb 038h,06ch,0c6h,0c6h,0c6h,06ch,038h,000h	; af20  8l...l8.
	defb 0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; af28  ........
	defb 07ch,0c6h,0c6h,0c6h,0dah,0cch,076h,000h	; af30  |.....v.
	defb 0fch,0c6h,0c6h,0cch,0f8h,0cch,0c6h,000h	; af38  ........
	defb 07ch,0c6h,0c0h,07ch,006h,0c6h,07ch,000h	; af40  |..|..|.
	defb 07eh,018h,018h,018h,018h,018h,018h,000h	; af48  ~.......
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; af50  ......|.
	defb 0c6h,0c6h,0c6h,0c6h,06ch,038h,010h,000h	; af58  ....l8..
	defb 0c6h,0c6h,0c6h,0d6h,0feh,0eeh,044h,000h	; af60  ......D.
	defb 0c6h,0c6h,06ch,038h,06ch,0c6h,0c6h,000h	; af68  ..l8l...
	defb 066h,066h,066h,03ch,018h,018h,018h,000h	; af70  fff<....
	defb 0feh,00eh,01ch,038h,070h,0e0h,0feh,000h	; af78  ...8p...
	defb 000h,000h,000h,000h,000h,030h,030h,000h	; af80  .....00.
	defb 018h,038h,038h,030h,000h,060h,060h,000h	; af88  .880.``.
	defb 07ch,0c6h,006h,00ch,010h,000h,010h,000h	; af90  |.......
	defb 03ch,042h,09dh,0a1h,0a1h,09dh,042h,03ch	; af98  <B....B<
	defb 00fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh	; afa0  .?......
	defb 0ffh,0ffh,000h,071h,04ah,04ah,072h,041h	; afa8  ...qJJrA
	defb 0e0h,0f8h,0fch,0feh,0feh,0feh,0feh,0fch	; afb0  ........
	defb 0f8h,0e0h,000h,092h,05ah,056h,056h,092h	; afb8  ....ZVV.
	defb 00fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,07fh	; afc0  .?......
	defb 03fh,00fh,000h,093h,094h,064h,024h,023h	; afc8  ?....d$#
	defb 0e0h,0f8h,0fch,0feh,000h,000h,0feh,0fch	; afd0  ........
	defb 0f8h,0e0h,000h,018h,0a4h,024h,0bch,024h	; afd8  .....$.$

; ----------------------------------------------------------------------
; DATOS letras_colores: Un color por cada cuatro letras: blanco; el escudo,
;   rojo
;   0xafe0..0xafed  (13 bytes)
DATA_letras_colores:
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,006h,006h	; afe0  .............

; ----------------------------------------------------------------------
; DATOS hueco_4: Sin uso: lo que habia en la memoria
;   0xafed..0xaff8  (11 bytes)
DATA_hueco_4:
	defb 040h,040h,000h,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh,0bfh,0bfh	; afed  @@.........

; ----------------------------------------------------------------------
; DATOS cabecera_dibujos: 48 fichas y 64 sprites; donde empiezan las fichas
;   (B000), los sprites (BC00) y sus colores (C400)
;   0xaff8..0xb000  (8 bytes)

; ----------------------------------------------------------------------
; ===== DIBUJOS DEL JUEGO =====
; ----------------------------------------------------------------------
DATA_cabecera_dibujos:
	defb 030h,040h	; aff8
	defw 0b000h,0bc00h,0c400h	; affa  -> DATA_fichas DATA_sprites DATA_sprites_colores

; ----------------------------------------------------------------------
; DATOS fichas: 48 fichas de 16 x 16: 32 bytes de patrones y 32 de colores.
;   Hay ocho dibujadas: 1 a 4, el rotulo; 5 a 8, el fondo. De la 9 a la 19,
;   negro liso (FF y 10), y la 0 y de la 20 a la 47, todo a 11: sin uso
;   0xb000..0xbc00  (3072 bytes)
DATA_fichas:
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b000  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b020  ................................
	defb 001h,001h,001h,001h,001h,001h,001h,0ffh,03fh,03fh,03fh,0ffh,03fh,03fh,03fh,0ffh,07fh,07fh,07fh,083h,083h,083h,0ffh,0ffh,0f9h,0f9h,0f9h,001h,0f9h,0f9h,0f9h,0ffh	; b040  ........???.???.................
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,010h,01ch,01ch,01ch,0c0h,01ch,01ch,01ch,010h,01ch,01ch,01ch,0c1h,0c1h,0c1h,0c0h,010h,01ch,01ch,01ch,01ch,01ch,01ch,01ch,010h	; b060  ................................
	defb 0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,001h,0ffh,0ffh,03fh,03fh,0ffh,03fh,03fh,0ffh,0ffh,0ffh,03fh,03fh,03fh,0ffh,03fh,03fh,0ffh,001h,0ffh,0ffh,0ffh,0ffh,0ffh,001h,0ffh	; b080  .........??.??...???.??.........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,010h,0c0h,01ch,01ch,0c0h,01ch,01ch,0c0h,010h,0c0h,01ch,01ch,01ch,0c0h,01ch,01ch,010h,01ch,010h,010h,010h,010h,010h,01ch,010h	; b0a0  ................................
	defb 001h,0f9h,0f9h,0f9h,001h,0f9h,0f9h,0ffh,0ffh,03fh,03fh,03fh,0ffh,03fh,03fh,0ffh,0ffh,03fh,03fh,03fh,0ffh,03fh,03fh,0ffh,001h,0f9h,0f9h,0f9h,001h,0f9h,0f9h,0ffh	; b0c0  .........???.??..???.??.........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,010h,0c0h,01ch,01ch,01ch,0c0h,01ch,01ch,010h,0c0h,01ch,01ch,01ch,0c0h,01ch,01ch,010h,01ch,01ch,01ch,01ch,01ch,01ch,01ch,010h	; b0e0  ................................
	defb 001h,0f9h,0f9h,0f9h,001h,087h,0e1h,0ffh,07fh,09fh,0ffh,003h,0ffh,09fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,0f9h,0f9h,0f9h,0f9h,0f9h,001h,0ffh	; b100  ................................
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,010h,0c1h,01ch,010h,01ch,010h,01ch,0c1h,010h,010h,010h,010h,010h,010h,010h,010h,010h,01ch,01ch,01ch,01ch,01ch,01ch,01ch,010h	; b120  ................................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,0ffh,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0ffh	; b140  ................................
	defb 054h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,015h,050h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,010h	; b160  TEEEEEEEEEEEEEE.P...............
	defb 0ffh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,0ffh,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; b180  ................................
	defb 010h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,050h,051h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,045h	; b1a0  .AAAAAAAAAAAAAAPQTTTTTTTTTTTTTTE
	defb 07fh,0bfh,0dfh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,03fh,07fh,0ffh,001h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,0ffh,0ffh	; b1c0  ..............?.................
	defb 054h,054h,054h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,015h,015h,050h,015h,015h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,010h,010h	; b1e0  TTTEEEEEEEEEEE..P...............
	defb 07fh,0bfh,0dfh,0efh,0f7h,0fbh,003h,003h,003h,003h,003h,007h,00fh,01fh,03fh,07fh,0ffh,001h,003h,007h,00fh,01fh,03fh,03fh,03fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b200  ..............?.......????......
	defb 054h,054h,054h,054h,054h,054h,045h,045h,045h,045h,015h,015h,015h,015h,015h,015h,050h,015h,015h,015h,015h,015h,014h,014h,014h,014h,010h,010h,010h,010h,010h,010h	; b220  TTTTTTEEEE......P...............
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b240  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b260  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b280  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b2a0  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b2c0  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b2e0  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b300  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b320  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b340  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b360  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b380  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b3a0  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b3c0  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b3e0  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b400  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b420  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b440  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b460  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b480  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b4a0  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b4c0  ................................
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; b4e0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b500  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b520  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b540  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b560  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b580  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b5a0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b5c0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b5e0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b600  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b620  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b640  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b660  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b680  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b6a0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b6c0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b6e0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b700  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b720  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b740  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b760  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b780  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b7a0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b7c0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b7e0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b800  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b820  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b840  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b860  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b880  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b8a0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b8c0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b8e0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b900  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b920  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b940  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b960  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b980  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b9a0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b9c0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b9e0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; ba00  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; ba20  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; ba40  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; ba60  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; ba80  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; baa0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; bac0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; bae0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; bb00  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; bb20  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; bb40  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; bb60  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; bb80  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; bba0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; bbc0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; bbe0  ................................

; ----------------------------------------------------------------------
; DATOS sprites: 64 sprites de 16 x 16. Dibujados, del 0 al 43; los demas,
;   todo a 11
;   0xbc00..0xc400  (2048 bytes)
DATA_sprites:
	defb 004h,00ch,01fh,000h,023h,073h,0fbh,0fbh,0fbh,0fbh,0f3h,0e2h,0c1h,084h,000h,002h,040h,060h,0f0h,000h,088h,09ch,0beh,0beh,0beh,0beh,09eh,08eh,046h,002h,080h,000h	; bc00  ....#s..........@`..........F...
	defb 004h,00ch,01fh,000h,023h,073h,0fbh,0fbh,0fbh,0fbh,0f3h,0e2h,0c2h,081h,004h,000h,040h,060h,0f0h,000h,088h,09ch,0beh,0beh,0beh,0beh,09eh,08eh,006h,042h,000h,080h	; bc20  ....#s..........@`...........B..
	defb 004h,00ch,01fh,000h,023h,073h,0fbh,0fbh,0fbh,0fbh,0f3h,0e2h,0c0h,082h,001h,004h,040h,060h,0f0h,000h,088h,09ch,0beh,0beh,0beh,0beh,09eh,08eh,086h,002h,040h,000h	; bc40  ....#s..........@`............@.
	defb 004h,00ch,01fh,000h,023h,073h,0fbh,0fbh,0fbh,0fbh,0f3h,0e2h,0c4h,080h,002h,001h,040h,060h,0f0h,000h,088h,09ch,0beh,0beh,0beh,0beh,09eh,08eh,006h,082h,000h,040h	; bc60  ....#s..........@`.............@
	defb 001h,009h,01fh,000h,013h,033h,07bh,07bh,07bh,07bh,063h,042h,001h,004h,000h,002h,0c0h,0e0h,0f0h,010h,0b8h,0bch,07ch,07ch,07ch,07ch,0bch,09ch,04ch,004h,080h,000h	; bc80  .....3{{{{cB..........||||..L...
	defb 001h,009h,01fh,000h,013h,033h,07bh,07bh,07bh,07bh,063h,042h,002h,001h,004h,000h,0c0h,0e0h,0f0h,010h,0b8h,0bch,07ch,07ch,07ch,07ch,0bch,09ch,00ch,044h,000h,080h	; bca0  .....3{{{{cB..........||||...D..
	defb 001h,009h,01fh,000h,013h,033h,07bh,07bh,07bh,07bh,063h,042h,000h,002h,001h,004h,0c0h,0e0h,0f0h,010h,0b8h,0bch,07ch,07ch,07ch,07ch,0bch,09ch,08ch,004h,040h,000h	; bcc0  .....3{{{{cB..........||||....@.
	defb 001h,009h,01fh,000h,013h,033h,07bh,07bh,07bh,07bh,063h,042h,004h,000h,002h,001h,0c0h,0e0h,0f0h,010h,0b8h,0bch,07ch,07ch,07ch,07ch,0bch,09ch,00ch,084h,000h,040h	; bce0  .....3{{{{cB..........||||.....@
	defb 007h,00fh,01fh,010h,03bh,07bh,07dh,07dh,07dh,07dh,07bh,072h,065h,040h,002h,000h,000h,020h,0f0h,000h,090h,098h,0bch,0bch,0bch,0bch,08ch,084h,000h,040h,000h,080h	; bd00  ....;{}}}}{re@... ...........@..
	defb 007h,00fh,01fh,010h,03bh,07bh,07dh,07dh,07dh,07dh,07bh,072h,060h,045h,000h,002h,000h,020h,0f0h,000h,090h,098h,0bch,0bch,0bch,0bch,08ch,084h,080h,000h,040h,000h	; bd20  ....;{}}}}{r`E... ............@.
	defb 007h,00fh,01fh,010h,03bh,07bh,07dh,07dh,07dh,07dh,07bh,072h,062h,040h,005h,000h,000h,020h,0f0h,000h,090h,098h,0bch,0bch,0bch,0bch,08ch,084h,000h,080h,000h,040h	; bd40  ....;{}}}}{rb@... .............@
	defb 007h,00fh,01fh,010h,03bh,07bh,07dh,07dh,07dh,07dh,07bh,072h,060h,042h,000h,005h,000h,020h,0f0h,000h,090h,098h,0bch,0bch,0bch,0bch,08ch,084h,040h,000h,080h,000h	; bd60  ....;{}}}}{r`B... ..........@...
	defb 003h,004h,008h,008h,02bh,048h,088h,088h,088h,088h,040h,03fh,000h,008h,004h,003h,0c0h,020h,010h,000h,0fch,002h,011h,011h,011h,011h,012h,0d4h,010h,010h,020h,0c0h	; bd80  ....+H....@?..... ............ .
	defb 000h,000h,000h,006h,009h,010h,012h,004h,008h,012h,011h,008h,006h,000h,000h,000h,000h,000h,000h,060h,010h,088h,048h,010h,020h,048h,008h,090h,060h,000h,000h,000h	; bda0  ...................`..H. H..`...
	defb 000h,000h,000h,000h,000h,001h,003h,004h,006h,002h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,060h,020h,0c0h,080h,000h,000h,000h,000h,000h	; bdc0  ......................@` .......
	defb 000h,000h,000h,000h,019h,017h,007h,00fh,00fh,007h,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0e0h,0f0h,0f0h,0e0h,0e0h,080h,000h,000h,000h,000h	; bde0  ................................
	defb 000h,000h,000h,000h,001h,007h,0c7h,0cfh,00fh,007h,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0e0h,0f0h,0f0h,0e0h,0e0h,080h,000h,000h,000h,000h	; be00  ................................
	defb 000h,000h,000h,000h,001h,007h,007h,00fh,00fh,0c7h,0c7h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0e0h,0f0h,0f0h,0e0h,0e0h,080h,000h,000h,000h,000h	; be20  ................................
	defb 000h,000h,000h,000h,001h,007h,007h,00fh,00fh,001h,006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0e0h,0f0h,0f0h,0e0h,0e0h,080h,000h,000h,000h,000h	; be40  ................................
	defb 000h,000h,000h,000h,001h,007h,007h,00fh,00fh,007h,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0e0h,0f0h,0f0h,0e0h,0d8h,098h,000h,000h,000h,000h	; be60  ................................
	defb 000h,000h,000h,000h,001h,007h,007h,00fh,00fh,007h,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0e0h,0f0h,0f3h,0e3h,0e0h,080h,000h,000h,000h,000h	; be80  ................................
	defb 000h,000h,000h,000h,001h,007h,007h,00fh,00fh,007h,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e3h,0e3h,0f0h,0f0h,0e0h,0e0h,080h,000h,000h,000h,000h	; bea0  ................................
	defb 000h,000h,000h,000h,001h,007h,007h,00fh,00fh,007h,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,090h,0e0h,0e0h,0f0h,0f0h,0e0h,0e0h,080h,000h,000h,000h,000h	; bec0  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,03fh,018h,07eh,07eh,0ffh,0ffh,07eh,07eh,018h,000h,006h,002h,000h,0f0h,010h,010h,090h,080h,080h,080h,080h,080h,080h,000h,000h	; bee0  .......?.~~..~~.................
	defb 000h,000h,000h,000h,000h,000h,00fh,000h,018h,07eh,07eh,0ffh,0ffh,07eh,07eh,018h,001h,000h,000h,038h,008h,008h,0c0h,040h,040h,040h,040h,040h,000h,000h,000h,000h	; bf00  .........~~..~~....8...@@@@@....
	defb 000h,000h,000h,000h,000h,003h,000h,000h,0ffh,001h,07dh,0fdh,0fdh,07dh,07dh,019h,000h,000h,01ch,004h,004h,0e0h,020h,020h,020h,020h,000h,000h,000h,000h,000h,000h	; bf20  ..........}..}}.......    ......
	defb 000h,000h,038h,020h,020h,007h,004h,004h,004h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,000h,000h,0ffh,080h,0beh,0bfh,0bfh,0beh,0beh,098h	; bf40  ..8  ...........................
	defb 000h,060h,040h,000h,00fh,008h,008h,009h,001h,001h,001h,001h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0fch,018h,07eh,07eh,0ffh,0ffh,07eh,07eh,018h	; bf60  .`@......................~~..~~.
	defb 080h,000h,000h,01ch,010h,010h,003h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h,000h,018h,07eh,07eh,0ffh,0ffh,07eh,07eh,018h	; bf80  .........................~~..~~.
	defb 003h,00fh,03eh,036h,063h,077h,0feh,0cdh,0cdh,0feh,077h,063h,036h,03eh,00fh,003h,0c0h,0f0h,07ch,06ch,0c6h,0eeh,07fh,0b3h,0b3h,07fh,0eeh,0c6h,06ch,07ch,0f0h,0c0h	; bfa0  ..>6cw....wc6>....|l........l|..
	defb 003h,00fh,03fh,033h,073h,07fh,0ceh,0cdh,0fdh,0feh,067h,067h,03ch,03ch,00fh,003h,0c0h,0f0h,03ch,03ch,0e6h,0e6h,07fh,0bfh,0b3h,073h,0feh,0ceh,0cch,0fch,0f0h,0c0h	; bfc0  ..?3s.....gg<<....<<.....s......
	defb 003h,00fh,039h,039h,07fh,04fh,0ceh,0fdh,0fdh,0ceh,04fh,07fh,039h,039h,00fh,003h,0c0h,0f0h,09ch,09ch,0feh,0f2h,073h,0bfh,0bfh,073h,0f2h,0feh,09ch,09ch,0f0h,0c0h	; bfe0  ..99.O....O.99........s..s......
	defb 003h,00fh,03ch,03ch,067h,067h,0feh,0fdh,0cdh,0ceh,07fh,073h,033h,03fh,00fh,003h,0c0h,0f0h,0fch,0cch,0ceh,0feh,073h,0b3h,0bfh,07fh,0e6h,0e6h,03ch,03ch,0f0h,0c0h	; c000  ..<<gg.....s3?........s.....<<..
	defb 000h,000h,000h,008h,01ch,01ch,01ch,01ch,008h,008h,008h,008h,014h,014h,000h,000h,000h,000h,000h,010h,038h,038h,038h,038h,010h,010h,010h,010h,028h,028h,000h,000h	; c020  ....................8888....((..
	defb 000h,000h,000h,008h,01ch,01ch,01ch,01ch,008h,008h,008h,008h,02ah,02ah,000h,000h,000h,000h,000h,010h,038h,038h,038h,038h,010h,010h,010h,010h,054h,054h,000h,000h	; c040  ............**......8888....TT..
	defb 000h,050h,050h,020h,020h,020h,075h,075h,071h,021h,001h,003h,003h,003h,001h,000h,000h,014h,014h,008h,008h,008h,05ch,05ch,01ch,008h,000h,080h,080h,080h,000h,000h	; c060  .PP   uuq!............\\........
	defb 000h,0a8h,0a8h,020h,020h,020h,072h,072h,071h,021h,001h,003h,003h,003h,001h,000h,000h,02ah,02ah,008h,008h,008h,09ch,09ch,01ch,008h,000h,080h,080h,080h,000h,000h	; c080  ...   rrq!.......**.............
	defb 000h,000h,000h,01fh,010h,010h,013h,012h,012h,013h,010h,010h,01fh,000h,000h,000h,000h,000h,000h,0f8h,008h,008h,0c8h,048h,048h,0c8h,008h,008h,0f8h,000h,000h,000h	; c0a0  .......................HH.......
	defb 000h,000h,03fh,020h,020h,027h,024h,024h,024h,024h,027h,020h,020h,03fh,000h,000h,000h,000h,0fch,004h,004h,0e4h,024h,024h,024h,024h,0e4h,004h,004h,0fch,000h,000h	; c0c0  ..?  '$$$$'  ?........$$$$......
	defb 000h,07fh,040h,040h,04fh,048h,048h,048h,048h,048h,048h,04fh,040h,040h,07fh,000h,000h,0feh,002h,002h,0f2h,012h,012h,012h,012h,012h,012h,0f2h,002h,002h,0feh,000h	; c0e0  ..@@OHHHHHHO@@..................
	defb 0ffh,080h,080h,09fh,090h,090h,090h,090h,090h,090h,090h,090h,09fh,080h,080h,0ffh,0ffh,001h,001h,0f9h,009h,009h,009h,009h,009h,009h,009h,009h,0f9h,001h,001h,0ffh	; c100  ................................
	defb 000h,000h,03fh,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,03fh,000h,000h,000h,000h,0fch,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,0fch,000h,000h	; c120  ..?          ?..................
	defb 000h,07fh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,07fh,000h,000h,0feh,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,0feh,000h	; c140  ..@@@@@@@@@@@@..................
	defb 0ffh,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,0ffh,0ffh,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0ffh	; c160  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c180  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c1a0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c1c0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c1e0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c200  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c220  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c240  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c260  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c280  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c2a0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c2c0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c2e0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c300  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c320  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c340  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c360  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c380  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c3a0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c3c0  ................................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c3e0  ................................

; ----------------------------------------------------------------------
; DATOS sprites_colores: Un color por sprite
;   0xc400..0xc440  (64 bytes)
DATA_sprites_colores:
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,009h,008h,006h,00ah	; c400  ................
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,007h,007h,007h,007h,007h,007h,00ch,002h,003h	; c410  ................
	defb 002h,00eh,00eh,00fh,00fh,006h,008h,009h,00bh,007h,00fh,00fh,001h,001h,001h,001h	; c420  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c430  ................

; ----------------------------------------------------------------------
; DATOS hueco_5: Sin uso: lo que habia en la memoria al guardar el programa
;   0xc440..0xc668  (552 bytes)
DATA_hueco_5:
	defb 040h,040h,040h,040h,040h,040h,040h,041h,040h,040h,040h,040h,040h,040h,040h,000h	; c440  @@@@@@@A@@@@@@@.
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; c450  ................
	defb 040h,040h,041h,040h,040h,040h,040h,040h,001h,040h,040h,040h,040h,040h,040h,040h	; c460  @@A@@@@@.@@@@@@@
	defb 0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh	; c470  ................
	defb 001h,050h,001h,040h,001h,040h,000h,040h,001h,040h,001h,040h,001h,040h,000h,040h	; c480  .P.@.@.@.@.@.@.@
	defb 0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh	; c490  ................
	defb 040h,000h,040h,000h,040h,000h,040h,000h,000h,010h,040h,000h,040h,000h,040h,000h	; c4a0  @.@.@.@...@.@.@.
	defb 0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0bfh,0bfh,0ffh,0ffh	; c4b0  ................
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; c4c0  @@@@@@@@@@@@@@@@
	defb 0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; c4d0  ................
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,000h	; c4e0  @@@@@@@@@@@@@@@.
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0feh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh	; c4f0  ................
	defb 040h,040h,000h,040h,040h,040h,040h,040h,040h,040h,000h,040h,040h,040h,040h,040h	; c500  @@.@@@@@@@.@@@@@
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; c510  ................
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,050h,040h,000h	; c520  @@@@@@@@@@@@@P@.
	defb 0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh	; c530  ................
	defb 040h,011h,040h,001h,040h,000h,040h,011h,040h,001h,040h,041h,040h,000h,040h,001h	; c540  @.@.@.@.@.@A@.@.
	defb 0beh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh,0beh,0bfh,0bfh,0bfh	; c550  ................
	defb 000h,040h,041h,040h,001h,040h,001h,040h,000h,040h,001h,040h,041h,040h,010h,040h	; c560  .@A@.@.@.@.@A@.@
	defb 0bfh,0beh,0bfh,0beh,0bfh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; c570  ................
	defb 040h,050h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; c580  @P@@@@@@@@@@@@@@
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; c590  ................
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,050h,040h,000h	; c5a0  @@@@@@@@@@@@@P@.
	defb 0ffh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh	; c5b0  ................
	defb 040h,040h,040h,041h,040h,040h,040h,040h,040h,041h,040h,041h,040h,041h,040h,041h	; c5c0  @@@A@@@@@A@A@A@A
	defb 0feh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0feh,0bfh,0beh,0bfh,0beh,0bfh,0bfh,0bfh	; c5d0  ................
	defb 041h,040h,041h,040h,041h,040h,041h,040h,041h,040h,041h,040h,041h,040h,041h,000h	; c5e0  A@A@A@A@A@A@A@A.
	defb 0bfh,0bfh,0bfh,0beh,0bfh,0beh,0bfh,0beh,0bfh,0beh,0bfh,0bfh,0bfh,0beh,0bfh,0ffh	; c5f0  ................
	defb 040h,051h,001h,040h,001h,040h,001h,040h,001h,040h,001h,040h,041h,040h,001h,040h	; c600  @Q.@.@.@.@.@A@.@
	defb 0bfh,0ffh,0bfh,0feh,0bfh,0feh,0bfh,0feh,0bfh,0ffh,0bfh,0feh,0bfh,0feh,0bfh,0bfh	; c610  ................
	defb 040h,010h,040h,040h,040h,000h,040h,000h,040h,000h,040h,000h,040h,050h,040h,001h	; c620  @.@@@.@.@.@.@P@.
	defb 0ffh,0bfh,0efh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0bfh,0ffh,0ffh	; c630  ................
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,041h,040h,001h	; c640  @@@@@@@@@@@@@A@.
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; c650  ................
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; c660  @@@@@@@@
