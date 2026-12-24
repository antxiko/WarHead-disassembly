; ==========================================================================
; War Head (Pony Inc., 1985) para MSX, en disquete: traslado
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0cf68


; ----------------------------------------------------------------------
; DATOS hueco_6: Sin uso: lo que habia en la memoria
;   0xcf68..0xcf6c  (4 bytes)

; ----------------------------------------------------------------------
; ===== EL FINAL DEL FICHERO: BLOAD con ,R entra en 0xCF6C =====
; ----------------------------------------------------------------------
DATA_hueco_6:
	defb 001h,040h,041h,040h	; cf68

; ======================================================================
; CODIGO 0xcf6c..0xcf78  (12 bytes)
; ======================================================================


traslado:
	ld hl,0c668h		;cf6c   ; las tres bibliotecas, tal como vienen en el fichero
	ld de,0e990h		;cf6f   ; donde trabajan. Con unidad de disco ahi esta la memoria del Disk BASIC, que se pierde
	ld bc,00900h		;cf72   ; 2.304 bytes
	ldir		;cf75
	ret			;cf77   ; vuelve al BASIC, que sigue con la linea 40

; ----------------------------------------------------------------------
; DATOS byte_final: Sin uso
;   0xcf78..0xcf79  (1 bytes)
DATA_byte_final:
	defb 000h	; cf78
