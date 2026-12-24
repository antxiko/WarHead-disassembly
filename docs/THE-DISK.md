# The disk

## The loading screen belongs to another game

![what you see while loading](imagenes/carga_como_sale.png)

*This is what you see while loading: nothing.*

The loading screen's file holds the drawing, but **the colours are missing**, and without them it all comes out plain. If we add them ourselves, this appears:

![what the file holds](imagenes/carga_con_un_color.png)

*In black and white, which is our doing.*

It reads **(G)UN RUNNER** and **EURO Soft**. At the top, in other lettering, somebody has written **(C)PONYCA**. It is not War Head.

## It does not look like the original

There are several copies of the game, and **the program is the same in all of them**. But none of them looks to us like the one Pony sold:

- **This disk** was put together by somebody else: the screen is not its own, and the game tramples on memory that an MSX with a disk drive needs. It works because the disk is not read again.
- **The cartridge** that goes round was made from the BASIC version. It copies everything to memory with a step a cartridge does not need.
- **The Italian tapes** have the same lines of BASIC, changed to load from tape.

*A guess of ours:* the original was a tape. We do not have one from Pony.

[Generation MSX](https://generation-msx.nl/software/pony-canyon/pattern-editor-robin/591) says War Head came with **Pattern Editor "Robin"**, a drawing editor by Pony. It fits with what is inside: the drawing routines have functions the game does not use and that are ready to be called from BASIC.

## The BASIC

**AUTOEXEC.BAS**

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>10</b> LOAD"w-head.bas",R</pre>

Disk BASIC runs this program at power-up: it loads W-HEAD.BAS and runs it (the R)

**W-HEAD.BAS**

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>5</b> POKE-1,170</pre>

A 170 into the last address of memory, 0xFFFF, which on an MSX whose RAM sits in an expanded slot picks the subslots: 2 in all four pages

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>10</b> SCREEN 2,2,0:BLOAD"WARH.SCR",S:F$=INPUT$(1)</pre>

SCREEN 2 with 16 x 16 sprites and no key click; loads the title picture into VRAM (the S) and waits for a key

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>20</b> CLEAR0,&amp;H8FFF:SCREEN 2,2,0</pre>

No string space, and BASIC memory up to 0x8FFF: from 0x9000 on it belongs to the game. Clears the screen

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>30</b> BLOAD"W-HEAD1.BIN",R</pre>

Loads the game at 0x9000-0xCF78 and starts it at 0xCF6C, which copies the libraries to 0xE990 and returns

<pre style="white-space:pre-wrap;overflow-wrap:anywhere;border-left:3px solid #f77;padding:6px 0 6px 12px;margin:0"><b>40</b> DEFUSR=&amp;H9A00:A=USR(0)</pre>

Calls the game at 0x9A00; it never returns


## The Italian copies

![Destroyer](imagenes/copia_destroyer_titulo.png)

*"Destroyer" and "Avenger", from 1988. They are the same program, with the signatures erased and the lettering turned into blots. The new name does not appear in the game.*

![Alienoid](imagenes/copia_alienoid_titulo.png)

![Alienoid, playing](imagenes/copia_alienoid_partida.png)

*"Alienoid", from 1989, with new lettering and in Italian.*
