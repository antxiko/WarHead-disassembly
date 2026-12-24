; War Head (Pony Inc., 1985) para MSX, en disquete: W-HEAD.BAS, 5 lineas de BASIC
; Generado por tools/programa.py
; Cada linea: donde empieza la siguiente, su numero, lo que dice (partido aqui en ordenes) y un 0.

	org 08000h
	defb 0ffh	;8000   guardado como lo tiene el BASIC en la memoria

; 5 POKE-1,170
;     Un 170 en la ultima direccion de la memoria, 0xFFFF, que en un MSX con la ranura de la RAM ampliada elige las subranuras: la 2 en las cuatro paginas
l5:	defw l5_fin,5	;8001
	defb 098h,0f2h,012h,02ch,00fh,0aah	;8005   POKE-1,170
	defb 000h
l5_fin:

; 10 SCREEN 2,2,0:BLOAD"WARH.SCR",S:F$=INPUT$(1)
;     SCREEN 2 con sprites de 16 x 16 y sin el ruido de las teclas; carga la pantalla de presentacion en la VRAM (la S) y espera una tecla
l10:	defw l10_fin,10	;800c
	defb 0c5h,020h,013h,02ch,013h,02ch,011h,03ah	;8010   SCREEN 2,2,0:
	defb 0cfh,022h,057h,041h,052h,048h,02eh,053h,043h,052h,022h,02ch,053h,03ah	;8018   BLOAD"WARH.SCR",S:
	defb 046h,024h,0efh,085h,024h,028h,012h,029h	;8026   F$=INPUT$(1)
	defb 000h
l10_fin:

; 20 CLEAR0,&H8FFF:SCREEN 2,2,0
;     Sin sitio para cadenas y con la memoria del BASIC hasta 0x8FFF: de 0x9000 en adelante es del juego. Borra la pantalla
l20:	defw l20_fin,20	;802f
	defb 092h,011h,02ch,00ch,0ffh,08fh,03ah	;8033   CLEAR0,&H8FFF:
	defb 0c5h,020h,013h,02ch,013h,02ch,011h	;803a   SCREEN 2,2,0
	defb 000h
l20_fin:

; 30 BLOAD"W-HEAD1.BIN",R
;     Carga el juego en 0x9000-0xCF78 y arranca en 0xCF6C, que copia las bibliotecas a 0xE990 y vuelve
l30:	defw l30_fin,30	;8042
	defb 0cfh,022h,057h,02dh,048h,045h,041h,044h,031h,02eh,042h,049h,04eh,022h,02ch,052h	;8046   BLOAD"W-HEAD1.BIN",R
	defb 000h
l30_fin:

; 40 DEFUSR=&H9A00:A=USR(0)
;     Llama al juego en 0x9A00; no vuelve
l40:	defw l40_fin,40	;8057
	defb 097h,0ddh,0efh,00ch,000h,09ah,03ah	;805b   DEFUSR=&H9A00:
	defb 041h,0efh,0ddh,028h,011h,029h	;8062   A=USR(0)
	defb 000h
l40_fin:

; No hay mas lineas
	defw 00000h	;8069
