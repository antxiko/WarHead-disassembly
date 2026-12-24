#!/usr/bin/env python3
"""Los ficheros del disquete que no son el juego: los dos programas en BASIC y la pantalla de carga. Lo que hace cada linea, en
castellano y en ingles, sale de tools/lineas.tsv.

    programa.py genera       escribe src/autoexec.bas y src/w-head.bas (el texto) y sus .asm (cada linea con sus bytes y lo que hace)
    programa.py comprueba    que el texto vuelve a dar los bytes, que no hay linea sin explicar y en que se va cada byte del disquete
    programa.py monta DIR    vuelve a montar W-HEAD1.BIN y el disquete con lo reensamblado en DIR, y los compara
"""
import os
import sys
import unicodedata

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import basic as B  # noqa: E402
import disco  # noqa: E402

SRC = os.path.join(disco.RAIZ, "src")
NOTAS = {}
with open(os.path.join(AQUI, "lineas.tsv"), encoding="utf-8") as _f:
    for _l in _f.read().split("\n"):
        if _l:
            _k, _n, _es, _en = _l.split("\t")
            NOTAS[_k, int(_n)] = (_es, _en)
BAS = ("AUTOEXEC.BAS", "W-HEAD.BAS")


def llano(s):
    return "".join(c for c in unicodedata.normalize("NFD", s) if ord(c) < 0x80)


def listado(k):
    return "".join("%d %s\n" % (n, B.texto(b)) for _, n, b in B.lineas(disco.ficheros()[k][1:])[0])


def genera():
    for k in BAS:
        n0 = os.path.join(SRC, k[:-4].lower())
        with open(n0 + ".bas", "w", encoding="utf-8", newline="\n") as f:
            f.write(listado(k))
        d = disco.ficheros()[k]
        ls, fin = B.lineas(d[1:])
        o = ["; War Head (Pony Inc., 1985) para MSX, en disquete: %s, %d lineas de BASIC" % (k, len(ls)), "; Generado por tools/programa.py",
             "; Cada linea: donde empieza la siguiente, su numero, lo que dice (partido aqui en ordenes) y un 0.", "", "\torg 08000h",
             "\tdefb 0ffh\t;8000   guardado como lo tiene el BASIC en la memoria"]
        for a, n, b in ls:
            o += ["", "; %d %s" % (n, B.texto(b)), ";     %s" % llano(NOTAS[k, n][0]), "l%d:\tdefw l%d_fin,%d\t;%04x" % (n, n, n, a)]
            for i, f, t in B.ordenes(b):
                o.append("\tdefb %s\t;%04x   %s" % (",".join("0%02xh" % x for x in b[i:f]), a + 4 + i, t))
            o += ["\tdefb 000h", "l%d_fin:" % n]
        o += ["", "; No hay mas lineas", "\tdefw 00000h\t;%04x" % fin, ""]
        with open(n0 + ".asm", "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(o))
        print("  src/%s.bas y .asm: %d lineas" % (k[:-4].lower(), len(ls)))


def comprueba():
    mal, fs = [], disco.ficheros()
    for k in BAS:
        with open(os.path.join(SRC, k[:-4].lower() + ".bas"), encoding="utf-8") as f:
            if b"\xff" + B.programa(f.read()) != fs[k]:
                mal.append("%s: el texto no da los bytes del disquete" % k)
        ns = [n for _, n, _ in B.lineas(fs[k][1:])[0]]
        mal += ["%s %d sin explicar" % (k, n) for n in ns if (k, n) not in NOTAS]
        print("  %s: %d lineas, todas explicadas" % (k, len(ns)))
    d = disco.Disco()
    s = {"sector de arranque": d.sector, "las dos FAT": d.fats * d.por_fat * d.sector, "directorio": 32 * d.entradas}
    usados = 0
    for n, t, r, _, _ in d.ficheros():
        s[n] = t
        s["hueco del ultimo racimo de " + n] = len(r) * 1024 - t
        usados += len(r)
    s["racimos sin usar"] = len(d.d) - d.datos - 1024 * usados
    libre = d.d[d.lugar(2 + usados):]
    for q, v in s.items():
        print("    %-45s %7d" % (q, v))
    print("    %-45s %7d de %d" % ("total", sum(s.values()), len(d.d)))
    if sum(s.values()) != len(d.d) or set(libre) != {0xE5}:
        mal.append("no cuadra el total o los racimos libres no estan a E5")
    p = fs["WARH.SCR"]
    print("  WARH.SCR: la cabecera dice %04X-%04X y solo trae %d bytes de la VRAM: 0000-%04X. Sin la tabla de colores" % (
        p[1] | p[2] << 8, p[3] | p[4] << 8, len(p) - 7, len(p) - 8))
    for m in mal:
        print("  MAL: " + m)
    print("  OK: ni una linea ni un byte del disquete sin explicar" if not mal else "  %d fallos" % len(mal))
    return 1 if mal else 0


def monta(carpeta):
    t = {}
    for n in ("autoexec", "w-head", "warhead", "rutinas", "traslado"):
        with open(os.path.join(carpeta, n + ".bin"), "rb") as f:
            t[n] = f.read()
    prog = t["warhead"] + t["rutinas"] + t["traslado"]
    bin_ = b"\xfe" + b"".join(x.to_bytes(2, "little") for x in (0x9000, 0x9000 + len(prog) - 1, 0xCF6C)) + prog
    fs = disco.ficheros()
    nuevo = dict(fs)
    nuevo.update({"AUTOEXEC.BAS": t["autoexec"], "W-HEAD.BAS": t["w-head"], "W-HEAD1.BIN": bin_})
    mal = 0
    for n in fs:
        print("  %-13s %6d bytes: %s" % (n, len(nuevo[n]), "IGUAL" if nuevo[n] == fs[n] else "DISTINTO"))
        mal += nuevo[n] != fs[n]
    d = disco.Disco()
    o = bytearray(d.d)
    for n, largo, r, _, _ in d.ficheros():
        for i, c in enumerate(r):
            q = nuevo[n][1024 * i:1024 * i + 1024]
            o[d.lugar(c):d.lugar(c) + len(q)] = q
    print("  el disquete, con ellos dentro: %s" % ("IGUAL" if bytes(o) == d.d else "DISTINTO"))
    return 1 if mal or bytes(o) != d.d else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(monta(sys.argv[2]) if sys.argv[1:2] == ["monta"] else comprueba() if sys.argv[1:] == ["comprueba"] else genera())
