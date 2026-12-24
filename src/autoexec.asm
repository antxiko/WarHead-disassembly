; War Head (Pony Inc., 1985) para MSX, en disquete: AUTOEXEC.BAS, 1 lineas de BASIC
; Generado por tools/programa.py
; Cada linea: donde empieza la siguiente, su numero, lo que dice (partido aqui en ordenes) y un 0.

	org 08000h
	defb 0ffh	;8000   guardado como lo tiene el BASIC en la memoria

; 10 LOAD"w-head.bas",R
;     El Disk BASIC arranca este programa al encender: carga W-HEAD.BAS y lo ejecuta (la R)
l10:	defw l10_fin,10	;8001
	defb 0b5h,022h,077h,02dh,068h,065h,061h,064h,02eh,062h,061h,073h,022h,02ch,052h	;8005   LOAD"w-head.bas",R
	defb 000h
l10_fin:

; No hay mas lineas
	defw 00000h	;8015
