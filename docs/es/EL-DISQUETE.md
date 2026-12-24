# El disquete

## La pantalla de carga es de otro juego

![lo que se ve al cargar](../imagenes/carga_como_sale.png)

*Esto es lo que se ve al cargar: nada.*

El fichero de la pantalla de carga trae el dibujo, pero **le faltan los colores**, y sin ellos sale todo liso. Si se los ponemos nosotros, aparece esto:

![lo que trae el fichero](../imagenes/carga_con_un_color.png)

*En blanco y negro, que es cosa nuestra.*

Se lee **(G)UN RUNNER** y **EURO Soft**. Arriba, con otra letra, alguien ha escrito **(C)PONYCA**. No es War Head.

## No parece el original

Hay varias copias del juego, y **el programa es el mismo en todas**. Pero ninguna nos parece la que vendió Pony:

- **Este disquete** lo montó otra persona: la pantalla es ajena, y el juego pisa la memoria que un MSX con disquetera necesita. Funciona porque después ya no se lee el disquete.
- **El cartucho** que circula se hizo a partir de la versión con BASIC. Lo copia todo a la memoria con un paso que a un cartucho no le hace falta.
- **Las cintas italianas** llevan las mismas líneas de BASIC, cambiadas para cargar de cinta.

*Suposición nuestra:* el original era una cinta. No tenemos ninguna de Pony.

[Generation MSX](https://generation-msx.nl/software/pony-canyon/pattern-editor-robin/591) dice que War Head venía con **Pattern Editor «Robin»**, un editor de dibujos de Pony. Encaja con lo que hay dentro: las rutinas de dibujo tienen funciones que el juego no usa y que están preparadas para llamarlas desde BASIC.

## El BASIC

**AUTOEXEC.BAS**

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>10</b> LOAD"w-head.bas",R</pre>

El Disk BASIC arranca este programa al encender: carga W-HEAD.BAS y lo ejecuta (la R)

**W-HEAD.BAS**

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>5</b> POKE-1,170</pre>

Un 170 en la última dirección de la memoria, 0xFFFF, que en un MSX con la ranura de la RAM ampliada elige las subranuras: la 2 en las cuatro páginas

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>10</b> SCREEN 2,2,0:BLOAD"WARH.SCR",S:F$=INPUT$(1)</pre>

SCREEN 2 con sprites de 16 x 16 y sin el ruido de las teclas; carga la pantalla de presentación en la VRAM (la S) y espera una tecla

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>20</b> CLEAR0,&amp;H8FFF:SCREEN 2,2,0</pre>

Sin sitio para cadenas y con la memoria del BASIC hasta 0x8FFF: de 0x9000 en adelante es del juego. Borra la pantalla

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>30</b> BLOAD"W-HEAD1.BIN",R</pre>

Carga el juego en 0x9000-0xCF78 y arranca en 0xCF6C, que copia las bibliotecas a 0xE990 y vuelve

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>40</b> DEFUSR=&amp;H9A00:A=USR(0)</pre>

Llama al juego en 0x9A00; no vuelve


## Las copias italianas

![Destroyer](../imagenes/copia_destroyer_titulo.png)

*«Destroyer» y «Avenger», de 1988. Son el mismo programa, con las firmas borradas y el rótulo hecho manchas. El nombre nuevo no sale en el juego.*

![Alienoid](../imagenes/copia_alienoid_titulo.png)

![Alienoid, jugando](../imagenes/copia_alienoid_partida.png)

*«Alienoid», de 1989, con rótulo nuevo y en italiano.*
